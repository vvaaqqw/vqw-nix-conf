{
  inputs,
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    ## CLI utility
    cryptsetup
    bitwise # cli tool for bit / hex manipulation
    caligula # User-friendly, lightweight TUI for disk imaging
    eza # ls replacement
    entr # perform action when file change
    fd # find replacement
    ffmpeg
    file # Show file information
    gifsicle # gif utility
    gtrash # rm replacement, put deleted files in system trash
    hexdump
    killall
    lazygit
    man-pages # extra man pages
    ncdu # disk space
    dua # another disk usage analyzer
    nitch # systhem fetch util
    openssl
    onefetch # fetch utility for git repo
    ripgrep # grep replacement
    tdf # cli pdf viewer
    tldr
    unzip
    valgrind # c memory analyzer
    wget
    yt-dlp-light
    xdg-utils
    xxd

    ## CLI
    tty-clock # cli clock

    # C / C++
    gcc
    gnumake

    # Python
    python3

    inputs.alejandra.defaultPackage.${stdenv.hostPlatform.system}
  ];
}
