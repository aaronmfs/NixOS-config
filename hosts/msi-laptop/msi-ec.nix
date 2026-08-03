{
  pkgs,
  config,
  ...
}: {
  boot.extraModulePackages = with config.boot.kernelPackages; [msi-ec];
  boot.kernelModules = ["msi-ec"];

  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="power_supply", KERNEL=="BAT*", ATTR{charge_control_end_threshold}="80"
    ACTION=="add|change", SUBSYSTEM=="platform", KERNEL=="msi-ec", RUN+="${pkgs.coreutils}/bin/chown aaronmfs:users /sys$env{DEVPATH}/shift_mode /sys$env{DEVPATH}/cooler_boost"
  '';

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "msi-game" ''
      EC=/sys/devices/platform/msi-ec
      SM="$EC/shift_mode"
      CB="$EC/cooler_boost"

      err() { printf 'msi-game: %s\n' "$*" >&2; }

      wr() {
        printf '%s' "$2" > "$1" 2>/dev/null || return 1
      }

      read_attr() { cat "$1" 2>/dev/null || printf 'unspecified'; }

      if [ "''${1:-}" = "--reset" ]; then
        wr "$SM" comfort || err "could not set shift_mode=comfort"
        wr "$CB" off || err "could not set cooler_boost=off"
        exit 0
      fi

      old_sm="$(read_attr "$SM")"
      old_cb="$(read_attr "$CB")"

      restore() {
        wr "$SM" "$old_sm"
        wr "$CB" "$old_cb"
      }
      trap restore EXIT INT TERM

      wr "$SM" turbo || err "could not set shift_mode=turbo"
      wr "$CB" on || err "could not set cooler_boost=on"

      "$@"
    '')
  ];
}
