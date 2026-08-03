{
  config,
  pkgs,
  ...
}: let
  rootDevice = config.fileSystems."/".device;
in {
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = ["v4l2loopback"];
    extraModulePackages = [config.boot.kernelPackages.v4l2loopback];
    kernel.sysctl = {"vm.max_map_count" = 2147483642;};
    kernelParams = ["quiet" "usbcore.autosuspend=-1"];

    blacklistedKernelModules = [
      "iTCO_wdt"
      "intel_oc_wdt"
      # NOTE: might be needed
      "spd5118"
    ];

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    tmp.cleanOnBoot = true;

    initrd.systemd.services.rollback-root = {
      description = "Btrfs root rollback to blank snapshot";
      wantedBy = ["initrd.target"];
      after = ["systemd-udevd.service"];
      before = ["sysroot.mount"];
      unitConfig.DefaultDependencies = false;
      serviceConfig.Type = "oneshot";
      script = ''
             set -euo pipefail

             # Wait briefly for the device node to appear. Unit ordering above
             # should already guarantee this, but it's a cheap safety net.
             for _ in $(seq 1 30); do
               [ -b "${rootDevice}" ] && break
               sleep 1
             done

             if [ ! -b "${rootDevice}" ]; then
               echo "ERROR: ${rootDevice} not found after 30s. Skipping rollback." >&2
               exit 1
             fi

             mkdir -p /btrfs-root
             mount -t btrfs "${rootDevice}" /btrfs-root

             delete_subvol_recursive() {
               local target="$1"
               local child
               for child in $(btrfs subvolume list -o "$target" | cut -f9- -d' '); do
                 delete_subvol_recursive "/btrfs-root/$child"
               done
               btrfs subvolume delete "$target"
             }

             # Clean up any stale @_old from a previous failed rollback FIRST
             if [[ -e /btrfs-root/@_old ]]; then
        delete_subvol_recursive /btrfs-root/@_old
             fi

             # Move the current @ out of the way so the snapshot path is free
             if [[ -e /btrfs-root/@ ]]; then
               mv -T /btrfs-root/@ /btrfs-root/@_old
             fi

             # Restore a fresh @ from the blank snapshot
             btrfs subvolume snapshot /btrfs-root/@_blank /btrfs-root/@

             # Delete the old @, including any subvolumes nested inside it.
             # No `|| true` here on purpose: if this fails, you want to know,
             # since a silent failure is exactly what let @_old pile up before.
             if [[ -e /btrfs-root/@_old ]]; then
               delete_subvol_recursive /btrfs-root/@_old
             fi

             umount /btrfs-root
      '';
    };
  };

  boot.binfmt.registrations.appimage = {
    wrapInterpreterInShell = false;
    interpreter = "${pkgs.appimage-run}/bin/appimage-run";
    recognitionType = "magic";
    offset = 0;
    mask = ''\xff\xff\xff\xff\x00\x00\x00\x00\xff\xff\xff'';
    magicOrExtension = ''\x7fELF....AI\x02'';
  };
}
