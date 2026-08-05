{inputs, ...}: {
  imports = [
    inputs.impermanence.nixosModules.impermanence
  ];

  programs.fuse.userAllowOther = true;

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/var/log"
      # "/var/lib/bluetooth"
      "/var/lib/NetworkManager"
      "/etc/ssh"
      "/etc/NetworkManager/system-connections"
      "/root"
      {
        directory = "/var/lib/nixos";
        user = "root";
        group = "root";
        mode = "0755";
      }
      {
        directory = "/var/lib/systemd";
        user = "root";
        group = "root";
        mode = "0755";
      }
    ];
    files = [
      "/etc/adjtime"
      "/etc/machine-id"
    ];
  };
}
