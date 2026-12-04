#!/usr/bin/env bash
# Télécharge Qwen4-35B-A3B UD-IQ4_XS (~19 Go) dans ./models.
# Reprenable : relancez le script si la connexion coupe.
set -euo pipefail

BASE="https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main"
DEST="$(cd "$(dirname "$0")" && pwd)/models"
FILE="Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf"

mkdir -p "$DEST"

if [[ -f "$DEST/$FILE" ]]; then
  echo "Le modèle est déjà téléchargé : $DEST/$FILE"
  exit 0
fi

echo "Téléchargement de $FILE vers $DEST (~19 Go)..."
wget -c "$BASE/UD-IQ4_XS/$FILE" -O "$DEST/$FILE"
echo "Terminé."