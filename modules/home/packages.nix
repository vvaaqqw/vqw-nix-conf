{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    (import ./packages-cli.nix)
  ];

  home.packages = with pkgs; [
    udiskie
    libnotify
    imv # image viewer
    mpv # video player
    playerctl # controller for media players
    poweralertd
    qview # minimal image viewer
    wl-clipboard # clipboard utils for wayland (wl-copy, wl-paste)

    ## GUI Apps
    # audacity
    bleachbit # cache cleaner
    gimp
    libreoffice
    pavucontrol # pulseaudio volume controle (GUI)
    #prismlauncher                     # minecraft launcher
    qalculate-gtk # calculator
    #soundwireserver                   # pass audio to android phone
    vlc
    zenity
  ];
}
