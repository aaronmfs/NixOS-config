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

      # Eden Switch Emu
      ".local/share/eden"
      ".config/eden"

      # Nixos Config
      "nix-config"
    ];

    files = [
      ".local/share/nix/trusted-settings.json"
    ];
  };
}
