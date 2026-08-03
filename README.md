# my-config

Minimal, flake-based NixOS configuration.

- **Btrfs root rollback + impermanence** — `/` resets to a clean snapshot every
  boot; only `/persist` survives
- **KDE Plasma 6** (minimal — stock apps excluded intentionally)
- **NVIDIA Prime** — Intel iGPU + RTX 2050 offload (laptop)
- **Stylix** theming from wallpaper
- **Nixvim** editor + Home Manager shell tooling

## Usage

```bash
sudo nixos-rebuild switch --flake .#msi-laptop
```

## Structure

```
flake.nix                  # Entry point + inputs
hosts/msi-laptop/          # Host-specific config
  variables.nix            # Per-machine values
  hardware.nix             # Generated hardware config
  host-packages.nix        # Laptop packages & power services
  msi-ec.nix               # MSI EC fan/power tricks + msi-game script
profiles/nvidia-laptop/    # GPU profile selector
modules/
  core/                    # NixOS system modules
  drivers/                 # GPU drivers
  home/                    # Home-manager modules
docs/                      # Maintenance notes
wallpapers/                # Stylix wallpapers
secrets/                   # GITIGNORED password hashes
```

## First-time setup

Password hashes must exist before building (files are gitignored):

```bash
mkpasswd -m sha-512            # run twice
echo '<hash>' > secrets/aaronmfs_hashed_password
echo '<hash>' > secrets/root_hashed_password
```

## Docs

| File | Purpose |
|---|---|
| [docs/known-issues.md](docs/known-issues.md) | Known warnings/quirks |
| [docs/security.md](docs/security.md) | Threat model & security posture |
| [docs/todos.md](docs/todos.md) | Maintenance to-dos |
