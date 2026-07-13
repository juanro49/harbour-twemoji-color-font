#!/bin/bash
set -e

# 1. Parámetros de rendimiento
THREADS=$(($(nproc) - 1))
[ $THREADS -lt 1 ] && THREADS=1
TMP_RAM_DIR="/dev/shm/twemoji_build_$$"

# Verificar herramientas necesarias
for cmd in resvg convert mkbitmap potrace fontforge; do
    if ! command -v $cmd &> /dev/null; then
        echo "[!] ERROR: Falta la herramienta '$cmd'. Por favor instálala."
        exit 1
    fi
done

echo "[*] Iniciando construcción optimizada con $THREADS hilos."

# 2. Gestión de Entorno Virtual (FontTools)
VENV_DIR="$(pwd)/.venv_build"
if [ ! -d "$VENV_DIR" ]; then
    echo "[+] Creando entorno virtual..."
    python3 -m venv --system-site-packages "$VENV_DIR"
fi
source "$VENV_DIR/bin/activate"
pip install --upgrade fonttools toml pyyaml > /dev/null 2>&1

ROOT_DIR=$(pwd)
TWEMOJI_DIR="$ROOT_DIR/twemoji"
ASSETS_DIR="$TWEMOJI_DIR/assets/svg"
BUILD_DIR="$ROOT_DIR/build"
BW_DIR="$BUILD_DIR/svg_bw_linear"
COLOR_DIR="$BUILD_DIR/svg_color"
SCFBUILD_DIR="$ROOT_DIR/scfbuild_tool"
FINAL_OUTPUT="$ROOT_DIR/TwitterColorEmoji-SVGinOT.ttf"

mkdir -p "$BW_DIR" "$COLOR_DIR" "$BUILD_DIR/tmp"
mkdir -p "$TMP_RAM_DIR"

# 3. Paso 1: Generar Activos (B/N Lineal)
echo "[+] Paso 1: Generando trazados lineales..."
export BW_DIR TMP_RAM_DIR
find "$ASSETS_DIR" -name "*.svg" -print0 | xargs -0 -n 1 -P $THREADS bash -c '
    svg="$0"; filename=$(basename "$svg"); name="${filename%.svg}"
    target_bw="$BW_DIR/$filename"

    # Solo procesamos si no existe en cache
    if [ ! -f "$target_bw" ]; then
        t_png="$TMP_RAM_DIR/${name}_tmp.png"; t_bmp="$TMP_RAM_DIR/${name}.bmp"; t_pgm="$TMP_RAM_DIR/${name}.pgm"
        resvg -h 1000 "$svg" "$t_png" > /dev/null 2>&1
        convert "$t_png" -gravity center -extent 1066x1066 "$t_bmp"
        mkbitmap -g -s 1 -f 10 -o "$t_pgm" "$t_bmp"
        potrace --flat -s --height 2048pt --width 2048pt -o "$target_bw" "$t_pgm"
        rm -f "$t_png" "$t_bmp" "$t_pgm"
    fi
'

# 4. Paso 2: Preparar SVGs de COLOR para Gecko/Webkit
echo "[+] Paso 2: Sincronizando activos de color real..."
rm -rf "$COLOR_DIR" && mkdir -p "$COLOR_DIR"
cp "$ASSETS_DIR"/*.svg "$COLOR_DIR/"

# 5. Paso 3: Construcción Híbrida (Motor SCFBuild)
echo "[+] Paso 3: Generando base híbrida (glyf + SVG) con SCFBuild..."
cat > "$BUILD_DIR/scfbuild.yml" <<EOF
output_file: $FINAL_OUTPUT
glyph_svg_dir: $BW_DIR
color_svg_dir: $COLOR_DIR
glyph_translate_x: 0
glyph_translate_y: 150
width_space: 561
table_name:
  family: Twitter Color Emoji
  subfamily: Regular
  version: "17.0.3"
EOF

export PYTHONPATH="$SCFBUILD_DIR"
python3 "$SCFBUILD_DIR/bin/scfbuild" -c "$BUILD_DIR/scfbuild.yml"

# 6. Paso 4: Post-procesamiento (Métricas y Compatibilidad)
echo "[+] Paso 4: Aplicando parches de compatibilidad final..."
python3 -c "
from fontTools.ttLib import TTFont
import sys

try:
    f = TTFont('$FINAL_OUTPUT')

    # Nombres Oficiales
    family = 'Twitter Color Emoji'
    f['name'].names = []
    for p, e, l in [(0,3,0), (1,0,0), (3,1,0x409)]:
        f['name'].setName(family, 1, p, e, l)
        f['name'].setName('Regular', 2, p, e, l)
        f['name'].setName(family + ' Regular', 4, p, e, l)
        f['name'].setName('TwitterColorEmoji', 6, p, e, l)

    # Métricas v0.14
    f['OS/2'].fsType = 0
    f['OS/2'].fsSelection = 0x0080
    f['OS/2'].sTypoAscender = 1900
    f['OS/2'].sTypoDescender = -500
    f['OS/2'].usWinAscent = 1900
    f['OS/2'].usWinDescent = 500

    # Flags de Sistema
    f['head'].flags |= (1 << 11)
    f['head'].flags &= ~(1 << 3) # BIT 3 OFF: PRIORIDAD A CONTORNOS (SISTEMA VISIBLE)

    # Eliminamos tablas de color que el sistema no soporta (evita conflictos)
    for tag in ['CBDT', 'CBLC', 'COLR', 'CPAL']:
        if tag in f: del f[tag]

    f.save('$FINAL_OUTPUT')
    print('[*] ¡Construcción finalizada con éxito!')
except Exception as e:
    print(f'[!] Error: {e}'); sys.exit(1)
"

rm -rf "$TMP_RAM_DIR"
echo "--------------------------------------------------"
echo "¡LISTO! Fuente generada: $(ls -lh $FINAL_OUTPUT)"
echo "--------------------------------------------------"
