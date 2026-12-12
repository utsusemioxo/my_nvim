return {
  "lewis6991/gitsigns.nvim",
  opts = {
    on_attach = function(buf)
      local git = require("gitsigns")
      local function map(key, action, desc)
        vim.keymap.set("n", key, action, { buffer = buf, desc = desc })
      end

      map("<leader>gp", git.preview_hunk, "Preview hunk")
      map("<leader>gB", git.blame_line, "Blame current line")
      map("]h", function() git.nav_hunk("next") end, "Next hunk")
      map("[h", function() git.nav_hunk("prev") end, "Previous hunk")
    end,
  },
}
