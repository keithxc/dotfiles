# Combined Home Manager module: Git (+ delta), Neovim, and fallback Vim.
{ ... }:

{
  imports = [
    ./git.nix
    ./neovim.nix
    ./vim.nix
  ];
}
