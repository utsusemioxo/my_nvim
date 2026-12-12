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
