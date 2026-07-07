#!/bin/zsh
# cleanup.sh — limpieza de disco para esta Mac
# Basado en la limpieza del 2026-07-06 que recuperó ~49 GB.
#
# Uso:
#   ./cleanup.sh           # modo reporte: muestra cuánto ocupa cada objetivo, no borra nada
#   ./cleanup.sh --clean   # borra los objetivos seguros (pide confirmación una vez)
#
# Todo lo que borra este script es regenerable: cachés, imágenes Docker sin
# usar y VMs re-descargables. NUNCA toca proyectos, volúmenes de Docker,
# bases de datos ni documentos.

set -u

MODE="${1:-report}"

# --- Objetivos seguros: se regeneran solos al volver a usar la herramienta ---
CACHE_TARGETS=(
  "$HOME/.cache"                                          # cachés de herramientas dev (uv, pip, etc.)
  "$HOME/Library/Caches/Google"                           # caché de Chrome
  "$HOME/Library/Caches/ms-playwright"                    # navegadores de Playwright
  "$HOME/Library/Caches/ms-playwright-go"
  "$HOME/Library/Caches/node-gyp"
  "$HOME/Library/Caches/pnpm"
  "$HOME/Library/Application Support/Claude/Cache"        # cachés de Claude Desktop
  "$HOME/Library/Application Support/Claude/Code Cache"
  "$HOME/Library/Application Support/Claude/GPUCache"
)

# --- Objetivos grandes que se re-descargan si vuelves a usar la función ---
REDOWNLOAD_TARGETS=(
  "$HOME/Library/Application Support/Claude/vm_bundles"   # VMs de agente local de Claude Desktop
  "$HOME/Library/Application Support/Claude/claude-code-vm"
  "$HOME/.claude-science"                                 # entorno conda de análisis científico
)

report_size() {
  local total_kb=0
  for t in "$@"; do
    if [[ -e "$t" ]]; then
      local kb=$(du -sk "$t" 2>/dev/null | cut -f1)
      total_kb=$((total_kb + kb))
      printf "  %8s  %s\n" "$(du -sh "$t" 2>/dev/null | cut -f1)" "$t"
    fi
  done
  printf "  %8s  (subtotal)\n" "$((total_kb / 1024)) MB"
}

echo "=== Cachés regenerables ==="
report_size "${CACHE_TARGETS[@]}"

echo ""
echo "=== Re-descargables (VMs de Claude, claude-science) ==="
report_size "${REDOWNLOAD_TARGETS[@]}"

echo ""
echo "=== Docker (imágenes/contenedores sin usar — NO toca volúmenes) ==="
docker system df 2>/dev/null || echo "  Docker no está corriendo"

echo ""
echo "=== Otras cachés gestionadas por sus herramientas ==="
[[ -d /opt/homebrew ]] && printf "  %8s  caché de Homebrew (brew cleanup)\n" "$(du -sh "$(brew --cache 2>/dev/null)" 2>/dev/null | cut -f1)"
command -v go >/dev/null && printf "  %8s  caché de compilación de Go (go clean -cache)\n" "$(du -sh "$(go env GOCACHE 2>/dev/null)" 2>/dev/null | cut -f1)"
command -v pnpm >/dev/null && printf "  %8s  store de pnpm (pnpm store prune)\n" "$(du -sh "$(pnpm store path 2>/dev/null)" 2>/dev/null | cut -f1)"

if [[ "$MODE" != "--clean" ]]; then
  echo ""
  echo "Modo reporte. Ejecuta './cleanup.sh --clean' para borrar."
  exit 0
fi

echo ""
read -q "REPLY?¿Borrar todo lo anterior? (los volúmenes de Docker y tus proyectos NO se tocan) [y/n] "
echo ""
[[ "$REPLY" != "y" ]] && { echo "Cancelado."; exit 0; }

df -h /System/Volumes/Data | tail -1

for t in "${CACHE_TARGETS[@]}" "${REDOWNLOAD_TARGETS[@]}"; do
  [[ -e "$t" ]] && rm -rf "$t" && echo "borrado: $t"
done

command -v brew >/dev/null && brew cleanup --prune=all
command -v go >/dev/null && go clean -cache
command -v pnpm >/dev/null && pnpm store prune

# Imágenes y contenedores detenidos sin usar. Deliberadamente SIN --volumes:
# los volúmenes pueden contener bases de datos.
docker system prune -a -f 2>/dev/null
docker builder prune -a -f 2>/dev/null

echo ""
echo "=== Resultado ==="
df -h /System/Volumes/Data | tail -1
