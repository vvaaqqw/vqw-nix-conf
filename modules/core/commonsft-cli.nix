{
  pkgs,
  inputs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    pkgs.cachix
    pkgs.nurl
    pkgs.nix-search-tv # search nix packages
    pkgs.nvfetcher # to update rev n hash
    # pkgs.nix-update # update rev n hash, could also do it with nvfetcher
    pkgs.just
    pkgs.unar
    pkgs.p7zip-rar
    pkgs.zip
    pkgs.htop
    pkgs.gocryptfs
    pkgs.opencode
    pkgs.deepseek-harness
    # pkgs.sirikali # gocrpyptfs gui front
  ];

  environment.localBinInPath = true; #https://nixos.wiki/wiki/Python
}
