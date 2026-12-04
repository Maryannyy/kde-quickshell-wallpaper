#!/usr/bin/env bash
set -u

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/wallpicker"
THUMBS_DIR="$CACHE_DIR/thumbs"
COLORS_FILE="$CACHE_DIR/colors.json"
CURRENT_WALL_FILE="$CACHE_DIR/current_wallpaper"

mkdir -p "$THUMBS_DIR"

decode_path() {
    local raw="$1"
    if [[ "$raw" == file://* ]]; then
        raw="${raw#file://}"
        if command -v python3 >/dev/null 2>&1; then
            python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.argv[1]))' "$raw"
            return
        fi
    fi
    printf '%s\n' "$raw"
}

is_video() {
    local lower
    lower="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
    case "$lower" in
        *.mp4|*.webm|*.mkv|*.mov|*.avi|*.m4v) return 0 ;;
        *) return 1 ;;
    esac
}

is_gif_or_avif() {
    local lower
    lower="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
    case "$lower" in
        *.gif|*.avif) return 0 ;;
        *) return 1 ;;
    esac
}

md5_of() {
    printf '%s' "$1" | md5sum | cut -d' ' -f1
}

ensure_video_thumb() {
    local src="$1"
    local hash thumb
    hash="$(md5_of "$src")"
    thumb="$THUMBS_DIR/${hash}.jpg"
    if [[ -s "$thumb" && "$thumb" -nt "$src" ]]; then
        printf '%s\n' "$thumb"
        return 0
    fi
    if ! command -v ffmpeg >/dev/null 2>&1; then
        return 1
    fi
    if ffmpeg -y -loglevel error -ss 00:00:01 -i "$src" -vframes 1 -vf "scale=960:-1:flags=lanczos" -q:v 3 "$thumb.tmp.jpg" 2>/dev/null && [[ -s "$thumb.tmp.jpg" ]]; then
        mv -f "$thumb.tmp.jpg" "$thumb"
        printf '%s\n' "$thumb"
        return 0
    fi
    if ffmpeg -y -loglevel error -ss 0 -i "$src" -vframes 1 -vf "scale=960:-1:flags=lanczos" -q:v 3 "$thumb.tmp.jpg" 2>/dev/null && [[ -s "$thumb.tmp.jpg" ]]; then
        mv -f "$thumb.tmp.jpg" "$thumb"
        printf '%s\n' "$thumb"
        return 0
    fi
    rm -f "$thumb.tmp.jpg"
    return 1
}

run_matugen() {
    local wall_path="$1"
    local mode="${2:-dark}"
    local scheme="${3:-scheme-tonal-spot}"
    local system_theme="${4:-true}"

    command -v matugen >/dev/null 2>&1 || return 0
    [[ -f "$wall_path" ]] || return 0

    local target_img="$wall_path"
    if is_video "$wall_path" || is_gif_or_avif "$wall_path"; then
        target_img="$(ensure_video_thumb "$wall_path")" || return 1
    fi

    local tmp_json="$COLORS_FILE.tmp"
    local ok=0
    if matugen image "$target_img" --source-color-index 0 -m "$mode" -t "$scheme" -j hex > "$tmp_json" 2>/dev/null && [[ -s "$tmp_json" ]]; then
        mv -f "$tmp_json" "$COLORS_FILE"
        ok=1
    elif matugen image "$target_img" --source-color-index 0 -m "$mode" -t "$scheme" --dry-run -j hex > "$tmp_json" 2>/dev/null && [[ -s "$tmp_json" ]]; then
        mv -f "$tmp_json" "$COLORS_FILE"
        ok=1
    else
        rm -f "$tmp_json"
    fi

    if [[ "$ok" -eq 1 && "$system_theme" == "true" ]]; then
        local script_dir
        script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        if [[ -x "$script_dir/apply-system-theme.py" ]]; then
            python3 "$script_dir/apply-system-theme.py" "$COLORS_FILE" "$mode" >/dev/null 2>&1 || true
        fi
    fi
    [[ "$ok" -eq 1 ]]
}

apply_kde_wallpaper() {
    local wall_path="$1"
    local trans_type="$2"
    local trans_dur="$3"
    local mute_video="$4"

    local url="file://${wall_path}"
    local safe_url="${url//\\/\\\\}"
    safe_url="${safe_url//\'/\\\'}"

    local mute_js="true"
    [[ "$mute_video" == "false" ]] && mute_js="false"

    local nonce
    nonce="$(date +%s%N)"

    local js_script="
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = 'org.kde.wallpicker.animated';
    d.currentConfigGroup = Array('Wallpaper', 'org.kde.wallpicker.animated', 'General');
    d.writeConfig('TransitionType', '${trans_type}');
    d.writeConfig('TransitionDuration', ${trans_dur});
    d.writeConfig('MuteVideo', ${mute_js});
    d.writeConfig('ApplyNonce', '${nonce}');
    d.writeConfig('WallpaperSource', '${safe_url}');
}"
    qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$js_script" >/dev/null
}

