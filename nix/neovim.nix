# Home Manager module: Neovim (C/C++/Shell/Embedded + AI agent workflow).
# All plugins, LSPs, and treesitter grammars come from Nix without lazy.nvim/mason.
{ pkgs, lib, ... }:

let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  spec = import ./neovim-spec.nix { inherit pkgs lib; };
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimdiffAlias = true;
    # Keep `vim` pointing to real Vim (configured separately in vim.nix).
    inherit (spec) extraPackages plugins initLua;
  };

  # gdb >= 14 supports DAP natively for nvim-dap (Linux only; gdb cannot debug
  # native macOS binaries cleanly). bear generates compile_commands.json for
  # Makefile/Kbuild embedded projects (`bear -- make`).
  home.packages = with pkgs; [ bear ] ++ lib.optionals isLinux [ gdb ];
}
