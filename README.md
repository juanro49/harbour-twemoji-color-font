# Twitter Color Emoji for SailfishOS

Este proyecto proporciona la fuente **Twemoji** optimizada específicamente para **SailfishOS**. Utiliza el formato **SVGinOT** (SVG in OpenType) para ofrecer la mejor compatibilidad posible entre las aplicaciones del sistema y los navegadores modernos.

## Características

- **Soporte Completo**: Incluye soporte para secuencias **ZWJ** (Zero Width Joiner), modificadores de **tonos de piel** y **banderas** de países.
- **Visibilidad Total**: Incluye contornos lineales detallados en la tabla `glyf`, asegurando que los emojis sean siempre visibles en las aplicaciones nativas del sistema (Mensajes, Notas, etc.) incluso si no soportan color.
- **Color en Navegadores**: Soporte completo de color en navegadores basados en **Webkit** (Atlantic Browser) y **Gecko** (Sailfish Browser) mediante la tabla `SVG `.
- **Alto Rendimiento**: Script de construcción optimizado para procesar los activos en paralelo y en memoria RAM (`/dev/shm`).

## Requisitos de Construcción (PC Host)

Para compilar la fuente y el paquete RPM, necesitas tener instaladas las siguientes herramientas en tu sistema (ej. SparkyLinux/Debian):

```bash
sudo apt update
sudo apt install fontforge imagemagick potrace resvg python3-venv coreutils
```

También es necesario tener el [Sailfish SDK](https://docs.sailfishos.org/Tools/Sailfish_SDK/) instalado en `/home/<user>/SailfishOS/`.

## Instrucciones de Uso

El proyecto utiliza un `Makefile` para automatizar todo el flujo de trabajo:

### 1. Construcción completa
Genera la fuente optimizada y el paquete RPM listo para instalar:
```bash
make
```

### 2. Generar solo la fuente (.ttf)
Si solo necesitas el archivo de la fuente:
```bash
make font
```

### 3. Limpieza
Para eliminar archivos temporales de construcción:
```bash
make clean
```

Para realizar una limpieza profunda (borrar venv, cache de trazados y RPMs):
```bash
make distclean
```

## Instalación en el Dispositivo

Una vez generado el RPM en la carpeta `RPMS/`, puedes transferirlo a tu dispositivo e instalarlo:

```bash
# En el PC
scp RPMS/twemoji-color-font-*.rpm defaultuser@<ip>:/home/defaultuser/

# En el dispositivo (terminal)
sudo pkcon install-local twemoji-color-font-*.rpm
fc-cache -rv
```

### Vía OpenRepos
1. Busca **Twemoji Color Font ** en Storeman o instálalo directamente desde la web de [OpenRepos](https://openrepos.net/content/juanro49/twemoji-color-font).
2. Si te has descargado el rpm, instálalo usando la terminal:
   ```bash
   devel-su pkcon install-local twemoji-color-font-*.rpm
   ```
3. Recarga la caché de fuentes:
    ```bash
   fc-cache -rv
   ```

## Créditos

- **Twemoji**: Gráficos originales de Twitter/Discord ([jdecked/twemoji](https://github.com/jdecked/twemoji)).
- **SCFBuild**: Motor de construcción de fuentes SVGinOT por [13rac1](https://github.com/13rac1/scfbuild).
- **Mantenimiento SFOS**: Optimización y trazado de contornos adaptado para SailfishOS.

## Licencia

- Gráficos: [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- Código de construcción: MIT
