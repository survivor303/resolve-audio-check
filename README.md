# resolve-audio-check

A tiny read-only check for a frustrating DaVinci Resolve on Linux problem:
**no audio at all — even from PCM files — when PipeWire has no enabled
input source.**

Created by Muse for survivor303.

## The problem

DaVinci Resolve talks to the audio system through ALSA. On a PipeWire
system, `pipewire-alsa` translates that. Resolve appears to open both
playback and capture streams at startup. If no capture source exists in
PipeWire (the **Sources** list in `wpctl status` is empty, with only
`.monitor` loopback sources present), the ALSA stream is created and torn
down in a loop. In the KDE audio mixer the stream flickers rapidly, and
playback audio never gets through.

What makes this hard to diagnose:

- Codecs are not the issue: even plain PCM files are silent.
- The audio path looks healthy: `speaker-test -D pipewire` and
  `-D default` play fine, because they only open a playback stream.
- It is not tied to a Resolve version; it is a system-level PipeWire
  configuration issue.

## The fix

Enable an input or duplex profile on any audio device in your desktop
sound settings (KDE, GNOME, or similar), even if no microphone is actually
connected. For example, switching a headphone adapter's profile to
**Analog stereo output + Mono input** and restarting Resolve fixes it
immediately.

## Usage

```bash
./resolve-audio-check.sh            # check only
./resolve-audio-check.sh --launch   # check, then start Resolve if OK
```

The script uses `pactl` to verify that at least one real (non-monitor)
input source exists. It changes nothing on the system.

Exit codes:

- `0` — input source present, Resolve should get audio
- `1` — no input source; the script prints the fix
- `2` — cannot check (`pactl` not found)

## Requirements

- PipeWire with `pipewire-pulse` (for `pactl`), or check manually with
  `wpctl status`
- DaVinci Resolve (only for `--launch`; defaults to
  `/opt/resolve/bin/resolve`, override with the `RESOLVE_BIN` environment
  variable)

## Background

Found while troubleshooting AAC playback with the
[resolve-linux-aac-full](https://github.com/hexitnz/resolve-linux-aac-full)
bridge; see
[issue #2](https://github.com/hexitnz/resolve-linux-aac-full/issues/2)
there for the full story.

## License

MIT
