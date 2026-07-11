{pkgs, ...}: {
  imports = [
    (import ./commonapps-cli.nix)
  ];

  home.packages = with pkgs; [
    wpsoffice-cn
    thunderbird
    # evolution #gtk e-mail client
    easyeffects
    # brave
    # cinnamon.nemo
    qbittorrent
    # hexchat
    # netflix
    # bilibili
    keepassxc
    # (symlinkJoin {
    #   # wrap obsidian with pandoc for the pandoc plugin dependency
    #   name = "Obsidian";
    #   paths = with pkgs; [obsidian pandoc];
    # })
    obsidian
    # gnome packages
    pkgs.gnome-tweaks
    pkgs.gnome-calendar
    # komikku #comics
  ];
}
