#!/bin/sh
set -e

MODEL="unsloth/Qwen3-27B-GGUF:Q4_K_M"
CACHE_DIR="/root/.cache/huggingface/hub"

# Find main model gguf (exclude mmproj vision adapter files)
GGUF=$(find "$CACHE_DIR" -name "*.gguf" ! -name "mmproj*" | head -1)

if [ -z "$GGUF" ]; then
  echo "Downloading model via llama-cli..."
  /app/llama-cli -hf "$MODEL"
  GGUF=$(find "$CACHE_DIR" -name "*.gguf" ! -name "mmproj*" | head -1)
fi

if [ -z "$GGUF" ]; then
  echo "ERROR: No .gguf file found in $CACHE_DIR after download"
  exit 1
fi

echo "Starting llama-server with $GGUF..."
exec /app/llama-server -m "$GGUF" --port 8080 --host 0.0.0.0
