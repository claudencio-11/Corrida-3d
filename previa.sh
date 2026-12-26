#!/usr/bin/env bash
# previa.sh - Exporta a versão web (HTML5) do jogo e serve em localhost para preview
# Godot 4.8 (Compatibility) - sem threads na exportação web
set -euo pipefail

# --- Configuração ---
GODOT_VERSION="4.8-stable"
GODOT_DIR="/tmp/godot48"
GODOT_ZIP_NAME="Godot_v${GODOT_VERSION}_linux.x86_64.zip"
GODOT_BIN_NAME="Godot_v${GODOT_VERSION}_linux.x86_64"
GODOT_BIN="$GODOT_DIR/$GODOT_BIN_NAME"
GODOT_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${GODOT_ZIP_NAME}"

TEMPLATE_ZIP="Godot_v${GODOT_VERSION}_export_templates.tpz"
TEMPLATE_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${TEMPLATE_ZIP}"
TEMPLATE_DIR="$HOME/.local/share/godot/export_templates"
TEMPLATE_TMP="/tmp/${TEMPLATE_ZIP}"

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WEB_EXPORT_DIR="$REPO_DIR/build/web"

log() { echo "[previa] $*"; }
die() { echo "[previa][ERRO] $*" >&2; exit 1; }

cd "$REPO_DIR"

# --- 1. Garantir Godot 4.8 baixado ---
if [[ ! -x "$GODOT_BIN" ]]; then
  log "Godot 4.8 não encontrado em $GODOT_BIN. Baixando..."
  mkdir -p "$GODOT_DIR"
  cd "$GODOT_DIR"
  if command -v curl >/dev/null 2>&1; then
    curl -L --fail -o "$GODOT_ZIP_NAME" "$GODOT_URL"
  elif command -v wget >/dev/null 2>&1; then
    wget -q "$GODOT_URL" -O "$GODOT_ZIP_NAME"
  else
    die "curl ou wget são necessários para baixar o Godot."
  fi
  if command -v unzip >/dev/null 2>&1; then
    unzip -o -q "$GODOT_ZIP_NAME"
  else
    die "unzip é necessário para extrair o Godot."
  fi
  chmod +x "$GODOT_BIN"
  rm -f "$GODOT_ZIP_NAME"
  log "Godot 4.8 baixado em $GODOT_BIN"
else
  log "Godot 4.8 já presente em $GODOT_BIN"
fi
cd "$REPO_DIR"

# --- 2. Baixar e extrair export templates (web/android) ---
# Godot 4.x espera os templates em export_templates/<versao>/ (ex: 4.8.stable/).
TEMPLATE_VERSION_DIR="$TEMPLATE_DIR/${GODOT_VERSION//-/.}"
mkdir -p "$TEMPLATE_DIR" "$TEMPLATE_VERSION_DIR"
if [[ ! -f "$TEMPLATE_VERSION_DIR/web_nothreads_release.zip" ]]; then
  log "Baixando export templates do Godot $GODOT_VERSION..."
  if command -v curl >/dev/null 2>&1; then
    curl -L --fail -o "$TEMPLATE_TMP" "$TEMPLATE_URL"
  elif command -v wget >/dev/null 2>&1; then
    wget -q "$TEMPLATE_URL" -O "$TEMPLATE_TMP"
  else
    die "curl ou wget são necessários para baixar os templates de exportação."
  fi
  log "Extraindo templates para $TEMPLATE_DIR ..."
  if command -v unzip >/dev/null 2>&1; then
    unzip -o -q "$TEMPLATE_TMP" -d "$TEMPLATE_DIR"
  else
    die "unzip é necessário para extrair os templates de exportação."
  fi
  rm -f "$TEMPLATE_TMP"
  # Copia os templates relevantes para o diretorio versionado que o Godot le na exportacao.
  cp -f "$TEMPLATE_DIR/templates/web_nothreads_release.zip" "$TEMPLATE_VERSION_DIR/" 2>/dev/null || true
  cp -f "$TEMPLATE_DIR/templates/web_nothreads_debug.zip" "$TEMPLATE_VERSION_DIR/" 2>/dev/null || true
  cp -f "$TEMPLATE_DIR/templates/android_release.zip" "$TEMPLATE_VERSION_DIR/" 2>/dev/null || true
  cp -f "$TEMPLATE_DIR/templates/android_debug.zip" "$TEMPLATE_VERSION_DIR/" 2>/dev/null || true
  log "Templates instalados em $TEMPLATE_VERSION_DIR"
