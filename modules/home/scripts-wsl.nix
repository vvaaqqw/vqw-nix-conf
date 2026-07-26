{pkgs, ...}: let
  nix-prx = pkgs.writeShellScriptBin "nix-prx" (builtins.readFile ./scripts/scripts/nix-prx.sh);
in {
  home.packages = [
    nix-prx
  ];
}
