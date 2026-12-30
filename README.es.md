# kde-tinyasr

[English](README.md)

Un widget de KDE Plasma para dictar en cualquier aplicación. Presione un atajo, hable, presiónelo otra vez y el texto se pega donde está el cursor: Slack, el navegador, una terminal, lo que sea.

La voz se convierte en texto en su propia computadora con [TinyASR](https://github.com/dkaraush/tinyasr), un modelo pequeño de código abierto. El audio no se sube a ningún lado y cada grabación se borra después de transcribirla.

![El widget mientras graba, y con el texto que oyó](docs/screenshot.png)

> Proyecto no oficial, sin relación con KDE ni con los autores de TinyASR.

## Requisitos

- **KDE Plasma 6** con PipeWire. Probado en Plasma 6.8 (Wayland, openSUSE Tumbleweed).
- **[uv](https://docs.astral.sh/uv/)**, o Python 3.11 a 3.14 con `venv`.
- Los comandos `pw-record` y `curl`. `pw-record` viene con PipeWire, en algunas distribuciones en un paquete aparte (`pipewire-bin` en Debian y Ubuntu, `pipewire-utils` en Fedora, `pipewire-tools` en openSUSE).

## Instalación

1. Descargue el archivo `.plasmoid` de la [última versión](https://github.com/crojasaragonez/kde-tinyasr/releases/latest) e instálelo:

   ```bash
   kpackagetool6 --type Plasma/Applet --install kde-tinyasr-*.plasmoid
   ```

2. Haga clic derecho en el panel, elija la opción para añadir widgets y agregue **Dictado por voz (TinyASR)**.
3. Haga clic en el micrófono y elija **Instalar TinyASR**. Descarga unos 100 MB, una sola vez.
4. Haga clic derecho en el micrófono, abra su configuración y asigne un atajo en **Atajos de teclado**, por ejemplo `Meta+Z`.

La primera vez que pega, KDE pide permiso para controlar el teclado. Solo se usa para presionar Mayús+Insert, que pega. Puede rechazarlo y desactivar el pegado en la configuración: así el texto solo se copia.

## Uso

| Acción | Cómo |
|---|---|
| Empezar o terminar de dictar | su atajo, o un clic en el micrófono |
| Ver el último dictado | clic con el botón central en el micrófono |
| Cambiar el idioma, o copiar sin pegar | la configuración del widget |

Los idiomas son español, inglés, italiano y portugués. Hemos probado español e inglés. Una grabación se detiene sola a los 10 minutos.

El texto se pega en la ventana que esté activa al terminar la transcripción. También queda en el portapapeles y en su historial.

## Desinstalar

Quite el widget del panel y luego ejecute:

```bash
kpackagetool6 --type Plasma/Applet --remove io.github.crojasaragonez.tinyasr
rm -r ~/.local/share/kde-tinyasr
```

## Qué descarga y ejecuta

**Instalar TinyASR** ejecuta [`setup.sh`](package/contents/code/setup.sh). Descarga una revisión fija del modelo desde Hugging Face, verifica el SHA-256 de cada archivo e instala `numpy`, `ai-edge-litert` y `jeepney` desde PyPI en una carpeta propia, `~/.local/share/kde-tinyasr`. Nada necesita permisos de administrador.

Después, `dictate.sh` graba con `pw-record`, `transcribe.py` ejecuta el modelo en el procesador y `deliver.py` copia el texto con Klipper y lo pega a través del portal de escritorio.

## Desarrollo

```bash
./build.sh   # necesita gettext y zip
kpackagetool6 --type Plasma/Applet --upgrade dist/*.plasmoid
plasmawindowed io.github.crojasaragonez.tinyasr
```

Las traducciones están en `po/`. Para agregar una, copie `es.po` con el código de su idioma y tradúzcala.

## Créditos y licencias

El código de este repositorio tiene [licencia MIT](LICENSE). No incluye TinyASR; el widget lo descarga de quienes lo publican, con sus propias licencias:

- [TinyASR](https://github.com/dkaraush/tinyasr), el modelo y la biblioteca originales: GPL-3.0 o posterior.
- [TinyASR para LiteRT](https://huggingface.co/litert-community/TinyASR), la versión que se usa aquí: publicada como Apache-2.0.

Para dictar en Claude Code, vea [claude-tinyasr](https://github.com/crojasaragonez/claude-tinyasr).
