-- Neovim configuration entry point.
-- Dual-mode:
--   * Nix mode (`vim.g.dotfiles_nix = true`): plugins, LSP servers, and
--     treesitter grammars are provided by Nix; lazy.nvim is never loaded.
--   * Standalone mode (Linux/macOS/WSL without Nix): bootstraps lazy.nvim
--     automatically with the same plugin set.
--
-- Press <Space> and pause to open the which-key cheat sheet.

vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

if not vim.g.dotfiles_nix then
  require("dotfiles.bootstrap")
end

require("dotfiles.options")
require("dotfiles.ui")
require("dotfiles.lsp")
require("dotfiles.dap")
require("dotfiles.tools")
require("dotfiles.keymaps")
