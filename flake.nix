{
  description = "my-config - minimal NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence.url = "github:nix-community/impermanence";

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NOTE: Flatpak stuffs
    # nix-flatpak.url = "github:gmodena/nix-flatpak?ref=latest";

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    impermanence,
    nixvim,
    # NOTE: Flatpak stuffs
    # nix-flatpak,
    plasma-manager,
    ...
  } @ inputs: let
    system = "x86_64-linux";

    mkNixosConfig = host: profile:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs;
          inherit host;
        };
        modules = [
          ./profiles/${profile}
          # NOTE: Flatpak stuffs
          # nix-flatpak.nixosModules.nix-flatpak
        ];
      };
  in {
    nixosConfigurations = {
      msi-laptop = mkNixosConfig "msi-laptop" "nvidia-laptop";
    };

    # For adding more hosts later:
    # desktop = mkNixosConfig "desktop" "amd";
  };
}
