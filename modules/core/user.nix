{
  pkgs,
  inputs,
  host,
  ...
}: let
  vars = import ../../hosts/${host}/variables.nix;
  username = "aaronmfs";
  userPassword = import ../../secrets/${username}_password.nix;
in {
  imports = [inputs.home-manager.nixosModules.home-manager];

  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    backupFileExtension = "backup";
    extraSpecialArgs = {
      inherit inputs username host;
    };
    users.${username} = {
      imports = [../../modules/home];
      home = {
        username = "${username}";
        homeDirectory = "/home/${username}";
        stateVersion = "24.05";
      };
    };
  };

  users.mutableUsers = false;

  users.users.root = {
    hashedPasswordFile = toString ../../secrets/root_hashed_password;
  };

  users.users.${username} = {
    isNormalUser = true;
    description = vars.gitUsername;
    password = userPassword;
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
      "audio"
      "video"
      "input"
    ];
    shell = pkgs.bash;
  };

  # Init profile link for home-manager
  system.activationScripts.profile-init.text = ''
    ln -sfn /home/${username}/.local/state/nix/profiles/profile /home/${username}/.nix-profile
  '';

  nix.settings.trusted-users = ["${username}"];
}
