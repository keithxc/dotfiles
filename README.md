# dotfiles

Version: `0.1.0`

Portable Git, Neovim (C/C++/Shell/Embedded + AI agent workflow), and fallback Vim configuration designed to work from a single source of truth on both:

- **Regular Linux, macOS, and WSL hosts** (no Nix required): installed via `./install.sh`, with Neovim plugins bootstrapped automatically via `lazy.nvim` and Git settings added non-destructively via `[include]`.
- **NixOS and macOS (nix-darwin / Home Manager) hosts**: consumed as a Nix Flake exporting `homeModules.{default,git,neovim,vim}` and a standalone `packages.<system>.neovim`, where Nix supplies every plugin, LSP server, formatter, and treesitter grammar without runtime downloads.

## Supported Platforms

- Linux (`x86_64`, `aarch64`), including WSL2
- macOS (`aarch64-darwin`, `x86_64-darwin`)
- NixOS & `nix-darwin` with Home Manager (`26.11` / unstable)

## Quick Start (Non-Nix Linux / macOS / WSL)

```bash
git clone https://github.com/keithxc/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Selective installation and cleanup:

```bash
./install.sh --git --nvim        # Install only Git and Neovim
./install.sh --dry-run           # Preview actions without modifying files
./install.sh --uninstall         # Remove symlinks and ~/.gitconfig [include] entries
```

### How `./install.sh` Keeps Work Hosts Safe

- **Git identity is never overwritten**: `git/config` intentionally omits `user.name` and `user.email`. `./install.sh` links `$XDG_CONFIG_HOME/git/dotfiles.gitconfig` and adds an `include.path` entry to `~/.gitconfig`, preserving existing corporate email, proxy, or credential settings.
- **Safe `delta` activation**: `git/delta.gitconfig` (`core.pager = delta`) is only enabled when `delta` is present on `PATH` (or when `--with-delta` is passed), so `git diff` / `git log` never break on fresh hosts.
- **Automatic backups**: existing non-matching `~/.config/nvim` or `~/.vimrc` paths are moved to `<path>.bak.<timestamp>` before linking.
- **Clean repository working tree**: `lazy.nvim` writes its lockfile to `~/.local/state/nvim/lazy-lock.json` instead of inside the cloned repository.

### Recommended Companion Tools (Non-Nix)

Neovim requires **Neovim >= 0.11** (for `vim.lsp.config` / `vim.lsp.enable`). Language servers are enabled automatically only when their binaries exist on `PATH`.

macOS (Homebrew):

```bash
brew install neovim git-delta ripgrep fd lazygit llvm shfmt shellcheck bear
```

Debian / Ubuntu:

```bash
sudo apt install git-delta ripgrep fd-find clangd clang-format bear gdb xxd
# Install Neovim >= 0.11 from official GitHub releases if distro packages are older.
```

First launch on a non-Nix host bootstraps `lazy.nvim` and installs all plugins. To install the full treesitter parser set (requires `tree-sitter` CLI and a C compiler), run inside Neovim:

```vim
:DotfilesInstallParsers
```

## Quick Start (Nix Flake / Home Manager)

Add `dotfiles` as a flake input:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    dotfiles = {
      url = "github:keithxc/dotfiles";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

Import the combined module (or pick individual modules `git`, `neovim`, `vim`):

```nix
{ inputs, ... }: {
  imports = [
    inputs.dotfiles.homeModules.default
    # Or selectively:
    # inputs.dotfiles.homeModules.git
    # inputs.dotfiles.homeModules.neovim
    # inputs.dotfiles.homeModules.vim
  ];
}
```

For consumers pinned to older Home Manager schemas (such as legacy Nix-on-Droid), raw attribute sets are also exposed via `inputs.dotfiles.lib.gitData`.

Try the fully wrapped Neovim immediately on any Nix host without changing your system configuration:

```bash
nix run github:keithxc/dotfiles
```

## Highlights & Keybindings

Press `<Space>` and pause in Neovim to view the full `which-key` cheat sheet.

| Category | Keybindings | Notes |
| --- | --- | --- |
| Files & Search | `<Space><Space>`, `<C-p>`, `<Space>ff`, `<Space>fg`, `<Space>fR`, `<Space>e`, `<C-b>` | `snacks.picker`, `snacks.explorer`, `grug-far` |
| Outline & Jump | `<Space>fs`, `<Space>o`, `s`, `S`, `gsa`/`gsd`/`gsr` | `aerial.nvim`, `flash.nvim`, `mini.surround` |
| Git | `<Space>gg`, `<Space>gd`, `<Space>gf`, `<Space>gF`, `<Space>gh`, `<Space>gr`, `]h`/`[h` | `lazygit`, `diffview.nvim`, `gitsigns.nvim`; `git lg`, `git lgshort`, `zdiff3` |
| LSP & Format | `gd`, `gD`, `gr`, `gI`, `<F12>`, `<F2>`, `<Space>ca`, `<Space>ch`, `<Space>cf` | `clangd` with `--query-driver` for cross-compilers; manual `conform.nvim` formatting |
| Debugging (DAP) | `<F5>`, `<F9>`, `<F10>`, `<F11>`, `<S-F11>`, `<Space>db`, `<Space>du` | Native `gdb -i dap`; cross-debug via `NVIM_GDB=arm-none-eabi-gdb nvim` |
| AI Agents | `<Space>ac`, `<Space>af`, `<Space>ab`, `<Space>as`, `<Space>aa`, `<Space>ad`, `<Space>ax` | `claudecode.nvim` IDE protocol + Codex side terminal + `autoread` |
| Themes & Tools | `<Space>fc`, `<Space>Ss`, `<Space>um`, `<Space>ux` | 9 themes persisted locally, `persistence.nvim`, `render-markdown.nvim`, `hex.nvim` |
| Mac / VS Code | `<D-c/x/v/z/a/s/w>`, `<C-/>`, `<A-Up/Down/Left/Right>` | `<D-*>` requires kitty keyboard protocol (Konsole, Kitty, Ghostty, WezTerm, iTerm2) |

## Repository Layout

```text
├── flake.nix                  # Nix Flake: Home Manager modules, standalone Neovim, checks
├── install.sh                 # Safe, idempotent installer for non-Nix hosts
├── git/
│   ├── config                 # Portable Git aliases, merge/pull defaults, delta theme options
│   └── delta.gitconfig        # Optional pager/diffFilter enablement for git-delta
├── vim/
│   └── vimrc                  # Lightweight fallback Vim config (shared with nix/vim.nix)
├── nvim/
│   ├── init.lua               # Dual-mode entry point (Nix vs standalone lazy.nvim)
│   └── lua/dotfiles/          # Modular Lua config (bootstrap, options, ui, lsp, dap, tools, keymaps)
└── nix/
    ├── default.nix            # Combined Home Manager module
    ├── git-data.nix           # Pure Git/delta attrsets for Nix modules and legacy schemas
    ├── git.nix                # Home Manager Git + delta module
    ├── neovim-spec.nix        # Shared Nix Neovim packages, plugins, and initLua
    ├── neovim.nix             # Home Manager Neovim module (+ bear / Linux gdb)
    └── vim.nix                # Home Manager fallback Vim module
```

## Known Limitations

- **Neovim >= 0.11 required** for native `vim.lsp.config` / `vim.lsp.enable`. Older Neovim versions still open with core options and plugins, but LSP setup is skipped.
- **`<D-*>` shortcuts** require a terminal emulator that negotiates the kitty keyboard protocol.
- **Nerd Font icons** in file explorer / statusline require a Nerd Font (such as Symbols Nerd Font Mono) configured in your terminal.
- **Offline / corporate proxy hosts**: on non-Nix machines, initial `lazy.nvim` bootstrap needs GitHub access (via standard Git/HTTPS proxy settings).

## Feedback & License

Issues and suggestions are welcome via [GitHub Issues](https://github.com/keithxc/dotfiles/issues).

Licensed under the [MIT License](LICENSE).
