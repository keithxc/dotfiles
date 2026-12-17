# Home Manager module: lightweight fallback terminal Vim.
{ pkgs, ... }:

{
  programs.vim = {
    enable = true;
    # Default vim-full pulls in GTK gvim, which is unnecessary for a fallback editor.
    packageConfigurable = pkgs.vim;
    extraConfig = builtins.readFile ../vim/vimrc;
  };
}
