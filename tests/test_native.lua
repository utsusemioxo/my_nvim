-- Run from the config directory with nvim --headless -i NONE "+luafile tests/test_native.lua" +qa!
local function check()
  assert(vim.v.errmsg == "", vim.v.errmsg)
  assert(vim.o.undofile and vim.o.splitright and vim.o.splitbelow)
  assert(vim.lsp.is_enabled("clangd") and vim.lsp.is_enabled("ruff"))
  assert(require("nvim-web-devicons").get_icon("test.lua", "lua"))
  for _, key in ipairs({
    "ff", "fg", "fb", "fh", "fs", "fw", "fc", "fr", "fp", "fk", "fu", "f/", 'f"', " ",
    "xx", "xX", "xq", "xl", "gs", "gl", "gb", "gd",
  }) do
    assert(vim.fn.maparg(" " .. key, "n") ~= "", key)
  end
  local plugins = require("lazy.core.config").plugins
  assert(not plugins["telescope.nvim"] and not plugins["plenary.nvim"])
  local editor = vim.api.nvim_get_current_win()
  Snacks.explorer()
  assert(vim.wait(1500, function()
    local picker = Snacks.picker.get({ source = "explorer" })[1]
    return picker and picker.list.win:valid()
      and vim.fn.win_screenpos(picker.list.win.win)[2] > vim.fn.win_screenpos(editor)[2]
  end), "Explorer should be on the right")
  vim.api.nvim_set_current_win(editor)
  vim.cmd.file("test-native-buffer")
  vim.cmd.ExplorerQuit()
  assert(vim.api.nvim_win_is_valid(editor))
  assert(vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(editor)) == "")
  Snacks.picker.get({ source = "explorer" })[1]:close()
  vim.cmd("doautocmd User VeryLazy")
  assert(vim.v.errmsg == "", vim.v.errmsg)
end

local ok, err = pcall(check)
if not ok then
  print(err)
  vim.cmd("cquit 1")
end