else
  log "Export templates ja presentes em $TEMPLATE_VERSION_DIR"
fi

# Godot localiza os templates em ~/.local/share/godot/export_templates por padrão no Linux.
export GODOT_TEMPLATES_DIR="$TEMPLATE_DIR"

# --- 3. Garantir preset de exportacao "Web" (HTML5, sem threads) ---
PRESET_FILE="$REPO_DIR/export_presets.cfg"
if [[ ! -f "$PRESET_FILE" ]]; then
  die "export_presets.cfg nao encontrado. Rode este script na raiz do projeto Godot."
fi

if ! grep -Eq 'platform="Web"' "$PRESET_FILE"; then
  log "Preset de exportacao 'Web' nao encontrado em export_presets.cfg. Criando preset minimo..."
  # Determina o proximo indice livre (preset.0, preset.1, ...).
  NEXT=0
  if grep -Eq '^\[preset\.' "$PRESET_FILE"; then
    NEXT=$(grep -c '^\[preset\.' "$PRESET_FILE")
  fi
  cat >> "$PRESET_FILE" <<EOF

[preset.${NEXT}]
name="Web"
platform="Web"
custom_features=""
export_path="res://build/web/index.html"
include_filter="*"
exclude_filter=""
export_filter="*"
template_debug="web_release"
template_release="web_release"
EOF
  log "Preset 'Web' criado em export_presets.cfg (preset.${NEXT})."
else
  log "Preset de exportacao 'Web' ja configurado."
fi

# --- 4. Exportar para web (HTML5) ---
log "Exportando projeto para HTML5 em build/web/ ..."
rm -rf "$WEB_EXPORT_DIR"
mkdir -p "$WEB_EXPORT_DIR"

"$GODOT_BIN" --headless --export-release "Web" "$WEB_EXPORT_DIR/index.html"

if [[ ! -f "$WEB_EXPORT_DIR/index.html" ]]; then
  die "A exportacao web nao gerou build/web/index.html. Verifique o preset 'Web' em export_presets.cfg e se os templates web estao instalados."
fi
log "Exportacao concluida: $WEB_EXPORT_DIR/index.html"

# --- 5. Encontrar porta disponível e iniciar servidor HTTP ---
find_free_port() {
  local p="$1"
  while [ "$p" -le 65535 ]; do
    if python3 -c "import socket; s=socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind(('0.0.0.0', $p)); s.close()" 2>/dev/null; then
      echo "$p"
      return 0
    fi
    p=$((p + 1))
  done
  return 1
}

PORT="$(find_free_port 8080)" || die "Nao foi possivel encontrar uma porta disponivel para o servidor HTTP."

cd "$WEB_EXPORT_DIR"
python3 -m http.server "$PORT" &
SERVER_PID=$!

sleep 1
if ! kill -0 "$SERVER_PID" 2>/dev/null; then
  die "Nao foi possivel iniciar o servidor HTTP na porta $PORT."
fi

echo ""
echo "============================================================"
echo "  PREVIEW WEB DO JOGO DISPONIVEL:"
echo ""
echo "      http://localhost:${PORT}/"
echo ""
echo "  No Codespace: use a URL de encaminhamento da porta ${PORT}."
echo ""
echo "  O servidor permanece rodando. Pressione Ctrl+C para parar."
echo "============================================================"
echo ""

# Aguarda o servidor (o usuario pode encerrar com Ctrl+C)
wait "$SERVER_PID"
