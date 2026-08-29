--------------------------------------------------
-- 基础设置（永远安全）
--------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.smartindent = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 200
vim.opt.ignorecase = true
vim.opt.smartcase = true

--（可选）mac 上剪贴板通常 OK；如果你遇到远程/TTY怪问题再关
vim.opt.clipboard = "unnamedplus"

--------------------------------------------------
-- lazy.nvim 本体（不自动 clone，避免卡死）
--------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.api.nvim_err_writeln(
    "lazy.nvim not found.\n" ..
    "Please install it with:\n" ..
    "git clone https://github.com/folke/lazy.nvim.git " .. lazypath
  )
  return
end
vim.opt.rtp:prepend(lazypath)

--------------------------------------------------
-- 插件配置
-- LSP 用 nvim 0.11 原生 vim.lsp，不用 nvim-lspconfig
--------------------------------------------------
require("lazy").setup({

  --------------------------------------------------
  -- GitHub Dark（来自 awesome-nvim-colorschemes）
  --------------------------------------------------
  {
    "projekt0n/github-nvim-theme",
    name = "github-theme",
    lazy = false,
    priority = 1000,
    opts = {
      options = { transparent = true },
    },
    config = function(_, opts)
      require("github-theme").setup(opts)
      vim.cmd.colorscheme("github_dark")
    end,
  },

  --------------------------------------------------
  -- lualine（状态栏）
  --------------------------------------------------
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
      {
        "SmiteshP/nvim-navic",
        opts = {
          highlight = true,
          separator = " › ",
          depth_limit = 3,
        },
      },
    },
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
      },
      sections = {
        lualine_c = {
          { "filename", path = 1 },
          { "navic", color_correction = "dynamic" },
        },
      },
      extensions = { "lazy" },
    },
  },

  --------------------------------------------------
  -- which-key（Leader 快捷键提示）
  --------------------------------------------------
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 300,
      spec = {
        { "<leader>f", group = "Find" },
        { "<leader>r", group = "Refactor" },
        { "<leader>c", group = "Code" },
      },
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer local keymaps",
      },
    },
  },

  --------------------------------------------------
  -- Flash（快速跳转）
  --------------------------------------------------
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash jump",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote Flash",
      },
      {
        "R",
        mode = { "o", "x" },
        function()
          require("flash").treesitter_search()
        end,
        desc = "Treesitter search",
      },
      {
        "<C-s>",
        mode = "c",
        function()
          require("flash").toggle()
        end,
        desc = "Toggle Flash search",
      },
    },
  },

  --------------------------------------------------
  -- 1) Treesitter（高亮）— main 分支使用新版 API
  --------------------------------------------------
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local treesitter = require("nvim-treesitter")
      local languages = { "cpp", "c", "rust", "lua", "bash", "markdown", "markdown_inline" }

      treesitter.setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })
      treesitter.install(languages)

      -- 新版 nvim-treesitter 由 Neovim 原生 API 启用高亮。
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "cpp", "c", "rust", "lua", "sh", "markdown" },
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },

  --------------------------------------------------
  -- 2) blink.cmp（自动补全）
  --------------------------------------------------
  {
    "saghen/blink.cmp",
    version = "1.*",
    opts = {
      keymap = {
        preset = "none",
        ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "fallback" },
        ["<S-Tab>"] = { "select_prev", "fallback" },
      },
      completion = {
        menu = {
          auto_show = true,
          border = "rounded",
        },
        documentation = {
          auto_show = true,
          window = { border = "rounded" },
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
    },
  },

  --------------------------------------------------
  -- 3) Telescope（文件、全文、缓冲区搜索）
  --------------------------------------------------
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local telescope = require("telescope")
      local builtin = require("telescope.builtin")

      telescope.setup({
        defaults = {
          mappings = {
            i = { ["<Esc>"] = require("telescope.actions").close },
          },
        },
      })

      vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find buffers" })
      vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
    end,
  },

  --------------------------------------------------
  -- 4) Snacks Explorer（文件树 Picker）
  --------------------------------------------------
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      dashboard = { enabled = false },
      explorer = { enabled = true },
      picker = {
        enabled = true,
        sources = {
          explorer = {
            hidden = true,
            ignored = false,
            follow_file = true,
          },
        },
      },
    },
    keys = {
      {
        "<leader>e",
        function()
          Snacks.explorer()
        end,
        desc = "File explorer",
      },
    },
  },

})

--------------------------------------------------
-- 5) 原生 LSP（Neovim 0.11+ 推荐方式）
--------------------------------------------------
-- clangd 配置（不依赖 nvim-lspconfig）
vim.lsp.config.clangd = {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=never",
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  root_markers = {
    ".clangd",
    ".clang-tidy",
    ".clang-format",
    "compile_commands.json",
    "compile_flags.txt",
    ".git",
  },
  capabilities = require("blink.cmp").get_lsp_capabilities(),
}
vim.lsp.enable("clangd")

-- rust-analyzer 配置
vim.lsp.config.rust_analyzer = {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", "rust-project.json", ".git" },
  capabilities = require("blink.cmp").get_lsp_capabilities(),
}
vim.lsp.enable("rust_analyzer")

-- LSP 快捷键（attach 时绑定）
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client.server_capabilities.documentSymbolProvider then
      require("nvim-navic").attach(client, ev.buf)
    end

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to definition" })
    vim.keymap.set("n", "gr", vim.lsp.buf.references, { buffer = ev.buf, desc = "Find references" })
    vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = ev.buf, desc = "Hover documentation" })
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = ev.buf, desc = "Rename symbol" })
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = ev.buf, desc = "Code action" })
  end
})
