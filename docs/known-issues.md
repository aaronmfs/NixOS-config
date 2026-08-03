# NixOS Warnings

---

## 1. MSI Laptop ACPI BIOS Error
* **Warning:**
  > `ACPI BIOS Error (bug): Could not resolve symbol [\_TZ.ETMD], AE_NOT_FOUND`
  > `ACPI Error: Aborting method \_SB.IETM._OSC due to previous error (AE_NOT_FOUND)`
* **Context:** The MSI laptop's firmware ACPI tables reference `\_TZ.ETMD` in the `\_SB.IETM._OSC` method, but this symbol does not exist in the DSDT/SSDT tables. This is an MSI BIOS bug, not a Linux or NixOS issue. Appears on every boot/reboot/poweroff.
* **Impact:** Cosmetic only — thermal management still works through other ACPI methods.
* **How to fix:** Cannot be fixed from NixOS. Options: (1) ignore it (safe), (2) check for a BIOS update from MSI, (3) boot with `acpi=strict` kernel parameter (risky — may break other ACPI features).

## 2. Stylix: Qt `kde` platform unsupported
* **Warning:**
  > `stylix: qt: config.stylix.targets.qt.platform other than 'qtct' are currently unsupported: kde. Support may be added in the future.`
* **Context:** Stylix's Qt theming doesn't support the `kde` platform yet, so it won't apply a kvantum-style Qt theme on KDE Plasma. Not a functional issue.
* **Impact:** Cosmetic only — Qt apps fall back to Plasma's native Breeze theming instead of Stylix's generated Qt style.
* **How to fix:** Nothing to do. If Plasma itself misbehaves, set `stylix.targets.qt.enable = false;` in `modules/core/stylix.nix`.

## 3. Home Manager: `home.pointerCursor` deprecation
* **Warning:**
  > `Relying on home.pointerCursor to enable cursor config generation is deprecated. Please update your configuration to explicitly set home.pointerCursor.enable = true.`
* **Context:** Home Manager used to auto-enable cursor config generation whenever `home.pointerCursor` was set. Future versions require explicit `enable = true`. Triggered by Stylix's cursor config.
* **Impact:** None yet — current Home Manager still honors the implicit enable.
* **How to fix:** Add `enable = true;` to the `home.pointerCursor` block (in Stylix's cursor module or your own config) once it's required.
