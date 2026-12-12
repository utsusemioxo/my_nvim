local function picker(key, source, desc)
  return { "<leader>" .. key, function() Snacks.picker[source]() end, desc = desc }
end

return {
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
          layout = { layout = { position = "right" } },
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
      win = {
        style = "terminal",
        height = 15,
        -- 使用上面的双 Esc 映射，避免内置的单 Esc 计时映射抢先处理。
        keys = { term_normal = false },
      },
    },
    words = { enabled = true },
  },
  keys = {
    picker("<Space>", "smart", "Smart file search"),
    picker("ff", "files", "Find files"),
    picker("fg", "grep", "Live grep"),
    picker("fb", "buffers", "Find buffers"),
    picker("fh", "help", "Help tags"),
    picker("fs", "lsp_symbols", "Document symbols"),
    picker("fw", "lsp_workspace_symbols", "Workspace symbols"),
    picker("fc", "grep_word", "Find word under cursor"),
    picker("fr", "recent", "Recent files"),
    picker("fp", "projects", "Recent projects"),
    picker("fk", "keymaps", "Keymaps"),
    picker("fu", "undo", "Undo history"),
    picker("f/", "lines", "Search current buffer"),
    picker('f"', "registers", "Registers"),

    picker("xx", "diagnostics", "Workspace diagnostics"),
    picker("xX", "diagnostics_buffer", "Buffer diagnostics"),
    picker("xq", "qflist", "Quickfix list"),
    picker("xl", "loclist", "Location list"),

    picker("gs", "git_status", "Git status"),
    picker("gl", "git_log", "Git log"),
    picker("gb", "git_branches", "Git branches"),
    picker("gd", "git_diff", "Git diff"),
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
}
