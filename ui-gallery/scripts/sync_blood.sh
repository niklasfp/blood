#!/usr/bin/env bash
# Blood upgrade, coverage & API drift-detection script for ui-gallery.
# Works on macOS and Linux using standard POSIX/bash tools.
#
# Usage:
#   ./scripts/sync_blood.sh [--check] [--apply] [--verify] [-h|--help]

set -euo pipefail

export PATH="$HOME/.blood/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GALLERY_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

DO_CHECK=0
DO_APPLY=0
DO_VERIFY=0
DO_NOTIFY=0

usage() {
    cat <<'EOF'
Usage: ./scripts/sync_blood.sh [OPTIONS]

Automated Blood toolchain upgrade, API drift detection, and verification for ui-gallery.

Options:
  --check     (default) Check for Blood updates and print the Drift & Coverage Report.
  --notify    Send a desktop notification (macOS/Linux) when a Blood update or API drift
              is detected (read-only; NEVER auto-updates).
  --apply     Run `blood update` (if available), then `blood pkg update && blood pkg lock`
              inside ui-gallery/, and automatically run the Drift & Coverage Report.
  --verify    Run `blood check`, `blood lint`, `blood test`, release build, and capture
              headless GPU (`--audit`) + TUI (`--tui-snap`) snapshots under /tmp.
  -h, --help  Show this help message.
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --check)
            DO_CHECK=1
            ;;
        --notify)
            DO_NOTIFY=1
            ;;
        --apply)
            DO_APPLY=1
            ;;
        --verify)
            DO_VERIFY=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            printf 'error: unknown option: %s\n\n' "$1" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

if [ "$DO_CHECK" -eq 0 ] && [ "$DO_APPLY" -eq 0 ] && [ "$DO_VERIFY" -eq 0 ]; then
    DO_CHECK=1
fi

if ! command -v blood >/dev/null 2>&1; then
    printf 'error: `blood` CLI not found on PATH (checked %s/bin).\n' "$HOME/.blood" >&2
    exit 1
fi

# Colors only when stdout is a TTY and NO_COLOR is unset.
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    C_BOLD="$(printf '\033[1m')"
    C_DIM="$(printf '\033[2m')"
    C_GREEN="$(printf '\033[32m')"
    C_YELLOW="$(printf '\033[33m')"
    C_RED="$(printf '\033[31m')"
    C_CYAN="$(printf '\033[36m')"
    C_RESET="$(printf '\033[0m')"
else
    C_BOLD=""
    C_DIM=""
    C_GREEN=""
    C_YELLOW=""
    C_RED=""
    C_CYAN=""
    C_RESET=""
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/sync-blood.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

section() {
    printf '\n%s== %s ==%s\n' "$C_BOLD$C_CYAN" "$1" "$C_RESET"
}

