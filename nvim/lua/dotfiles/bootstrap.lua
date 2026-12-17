-- Standalone (non-Nix) plugin bootstrap via lazy.nvim.
-- Never executed when Nix manages plugins (`vim.g.dotfiles_nix = true`).

if vim.g.dotfiles_nix then
  return
end

local parsers = {
  "c", "cpp", "asm", "make", "cmake", "kconfig", "devicetree", "linkerscript",
  "bash", "lua", "nix", "python",
  "json", "yaml", "toml", "markdown", "markdown_inline",
  "diff", "gitcommit", "git_rebase",
  "vim", "vimdoc", "query", "regex", "printf",
}

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  if vim.fn.executable("git") ~= 1 then
    vim.notify("git is required to bootstrap lazy.nvim plugins", vim.log.levels.WARN)
    return
  end
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.notify("Failed to clone lazy.nvim:\n" .. out, vim.log.levels.WARN)
    return
  end
end
vim.opt.rtp:prepend(lazypath)

local ok, lazy = pcall(require, "lazy")
if not ok then
  return
end

lazy.setup({
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
  },
  { "neovim/nvim-lspconfig" },
  { "saghen/blink.cmp", version = "1.*" },
  { "stevearc/conform.nvim" },
  { "folke/snacks.nvim", priority = 1000 },
  { "folke/which-key.nvim" },
  { "sindrets/diffview.nvim" },
  { "MagicDuck/grug-far.nvim" },
  { "folke/persistence.nvim" },
  { "MeanderingProgrammer/render-markdown.nvim" },
  { "folke/flash.nvim" },
  { "RaafatTurki/hex.nvim" },
  { "stevearc/aerial.nvim" },
  { "lewis6991/gitsigns.nvim" },
  { "nvim-lualine/lualine.nvim" },
  { "nvim-mini/mini.nvim" },
  -- Colorschemes (live-preview and persist per machine via `<Space>fc`).
  { "folke/tokyonight.nvim", priority = 1000 },
  { "catppuccin/nvim", name = "catppuccin" },
  { "rebelot/kanagawa.nvim" },
  { "ellisonleao/gruvbox.nvim" },
  { "rose-pine/neovim", name = "rose-pine" },
  { "EdenEast/nightfox.nvim" },
  { "olimorris/onedarkpro.nvim" },
  { "sainnhe/everforest" },
  { "projekt0n/github-nvim-theme" },
  { "tpope/vim-sleuth" },
  { "mfussenegger/nvim-dap" },
  { "nvim-neotest/nvim-nio" },
  { "rcarriga/nvim-dap-ui", dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" } },
  { "coder/claudecode.nvim", dependencies = { "folke/snacks.nvim" } },
}, {
  -- Load eagerly to match Nix's start-pack behavior and share one config path.
  defaults = { lazy = false },
  -- Keep lockfile in state dir so the cloned dotfiles repo stays clean.
  lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
  install = { colorscheme = { "tokyonight-night", "habamax" } },
  checker = { enabled = false },
  change_detection = { notify = false },
})

vim.api.nvim_create_user_command("DotfilesInstallParsers", function()
  local ok_ts, ts = pcall(require, "nvim-treesitter")
  if not ok_ts then
    vim.notify("nvim-treesitter is not installed yet; run :Lazy sync first", vim.log.levels.WARN)
    return
  end
  ts.install(parsers)
end, { desc = "Install the full treesitter parser set for non-Nix hosts" })
