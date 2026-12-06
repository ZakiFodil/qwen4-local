#!/usr/bin/env bash
# Télécharge Qwen4-35B-A3B-NVFP4.basalt (~34,4 Go) dans ./models.
# Reprenable : relancez le script si la connexion coupe.
set -euo pipefail

URL="https://huggingface.co/jesdga/Qwen4-35B-A3B-Basalt/resolve/main/Qwen4-35B-A3B-NVFP4.basalt"
DEST="$(cd "$(dirname "$0")" && pwd)/models"
FILE="Qwen4-35B-A3B-NVFP4.basalt"

mkdir -p "$DEST"

echo "Téléchargement de $FILE vers $DEST (~34,4 Go)..."
wget -c "$URL" -O "$DEST/$FILE"
echo "Terminé."
