# kde-tinyasr

[Español](README.es.md)

Dictate in any application on KDE Plasma, as if you were typing. Press `Meta+Z`, speak, press it again, and the text appears where your cursor is: Slack, the browser, a terminal, anything. There is no window or widget, only the shortcut.

Speech is turned into text on your own computer by [TinyASR](https://github.com/dkaraush/tinyasr), a small open-source model. Your audio is not uploaded, and each recording is deleted once it has been transcribed.

> Unofficial project, not affiliated with KDE or with the authors of TinyASR.

## Requirements

- **KDE Plasma 6** with PipeWire. Tested on Plasma 6.8 (Wayland, openSUSE Tumbleweed).
- **[uv](https://docs.astral.sh/uv/)**, or Python 3.11 to 3.14 with `venv`.
- The commands `pw-record`, `curl` and `notify-send`. `pw-record` comes with PipeWire, on some distributions in a separate package (`pipewire-bin` on Debian and Ubuntu, `pipewire-utils` on Fedora, `pipewire-tools` on openSUSE). `notify-send` comes in `libnotify-bin` on Debian and Ubuntu, `libnotify` on Fedora and `libnotify-tools` on openSUSE.

## Install

```bash
git clone https://github.com/crojasaragonez/kde-tinyasr.git
cd kde-tinyasr
./install.sh en   # or es, it, pt: the language you speak
```

It downloads about 100 MB, once, and sets `Meta+Z` as the shortcut. If something else already uses `Meta+Z`, it says so and leaves it alone.

KDE asks for permission to control the keyboard. It is used only to press Shift+Insert, which pastes. If you refuse it, the text is only copied.

If you used the widget from version 0.1.0, remove it with `kpackagetool6 --type Plasma/Applet --remove io.github.crojasaragonez.tinyasr`.

## Use

1. Put the cursor where you want the text.
2. Press `Meta+Z` and speak. A notification stays on screen while it records.
3. Press `Meta+Z` again. The text is pasted in the active window.

The languages are English, Spanish, Italian and Portuguese. English and Spanish are the ones we have tried. To change it, run `./install.sh` again with another one. A recording stops by itself after 10 minutes.

To use another shortcut, change **Voice Dictation (TinyASR)** in System Settings, under Keyboard > Shortcuts.

The text replaces what was in the clipboard; what you had copied before is still in the clipboard history.

## Update

```bash
git pull
./install.sh en   # the language you speak
```

## Uninstall

```bash
./uninstall.sh
```

## What it downloads and runs

`install.sh` runs [`setup.sh`](src/setup.sh), which downloads a fixed revision of the model from Hugging Face, checks each file's SHA-256, and installs `numpy`, `ai-edge-litert` and `jeepney` from PyPI in a folder of its own, `~/.local/share/kde-tinyasr`. Nothing needs root.

After that, `dictate.sh` records with `pw-record`, `transcribe.py` runs the model on the CPU, and `deliver.py` copies the text with Klipper and pastes it through the desktop portal.

## Credits and licenses

The code in this repository is under the [MIT license](LICENSE). It does not include TinyASR; the installer downloads it from its publishers, under their own licenses:

- [TinyASR](https://github.com/dkaraush/tinyasr), the original model and library: GPL-3.0-or-later.
- [TinyASR for LiteRT](https://huggingface.co/litert-community/TinyASR), the version used here: listed as Apache-2.0.

To dictate in Claude Code, see [claude-tinyasr](https://github.com/crojasaragonez/claude-tinyasr).
