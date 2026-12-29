#!/bin/bash

# Default starting directory for the macOS folder picker
DEFAULT_DIR="$(pwd)"

while true; do
    clear
    echo "================================================="
    echo "   YouTube MP3 / MP4 Downloader"
    echo "================================================="
    read -r -p "Paste YouTube URL (or Enter/q to quit): " yt_url
    if [[ -z "$yt_url" || "$yt_url" == "q" || "$yt_url" == "Q" ]]; then
        echo "Exiting..."
        exit 0
    fi

    echo ""
    echo "🔎 Fetching video title..."
    DEFAULT_TITLE=$(yt-dlp --no-playlist --get-title "$yt_url" 2>/dev/null | head -n 1)
    # Strip characters that are unsafe in filenames (/, :, etc.)
    DEFAULT_TITLE=$(echo "$DEFAULT_TITLE" | tr '/:' '__')
    if [[ -z "$DEFAULT_TITLE" ]]; then
        DEFAULT_TITLE="youtube_download"
    fi

    echo ""
    echo "Filename [$DEFAULT_TITLE]"
    read -r -p "Press Enter to keep, or type a new name (without extension): " custom_name
    FINAL_NAME="${custom_name:-$DEFAULT_TITLE}"

    echo ""
    echo "Format:"
    echo "1) MP3 (Audio only)"
    echo "2) MP4 (Video + Audio)"
    read -p "Choice [1-2, default 1]: " fmt_choice
    fmt_choice="${fmt_choice:-1}"

    echo ""
    read -r -p "Time snippet (e.g., 00:15-00:45, or Enter for full): " yt_section

    echo ""
    echo "📂 Opening folder picker to select save location..."
    OUT_DIR=$(osascript -e "POSIX path of (choose folder with prompt \"Select folder to save the download\" default location (POSIX file \"$DEFAULT_DIR\"))" 2>/dev/null)
    if [[ -z "$OUT_DIR" ]]; then
        echo "No folder selected. Cancelled."
        sleep 1
        continue
    fi

    # Strip trailing slash if present
    OUT_DIR="${OUT_DIR%/}"
    OUT_TEMPLATE="$OUT_DIR/${FINAL_NAME}.%(ext)s"

    echo "------------------------------------------------"
    echo "Saving to: $OUT_DIR/${FINAL_NAME}"
    if [[ "$fmt_choice" == "2" ]]; then
        echo "⬇️ Downloading MP4..."
        YTDLP_CMD=(yt-dlp --no-playlist -f "bestvideo[vcodec^=avc1][ext=mp4]+bestaudio[acodec^=mp4a][ext=m4a]/best[vcodec^=avc1][ext=mp4]/best[ext=mp4]/best" --merge-output-format mp4 -o "$OUT_TEMPLATE")
    else
        echo "⬇️ Downloading MP3..."
        YTDLP_CMD=(yt-dlp --no-playlist -x --audio-format mp3 -o "$OUT_TEMPLATE")
    fi

    if [[ -n "$yt_section" ]]; then
        YTDLP_CMD+=(--download-sections "*${yt_section}")
    fi

    YTDLP_CMD+=("$yt_url")
    "${YTDLP_CMD[@]}"

    echo "------------------------------------------------"
    read -p "Done! Press Enter to download another (or Ctrl+C to quit)..."
done