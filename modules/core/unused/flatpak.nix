{
  pkgs,
  lib,
  ...
}: {
  xdg.portal = {
    enable = true;
    extraPortals = [pkgs.kdePackages.xdg-desktop-portal-kde];
  };
  services.flatpak = {
    enable = true;

    packages = [
      # "com.usebottles.bottles"
      # "org.vinegarhq.Sober"
      # {
      #   flatpakref = "https://elyprismlauncher.github.io/flatpak/elyprismlauncher.flatpakref";
      #   sha256 = "0xxla25hkawwl87api88f10kfiqf0fm0k29pw80wqj6h6701kjdp";
      # }
    ];

    # Flatpak app fixes
    # overrides = {
    #   "com.usebottles.bottles" = {
    #     Context = {
    #       filesystems = ["/home/aaronmfs/Games/:ro"];
    #     };
    #   };
    #   "io.mrarm.mcpelauncher" = {
    #     Environment = {
    #       QT_STYLE_OVERRIDE = "";
    #     };
    #   };
    # };

    update.onActivation = true;
  };

  system.activationScripts.flatpak-nvidia-offload = let
    nvidiaApps = [
    ];
  in ''
    ${lib.concatMapStringsSep "\n" (app: ''
        ${pkgs.flatpak}/bin/flatpak override --user \
          --env=__NV_PRIME_RENDER_OFFLOAD=1 \
          --env=__GLX_VENDOR_LIBRARY_NAME=nvidia \
          ${app} 2>/dev/null || true
      '')
      nvidiaApps}
  '';

  environment.persistence."/persist" = {
    directories = ["/var/lib/flatpak"];
  };

  home-manager.users.aaronmfs = {
    home.persistence."/persist" = {
      directories = [
        ".var/app"
        ".local/share/flatpak"
      ];
    };
  };
}
