# my-config — minimal NixOS configuration

```
my-config/
├── flake.nix                       ← Entry point (nixosConfigurations.msi-laptop)
├── secrets/                        ← GITIGNORED
│   ├── .gitignore
│   └── aaronmfs_password.nix       ← plaintext user password
├── hosts/msi-laptop/
│   ├── variables.nix               ← host options (git user, wallpaper, bus IDs)
│   ├── hardware.nix                ← generated hardware config
│   ├── host-packages.nix           ← laptop-specific packages & services
│   └── default.nix                 ← imports hardware + host-packages
├── profiles/nvidia-laptop/
│   └── default.nix                 ← nvidia-prime + intel drivers
└── modules/
    ├── core/                       ← system-level NixOS modules
    │   ├── boot.nix                ← btrfs root rollback, systemd-boot
    │   ├── nix.nix                 ← flakes, GC, substituters
    │   ├── system.nix              ← timezone, locale
    │   ├── network.nix             ← NetworkManager, SSH
    │   ├── fonts.nix               ← JetBrainsMono Nerd Font, Noto
    │   ├── stylix.nix              ← dynamic theming from wallpaper
    │   ├── services.nix            ← PipeWire, bluetooth, printing
    │   ├── security.nix            ← sudo, GPG agent
    │   ├── impermanence.nix        ← /persist bind-mounts
    │   ├── user.nix                ← home-manager + user setup
    │   ├── sddm.nix                ← SDDM display manager
    │   ├── kde.nix                 ← KDE Plasma 6
    │   └── packages.nix            ← system packages
    ├── drivers/
    │   ├── nvidia-drivers.nix
    │   ├── nvidia-prime-drivers.nix
    │   ├── intel-drivers.nix
    │   └── amd-drivers.nix
    └── home/
        ├── default.nix             ← aggregator
        ├── bash.nix                ← aliases, completions
        ├── starship.nix            ← prompt
        ├── kitty.nix               ← terminal (stylix-themed)
        ├── nixvim.nix              ← editor: C++/Python/Java/frontend LSPs
        ├── git.nix                 ← git config
        ├── persistence.nix         ← per-app persistence
        └── cli/default.nix         ← eza, bat, fzf, ripgrep, fd, btop, yazi
```

## Features

- **Btrfs root rollback** — every boot resets `/` to a clean golden snapshot. Malware, cruft, accidental changes: gone. Only `/persist` survives.
- **Impermanence** — explicit bind-mount persistence for SSH keys, machine-id, logs, and per-user dirs (`Desktop`, `Documents`, `.ssh`, `.gnupg`, etc.)
- **KDE Plasma 6** — clean stock desktop, no window managers
- **NVIDIA Prime** — Intel iGPU + RTX 2050 with `nvidia-offload` for the laptop
- **Nixvim** — preconfigured with clangd (C++), pyright/ruff (Python), jdtls (Java), and frontend LSPs
- **Stylix** — auto-themed SDDM, Kitty, GTK, and cursor from your wallpaper
- **CLI tools** — eza, bat, fzf, ripgrep, fd, btop, yazi, tealdeer, glow, ncdu, jq

## Installation

### 1. Set your password

```bash
echo '"your_actual_password"' > secrets/aaronmfs_password.nix
```

### 2. Partition (from NixOS live USB)

```bash
# /dev/nvme0n1p1 -> /boot  vfat  1G (label: ESP)
# /dev/nvme0n1p2 -> btrfs      rest (label: nixos)
# /dev/nvme0n1p3 -> swap       8G  (label: swap)

mkfs.vfat -n ESP /dev/nvme0n1p1
mkfs.btrfs -L nixos /dev/nvme0n1p2
mkswap -L swap /dev/nvme0n1p3
```

### 3. Create btrfs subvolumes & mount

```bash
mount /dev/disk/by-label/nixos /mnt
btrfs subvolume create /mnt/@_blank    # golden image (set once)
btrfs subvolume create /mnt/@nix       # nix store (persistent)
btrfs subvolume create /mnt/@persist   # persisted data
btrfs subvolume snapshot /mnt/@_blank /mnt/@
umount /mnt

mount -o subvol=@,compress=zstd,noatime /dev/disk/by-label/nixos /mnt
mkdir -p /mnt/{nix,persist,boot}
mount -o subvol=@nix,compress=zstd,noatime /dev/disk/by-label/nixos /mnt/nix
mount -o subvol=@persist,compress=zstd,noatime /dev/disk/by-label/nixos /mnt/persist
mount /dev/disk/by-label/ESP /mnt/boot
swapon /dev/disk/by-label/swap
```

### 4. Generate hardware config

```bash
nixos-generate-config --root /mnt
cp /mnt/etc/nixos/hardware-configuration.nix hosts/msi-laptop/hardware.nix
```

### 5. Verify PCI bus IDs

```bash
lspci | grep -E "VGA|3D"
# Expected:
#   00:02.0 VGA ... Intel Corporation ...
#   01:00.0 3D ... NVIDIA Corporation ...
# Update intelID/nvidiaID in hosts/msi-laptop/variables.nix if different
# Format: PCI:bus:device:function  (e.g. "PCI:0:2:0" for 00:02.0)
```

### 6. Install

```bash
sudo nixos-install --flake /path/to/my-config#msi-laptop
```

Note: Since the config path is outside the nix store (not in `/etc/nixos`), you may need `--impure` or to copy the flake to `/etc/nixos` first.

## How root rollback works

1. `@_blank` is the golden subvolume — a clean snapshot taken right after first install
2. On every boot, `boot.initrd.postDeviceCommands` runs:
   - Delete current `@`
   - Snapshot `@_blank` -> `@`
   - Mount new `@` as `/`
3. Only `@persist` survives (SSH keys, machine-id, /var/log, plus home dirs listed in `home/persistence.nix`)

To update the golden image after system changes:

```bash
sudo mount /dev/disk/by-label/nixos /mnt
sudo btrfs subvolume delete /mnt/@_blank
sudo btrfs subvolume snapshot /mnt/@ /mnt/@_blank
sudo umount /mnt
```

## Adding another host (e.g. desktop)

1. `cp -r hosts/msi-laptop hosts/desktop` and edit `variables.nix`
2. Create the matching profile or reuse `profiles/amd/`
3. Add the host to `nixosConfigurations` in `flake.nix`

### 7. (Optional) Set root password

To set a root password declaratively, generate a hash and save it:

```bash
mkpasswd -m sha-512
# Enter your desired root password when prompted
# Copy the output hash
```

Then create `secrets/root_hashed_password`:

```bash
echo 'your-hashed-password-here' > secrets/root_hashed_password
```

And add this to `modules/core/user.nix` inside `users.users`:

```nix
root.hashedPasswordFile = toString ./secrets/root_hashed_password;
```

If you skip this, root has no password set (you can still `sudo` as `aaronmfs`).

