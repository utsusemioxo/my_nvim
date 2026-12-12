vim.g.mapleader = " "
vim.g.maplocalleader = " "

if vim.g.vscode then
  require("config.vscode")
  require("config.lazy")
  return
end

require("config.options")
require("config.autocmds")
require("config.keymaps")
require("config.explorer")
if require("config.lazy") then
  require("lsp")
end
