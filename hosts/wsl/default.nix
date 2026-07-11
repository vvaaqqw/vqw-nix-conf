{
  pkgs,
  config,
  ...
}: {
  imports = [
    ./../../modules/core
  ];

  # WSL does not use a NixOS bootloader or hardware-configuration.nix.
  # modules/core/default.nix already excludes those modules when host == "wsl".

  networking.hostName = "wsl";

  # Place any WSL-specific overrides here.
}
