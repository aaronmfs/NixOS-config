{
  pkgs,
  host,
  lib,
  ...
}: let
  vars = import ../../hosts/${host}/variables.nix;
in {
  services = {
    upower.enable = true;
    gvfs.enable = true;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
    };
    printing.enable = vars.printEnable;

    libinput = {
      enable = true;
      touchpad.disableWhileTyping = true;
    };
  };

  hardware.bluetooth.enable = vars.bluetoothEnable;

  # TODO: find a good spot for this
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # Crucial alongside alsa.support32Bit
  };

  systemd.services.bluetooth.wantedBy = lib.mkForce [];

  security.rtkit.enable = true;

  environment.systemPackages = with pkgs; [
    pavucontrol
    libnotify
  ];
}
