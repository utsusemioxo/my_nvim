return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local treesitter = require("nvim-treesitter")

    treesitter.setup({
      install_dir = vim.fn.stdpath("data") .. "/site",
    })
    -- 按需手动安装，避免启动时下载或编译 parser：
    -- :TSInstall cpp c rust python lua bash markdown markdown_inline cmake

    -- 新版 nvim-treesitter 由 Neovim 原生 API 启用高亮。
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "cpp", "c", "rust", "python", "lua", "sh", "markdown", "cmake" },
      callback = function()
        pcall(vim.treesitter.start)
      end,
    })
  end,
}
