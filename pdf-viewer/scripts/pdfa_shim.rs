//! Tiny panic-safe C ABI shim exposing Darkline `reader-ops`'s PDF/A-2b archival converter
//! (`edit::pdfa::save_pdfa_2b_bytes`) and PDF/A + PDF/UA standards inspector
//! (`inspect::Inspector::standards` + `edit::pdfa::preflight`) to Blood FFI.

use std::cell::RefCell;
use std::ffi::{CStr, c_char};
use std::path::Path;
use std::sync::Arc;

thread_local! {
    static LAST_ERR: RefCell<String> = const { RefCell::new(String::new()) };
}

fn set_err(msg: impl Into<String>) {
    LAST_ERR.with(|slot| *slot.borrow_mut() = msg.into());
}

fn clear_err() {
    LAST_ERR.with(|slot| slot.borrow_mut().clear());
}

fn write_buf(text: &str, out: *mut u8, cap: usize, out_len: *mut usize) {
    let bytes = text.as_bytes();
    if !out_len.is_null() {
        unsafe { *out_len = bytes.len() };
    }
    if !out.is_null() && cap > 0 {
        let n = bytes.len().min(cap);
        unsafe {
            std::ptr::copy_nonoverlapping(bytes.as_ptr(), out, n);
        }
    }
}

fn cstr_to_str<'a>(p: *const c_char) -> Result<&'a str, String> {
    if p.is_null() {
        return Err("null path pointer".into());
    }
    unsafe { CStr::from_ptr(p) }
        .to_str()
        .map_err(|_| "path is not valid UTF-8".into())
}

fn open_edit_doc(path: &Path) -> Result<reader_ops::edit::EditDoc, String> {
    let data = std::fs::read(path).map_err(|e| format!("read {}: {e}", path.display()))?;
    let bytes = Arc::new(reader_ops::Bytes::Owned(data));
    reader_ops::edit::open(bytes, None, Some(path)).map_err(|e| format!("open PDF: {e}"))
}

/// Copies the thread-local last error message into `out_buf` and returns its full byte length.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn darkline_pdfa_last_error(out_buf: *mut u8, out_cap: usize) -> usize {
    LAST_ERR.with(|slot| {
        let s = slot.borrow();
        let bytes = s.as_bytes();
        if !out_buf.is_null() && out_cap > 0 {
            let n = bytes.len().min(out_cap);
            unsafe {
                std::ptr::copy_nonoverlapping(bytes.as_ptr(), out_buf, n);
            }
        }
        bytes.len()
    })
}

/// Converts `in_path` to a PDF/A-2b archival copy written to `out_path` via
/// `reader_ops::edit::pdfa::save_pdfa_2b_bytes` (strips JS scripts, removes non-PDF/A
/// attachments, embeds sRGB ICC OutputIntent, writes uncompressed PDF/A-2b XMP packet).
/// Writes newline-separated preflight/conversion warnings into `warn_buf`.
/// Returns `0` on success, non-zero on error (see `darkline_pdfa_last_error`).
#[unsafe(no_mangle)]
pub unsafe extern "C" fn darkline_pdfa_convert(
    in_path: *const c_char,
    out_path: *const c_char,
    warn_buf: *mut u8,
    warn_cap: usize,
    warn_len: *mut usize,
) -> i32 {
    clear_err();
    let res = std::panic::catch_unwind(|| -> Result<String, String> {
        let src = cstr_to_str(in_path)?;
        let dst = cstr_to_str(out_path)?;
        let doc = open_edit_doc(Path::new(src))?;
        let (bytes, warnings) = reader_ops::edit::pdfa::save_pdfa_2b_bytes(&doc)
            .map_err(|e| format!("PDF/A-2b save failed: {e}"))?;
        std::fs::write(dst, &bytes).map_err(|e| format!("write {dst}: {e}"))?;
        Ok(warnings.join("\n"))
    });
    match res {
        Ok(Ok(warns)) => {
            write_buf(&warns, warn_buf, warn_cap, warn_len);
            0
        }
        Ok(Err(msg)) => {
            set_err(msg);
            1
        }
        Err(_) => {
            set_err("internal panic in darkline_pdfa_convert");
            2
        }
    }
}

