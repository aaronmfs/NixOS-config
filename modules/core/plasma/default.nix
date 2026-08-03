{inputs, ...}: {
  imports = [
    ./desktop-environment.nix
  ];

  home-manager.users.aaronmfs.imports = [
    inputs.plasma-manager.homeModules.plasma-manager
    ./taskbar.nix
    ./desktop.nix
    ./mouse-touchpad.nix
    ./display.nix
  ];
}
