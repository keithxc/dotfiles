-- Treesitter, blink.cmp completion, native LSP (Neovim >= 0.11), and conform.nvim.

local map = vim.keymap.set

-- Treesitter highlighting and indentation (gracefully skipped if a parser is missing).
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      if pcall(require, "nvim-treesitter") then
        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end
  end,
})

local ok_blink, blink = pcall(require, "blink.cmp")
if ok_blink then
  blink.setup({
    keymap = { preset = "enter" },
    completion = { documentation = { auto_show = true } },
    signature = { enabled = true },
    fuzzy = { implementation = "prefer_rust" },
  })
end

if vim.lsp and vim.lsp.config then
  if ok_blink then
    vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities() })
  end

  vim.lsp.config("clangd", {
    cmd = {
      "clangd",
      "--background-index",
      "--clang-tidy",
      "--header-insertion=never",
      "--completion-style=detailed",
      -- Allow clangd to query cross-compilers (arm-none-eabi-gcc,
      -- aarch64-linux-gnu-gcc, etc.) for built-in include paths and macros.
      "--query-driver=**/*gcc*,**/*g++*,**/*clang*,**/*cc",
    },
  })
  vim.lsp.config("lua_ls", {
    settings = { Lua = { diagnostics = { globals = { "vim", "Snacks", "MiniIcons" } } } },
  })

  -- Enable only language servers whose executables exist on PATH so hosts
  -- without the full toolchain stay quiet.
  local lsp_servers = {
    clangd = "clangd",
    bashls = "bash-language-server",
    nixd = "nixd",
    lua_ls = "lua-language-server",
    neocmake = "neocmakelsp",
  }
  for server, bin in pairs(lsp_servers) do
    if vim.fn.executable(bin) == 1 then
      vim.lsp.enable(server)
    end
  end
end

vim.diagnostic.config({ virtual_text = true, severity_sort = true, float = { border = "rounded" } })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local function bmap(lhs, rhs, desc)
      map("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    local ok_snacks, Snacks = pcall(require, "snacks")
    bmap("gd", ok_snacks and function() Snacks.picker.lsp_definitions() end or vim.lsp.buf.definition, "Go to definition")
    bmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    bmap("gr", ok_snacks and function() Snacks.picker.lsp_references() end or vim.lsp.buf.references, "References")
    bmap("gI", ok_snacks and function() Snacks.picker.lsp_implementations() end or vim.lsp.buf.implementation, "Implementations")
    bmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
    bmap("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
    bmap("<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", "Switch .c/.h")
    bmap("<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
    -- K hover, [d/]d diagnostics, and Ctrl-S signature help are Neovim 0.11+ defaults.
  end,
})

-- Formatting is manual-only so vendor/BSP files are never reformatted on save.
local ok_conform, conform = pcall(require, "conform")
if ok_conform then
  conform.setup({
    formatters_by_ft = {
      c = { "clang_format" },
      cpp = { "clang_format" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      nix = { "nixfmt" },
    },
  })
  map({ "n", "x" }, "<leader>cf", function()
    conform.format({ lsp_format = "fallback" })
  end, { desc = "Format buffer or selection" })
end