/// Runs Darkline's PDF/A & PDF/UA standards inspector (`Inspector::standards`) and PDF/A
/// preflight (`edit::pdfa::preflight`) on `in_path`.
/// Writes a structured key=value summary into `out_buf`.
/// Returns `0` on success, non-zero on error.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn darkline_pdfa_check(
    in_path: *const c_char,
    out_buf: *mut u8,
    out_cap: usize,
    out_len: *mut usize,
) -> i32 {
    clear_err();
    let res = std::panic::catch_unwind(|| -> Result<String, String> {
        let src = cstr_to_str(in_path)?;
        let path = Path::new(src);
        let raw = std::fs::read(path).map_err(|e| format!("read {src}: {e}"))?;
        let bytes = Arc::new(reader_ops::Bytes::Owned(raw));

        let edit_doc = reader_ops::edit::open(Arc::clone(&bytes), None, Some(path))
            .map_err(|e| format!("open PDF: {e}"))?;
        let pre = reader_ops::edit::pdfa::preflight(&edit_doc);

        let insp = reader_ops::inspect::Inspector::open(bytes, None)
            .map_err(|e| format!("inspect PDF: {e}"))?;
        let cancel = reader_core::CancelToken::new();
        let report = insp
            .standards(&cancel)
            .map_err(|e| format!("standards check: {e}"))?;

        let mut lines = Vec::new();
        if let Some(rep) = report {
            lines.push(format!(
                "pdfa_claim={}",
                rep.claims.pdfa.as_deref().unwrap_or("none")
            ));
            lines.push(format!(
                "pdfua_claim={}",
                rep.claims.pdfua.as_deref().unwrap_or("none")
            ));
            lines.push(format!("xmp_present={}", if rep.claims.xmp_present { 1 } else { 0 }));
            lines.push(format!(
                "output_intent={}",
                rep.output_intent.as_deref().unwrap_or("none")
            ));
            lines.push(format!("pass={}", rep.pass_count));
            lines.push(format!("fail={}", rep.fail_count));
            lines.push(format!("warn={}", rep.warn_count));
            lines.push(format!("unembedded_fonts={}", pre.unembedded_fonts.len()));
            lines.push(format!("total_fonts={}", pre.total_fonts));
            lines.push(format!("scripts={}", pre.scripts_count));
            lines.push(format!("attachments={}", pre.attachments_count));
            lines.push(format!("encrypted={}", if pre.encrypted { 1 } else { 0 }));
            lines.push(format!("signed={}", if pre.signed { 1 } else { 0 }));
            for chk in &rep.checks {
                let st = format!("{:?}", chk.status);
                if st == "Fail" || st == "Warn" {
                    lines.push(format!("issue={}:{}:{}", st, chk.id, chk.value));
                }
            }
        } else {
            lines.push("pdfa_claim=none".into());
            lines.push("pass=0".into());
            lines.push("fail=0".into());
            lines.push("warn=0".into());
            lines.push(format!("unembedded_fonts={}", pre.unembedded_fonts.len()));
            lines.push(format!("total_fonts={}", pre.total_fonts));
            lines.push(format!("scripts={}", pre.scripts_count));
            lines.push(format!("attachments={}", pre.attachments_count));
            lines.push(format!("encrypted={}", if pre.encrypted { 1 } else { 0 }));
            lines.push(format!("signed={}", if pre.signed { 1 } else { 0 }));
            lines.push(format!(
                "output_intent={}",
                if pre.has_output_intent { "present" } else { "none" }
            ));
        }
        Ok(lines.join("\n"))
    });
    match res {
        Ok(Ok(summary)) => {
            write_buf(&summary, out_buf, out_cap, out_len);
            0
        }
        Ok(Err(msg)) => {
            set_err(msg);
            1
        }
        Err(_) => {
            set_err("internal panic in darkline_pdfa_check");
            2
        }
    }
}
