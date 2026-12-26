#!/usr/bin/env bash
# resolve-audio-check.sh — by Muse
#
# DaVinci Resolve on Linux (PipeWire + pipewire-alsa) produces no audio at
# all — even from PCM files — when PipeWire has no enabled input source.
# Resolve opens playback and capture streams at startup; with no capture
# source the ALSA stream is created and torn down in a loop (the stream
# flickers in the KDE mixer) and playback never gets through.
#
# This read-only check verifies that a real (non-monitor) input source
# exists before you start Resolve. It changes nothing.
#
# Usage:
#   ./resolve-audio-check.sh            # check only
#   ./resolve-audio-check.sh --launch   # check, then start Resolve if OK
#
# Set RESOLVE_BIN if Resolve is not at /opt/resolve/bin/resolve.
#
# Exit codes: 0 = input source present, 1 = no input source, 2 = cannot check.

set -u

if ! command -v pactl >/dev/null 2>&1; then
    echo "pactl not found — cannot check PipeWire sources." >&2
    echo "Install pipewire-pulse / pulseaudio-utils, or check with: wpctl status" >&2
    exit 2
fi

# Real sources = everything except ".monitor" loopback sources.
sources="$(pactl list sources short 2>/dev/null | awk '$2 !~ /\.monitor$/ {print $2}')"

if [ -z "$sources" ]; then
    cat <<'EOF'
NO INPUT SOURCE — Resolve audio will most likely be silent.

PipeWire currently has no enabled recording device (only .monitor sources).
Fix: in your desktop sound settings (KDE, GNOME, ...), give any audio
device an input/duplex profile (for example "Analog stereo output +
Mono input") — no microphone needs to be connected — then start Resolve
again.
EOF
    exit 1
fi

echo "OK — input source(s) present, Resolve should get audio:"
printf '  %s\n' $sources

default_source="$(pactl get-default-source 2>/dev/null || true)"
if [ -n "$default_source" ]; then
    echo "Default source: $default_source"
    case "$default_source" in
        *.monitor)
            echo "Note: default source is a monitor; Resolve usually still works," \
                 "but a real input as default is safer."
            ;;
    esac
fi

if [ "${1:-}" = "--launch" ]; then
    echo "Starting DaVinci Resolve…"
    exec "${RESOLVE_BIN:-/opt/resolve/bin/resolve}"
fi

exit 0
