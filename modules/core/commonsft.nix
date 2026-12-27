{
  pkgs,
  inputs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    pkgs.bluez
    pkgs.ripdrag #dragndrop
    pkgs.wlprop #xprop for wl
    pkgs.waylyrics #desktop lyrics
    pkgs.netease-cloud-music-gtk # netease cloud music gui
    pkgs.piper # front end for ratbagd
    pkgs.copyq
    #pkgs.pywal #hyprpanel uses
    # kde stuff
    pkgs.kdePackages.kate
    pkgs.kdePackages.dolphin
    pkgs.kdePackages.dolphin-plugins
    pkgs.kdePackages.okular
    pkgs.kdePackages.kio
    pkgs.kdePackages.kio-extras
    pkgs.kdePackages.kimageformats
    pkgs.kdePackages.kdegraphics-thumbnailers

    # citrix workspace
    pkgs.citrix-workspace

    pkgs.ungoogled-chromium #chromium
    #inputs.nixos-conf-editor.packages.${system}.nixos-conf-editor
    #inputs.nix-software-center.packages.${system}.nix-software-center

    # kimi-code
    # pkgs.kimi-code
  ];
}
