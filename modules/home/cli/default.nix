{pkgs, ...}: {
  imports = [
    ./tealdeer.nix
    ./zoxide.nix
    ./eza.nix
    ./bat.nix
    ./btop.nix
    ./fzf.nix
    ./git.nix
    ./cava.nix
  ];

  home.packages = with pkgs; [
    # Core system tools
    ripgrep
    fd
    ncdu
    xclip
    jq
    glow
    killall
    pciutils
    usbutils
    wget
    unzip
    unrar
    ffmpeg
    curl
    file
    gnumake
    appimage-run
    lm_sensors
    dysk

    # CLI extras
    ripgrep-all
    hyperfine
    speedtest-cli
    comma
    hexd

    # LSPs and dev tools
    nixpkgs-fmt

    # Wayland utils
    wl-clipboard
    wtype
  ];
}
