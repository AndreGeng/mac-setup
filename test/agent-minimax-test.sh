#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

model_home="$(mktemp -d)"
trap 'rm -rf "$model_home"' EXIT
mkdir -p "$model_home/.config/opencode" "$model_home/.pi/agent"
model_opencode="$model_home/.config/opencode/opencode.json"
model_pi="$model_home/.pi/agent/models.json"
printf '%s\n' '{"model":"custom/default","provider":{"custom":{"name":"Local"}}}' >"$model_opencode"
printf '%s\n' '{"providers":{"custom":{"models":[{"id":"local"}]}}}' >"$model_pi"
for target in opencode pi; do
  HOME="$model_home" MIFY_API_URL="https://openai.example.invalid" \
    bash "$ROOT_DIR/modules/agents.sh" --add-minimax-m4 --only "$target"
done
jq -e '.model == "custom/default" and .provider.custom.name == "Local" and
  .provider["Mify-MiniMax"].models["minimax/MiniMax-M4"].modalities.input == ["text", "image"]' \
  "$model_opencode" >/dev/null
jq -e '.providers.custom.models[0].id == "local" and
  .providers["mify-minimax"].baseUrl == "https://openai.example.invalid" and
  .providers["mify-minimax"].models[0].id == "minimax/MiniMax-M4" and
  .providers["mify-minimax"].models[0].input == ["text", "image"]' "$model_pi" >/dev/null
cp "$model_opencode" "$model_home/minimax-opencode.json"
cp "$model_pi" "$model_home/minimax-pi.json"
old_models='.provider["Mify-MiniMax"].models'
jq "$old_models |= with_entries(.key = \"MiniMax-M4\")" \
  "$model_opencode" >"$model_home/legacy-opencode.json"
jq '.providers["mify-minimax"].models[0].id = "MiniMax-M4"' \
  "$model_pi" >"$model_home/legacy-pi.json"
cp "$model_home/legacy-opencode.json" "$model_opencode"
cp "$model_home/legacy-pi.json" "$model_pi"
for target in opencode pi; do
  HOME="$model_home" MIFY_API_URL="https://openai.example.invalid" \
    bash "$ROOT_DIR/modules/agents.sh" --add-minimax-m4 --only "$target"
done
cmp "$model_opencode" "$model_home/minimax-opencode.json"
cmp "$model_pi" "$model_home/minimax-pi.json"

HOME="$model_home" MIFY_API_URL="https://openai.example.invalid" \
  bash "$ROOT_DIR/modules/agents.sh" --add-minimax-m4 --only pi
cmp "$model_pi" "$model_home/minimax-pi.json"

jq '.providers["mify-minimax"].baseUrl = "https://other.example.invalid"' \
  "$model_pi" >"$model_home/conflict.json"
cp "$model_home/conflict.json" "$model_pi"
if HOME="$model_home" MIFY_API_URL="https://openai.example.invalid" \
  bash "$ROOT_DIR/modules/agents.sh" --add-minimax-m4 --only pi >/dev/null; then
  printf 'Expected an existing conflicting provider to be rejected.\n' >&2
  exit 1
fi
cmp "$model_pi" "$model_home/conflict.json"

cp "$model_home/minimax-pi.json" "$model_pi"
settings_pi="$model_home/.pi/agent/settings.json"
printf '%s\n' '{"defaultModel":"local","theme":"dark","defaultThinkingLevel":"high"}' >"$settings_pi"
cp "$model_pi" "$model_home/registered-pi.json"
printf '%s\n' '{"providers":{}}' >"$model_pi"
if HOME="$model_home" bash "$ROOT_DIR/modules/agents.sh" --set-minimax-default --only pi; then
  printf 'Expected setting a missing model as default to fail.\n' >&2
  exit 1
fi
jq -e '.defaultModel == "local"' "$settings_pi" >/dev/null
mv "$model_home/registered-pi.json" "$model_pi"
for target in opencode pi; do
  HOME="$model_home" bash "$ROOT_DIR/modules/agents.sh" --set-minimax-default --only "$target"
done
jq -e '.model == "Mify-MiniMax/minimax/MiniMax-M4"' "$model_opencode" >/dev/null
jq -e '.defaultProvider == "mify-minimax" and .defaultModel == "minimax/MiniMax-M4" and
  .theme == "dark" and .defaultThinkingLevel == "high"' "$settings_pi" >/dev/null
cmp "$model_pi" "$model_home/minimax-pi.json"

printf 'MiniMax-M4 configuration tests passed.\n'
