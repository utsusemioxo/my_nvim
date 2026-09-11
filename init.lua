--------------------------------------------------
-- 基础设置（永远安全）
--------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- vscode-neovim 中，VSCode 负责 LSP、补全、语法高亮和窗口/UI。
-- 这里只保留 Neovim 的编辑能力，并把常用快捷键转发给 VSCode。
local in_vscode = vim.g.vscode

if in_vscode then
  local vscode = require("vscode")

  local function vscode_action(command)
    return function()
      vscode.action(command)
    end
  end

  local function map(lhs, command, desc)
    vim.keymap.set("n", lhs, vscode_action(command), {
      desc = desc,
      silent = true,
    })
  end

  map("<leader>e", "workbench.view.explorer", "Toggle Explorer")
  map("<leader>ff", "workbench.action.quickOpen", "Find Files")
  map("<leader>fg", "workbench.action.findInFiles", "Live Grep")
  map("<leader>fb", "workbench.action.showAllEditors", "Find Buffers")
  map("<leader>cd", "workbench.actions.view.problems", "Show Problems")

  map("gd", "editor.action.revealDefinition", "Go to Definition")
  map("gr", "editor.action.goToReferences", "Find References")
  map("K", "editor.action.showHover", "Show Hover")
  map("<leader>rn", "editor.action.rename", "Rename Symbol")
  map("<leader>ca", "editor.action.quickFix", "Code Action")
  map("]d", "editor.action.marker.next", "Next Diagnostic")
  map("[d", "editor.action.marker.prev", "Previous Diagnostic")

  -- flash.nvim 是跳转/编辑插件，可以在 VSCode Neovim 中保留。
  -- 这里单独启动 lazy.nvim，只加载 flash，不加载其他 Neovim UI 插件。
  local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
  if vim.uv.fs_stat(lazypath) then
    vim.opt.rtp:prepend(lazypath)
    require("lazy").setup({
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
    })
  else
    vim.notify("lazy.nvim not found; flash.nvim is disabled in VSCode", vim.log.levels.WARN)
  end
end

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"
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

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp", "cmake" },
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2
    vim.opt_local.softtabstop = 2
  end,
})

-- 诊断信息快捷键。
if not in_vscode then
  vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show diagnostic" })
  vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
  vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
end

-- 终端快捷键（基于 snacks.nvim 的 terminal，仅原生 Neovim 生效）
-- 支持多开：按编号管理不同终端
--   <leader>t     第 1 个终端（底部）
--   2<leader>t    第 2 个终端
--   3<leader>t    第 3 个终端 ...
-- 再按同一个组合一次 = 收起该终端
--------------------------------------------------
if not in_vscode then
  vim.keymap.set("n", "<leader>t", function()
    require("snacks.terminal").toggle()
  end, { desc = "Toggle terminal (#2,#3 via count prefix)" })

  -- 在终端窗口里：
  --   双击 Esc（或 <C-\><C-n>）→ 回到 Normal，再按 q 关闭当前终端窗口
  --   直接输入 exit → 退出 shell（buffer 会自动清理）
  --   <C-j>/<C-k> 在终端窗口之间上下切换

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
end

