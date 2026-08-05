{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    # Desktop utilities
    mpv

    qbittorrent

    mullvad-browser
    firefox

    eden
  ];
}
