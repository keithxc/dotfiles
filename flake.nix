{
  description = "Portable Git, Neovim, and fallback Vim dotfiles (Nix Flake + standalone Linux/macOS/WSL)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      forAllSystems = lib.genAttrs systems;
      gitData = import ./nix/git-data.nix;

      mkNeovim = pkgs:
        let
          spec = import ./nix/neovim-spec.nix { inherit pkgs lib; };
        in
        pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
          plugins = spec.plugins;
          luaRcContent = spec.initLua;
          wrapRc = true;
          withPython3 = false;
          withRuby = false;
          withNodeJs = false;
          wrapperArgs = [
            "--suffix"
            "PATH"
            ":"
            (lib.makeBinPath spec.extraPackages)
          ];
        };
    in
    {
      # Pure data for consumers pinned to older Home Manager schemas (e.g. Nix-on-Droid).
      lib = {
        inherit gitData;
        version = lib.trim (builtins.readFile ./VERSION);
      };

      homeModules = {
        default = ./nix/default.nix;
        git = ./nix/git.nix;
        neovim = ./nix/neovim.nix;
        vim = ./nix/vim.nix;
      };

      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          neovim = mkNeovim pkgs;
        in
        {
          inherit neovim;
          default = neovim;
        });

      checks = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          neovim = self.packages.${system}.neovim;
        in
        {
          neovim-headless = pkgs.runCommand "dotfiles-neovim-headless-check" {
            nativeBuildInputs = [ neovim pkgs.git ];
          } ''
            export HOME="$TMPDIR/home"
            export XDG_CONFIG_HOME="$HOME/.config"
            export XDG_DATA_HOME="$HOME/.local/share"
            export XDG_STATE_HOME="$HOME/.local/state"
            export XDG_CACHE_HOME="$HOME/.cache"
            mkdir -p "$HOME"

            nvim --headless -c 'lua
              assert(vim.g.dotfiles_nix == true, "expected Nix mode flag")
              assert(vim.opt.titlestring:get() == "%t : nvim", "unexpected titlestring")
              local required = {
                "snacks", "blink.cmp", "conform", "dap", "dapui", "aerial",
                "diffview", "grug-far", "persistence", "render-markdown",
                "flash", "hex", "gitsigns", "lualine", "mini.icons",
                "mini.surround", "mini.pairs", "which-key", "claudecode",
                "nvim-treesitter",
              }
              for _, mod in ipairs(required) do
                local ok, err = pcall(require, mod)
                assert(ok, "failed to require " .. mod .. ": " .. tostring(err))
              end
              assert(vim.fn.maparg("<D-c>", "n") ~= "", "missing <D-c> keymap")
              assert(vim.fn.maparg("<C-p>", "n") ~= "", "missing <C-p> keymap")
              assert(vim.fn.maparg("s", "n") ~= "", "missing flash s keymap")
              assert(vim.g.colors_name == "tokyonight-night", "unexpected colorscheme: " .. tostring(vim.g.colors_name))
            ' -c 'qa!'
            touch "$out"
          '';

          git-config-parity = pkgs.runCommand "dotfiles-git-config-parity-check" {
            nativeBuildInputs = [ pkgs.git ];
          } ''
            check_val() {
              local file="$1" key="$2" expected="$3"
              local actual
              actual="$(git config --file "$file" --get "$key")"
              if [ "$actual" != "$expected" ]; then
                echo "Mismatch for $key in $file:" >&2
                echo "  expected: $expected" >&2
                echo "  actual:   $actual" >&2
                exit 1
              fi
            }

            check_val ${./git/config} alias.lg ${lib.escapeShellArg gitData.git.alias.lg}
            check_val ${./git/config} alias.lgshort ${lib.escapeShellArg gitData.git.alias.lgshort}
            check_val ${./git/config} pull.rebase "false"
            check_val ${./git/config} merge.conflictstyle ${lib.escapeShellArg gitData.git.merge.conflictstyle}
            check_val ${./git/config} delta.syntax-theme ${lib.escapeShellArg gitData.delta.syntax-theme}
            check_val ${./git/config} delta.side-by-side "false"
            check_val ${./git/config} delta.line-numbers "true"
            check_val ${./git/config} delta.navigate "true"
            check_val ${./git/delta.gitconfig} core.pager "delta"
            check_val ${./git/delta.gitconfig} interactive.diffFilter "delta --color-only"
            touch "$out"
          '';

          install-script = pkgs.runCommand "dotfiles-install-script-check" {
            nativeBuildInputs = [ pkgs.bash pkgs.git pkgs.delta pkgs.shellcheck ];
          } ''
            shellcheck ${./install.sh}

            export HOME="$TMPDIR/home"
            export XDG_CONFIG_HOME="$HOME/.config"
            mkdir -p "$HOME"
            cp -r ${self} "$TMPDIR/repo"
            chmod -R u+w "$TMPDIR/repo"
            chmod +x "$TMPDIR/repo/install.sh"

            # Seed existing corporate Git identity and legacy .vimrc.
            git config --global user.name "Work User"
            git config --global user.email "work@example.com"
            printf 'set nocompatible\n' > "$HOME/.vimrc"

            # Install, then verify idempotency.
            "$TMPDIR/repo/install.sh" --all
            "$TMPDIR/repo/install.sh" --all

            [ "$(git config --global user.email)" = "work@example.com" ]
            [ "$(git config --includes --global merge.conflictstyle)" = "zdiff3" ]
            [ "$(git config --includes --global core.pager)" = "delta" ]
            [ -L "$XDG_CONFIG_HOME/nvim" ]
            [ -L "$HOME/.vimrc" ]
            ls "$HOME"/.vimrc.bak.* >/dev/null

            # Uninstall must preserve corporate user.email and remove managed links.
            "$TMPDIR/repo/install.sh" --uninstall
            [ "$(git config --global user.email)" = "work@example.com" ]
            [ ! -e "$XDG_CONFIG_HOME/nvim" ]
            [ ! -e "$HOME/.vimrc" ]
            [ ! -e "$XDG_CONFIG_HOME/git/dotfiles.gitconfig" ]
            [ ! -e "$XDG_CONFIG_HOME/git/dotfiles-delta.gitconfig" ]
            touch "$out"
          '';
        });
    };
}
