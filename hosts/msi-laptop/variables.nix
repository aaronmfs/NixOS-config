{
  # Git Configuration
  gitUsername = "aaronmfs";
  gitEmail = "sinay.aaronmathew@gmail.com";

  # Hostname
  hostname = "msi-laptop";

  # Display Manager: "sddm" (default)
  displayManager = "sddm";

  # Keyboard
  keyboardLayout = "us";
  consoleKeyMap = "us";

  # Stylix wallpaper (drives color palette)
  stylixImage = ../../wallpapers/gruvbox-nixos.png;

  # NVIDIA Prime Bus IDs (verify with `lspci | grep -E "VGA|3D"`)
  # Intel 12th gen iGPU typically: PCI:0:2:0
  # RTX 2050 typically: PCI:1:0:0
  intelID = "PCI:0:2:0";
  nvidiaID = "PCI:1:0:0";

  # Enable/disable optional features
  printEnable = false;
  bluetoothEnable = false;
}
