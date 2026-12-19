#!/usr/bin/env bash
# Se ejecuta una vez al crear el contenedor.
set -euo pipefail

PROYECTO_URL="${PROYECTO_URL:-}"
PROYECTO_DIR="dir-aquaapp"

# Los volúmenes nombrados se crean como root: devolvérselos al usuario.
sudo chown -R "$(id -u):$(id -g)" "$HOME/.m2" "$HOME/.cache" /usr/local/cargo/registry \
  "$HOME/.local/share/opencode" "$HOME/.config/opencode" 2>/dev/null || true
# Docker crea como root los directorios intermedios de los montajes
sudo chown "$(id -u):$(id -g)" "$HOME/.local" "$HOME/.local/share" "$HOME/.config" 2>/dev/null || true

# opencode (asistente de código en terminal): instalador oficial, a ~/.opencode/bin
if ! command -v opencode >/dev/null 2>&1 && [ ! -x "$HOME/.opencode/bin/opencode" ]; then
  curl -fsSL https://opencode.ai/install | bash \
    || echo "No se pudo instalar opencode; reintenta con: curl -fsSL https://opencode.ai/install | bash"
fi
[ -f "$HOME/.config/opencode/opencode.jsonc" ] || \
  echo '{ "$schema": "https://opencode.ai/config.json" }' > "$HOME/.config/opencode/opencode.jsonc"

# aquaapp vive en su propio repositorio; se clona dentro del entorno
# (carpeta ignorada por git en este repo). Define PROYECTO_URL con su URL.
if [ ! -d "$PROYECTO_DIR/.git" ]; then
  if [ -n "$PROYECTO_URL" ]; then
    git clone "$PROYECTO_URL" "$PROYECTO_DIR" || echo "No se pudo clonar $PROYECTO_URL (¿privado? haz 'gh auth login' y reintenta)"
  else
    echo "PROYECTO_URL no definida: clona tu aquaapp a mano con 'git clone <url> $PROYECTO_DIR'"
  fi
fi

echo "== Versiones =="
java -version 2>&1 | head -1
mvn -v | head -1
rustc --version
cargo --version
deno --version | head -1
docker --version || true
"$HOME/.opencode/bin/opencode" --version 2>/dev/null || true
