# Home Manager module: portable Git + delta baseline.
# Identity stays repository-local so public, private, and work repositories
# can use separate authors without a machine-wide override.
let
  gitData = import ./git-data.nix;
in
{ ... }:

{
  programs.git = {
    enable = true;
    settings = gitData.git;
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = gitData.delta;
  };
}
