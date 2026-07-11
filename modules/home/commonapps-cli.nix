{pkgs, ...}: {
  home.packages = with pkgs; [
    openssl
    aria2
    ranger
  ];
}
