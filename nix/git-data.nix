# Pure Git and delta configuration data shared by Home Manager modules and
# consumers pinned to older Home Manager schemas.
{
  git = {
    alias = {
      # Compact colored commit graph with relative dates.
      lg = "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
      # Short all-branches graph with YYYY-MM-DD dates for narrow terminals.
      lgshort = "log --graph --decorate --oneline --all --date=format:'%Y-%m-%d' --pretty=format:'%C(auto)%h%d %Cgreen%cd %C(bold blue)<%an> %s'";
    };
    pull.rebase = false;
    merge.conflictstyle = "zdiff3";
  };

  delta = {
    syntax-theme = "Dracula";
    side-by-side = false;
    line-numbers = true;
    navigate = true;
  };
}
