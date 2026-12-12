#!/bin/zsh
set -euo pipefail

root=${0:A:h:h}
runtime=("$HOME"/.vscode/extensions/asvetliakov.vscode-neovim-*/runtime(N/nOn))
if (( ! ${#runtime} )); then
  print -u2 'VSCode Neovim runtime not found'
  exit 1
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache"
export NVIM_TEST_RUNTIME="$runtime[1]" NVIM_TEST_ROOT="$root"
nvim --headless -i NONE -u NONE --cmd 'set loadplugins' \
  --cmd 'lua vim.opt.rtp:prepend(vim.env.NVIM_TEST_ROOT); vim.opt.rtp:prepend(vim.env.NVIM_TEST_RUNTIME); vim.g.vscode = 1' \
  '+lua local ok, err = pcall(function()
    dofile(vim.env.NVIM_TEST_ROOT .. "/init.lua")
    assert(vim.fn.maparg("s", "n", false, true).desc == "Flash jump")
    assert(vim.fn.maparg(" e", "n", false, true).desc == "Toggle Explorer")
    assert(not vim.lsp.is_enabled("clangd"))
    assert(not package.loaded.snacks)
  end); if not ok then print(err); vim.cmd("cquit 1") end' +qa!
