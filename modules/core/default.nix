{
  host,
  inputs,
  ...
}: let
  vars = import ../../hosts/${host}/variables.nix;
in {
  imports =
    [
      ./boot.nix
      ./nix.nix
      ./system.nix
      ./network.nix
      ./fonts.nix
      ./services.nix
      ./security.nix
      ./impermanence.nix
      ./user.nix
      ./packages.nix
      ./steam.nix
      ./vial.nix
      ./stylix.nix
      ./plasma
      inputs.stylix.nixosModules.stylix
    ]
    ++ (
      if vars.displayManager == "sddm"
      then [./sddm.nix]
      else []
    );
}
