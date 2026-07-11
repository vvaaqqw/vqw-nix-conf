{
  inputs,
  nixpkgs,
  self,
  username,
  lib,
  host,
  ...
}: {
  imports =
    [
      (import ./makedir.nix)
      (import ./nh.nix)
      (import ./program.nix)
      (import ./proxychains.nix)
      (import ./security.nix)
      (import ./system.nix)
      (import ./user.nix)
      (import ./font.nix)
      (import ./commonsft-cli.nix)
    ]
    ++ lib.optionals (host != "wsl") [
      (import ./bootloader.nix)
      (import ./hardware.nix)
      (import ./tlp.nix)
      (import ./firejail.nix)
      (import ./commonsft.nix)
      (import ./xserver.nix)
      (import ./network.nix)
      (import ./pipewire.nix)
      (import ./services.nix)
      (import ./greetd-niri.nix)
      (import ./wayland.nix)
      (import ./steam.nix)
      (import ./virtualization.nix)
    ]
    ++ lib.optionals (host == "ghostrace") [
      ./rust.nix
      ./4_ghostrace.nix
    ];
}
