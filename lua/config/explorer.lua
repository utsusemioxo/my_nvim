-- Explorer 旁只剩一个编辑窗口时，:q / :wq 关闭文件并保留窗口。
local function quit_with_explorer(opts, write)
  local keep_window = false
  if _G.Snacks then
    for _, picker in ipairs(Snacks.picker.get({ source = "explorer" })) do
      if picker.list.win:valid() and vim.api.nvim_win_get_tabpage(picker.list.win.win) == vim.api.nvim_get_current_tabpage() then
        local editors = 0
        local explorer_wins = {}
        for _, win in pairs(picker.layout:get_wins()) do
          if win:valid() then
            explorer_wins[win.win] = true
          end
        end
        local only_explorer = true
        local other_wins = {}
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
          if not explorer_wins[win] then
            only_explorer = false
            table.insert(other_wins, win)
          end
          if vim.api.nvim_win_get_config(win).relative == ""
            and vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "" then
            editors = editors + 1
          end
        end
        local remaining_buf = #other_wins == 1 and vim.api.nvim_win_get_buf(other_wins[1]) or nil
        local empty_editor = remaining_buf
          and vim.bo[remaining_buf].buftype == ""
          and vim.api.nvim_buf_get_name(remaining_buf) == ""
          and not vim.bo[remaining_buf].modified
          and vim.api.nvim_buf_line_count(remaining_buf) == 1
          and vim.api.nvim_buf_get_lines(remaining_buf, 0, 1, false)[1] == ""
        -- 最后一个文件关闭后留下的空白 [No Name]，再次 :q 即退出。
        if not write and (only_explorer or empty_editor) then
          vim.cmd((#vim.api.nvim_list_tabpages() > 1 and "tabclose" or "qall") .. (opts.bang and "!" or ""))
          return
        end
        keep_window = vim.bo.buftype == "" and editors == 1
        break
      end
    end
  end
  if not keep_window then
    vim.cmd((write and "wq" or "quit") .. (opts.bang and "!" or ""))
    return
  end
  if write then
    vim.cmd("write" .. (opts.bang and "!" or ""))
  elseif vim.bo.modified and not opts.bang then
    vim.api.nvim_err_writeln("No write since last change (use :wq to save or :q! to discard)")
    return
  end
  Snacks.bufdelete({ force = opts.bang })
end

vim.api.nvim_create_user_command("ExplorerQuit", function(opts)
  quit_with_explorer(opts, false)
end, { bang = true })
vim.api.nvim_create_user_command("ExplorerWriteQuit", function(opts)
  quit_with_explorer(opts, true)
end, { bang = true })
for lhs, rhs in pairs({ q = "ExplorerQuit", wq = "ExplorerWriteQuit" }) do
  vim.keymap.set("ca", lhs, function()
    return vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == lhs and rhs or lhs
  end, { expr = true })
end
