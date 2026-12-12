#!/bin/zsh
set -euo pipefail

task_settings="$HOME/Library/Application Support/Code/User/settings.json"

if ! rg -Uq '^\s*"swift\.sourcekit-lsp\.supported-languages"\s*:\s*\[\s*"swift"\s*,?\s*\],?\s*$' "$task_settings"; then
  print -u2 -- 'Swift SourceKit-LSP must be limited to Swift so clangd owns C/C++ completion.'
  exit 1
fi
