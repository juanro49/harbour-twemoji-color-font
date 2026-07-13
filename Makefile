# Makefile para Twemoji Color Font (SailfishOS)

VERSION    := 17.0.3
FONT_NAME  := TwitterColorEmoji-SVGinOT
OUTPUT_TTF := $(FONT_NAME).ttf
THREADS    := $(shell expr $$(nproc) - 1)

# Ruta a sfdk (ajustar si es necesario)
SFDK       := $(HOME)/SailfishOS/bin/sfdk

.PHONY: all font rpm clean distclean help

all: rpm

help:
	@echo "Comandos disponibles:"
	@echo "  make font      - Genera la fuente (.ttf) optimizada"
	@echo "  make rpm       - Genera el paquete RPM para SailfishOS"
	@echo "  make clean     - Limpia temporales de construcción"
	@echo "  make distclean - Limpia todo (incluyendo fuente y venv)"

font: $(OUTPUT_TTF)

$(OUTPUT_TTF): build_native.sh $(wildcard twemoji/assets/svg/*.svg)
	@echo "[*] Iniciando construcción nativa de la fuente..."
	./build_native.sh
	@echo "[*] Fuente generada: $@"

rpm: $(OUTPUT_TTF)
	@echo "[*] Construyendo paquete RPM con $(SFDK)..."
	$(SFDK) build
	@echo "[*] Paquete RPM generado en RPMS/"

clean:
	@echo "[*] Limpiando archivos temporales..."
	rm -rf build/tmp/
	rm -rf build/svg_bw_linear/
	rm -rf build/svg_color/
	rm -f build/base.ttf
	rm -f build/scfbuild.yml
	rm -f build.log build.pid

distclean: clean
	@echo "[*] Limpieza profunda del workspace..."
	rm -rf build/
	rm -rf RPMS/
	rm -f $(OUTPUT_TTF)
	rm -rf .venv_build/
	rm -f *.ttx
