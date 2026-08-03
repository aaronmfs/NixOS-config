{...}: {
  home.persistence."/persist" = {
    directories = [
      "Documents"
      "Downloads"
      "Pictures"
      "Videos"
      "Games"

      ".config/pulse"
      ".local/share/applications"
      ".ssh"

      {
        directory = ".gnupg";
        mode = "0700";
      }

      # Browsers
      ".mozilla/firefox"
      ".mullvad/mullvadbrowser"

      # qBittorrent
      ".config/qBittorrent"
      ".local/share/qBittorrent"
      ".cache/qBittorrent"

      # Nixos Config
      "nix-config"
    ];

    files = [
      ".local/share/nix/trusted-settings.json"

      # Plasma Wallpaper
      ".config/plasma-org.kde.plasma-desktop-appletsrc"
    ];
  };
}
