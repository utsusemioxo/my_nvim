return {
  {
    "WTFox/luna.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      accent = 1.0,
      transparent = false,
      plugins = { all = true, auto = true },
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
    priority = 1100,
    config = function()
      require("mini.icons").setup()
      MiniIcons.mock_nvim_web_devicons()
    end,
  },

  --------------------------------------------------
  -- lualine（状态栏）
  --------------------------------------------------
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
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
        -- 关闭 buffer 时保留编辑窗口，避免只剩 Explorer 后撑满屏幕。
        close_command = function(buf) Snacks.bufdelete(buf) end,
        right_mouse_command = function(buf) Snacks.bufdelete(buf) end,
        middle_mouse_command = function(buf) Snacks.bufdelete(buf) end,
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
        { "<leader>x", group = "Diagnostics & Lists" },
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
}
