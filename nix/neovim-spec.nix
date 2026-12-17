# Shared Neovim package/plugin/config specification for Nix consumers
# (both Home Manager and standalone `nix run` / `nix profile` packages).
#
# All plugins, LSP servers, formatters, and treesitter grammars come from Nix
# so NixOS and nix-darwin never depend on mason or runtime downloads.
{ pkgs, lib }:

let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;

  dotfilesLuaPlugin = pkgs.runCommandLocal "dotfiles-nvim-lua" { } ''
    mkdir -p "$out/lua"
    cp -r ${../nvim/lua/dotfiles} "$out/lua/dotfiles"
  '';
in
{
  extraPackages = with pkgs; [
    clang-tools # clangd / clang-format
    bash-language-server
    shellcheck # automatically used by bash-language-server when on PATH
    shfmt
    nixd
    nixfmt
    lua-language-server
    neocmakelsp
    fd # snacks.picker file search
    ripgrep # snacks.picker live grep and grug-far
    lazygit
    xxd # hex.nvim
  ] ++ lib.optionals isLinux [
    wl-clipboard # Wayland "+ clipboard; macOS uses built-in pbcopy
  ];

  plugins = [
    dotfilesLuaPlugin
  ] ++ (with pkgs.vimPlugins; [
    (nvim-treesitter.withPlugins (p: with p; [
      c cpp asm make cmake kconfig devicetree linkerscript
      bash lua nix python
      json yaml toml markdown markdown_inline
      diff gitcommit git_rebase
      vim vimdoc query regex printf
    ]))
    nvim-lspconfig
    blink-cmp
    conform-nvim
    snacks-nvim # picker / terminal / lazygit / explorer
    which-key-nvim
    diffview-nvim # side-by-side git diff and history review
    grug-far-nvim # workspace search & replace (ripgrep)
    persistence-nvim # per-directory session save/restore
    render-markdown-nvim # inline markdown rendering
    flash-nvim # fast jump labels and treesitter selection
    hex-nvim # automatic hex view for binary files (xxd)
    aerial-nvim # outline for C/C++ (clangd) and Markdown
    gitsigns-nvim
    lualine-nvim
    mini-nvim # icons / surround / pairs
    # Themes selectable live via `<Space>fc` (persisted per host).
    tokyonight-nvim
    catppuccin-nvim
    kanagawa-nvim
    gruvbox-nvim
    rose-pine
    nightfox-nvim
    onedarkpro-nvim
    everforest
    github-nvim-theme
    vim-sleuth # infer indentation per file (kernel tabs vs 4-space projects)
    nvim-dap
    nvim-dap-ui
    nvim-nio # dependency of nvim-dap-ui
    claudecode-nvim # IDE protocol integration for Claude Code
  ]);

  initLua = ''
    vim.g.dotfiles_nix = true
  '' + builtins.readFile ../nvim/init.lua;
}
