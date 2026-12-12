local capabilities = require("blink.cmp").get_lsp_capabilities()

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
  capabilities = capabilities,
}
vim.lsp.enable("clangd")

-- rust-analyzer 配置
vim.lsp.config.rust_analyzer = {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", "rust-project.json", ".git" },
  capabilities = capabilities,
}
vim.lsp.enable("rust_analyzer")

-- Python：ty 提供类型检查、补全和代码导航；Ruff 提供 lint 和格式化。
vim.lsp.config.ty = {
  cmd = { "ty", "server" },
  filetypes = { "python" },
  root_markers = { "ty.toml", "pyproject.toml", ".git" },
  capabilities = capabilities,
}
vim.lsp.enable("ty")

vim.lsp.config.ruff = {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", ".git" },
  capabilities = capabilities,
}
vim.lsp.enable("ruff")

-- CMake LSP：优先 neocmakelsp（Rust，快、活跃维护），
-- 否则回退 cmake-language-server（Python）。
-- macOS 上动态文件监听曾触发 EMFILE；关闭它会影响外部文件变更通知。
local no_watch = vim.tbl_deep_extend("force",
  {}, capabilities, {
    workspace = { didChangeWatchedFiles = { dynamicRegistration = false } },
  })
if vim.fn.executable("neocmakelsp") == 1 then
  vim.lsp.config.cmake = {
    cmd = { "neocmakelsp", "stdio" },
    filetypes = { "cmake" },
    root_markers = { "CMakeLists.txt", ".git" },
    capabilities = no_watch,
  }
  vim.lsp.enable("cmake")
elseif vim.fn.executable("cmake-language-server") == 1 then
  vim.lsp.config.cmake = {
    cmd = { "cmake-language-server" },
    filetypes = { "cmake" },
    root_markers = { "CMakeLists.txt", ".git" },
    capabilities = no_watch,
  }
  vim.lsp.enable("cmake")
else
  vim.notify("未检测到 CMake LSP，请先运行: brew install neocmakelsp", vim.log.levels.INFO)
end

if vim.fn.executable("lua-language-server") == 1 then
  vim.lsp.config.lua_ls = {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
    capabilities = capabilities,
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = { globals = { "vim", "Snacks", "MiniIcons" } },
        workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
      },
    },
  }
  vim.lsp.enable("lua_ls")
end

-- LSP 快捷键（attach 时绑定）
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client.server_capabilities.documentSymbolProvider then
      require("nvim-navic").attach(client, ev.buf)
    end

    if client and client.name == "clangd" then
      vim.keymap.set("n", "<leader>ch", function()
        client:request("textDocument/switchSourceHeader", { uri = vim.uri_from_bufnr(ev.buf) }, function(err, uri)
          if err or not uri or uri == "" then
            vim.notify(err and err.message or "未找到对应的源文件或头文件", vim.log.levels.WARN)
          elseif vim.api.nvim_get_current_buf() == ev.buf then
            vim.cmd.edit(vim.fn.fnameescape(vim.uri_to_fname(uri)))
          end
        end, ev.buf)
      end, { buffer = ev.buf, desc = "Switch source/header" })
    end
    local function navigation(key, source, desc)
      vim.keymap.set("n", key, function()
        Snacks.picker[source]()
      end, { buffer = ev.buf, desc = desc })
    end
    navigation("gd", "lsp_definitions", "Go to definition")
    navigation("gD", "lsp_declarations", "Go to declaration")
    navigation("gi", "lsp_implementations", "Find implementations")
    navigation("gy", "lsp_type_definitions", "Go to type definition")

    local function references()
      Snacks.picker.lsp_references({ auto_confirm = false, include_current = true })
    end
    for _, key in ipairs({ "gr", "grr" }) do
      vim.keymap.set("n", key, references, { buffer = ev.buf, desc = "Find references" })
    end
    vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = ev.buf, desc = "Hover documentation" })
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = ev.buf, desc = "Rename symbol" })
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = ev.buf, desc = "Code action" })
  end
})

local formatters = {
  c = "clangd", cpp = "clangd", objc = "clangd", objcpp = "clangd", cuda = "clangd",
  rust = "rust_analyzer", python = "ruff", cmake = "cmake",
}

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("LspFormatOnSave", { clear = true }),
  callback = function(ev)
    local name = formatters[vim.bo[ev.buf].filetype]
    if not name then return end
    local clients = vim.lsp.get_clients({ bufnr = ev.buf, name = name, method = "textDocument/formatting" })
    if clients[1] then
      vim.lsp.buf.format({ bufnr = ev.buf, id = clients[1].id, timeout_ms = 3000 })
    end
  end,
})
