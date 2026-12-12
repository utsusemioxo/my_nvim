vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show diagnostic" })
-- [d 和 ]d 使用 Neovim 内置的诊断跳转。

-- 终端快捷键（基于 snacks.nvim 的 terminal，仅原生 Neovim 生效）
-- 支持多开：按编号管理不同终端
--   <leader>t     第 1 个终端（底部）
--   2<leader>t    第 2 个终端
--   3<leader>t    第 3 个终端 ...
-- 再按同一个组合一次 = 收起该终端
--------------------------------------------------
vim.keymap.set("n", "<leader>t", function()
  require("snacks.terminal").toggle()
end, { desc = "Toggle terminal (#2,#3 via count prefix)" })

-- 在终端窗口里：
--   双击 Esc（或 <C-\><C-n>）→ 回到 Normal，再按 q 关闭当前终端窗口
--   直接输入 exit → 退出 shell（buffer 会自动清理）
--   <C-j>/<C-k> 在终端窗口之间上下切换
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Normal 模式切窗口
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Terminal 模式下也可以直接切窗口
vim.keymap.set("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Terminal window left" })
vim.keymap.set("t", "<C-j>", "<C-\\><C-n><C-w>j", { desc = "Terminal window down" })
vim.keymap.set("t", "<C-k>", "<C-\\><C-n><C-w>k", { desc = "Terminal window up" })
vim.keymap.set("t", "<C-l>", "<C-\\><C-n><C-w>l", { desc = "Terminal window right" })
