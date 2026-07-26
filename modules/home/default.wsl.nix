{
  inputs,
  lib,
  username,
  host,
  ...
}: {
  imports = [
    (import ./gh.nix)
    (import ./uv.nix)
    (import ./bat.nix)
    (import ./btop.nix)
    (import ./fastfetch.nix)
    (import ./fzf.nix)
    (import ./git.nix)
    (import ./kitty.nix)
    (import ./micro.nix)
    (import ./nvim)
    (import ./helix.nix)
    (import ./yazi)
    (import ./zsh.nix)
    (import ./zellij.nix)
    (import ./direnv.nix)
    (import ./starship.nix)
    (import ./commonapps-cli.nix)
    (import ./packages-cli.nix)
    (import ./scripts-wsl.nix)
  ];
}
