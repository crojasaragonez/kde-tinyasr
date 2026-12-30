# kde-tinyasr

[English](README.md)

Dicte en cualquier aplicación de KDE Plasma, como si escribiera con el teclado. Presione `Meta+Z` (Super+Z), hable, presiónelo otra vez y el texto aparece donde está el cursor: Slack, el navegador, una terminal, lo que sea. No hay ventana ni widget, solo el atajo.

La voz se convierte en texto en su propia computadora con [TinyASR](https://github.com/dkaraush/tinyasr), un modelo pequeño de código abierto. El audio no se sube a ningún lado y cada grabación se borra después de transcribirla.

> Proyecto no oficial, sin relación con KDE ni con los autores de TinyASR.

## Requisitos

- **KDE Plasma 6** con PipeWire. Probado en Plasma 6.8 (Wayland, openSUSE Tumbleweed).
- **[uv](https://docs.astral.sh/uv/)**, o Python 3.11 a 3.14 con `venv`.
- Los comandos `pw-record`, `curl` y `notify-send`. `pw-record` viene con PipeWire, en algunas distribuciones en un paquete aparte (`pipewire-bin` en Debian y Ubuntu, `pipewire-utils` en Fedora, `pipewire-tools` en openSUSE). `notify-send` viene en `libnotify-bin` en Debian y Ubuntu, `libnotify` en Fedora y `libnotify-tools` en openSUSE.

## Instalación

```bash
git clone https://github.com/crojasaragonez/kde-tinyasr.git
cd kde-tinyasr
./install.sh es   # o en, it, pt: el idioma en que habla
```

Descarga unos 100 MB, una sola vez, y asigna el atajo `Meta+Z`. Si otra cosa ya usa `Meta+Z`, lo avisa y no lo toca.

KDE pide permiso para controlar el teclado. Solo se usa para presionar Mayús+Insert, que pega. Si lo rechaza, el texto solo se copia.

Si usó el widget de la versión 0.1.0, quítelo con `kpackagetool6 --type Plasma/Applet --remove io.github.crojasaragonez.tinyasr`.

## Uso

1. Ponga el cursor donde quiere el texto.
2. Presione `Meta+Z` y hable. Un aviso queda en pantalla mientras graba.
3. Presione `Meta+Z` otra vez. El texto se pega en la ventana activa.

Los idiomas son español, inglés, italiano y portugués. Hemos probado español e inglés. Para cambiarlo, ejecute `./install.sh` otra vez con otro idioma. Una grabación se detiene sola a los 10 minutos.

Para usar otro atajo, cambie **Dictado por voz (TinyASR)** en Preferencias del sistema, en Teclado > Atajos.

El texto reemplaza lo que había en el portapapeles; lo que tenía copiado antes sigue en el historial.

## Actualizar

```bash
git pull
./install.sh es   # el idioma en que habla
```

## Desinstalar

```bash
./uninstall.sh
```

## Qué descarga y ejecuta

`install.sh` ejecuta [`setup.sh`](src/setup.sh), que descarga una revisión fija del modelo desde Hugging Face, verifica el SHA-256 de cada archivo e instala `numpy`, `ai-edge-litert` y `jeepney` desde PyPI en una carpeta propia, `~/.local/share/kde-tinyasr`. Nada necesita permisos de administrador.

Después, `dictate.sh` graba con `pw-record`, `transcribe.py` ejecuta el modelo en el procesador y `deliver.py` copia el texto con Klipper y lo pega a través del portal de escritorio.

## Créditos y licencias

El código de este repositorio tiene [licencia MIT](LICENSE). No incluye TinyASR; el instalador lo descarga de quienes lo publican, con sus propias licencias:

- [TinyASR](https://github.com/dkaraush/tinyasr), el modelo y la biblioteca originales: GPL-3.0 o posterior.
- [TinyASR para LiteRT](https://huggingface.co/litert-community/TinyASR), la versión que se usa aquí: publicada como Apache-2.0.

Para dictar en Claude Code, vea [claude-tinyasr](https://github.com/crojasaragonez/claude-tinyasr).