apply_wlroots_wallpaper() {
    local wall_path="$1"
    local trans_type="$2"
    local trans_dur="$3"
    local mute_video="$4"

    if is_video "$wall_path"; then
        if command -v mpvpaper >/dev/null 2>&1; then
            pkill -x mpvpaper >/dev/null 2>&1 || true
            local mpv_opts="loop"
            [[ "$mute_video" != "false" ]] && mpv_opts="no-audio loop"
            mpvpaper -f -p -o "$mpv_opts" "*" "$wall_path" >/dev/null 2>&1 &
        fi
        return 0
    fi

    pkill -x mpvpaper >/dev/null 2>&1 || true

    local wall_bin=""
    local daemon_bin=""
    if command -v awww >/dev/null 2>&1; then
        wall_bin="awww"
        daemon_bin="awww-daemon"
    elif command -v swww >/dev/null 2>&1; then
        wall_bin="swww"
        daemon_bin="swww-daemon"
    fi

    if [[ -n "$wall_bin" ]]; then
        if ! pgrep -x "$daemon_bin" >/dev/null 2>&1; then
            "$daemon_bin" >/dev/null 2>&1 &
            sleep 0.3
        fi
        local mapped_type="fade"
        case "$trans_type" in
            none) mapped_type="none" ;;
            wipe) mapped_type="wipe" ;;
            curtain) mapped_type="grow" ;;
            slideLeft) mapped_type="left" ;;
            slideUp) mapped_type="top" ;;
            zoom) mapped_type="outer" ;;
            *) mapped_type="fade" ;;
        esac
        local sec
        sec="$(awk "BEGIN { printf \"%.2f\", $trans_dur / 1000.0 }")"
        "$wall_bin" img "$wall_path" --transition-type "$mapped_type" --transition-duration "$sec" >/dev/null 2>&1 || true
    fi
}

generate_thumbs() {
    local dir="$1"
    [[ -d "$dir" ]] || return 0
    local f
    while IFS= read -r -d '' f; do
        ensure_video_thumb "$f" >/dev/null 2>&1 || true
    done < <(find "$dir" -maxdepth 1 -type f \( -iname "*.mp4" -o -iname "*.webm" -o -iname "*.mkv" -o -iname "*.mov" -o -iname "*.avi" -o -iname "*.m4v" \) -print0 2>/dev/null)
}

ACTION="${1:-apply}"
shift || true

case "$ACTION" in
    apply)
        WALL_PATH="$(decode_path "${1:-}")"
        TRANS_TYPE="${2:-fade}"
        TRANS_DUR="${3:-600}"
        MUTE_VIDEO="${4:-true}"
        MATUGEN_ON="${5:-true}"
        MATUGEN_MODE="${6:-dark}"
        MATUGEN_SCHEME="${7:-scheme-tonal-spot}"
        MATUGEN_SYSTEM="${8:-true}"

        [[ -n "$WALL_PATH" && -f "$WALL_PATH" ]] || exit 1
        printf '%s' "$WALL_PATH" > "$CURRENT_WALL_FILE"

        if pgrep -x plasmashell >/dev/null 2>&1; then
            apply_kde_wallpaper "$WALL_PATH" "$TRANS_TYPE" "$TRANS_DUR" "$MUTE_VIDEO"
        else
            apply_wlroots_wallpaper "$WALL_PATH" "$TRANS_TYPE" "$TRANS_DUR" "$MUTE_VIDEO"
        fi

        if [[ "$MATUGEN_ON" == "true" ]]; then
            run_matugen "$WALL_PATH" "$MATUGEN_MODE" "$MATUGEN_SCHEME" "$MATUGEN_SYSTEM" || true
        fi
        ;;
    matugen)
        WALL_PATH="$(decode_path "${1:-}")"
        MATUGEN_MODE="${2:-dark}"
        MATUGEN_SCHEME="${3:-scheme-tonal-spot}"
        MATUGEN_SYSTEM="${4:-true}"

        if [[ -z "$WALL_PATH" && -f "$CURRENT_WALL_FILE" ]]; then
            WALL_PATH="$(cat "$CURRENT_WALL_FILE")"
        fi
        if [[ -z "$WALL_PATH" ]] && pgrep -x plasmashell >/dev/null 2>&1; then
            WALL_PATH="$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
                var ds = desktops();
                if (ds.length > 0) {
                    var d = ds[0];
                    d.currentConfigGroup = Array("Wallpaper", d.wallpaperPlugin, "General");
                    print(d.readConfig("WallpaperSource") || d.readConfig("Image"));
                }
            ' 2>/dev/null | head -n 1)"
            WALL_PATH="$(decode_path "$WALL_PATH")"
        fi
        [[ -n "$WALL_PATH" && -f "$WALL_PATH" ]] && run_matugen "$WALL_PATH" "$MATUGEN_MODE" "$MATUGEN_SCHEME" "$MATUGEN_SYSTEM"
        ;;
    thumbs)
        WALL_DIR="$(decode_path "${1:-}")"
        generate_thumbs "$WALL_DIR"
        ;;
    *)
        echo "Unknown action: $ACTION" >&2
        exit 1
        ;;
esac
