local path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(path) then
  vim.notify("请先安装 lazy.nvim 到 " .. path, vim.log.levels.ERROR)
  return false
end

vim.opt.rtp:prepend(path)
if vim.g.vscode then
  require("lazy").setup({ require("plugins.flash") })
else
  require("lazy").setup({ { import = "plugins" } })
end
return true