-- lazy.nvim 本体（不自动 clone，避免卡死）
--------------------------------------------------
if not in_vscode then
  local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
  if not vim.uv.fs_stat(lazypath) then
    vim.api.nvim_err_writeln(
      "lazy.nvim not found.\n" ..
      "Please install it with:\n" ..
      "git clone https://github.com/folke/lazy.nvim.git " .. lazypath
    )
  else
    vim.opt.rtp:prepend(lazypath)

    --------------------------------------------------
    -- 插件配置
    -- LSP 用 nvim 0.11 原生 vim.lsp，不用 nvim-lspconfig
    --------------------------------------------------
    require("lazy").setup({

  --------------------------------------------------
  -- Luna
  --------------------------------------------------
  {
    "WTFox/luna.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      accent = 1.0,
      transparent = false,
      plugins = { all = true , auto = true, },
      on_colors = function(colors) end,
      on_highlights = function(highlights, colors) end,
    },

    config = function(_, opts)
      require("luna").setup(opts)
      vim.cmd.colorscheme("luna")
    end,
  },

  --------------------------------------------------
  -- mini.icons（通用图标库）
  --------------------------------------------------
  {
    "echasnovski/mini.icons",
    version = false,
    opts = {},
  },

  --------------------------------------------------
  -- gitsigns（行号栏 Git 变更标记）
  --------------------------------------------------
  {
    "lewis6991/gitsigns.nvim",
    opts = {},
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
      lualine_a = {
        "mode",
      },

      lualine_b = {
        "branch",
        "diff",
        "diagnostics",
      },

      lualine_c = {
        { "filename", path = 1 },
        { "navic", color_correction = "dynamic" },
      },

      lualine_x = {
        "filetype",
      },

      lualine_y = {
        "progress",
      },

      lualine_z = {
        "location",
      },
    },
      extensions = { "lazy" },
    },
  },

  --------------------------------------------------
  -- bufferline（顶部 buffer 标签栏）
  --------------------------------------------------
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous buffer" },
      { "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
      { "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous buffer" },
      { "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
      { "<leader>bd", "<cmd>BufferLinePickClose<cr>", desc = "Pick buffer to close" },
      { "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", desc = "Close other buffers" },
      { "<leader>bl", "<cmd>BufferLineCloseLeft<cr>", desc = "Close buffers to the left" },
      { "<leader>br", "<cmd>BufferLineCloseRight<cr>", desc = "Close buffers to the right" },
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Toggle buffer pin" },
    },
    opts = {
      options = {
        mode = "buffers",
        numbers = "ordinal",
        close_command = "bdelete %d",
        right_mouse_command = "bdelete %d",
        middle_mouse_command = "bdelete %d",
        left_mouse_command = "buffer %d",
        indicator = {
          style = "underline",
        },
        buffer_close_icon = "󰅖",
        modified_icon = "●",
        close_icon = "",
        left_trunc_marker = "",
        right_trunc_marker = "",
        max_name_length = 30,
        max_prefix_length = 15,
        truncate_names = true,
        tab_size = 18,
        diagnostics = "nvim_lsp",
        diagnostics_indicator = function(_, _, diagnostics_dict)
          local parts = {}
          if diagnostics_dict.error then
            table.insert(parts, " " .. diagnostics_dict.error)
          end
          if diagnostics_dict.warning then
            table.insert(parts, " " .. diagnostics_dict.warning)
          end
          if diagnostics_dict.info then
            table.insert(parts, " " .. diagnostics_dict.info)
          end
          return " " .. table.concat(parts, " ")
        end,
        separator_style = "slant",
        show_buffer_close_icons = false,
        show_close_icon = false,
        always_show_bufferline = true,
        persist_buffer_sort = true,
      },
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
        { "<leader>b", group = "Buffers" },
        { "<leader>g", group = "Git" },
        { "<leader>u", group = "UI" },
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
  -- flash（快速跳转）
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
      vim.keymap.set("n", "<leader>fs", builtin.lsp_document_symbols, { desc = "Document symbols" })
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
      bigfile = { enabled = true },
      dashboard = { enabled = false },
      explorer = { enabled = true },
      indent = { enabled = true },
      input = { enabled = true },
      lazygit = {},
      notifier = { enabled = true },
      zen = {},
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
      quickfile = { enabled = true },
      scope = { enabled = true },
      statuscolumn = { enabled = true },
      terminal = {
        -- 底部 15 行；不带 cmd 时默认就是 bottom split
        win = { style = "terminal", height = 15 },
      },
      words = { enabled = true },
    },
    keys = {
      {
        "<leader>e",
        function()
          Snacks.explorer()
        end,
        desc = "File explorer",
      },
      {
        "<leader>uz",
        function()
          Snacks.zen()
        end,
        desc = "Toggle Zen Mode",
      },
      {
        "<leader>gg",
        function()
          Snacks.lazygit()
        end,
        desc = "LazyGit",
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

    -- Python：ty 提供类型检查、补全和代码导航；Ruff 提供 lint 和格式化。
    vim.lsp.config.ty = {
      cmd = { "ty", "server" },
      filetypes = { "python" },
      root_markers = { "ty.toml", "pyproject.toml", ".git" },
      capabilities = require("blink.cmp").get_lsp_capabilities(),
    }
    vim.lsp.enable("ty")

    vim.lsp.config.ruff = {
      cmd = { "ruff", "server" },
      filetypes = { "python" },
      root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
      capabilities = require("blink.cmp").get_lsp_capabilities(),
    }
    vim.lsp.enable("ruff")

    -- CMake LSP：优先 neocmakelsp（Rust，快、活跃维护），
    -- 否则回退 cmake-language-server（Python）。
    -- macOS 上动态文件监听曾触发 EMFILE；关闭它会影响外部文件变更通知。
    local cmake_capabilities = vim.tbl_deep_extend("force",
      require("blink.cmp").get_lsp_capabilities(), {
        workspace = { didChangeWatchedFiles = { dynamicRegistration = false } },
      })
    if vim.fn.executable("neocmakelsp") == 1 then
      vim.lsp.config.cmake = {
        cmd = { "neocmakelsp", "stdio" },
        filetypes = { "cmake" },
        root_markers = { "CMakeLists.txt", ".git" },
        capabilities = cmake_capabilities,
      }
      vim.lsp.enable("cmake")
    elseif vim.fn.executable("cmake-language-server") == 1 then
      vim.lsp.config.cmake = {
        cmd = { "cmake-language-server" },
        filetypes = { "cmake" },
        root_markers = { "CMakeLists.txt", ".git" },
        capabilities = cmake_capabilities,
      }
      vim.lsp.enable("cmake")
    else
      vim.notify("未检测到 CMake LSP，请先运行: brew install neocmakelsp", vim.log.levels.INFO)
    end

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

    -- 保存前使用当前 buffer 中支持格式化的 LSP 自动格式化。
    local format_group = vim.api.nvim_create_augroup("LspFormatOnSave", { clear = true })
    vim.api.nvim_create_autocmd("BufWritePre", {
      group = format_group,
      callback = function(ev)
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = ev.buf })) do
          if client:supports_method("textDocument/formatting") then
            vim.lsp.buf.format({
              bufnr = ev.buf,
              id = client.id,
              async = false,
              timeout_ms = 3000,
            })
            return
          end
        end
      end
    })
  end
end
