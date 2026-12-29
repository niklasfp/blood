#!/usr/bin/env bash
set -euo pipefail

# Reproducible build script for Anomaly's Darkline PDF renderer C ABI (`libreader`).
# Clones anomalyco/darkline (or reuses $DARKLINE_SRC_DIR) into .cache/darkline,
# builds crates/ffi (`reader-ffi`) in release mode, and installs the shared library
# and C header into vendor/lib/ and vendor/include/ (all gitignored).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
VENDOR_LIB_DIR="${APP_DIR}/vendor/lib"
VENDOR_INC_DIR="${APP_DIR}/vendor/include"
CACHE_SRC_DIR="${DARKLINE_SRC_DIR:-${APP_DIR}/.cache/darkline}"
DARKLINE_REPO="${DARKLINE_REPO:-https://github.com/anomalyco/darkline.git}"
DARKLINE_REF="${DARKLINE_REF:-main}"

mkdir -p "${VENDOR_LIB_DIR}" "${VENDOR_INC_DIR}"

if [ ! -d "${CACHE_SRC_DIR}/.git" ]; then
    echo "==> Cloning ${DARKLINE_REPO} (${DARKLINE_REF}) into ${CACHE_SRC_DIR}"
    mkdir -p "$(dirname "${CACHE_SRC_DIR}")"
    git clone --depth 1 --branch "${DARKLINE_REF}" "${DARKLINE_REPO}" "${CACHE_SRC_DIR}"
else
    echo "==> Reusing Darkline checkout at ${CACHE_SRC_DIR}"
fi

# Choose toolchain: Darkline pins rust-toolchain.toml = 1.99.1; if stable >= 1.99.1 is
# installed, use RUSTUP_TOOLCHAIN=stable unless the caller explicitly overrode it.
if [ -z "${RUSTUP_TOOLCHAIN:-}" ]; then
    if command -v rustc >/dev/null 2>&1; then
        export RUSTUP_TOOLCHAIN="stable"
    fi
fi

echo "==> Building Darkline crates/ffi (reader-ffi --release)..."
(
    cd "${CACHE_SRC_DIR}"
    cargo build --release -p reader-ffi --lib
)

OS_NAME="$(uname -s)"
if [ "${OS_NAME}" = "Darwin" ]; then
    SRC_LIB="${CACHE_SRC_DIR}/target/release/libreader.dylib"
    DST_LIB="${VENDOR_LIB_DIR}/libreader.dylib"
    cp -f "${SRC_LIB}" "${DST_LIB}"
    chmod 755 "${DST_LIB}"
    # Set install_name to the local vendor/lib path so `blood test`, `blood run`,
    # and binaries built anywhere on this machine resolve libreader.dylib without DYLD_LIBRARY_PATH.
    # Pass --rpath for relocatable app bundles that place libreader.dylib in @loader_path/lib.
    if [ "${1:-}" = "--rpath" ]; then
        install_name_tool -id "@rpath/libreader.dylib" "${DST_LIB}"
    else
        install_name_tool -id "${DST_LIB}" "${DST_LIB}"
    fi
    codesign --force --sign - "${DST_LIB}" >/dev/null 2>&1 || true
    echo "==> Installed ${DST_LIB} ($(du -h "${DST_LIB}" | awk '{print $1}'))"
elif [ "${OS_NAME}" = "Linux" ]; then
    SRC_LIB="${CACHE_SRC_DIR}/target/release/libreader.so"
    DST_LIB="${VENDOR_LIB_DIR}/libreader.so"
    cp -f "${SRC_LIB}" "${DST_LIB}"
    chmod 755 "${DST_LIB}"
    echo "==> Installed ${DST_LIB} ($(du -h "${DST_LIB}" | awk '{print $1}'))"
else
    echo "Unsupported OS for build_darkline_ffi.sh: ${OS_NAME}" >&2
    exit 1
fi

if [ -f "${CACHE_SRC_DIR}/crates/ffi/include/reader.h" ]; then
    cp -f "${CACHE_SRC_DIR}/crates/ffi/include/reader.h" "${VENDOR_INC_DIR}/reader.h"
    echo "==> Installed ${VENDOR_INC_DIR}/reader.h"
fi

# Build tiny panic-safe PDF/A-2b & standards inspection C ABI shim (`libdarkline_pdfa`)
# using Darkline's `reader-ops` + `reader-core` crates and sharing its Cargo target dir.
SHIM_DIR="${APP_DIR}/.cache/pdfa-shim"
mkdir -p "${SHIM_DIR}/src"
cp -f "${SCRIPT_DIR}/pdfa_shim.rs" "${SHIM_DIR}/src/lib.rs"
{
    cat <<EOF
[package]
name = "darkline-pdfa-shim"
version = "0.1.0"
edition = "2024"

[lib]
name = "darkline_pdfa"
crate-type = ["cdylib"]

[dependencies]
reader-ops = { path = "${CACHE_SRC_DIR}/crates/ops" }
reader-core = { path = "${CACHE_SRC_DIR}/crates/core", default-features = false, features = ["store", "serde", "system-fonts", "threads"] }

[patch.crates-io]
EOF
    awk '/^\[patch\.crates-io\]/{flag=1; next} /^\[/{flag=0} flag && /= *\{/' "${CACHE_SRC_DIR}/Cargo.toml" \
        | sed "s|path = \"vendor/|path = \"${CACHE_SRC_DIR}/vendor/|g"
} > "${SHIM_DIR}/Cargo.toml"
cp -f "${CACHE_SRC_DIR}/Cargo.lock" "${SHIM_DIR}/Cargo.lock"

echo "==> Building Darkline PDF/A-2b shim (libdarkline_pdfa)..."
CARGO_TARGET_DIR="${CACHE_SRC_DIR}/target" cargo build --release --manifest-path "${SHIM_DIR}/Cargo.toml"

if [ "${OS_NAME}" = "Darwin" ]; then
    SRC_PDFA="${CACHE_SRC_DIR}/target/release/libdarkline_pdfa.dylib"
    PDFA_LIB="${VENDOR_LIB_DIR}/libdarkline_pdfa.dylib"
    cp -f "${SRC_PDFA}" "${PDFA_LIB}"
    chmod 755 "${PDFA_LIB}"
    if [ "${1:-}" = "--rpath" ]; then
        install_name_tool -id "@rpath/libdarkline_pdfa.dylib" "${PDFA_LIB}"
    else
        install_name_tool -id "${PDFA_LIB}" "${PDFA_LIB}"
    fi
    codesign --force --sign - "${PDFA_LIB}" >/dev/null 2>&1 || true
    echo "==> Installed ${PDFA_LIB} ($(du -h "${PDFA_LIB}" | awk '{print $1}'))"
elif [ "${OS_NAME}" = "Linux" ]; then
    SRC_PDFA="${CACHE_SRC_DIR}/target/release/libdarkline_pdfa.so"
    PDFA_LIB="${VENDOR_LIB_DIR}/libdarkline_pdfa.so"
    cp -f "${SRC_PDFA}" "${PDFA_LIB}"
    chmod 755 "${PDFA_LIB}"
    echo "==> Installed ${PDFA_LIB} ($(du -h "${PDFA_LIB}" | awk '{print $1}'))"
fi

echo "==> Done! Darkline FFI & PDF/A libraries are ready for Blood."
