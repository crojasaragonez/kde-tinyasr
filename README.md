# kde-tinyasr

[Español](README.es.md)

A KDE Plasma widget to dictate in any application. Press a shortcut, speak, press it again, and the text is pasted where your cursor is: Slack, the browser, a terminal, anything.

Speech is turned into text on your own computer by [TinyASR](https://github.com/dkaraush/tinyasr), a small open-source model. Your audio is not uploaded, and each recording is deleted once it has been transcribed.

![The widget while recording, and with the text it heard](docs/screenshot.png)

> Unofficial project, not affiliated with KDE or with the authors of TinyASR.

## Requirements

- **KDE Plasma 6** with PipeWire. Tested on Plasma 6.8 (Wayland, openSUSE Tumbleweed).
- **[uv](https://docs.astral.sh/uv/)**, or Python 3.11 to 3.14 with `venv`.
- The commands `pw-record` and `curl`. `pw-record` comes with PipeWire, on some distributions in a separate package (`pipewire-bin` on Debian and Ubuntu, `pipewire-utils` on Fedora, `pipewire-tools` on openSUSE).

## Install

1. Download the `.plasmoid` file from the [latest release](https://github.com/crojasaragonez/kde-tinyasr/releases/latest) and install it:

   ```bash
   kpackagetool6 --type Plasma/Applet --install kde-tinyasr-*.plasmoid
   ```

2. Right-click the panel, choose **Add or Manage Widgets…**, and add **Voice Dictation (TinyASR)**.
3. Click the microphone and choose **Install TinyASR**. It downloads about 100 MB, once.
4. Right-click the microphone, open its settings and set a shortcut under **Keyboard Shortcuts**, such as `Meta+Z`.

The first time it pastes, KDE asks for permission to control the keyboard. It is used only to press Shift+Insert, which pastes. You can refuse it and turn off pasting in the settings: the text is then only copied.

## Use

| Action | How |
|---|---|
| Start or finish dictating | your shortcut, or click the microphone |
| See the last dictation | middle-click the microphone |
| Change the language, or copy without pasting | the widget's settings |

The languages are English, Spanish, Italian and Portuguese. English and Spanish are the ones we have tried. A recording stops by itself after 10 minutes.

The text is pasted in the window that is active when the transcription ends. It also stays in the clipboard and its history.

## Uninstall

Remove the widget from the panel, then:

```bash
kpackagetool6 --type Plasma/Applet --remove io.github.crojasaragonez.tinyasr
rm -r ~/.local/share/kde-tinyasr
```

## What it downloads and runs

**Install TinyASR** runs [`setup.sh`](package/contents/code/setup.sh). It downloads a fixed revision of the model from Hugging Face, checks each file's SHA-256, and installs `numpy`, `ai-edge-litert` and `jeepney` from PyPI in a folder of its own, `~/.local/share/kde-tinyasr`. Nothing needs root.

After that, `dictate.sh` records with `pw-record`, `transcribe.py` runs the model on the CPU, and `deliver.py` copies the text with Klipper and pastes it through the desktop portal.

## Development

```bash
./build.sh   # needs gettext and zip
kpackagetool6 --type Plasma/Applet --upgrade dist/*.plasmoid
plasmawindowed io.github.crojasaragonez.tinyasr
```

Translations are in `po/`. To add one, copy `es.po` to your language's code and translate it.

## Credits and licenses

The code in this repository is under the [MIT license](LICENSE). It does not include TinyASR; the widget downloads it from its publishers, under their own licenses:

- [TinyASR](https://github.com/dkaraush/tinyasr), the original model and library: GPL-3.0-or-later.
- [TinyASR for LiteRT](https://huggingface.co/litert-community/TinyASR), the version used here: listed as Apache-2.0.

To dictate in Claude Code, see [claude-tinyasr](https://github.com/crojasaragonez/claude-tinyasr).