# Read coverage report from a built ui-gallery binary (`--coverage`) if available,
# falling back to parsing `coverage_report()` directly from `state.blood`.
load_coverage_report() {
    local out_file="$1"
    local source_label="state.blood (fallback)"
    local bin=""
    local candidate=""

    for candidate in \
        "/tmp/ui-gallery-release" \
        "$GALLERY_DIR/ui-gallery" \
        "$GALLERY_DIR/target/release/ui-gallery" \
        "$GALLERY_DIR/target/debug/ui-gallery"
    do
        if [ -x "$candidate" ] && [ -f "$candidate" ]; then
            # Skip stale binaries older than state.blood, and verify `--coverage`
            # is advertised in `--help` so older binaries don't accidentally open GUI.
            if [ -f "$GALLERY_DIR/state.blood" ] && [ "$GALLERY_DIR/state.blood" -nt "$candidate" ]; then
                continue
            fi
            if "$candidate" --help 2>/dev/null | grep -q -- '--coverage' \
                && "$candidate" --coverage >"$out_file" 2>/dev/null \
                && grep -q 'ui_kit_covered:' "$out_file"; then
                bin="$candidate"
                source_label="$bin --coverage"
                break
            fi
        fi
    done

    if [ -z "$bin" ]; then
        if [ ! -f "$GALLERY_DIR/state.blood" ]; then
            printf 'error: missing %s/state.blood\n' "$GALLERY_DIR" >&2
            exit 1
        fi
        awk '
            /pub fn coverage_report\(/ { in_fn = 1; next }
            in_fn && /^[[:space:]]*"""/ {
                if (in_str) { exit }
                in_str = 1
                next
            }
            in_fn && in_str {
                sub(/^[[:space:]]+/, "")
                sub(/[[:space:]]+$/, "")
                if (length($0) > 0) print
            }
        ' "$GALLERY_DIR/state.blood" >"$out_file"
    fi

    printf '%s' "$source_label"
}

cov_field() {
    local file="$1"
    local key="$2"
    awk -v k="$key" '
        index($0, k ":") == 1 {
            val = substr($0, length(k) + 2)
            sub(/^[[:space:]]+/, "", val)
            sub(/[[:space:]]+$/, "", val)
            print val
            exit
        }
    ' "$file"
}

csv_to_sorted_lines() {
    local csv="$1"
    local out_file="$2"
    if [ -z "$csv" ]; then
        : >"$out_file"
        return
    fi
    printf '%s\n' "$csv" \
        | tr ',' '\n' \
        | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' \
        | awk 'NF > 0' \
        | LC_ALL=C sort -u >"$out_file"
}

# Locate the Blood package cache directory containing fetched pkg/<name> sources.
pkg_cache_root() {
    if [ -n "${BLOOD_PKG_CACHE:-}" ] && [ -d "$BLOOD_PKG_CACHE" ]; then
        printf '%s' "$BLOOD_PKG_CACHE"
    elif [ -n "${XDG_CACHE_HOME:-}" ] && [ -d "$XDG_CACHE_HOME/blood/v1/pkgs" ]; then
        printf '%s/blood/v1/pkgs' "$XDG_CACHE_HOME"
    elif [ -d "$HOME/.cache/blood/v1/pkgs" ]; then
        printf '%s/.cache/blood/v1/pkgs' "$HOME"
    elif [ -d "$HOME/Library/Caches/blood/v1/pkgs" ]; then
        printf '%s/Library/Caches/blood/v1/pkgs' "$HOME"
    else
        printf ''
    fi
}

# Find the locked blake3 hash for a dependency in package.lock.
lock_hash_for_pkg() {
    local pkg_name="$1"
    local lock_file="$GALLERY_DIR/package.lock"
    [ -f "$lock_file" ] || return 0
    awk -v target="$pkg_name" '
        /LockedDep[[:space:]]*\{/ { in_dep = 1; matched = 0; next }
        in_dep && /^[[:space:]]*\}/ { in_dep = 0; matched = 0; next }
        in_dep && /name:[[:space:]]*"/ {
            line = $0
            sub(/.*name:[[:space:]]*"/, "", line)
            sub(/".*/, "", line)
            if (line == target) matched = 1
        }
        in_dep && matched && /hash:[[:space:]]*"blake3:/ {
            line = $0
            sub(/.*hash:[[:space:]]*"blake3:/, "", line)
            sub(/".*/, "", line)
            print line
            exit
        }
    ' "$lock_file"
}

# Find the `kit/` directory for `ui` or `tui` in the Blood package cache.
find_kit_dir() {
    local pkg_name="$1"
    local cache_root
    cache_root="$(pkg_cache_root)"
    [ -n "$cache_root" ] || return 0

    local hash
    hash="$(lock_hash_for_pkg "$pkg_name")"
    if [ -n "$hash" ] && [ -d "$cache_root/$hash/kit" ]; then
        printf '%s/%s/kit' "$cache_root" "$hash"
        return 0
    fi

    # Fallback: scan cached package directories for matching `name: "<pkg_name>"`.
    local d
    for d in "$cache_root"/*/kit; do
        [ -d "$d" ] || continue
        local parent
        parent="$(dirname "$d")"
        if [ -f "$parent/package.blood" ] \
            && grep -qE "name:[[:space:]]*\"$pkg_name\"" "$parent/package.blood"; then
            printf '%s' "$d"
            return 0
        fi
    done
}

# List non-test *.blood module basenames inside a kit/ directory.
list_kit_modules() {
    local kit_dir="$1"
    local out_file="$2"
    : >"$out_file"
    [ -n "$kit_dir" ] && [ -d "$kit_dir" ] || return 0

    local f base
    for f in "$kit_dir"/*.blood; do
        [ -f "$f" ] || continue
        base="$(basename "$f" .blood)"
        case "$base" in
            *_tests|*_spec|tests) continue ;;
        esac
        printf '%s\n' "$base"
    done | LC_ALL=C sort -u >"$out_file"
}

# Find the active toolchain's share/skill/pkg.sig file.
find_pkg_sig() {
    local ver="$1"
    local candidate
    for candidate in \
        "$HOME/.blood/toolchains/v$ver/share/skill/pkg.sig" \
        "$HOME/.blood/default/share/skill/pkg.sig"
    do
        if [ -f "$candidate" ]; then
            printf '%s' "$candidate"
            return 0
        fi
    done
}

# Extract top-level struct field names from a single-line `struct Name { ... }` in pkg.sig.
extract_sig_struct_fields() {
    local sig_file="$1"
    local struct_name="$2"
    local out_file="$3"
    awk -v target="struct $struct_name {" '
        index($0, target) == 1 {
            body = substr($0, length(target) + 1)
            sub(/\}[[:space:]]*$/, "", body)
            depth = 0
            token = ""
            n = length(body)
            for (i = 1; i <= n; i++) {
                ch = substr(body, i, 1)
                if (ch == "{" || ch == "<" || ch == "(" || ch == "[") {
                    depth++
                    token = token ch
                } else if (ch == "}" || ch == ">" || ch == ")" || ch == "]") {
                    depth--
                    token = token ch
                } else if (ch == "," && depth == 0) {
                    emit(token)
                    token = ""
                } else {
                    token = token ch
                }
            }
            emit(token)
            exit
        }
        function emit(seg,    pos, name) {
            sub(/^[[:space:]]+/, "", seg)
            pos = index(seg, ":")
            if (pos > 1) {
                name = substr(seg, 1, pos - 1)
                sub(/[[:space:]]+$/, "", name)
                if (length(name) > 0) print name
            }
        }
    ' "$sig_file" >"$out_file"
}

# Extract top-level enum variant names from `enum Name { ... }` in pkg.sig
# (handles both unit variants `A, B, C` and struct-payload variants `Foo { ... } Bar { ... }`).
extract_sig_enum_variants() {
    local sig_file="$1"
    local enum_name="$2"
    local out_file="$3"
    awk -v target="enum $enum_name {" '
        index($0, target) == 1 {
            body = substr($0, length(target) + 1)
            sub(/\}[[:space:]]*$/, "", body)
            depth = 0
            clean = ""
            n = length(body)
            for (i = 1; i <= n; i++) {
                ch = substr(body, i, 1)
                if (ch == "{" || ch == "<" || ch == "(" || ch == "[") {
                    depth++
                } else if (ch == "}" || ch == ">" || ch == ")" || ch == "]") {
                    depth--
                } else if (depth == 0) {
                    clean = clean ch
                }
            }
            gsub(/,/, " ", clean)
            cnt = split(clean, parts, /[[:space:]]+/)
            for (j = 1; j <= cnt; j++) {
                if (parts[j] ~ /^[A-Za-z_][A-Za-z0-9_]*$/) {
                    print parts[j]
                }
            }
            exit
        }
    ' "$sig_file" >"$out_file"
}

# Extract enum variants from `model.blood` (e.g. `pub enum GlassMode { ... }`).
extract_model_enum_variants() {
    local enum_name="$1"
    local out_file="$2"
    : >"$out_file"
    [ -f "$GALLERY_DIR/model.blood" ] || return 0
    awk -v target="pub enum $enum_name {" '
        index($0, target) == 1 { in_enum = 1; next }
        in_enum && /^[[:space:]]*\}/ { exit }
        in_enum {
            line = $0
            sub(/\/\/.*/, "", line)
            sub(/^[[:space:]]+/, "", line)
            sub(/[[:space:]]+$/, "", line)
            if (line ~ /^[A-Za-z_][A-Za-z0-9_]*$/) print line
        }
    ' "$GALLERY_DIR/model.blood" >"$out_file"
}

# Extract all package names listed in `blood guide packages` (or `blood pkg search` in Blood 0.0.30+).
extract_guide_packages() {
    local out_file="$1"
    blood guide packages 2>/dev/null | awk '
        /^## / {
            in_env = ($0 ~ /^## Environment variables/) ? 1 : 0
            next
        }
        !in_env && /^- `/ {
            line = $0
            # Keep only the package name prefix before the first ":" description separator.
            colon = index(line, ":")
            if (colon > 0) {
                prefix = substr(line, 1, colon - 1)
            } else {
                prefix = line
            }
            while (match(prefix, /`[a-z][a-z0-9_.-]*`/)) {
                tok = substr(prefix, RSTART + 1, RLENGTH - 2)
                print tok
                prefix = substr(prefix, RSTART + RLENGTH)
            }
        }
    ' | LC_ALL=C sort -u >"$out_file"
    if [ ! -s "$out_file" ]; then
        blood pkg search 2>/dev/null | awk '
            /^[a-z][a-z0-9_.-]*[[:space:]]/ { print $1 }
        ' | LC_ALL=C sort -u >"$out_file"
    fi
}

# Print a compact comma-separated list from a newline-delimited file.
join_lines() {
    local file="$1"
    awk 'NR > 1 { printf ", " } { printf "%s", $0 } END { if (NR > 0) printf "\n" }' "$file"
}

count_lines() {
    local file="$1"
    if [ -s "$file" ]; then
        wc -l <"$file" | tr -d ' '
    else
        printf '0'
    fi
}

compare_enum_surface() {
    local sig_file="$1"
    local api_enum="$2"
    local model_enum="$3"
    local sig_list="$TMP_DIR/sig_${api_enum}.txt"
    local sig_sorted="$TMP_DIR/sig_${api_enum}.sorted"
    local model_sorted="$TMP_DIR/model_${api_enum}.sorted"
    local missing_file="$TMP_DIR/missing_${api_enum}.txt"

    extract_sig_enum_variants "$sig_file" "$api_enum" "$sig_list"
    LC_ALL=C sort -u "$sig_list" >"$sig_sorted"
    local total
    total="$(count_lines "$sig_list")"
    local joined
    joined="$(join_lines "$sig_list")"

    printf '  %-20s (%2s): %s\n' "$api_enum" "$total" "${joined:-<not found in pkg.sig>}"

    if [ -n "$model_enum" ]; then
        extract_model_enum_variants "$model_enum" "$TMP_DIR/model_raw_${api_enum}.txt"
        LC_ALL=C sort -u "$TMP_DIR/model_raw_${api_enum}.txt" >"$model_sorted"
        comm -23 "$sig_sorted" "$model_sorted" >"$missing_file"
        local mcount
        mcount="$(count_lines "$missing_file")"
        if [ "$mcount" -gt 0 ]; then
            printf '    %sdrift hint:%s %s missing in model.blood `%s`: %s\n' \
                "$C_YELLOW" "$C_RESET" "$mcount" "$model_enum" "$(join_lines "$missing_file")"
        fi
    else
        # Non-mirrored enums: check references across *.blood files.
        : >"$missing_file"
        local short_name="${api_enum##*.}"
        local v
        while IFS= read -r v; do
            [ -n "$v" ] || continue
            if ! grep -qE "(${api_enum}|${short_name})\.${v}([^A-Za-z0-9_]|$)|\.${v}([[:space:]]*\{|[[:space:]]*,|[[:space:]]*\)|[[:space:]]*$)" "$GALLERY_DIR"/*.blood 2>/dev/null; then
                printf '%s\n' "$v" >>"$missing_file"
            fi
        done <"$sig_list"
        local ucount
        ucount="$(count_lines "$missing_file")"
        if [ "$ucount" -gt 0 ]; then
            printf '    %sdiff hint:%s not directly constructed in ui-gallery/*.blood: %s\n' \
                "$C_DIM" "$C_RESET" "$(join_lines "$missing_file")"
        fi
    fi
}

run_check_report() {
    local version_line installed_ver
    version_line="$(blood --version 2>&1 | head -n 1)"
    installed_ver="$(printf '%s\n' "$version_line" | awk '{ for (i=1; i<=NF; i++) if ($i ~ /^[0-9]+\.[0-9]+\.[0-9]+/) { print $i; exit } }')"

    local cov_file="$TMP_DIR/coverage.txt"
    local cov_source
    cov_source="$(load_coverage_report "$cov_file")"
    local gallery_ver stories_count ui_kit_csv tui_kit_csv pkgs_csv
    gallery_ver="$(cov_field "$cov_file" "blood_version")"
    stories_count="$(cov_field "$cov_file" "stories_count")"
    ui_kit_csv="$(cov_field "$cov_file" "ui_kit_covered")"
    tui_kit_csv="$(cov_field "$cov_file" "tui_kit_covered")"
    pkgs_csv="$(cov_field "$cov_file" "packages_covered")"

    printf '%sBlood ui-gallery — Drift & Coverage Report%s\n' "$C_BOLD" "$C_RESET"
    printf 'Gallery dir: %s\n' "$GALLERY_DIR"
    printf 'Coverage src: %s\n' "$cov_source"

    # 1. Toolchain & release status
    section "1. Toolchain & Release Status"
    printf '  Installed Blood:   %s\n' "$version_line"
    printf '  Gallery target:    %s (stories: %s)\n' "${gallery_ver:-unknown}" "${stories_count:-unknown}"

    if [ -n "$installed_ver" ] && [ -n "$gallery_ver" ] && [ "$installed_ver" != "$gallery_ver" ]; then
        printf '  %sDRIFT:%s installed Blood (%s) != gallery coverage_report blood_version (%s)\n' \
            "$C_YELLOW" "$C_RESET" "$installed_ver" "$gallery_ver"
    else
        printf '  %sOK:%s toolchain matches gallery blood_version (%s)\n' \
            "$C_GREEN" "$C_RESET" "${installed_ver:-unknown}"
    fi

    if [ -f "$GALLERY_DIR/package.lock" ]; then
        local lock_refs
        lock_refs="$(grep -E 'ref:[[:space:]]*"refs/tags/v' "$GALLERY_DIR/package.lock" \
            | sed 's/.*refs\/tags\/v//; s/".*//' | LC_ALL=C sort -u | tr '\n' ' ' | sed 's/[[:space:]]*$//')"
        printf '  package.lock tag:  %s\n' "${lock_refs:-<none>}"
        if [ -n "$installed_ver" ] && [ -n "$lock_refs" ] && [ "$lock_refs" != "$installed_ver" ]; then
            printf '  %sDRIFT:%s package.lock pins v%s, installed is v%s (run `--apply` to refresh)\n' \
                "$C_YELLOW" "$C_RESET" "$lock_refs" "$installed_ver"
        fi
    fi

    local update_out="$TMP_DIR/update_check.txt"
    local update_rc=0
    blood update --check >"$update_out" 2>&1 || update_rc=$?
    case "$update_rc" in
        0)
            printf '  Release check:     %sUp to date%s (%s)\n' \
                "$C_GREEN" "$C_RESET" "$(tr '\n' ' ' <"$update_out" | sed 's/[[:space:]]*$//')"
            ;;
        1)
            printf '  Release check:     %sUPDATE AVAILABLE%s (%s)\n' \
                "$C_YELLOW" "$C_RESET" "$(tr '\n' ' ' <"$update_out" | sed 's/[[:space:]]*$//')"
            printf '    Run: ./scripts/sync_blood.sh --apply\n'
            ;;
        *)
            printf '  Release check:     %sskipped/offline%s (%s)\n' \
                "$C_DIM" "$C_RESET" "$(tr '\n' ' ' <"$update_out" | sed 's/[[:space:]]*$//')"
            ;;
    esac

    # 2. ui.kit & tui.kit module drift
    section "2. ui.kit & tui.kit Module Coverage"
    local ui_cov="$TMP_DIR/ui_kit_cov.txt"
    local tui_cov="$TMP_DIR/tui_kit_cov.txt"
    local ui_inst="$TMP_DIR/ui_kit_inst.txt"
    local tui_inst="$TMP_DIR/tui_kit_inst.txt"
    csv_to_sorted_lines "$ui_kit_csv" "$ui_cov"
    csv_to_sorted_lines "$tui_kit_csv" "$tui_cov"

    local ui_kit_dir tui_kit_dir
    ui_kit_dir="$(find_kit_dir "ui")"
    tui_kit_dir="$(find_kit_dir "tui")"
    list_kit_modules "$ui_kit_dir" "$ui_inst"
    list_kit_modules "$tui_kit_dir" "$tui_inst"

    local ui_new="$TMP_DIR/ui_kit_new.txt"
    local ui_stale="$TMP_DIR/ui_kit_stale.txt"
    local tui_new="$TMP_DIR/tui_kit_new.txt"
    local tui_stale="$TMP_DIR/tui_kit_stale.txt"
    local ui_new_cnt=0
    local tui_new_cnt=0

    if [ -n "$ui_kit_dir" ]; then
        comm -23 "$ui_inst" "$ui_cov" >"$ui_new"
        comm -13 "$ui_inst" "$ui_cov" >"$ui_stale"
        ui_new_cnt="$(count_lines "$ui_new")"
        printf '  ui.kit:  %s covered / %s installed  (%s)\n' \
            "$(count_lines "$ui_cov")" "$(count_lines "$ui_inst")" "$ui_kit_dir"
        if [ "$ui_new_cnt" -gt 0 ]; then
            printf '    %sNEW ui.kit modules not in ui_kit_covered (%s):%s %s\n' \
                "$C_YELLOW" "$ui_new_cnt" "$C_RESET" "$(join_lines "$ui_new")"
        else
            printf '    %sOK:%s all installed ui.kit/*.blood modules are covered.\n' "$C_GREEN" "$C_RESET"
        fi
        if [ "$(count_lines "$ui_stale")" -gt 0 ]; then
            printf '    %sStale entries in ui_kit_covered:%s %s\n' \
                "$C_YELLOW" "$C_RESET" "$(join_lines "$ui_stale")"
        fi
    else
        printf '  ui.kit:  %s covered (cache dir not found; run `blood pkg lock` to populate)\n' \
            "$(count_lines "$ui_cov")"
    fi

    if [ -n "$tui_kit_dir" ]; then
        comm -23 "$tui_inst" "$tui_cov" >"$tui_new"
        comm -13 "$tui_inst" "$tui_cov" >"$tui_stale"
        tui_new_cnt="$(count_lines "$tui_new")"
        printf '  tui.kit: %s covered / %s installed  (%s)\n' \
            "$(count_lines "$tui_cov")" "$(count_lines "$tui_inst")" "$tui_kit_dir"
        if [ "$tui_new_cnt" -gt 0 ]; then
            printf '    %sNEW tui.kit modules not in tui_kit_covered (%s):%s %s\n' \
                "$C_YELLOW" "$tui_new_cnt" "$C_RESET" "$(join_lines "$tui_new")"
        else
            printf '    %sOK:%s all installed tui.kit/*.blood modules are covered.\n' "$C_GREEN" "$C_RESET"
        fi
        if [ "$(count_lines "$tui_stale")" -gt 0 ]; then
            printf '    %sStale entries in tui_kit_covered:%s %s\n' \
                "$C_YELLOW" "$C_RESET" "$(join_lines "$tui_stale")"
        fi
    else
        printf '  tui.kit: %s covered (cache dir not found; run `blood pkg lock` to populate)\n' \
            "$(count_lines "$tui_cov")"
    fi

    # 3. Core Style / Renderer / Terminal API Surface
    section "3. Renderer & Terminal API Surface (pkg.sig)"
    local sig_file
    sig_file="$(find_pkg_sig "${installed_ver:-}")"
    if [ -n "$sig_file" ]; then
        printf '  Source: %s\n' "$sig_file"
        local style_fields="$TMP_DIR/ui_style_fields.txt"
        local style_unused="$TMP_DIR/ui_style_unused.txt"
        extract_sig_struct_fields "$sig_file" "ui.Style" "$style_fields"
        local style_cnt
        style_cnt="$(count_lines "$style_fields")"
        printf '  %-20s (%2s): %s\n' "ui.Style fields" "$style_cnt" "$(join_lines "$style_fields")"

        : >"$style_unused"
        local fld
        while IFS= read -r fld; do
            [ -n "$fld" ] || continue
            if ! grep -qE "(^|[^A-Za-z0-9_])${fld}[[:space:]]*:" "$GALLERY_DIR"/*.blood 2>/dev/null; then
                printf '%s\n' "$fld" >>"$style_unused"
            fi
        done <"$style_fields"
        local unused_cnt
        unused_cnt="$(count_lines "$style_unused")"
        printf '    %sdiff hint:%s %s/%s ui.Style fields not set directly in ui-gallery/*.blood: %s\n' \
            "$C_DIM" "$C_RESET" "$unused_cnt" "$style_cnt" "$(join_lines "$style_unused")"

        compare_enum_surface "$sig_file" "ui.Glass" "GlassMode"
        compare_enum_surface "$sig_file" "ui.SurfaceMode" ""
        compare_enum_surface "$sig_file" "ui.HostCap" ""
        compare_enum_surface "$sig_file" "ui.Alert.Style" ""
        compare_enum_surface "$sig_file" "motion.WheelCurve" ""
        compare_enum_surface "$sig_file" "tui.Border" "BorderMode"
        compare_enum_surface "$sig_file" "terminal.Glyphs" "GlyphMode"
    else
        printf '  %sWARN:%s pkg.sig not found under %s/toolchains\n' "$C_YELLOW" "$C_RESET" "$HOME/.blood"
    fi

    # 4. First-party packages catalog partition
    section '4. Blood First-Party Packages (`blood guide packages`)'
    local guide_pkgs="$TMP_DIR/guide_pkgs.txt"
    local cov_pkgs="$TMP_DIR/cov_pkgs.txt"
    local pkgs_covered_in_guide="$TMP_DIR/pkgs_covered_in_guide.txt"
    local pkgs_avail="$TMP_DIR/pkgs_avail.txt"
    extract_guide_packages "$guide_pkgs"
    csv_to_sorted_lines "$pkgs_csv" "$cov_pkgs"

    comm -12 "$guide_pkgs" "$cov_pkgs" >"$pkgs_covered_in_guide"
    comm -23 "$guide_pkgs" "$cov_pkgs" >"$pkgs_avail"

    local total_guide covered_cnt avail_cnt
    total_guide="$(count_lines "$guide_pkgs")"
    covered_cnt="$(count_lines "$pkgs_covered_in_guide")"
    avail_cnt="$(count_lines "$pkgs_avail")"

    printf '  Catalog total: %s packages  |  Covered: %s  |  Available to add: %s\n' \
        "$total_guide" "$covered_cnt" "$avail_cnt"
    printf '\n  %sCovered in ui-gallery (%s):%s\n    %s\n' \
        "$C_GREEN" "$covered_cnt" "$C_RESET" "$(join_lines "$pkgs_covered_in_guide")"
    printf '\n  %sAvailable to add (%s):%s\n    %s\n' \
        "$C_CYAN" "$avail_cnt" "$C_RESET" "$(join_lines "$pkgs_avail")"

    # 5. Summary & Next Steps
    section "Summary"
    printf '  ui.kit drift: %s new  |  tui.kit drift: %s new  |  pkg coverage: %s/%s\n' \
        "$ui_new_cnt" "$tui_new_cnt" "$covered_cnt" "$total_guide"
    local upgrade_doc="$HOME/.blood/toolchains/v${installed_ver:-}/share/migrations/UPGRADE.md"
    if [ -f "$upgrade_doc" ]; then
        printf '  Release notes: %s\n' "$upgrade_doc"
    fi
    printf '  Playbook:      %s/UPDATING.md\n' "$GALLERY_DIR"
}

run_apply() {
    section "Applying Blood Toolchain & Package Updates"
    local check_rc=0
    blood update --check >/dev/null 2>&1 || check_rc=$?
    if [ "$check_rc" -eq 1 ]; then
        printf '  New Blood release detected; running `blood update`...\n'
        blood update
    elif [ "$check_rc" -eq 0 ]; then
        printf '  Blood toolchain is already up to date (%s).\n' "$(blood --version 2>&1 | head -n 1)"
    else
        printf '  %sWARN:%s `blood update --check` failed (offline or network error); continuing with local pkg sync.\n' \
            "$C_YELLOW" "$C_RESET"
    fi

    printf '  Updating locked packages inside %s...\n' "$GALLERY_DIR"
    (
        cd "$GALLERY_DIR"
        blood pkg update
        blood pkg lock
    )
    printf '  %sOK:%s package.lock refreshed.\n' "$C_GREEN" "$C_RESET"

    # Always run the drift & coverage report after applying updates.
    run_check_report
}

run_verify() {
    section "Running Full Verification Gate & Headless Visual Audits"
    local bin_out="/tmp/ui-gallery-release"
    local audit_dir="/tmp/ui-gallery-audit"
    local tui_dir="/tmp/ui-gallery-tui"

    (
        cd "$GALLERY_DIR"
        printf '  [1/6] blood check\n'
        blood check
        printf '  [2/6] blood lint\n'
        blood lint
        printf '  [3/6] blood test\n'
        blood test
        printf '  [4/6] blood build --release -o %s\n' "$bin_out"
        blood build --release -o "$bin_out"
    )

    printf '  [5/6] %s --audit %s\n' "$bin_out" "$audit_dir"
    "$bin_out" --audit "$audit_dir"

    printf '  [6/6] %s --tui-snap %s\n' "$bin_out" "$tui_dir"
    "$bin_out" --tui-snap "$tui_dir"

    local png_cnt tui_cnt
    png_cnt="$(find "$audit_dir" -maxdepth 1 -type f -name '*.png' 2>/dev/null | wc -l | tr -d ' ')"
    tui_cnt="$(find "$tui_dir" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')"
    printf '\n  %sPASS:%s verify gate succeeded (%s Retina GPU PNGs in %s, %s TUI snapshots in %s).\n' \
        "$C_GREEN" "$C_RESET" "$png_cnt" "$audit_dir" "$tui_cnt" "$tui_dir"
}

send_desktop_notification() {
    local title="$1"
    local body="$2"
    if command -v osascript >/dev/null 2>&1; then
        osascript -e "display notification \"${body//\"/\\\"}\" with title \"${title//\"/\\\"}\"" >/dev/null 2>&1 || true
    elif command -v notify-send >/dev/null 2>&1; then
        notify-send "$title" "$body" >/dev/null 2>&1 || true
    fi
}

if [ "$DO_APPLY" -eq 1 ]; then
    run_apply
elif [ "$DO_CHECK" -eq 1 ]; then
    report_out="$(run_check_report)"
    printf '%s\n' "$report_out"
    if [ "$DO_NOTIFY" -eq 1 ]; then
        if printf '%s\n' "$report_out" | grep -Eq 'UPDATE AVAILABLE|NEW ui\.kit|NEW tui\.kit|DRIFT:'; then
            send_desktop_notification "Blood Update / Drift Detected" "Run ./scripts/sync_blood.sh --check for details (no auto-update performed)."
        fi
    fi
fi

if [ "$DO_VERIFY" -eq 1 ]; then
    run_verify
fi
