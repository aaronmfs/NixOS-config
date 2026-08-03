# Threat Model & Security Posture

A living assessment of what this machine is defended against, what it protects,
and what to do about the gaps — written in plain language.

---

## 1. Threat Model

### Assets (what an attacker could gain)

| Asset | Where it lives | Persists across reboot? |
|---|---|---|
| SSH keys | `~/.ssh` | Yes (`modules/home/persistence.nix`) |
| Browser profiles / cookies / sessions | `~/.mozilla/firefox`, `~/.mullvad/mullvadbrowser` | Yes |
| Personal files | `~/Documents`, `~/Desktop`, `~/Downloads`, `~/Music`, `~/Pictures`, `~/Videos` | Yes |
| Game data + repack files | `~/Games`, `~/.local/share/Steam` | Yes |
| Torrent state | `~/.config/qBittorrent`, `~/.local/share/qBittorrent` | Yes |
| SSH host keys | `/etc/ssh` | Yes |
| Network config | `/etc/NetworkManager`, `/var/lib/NetworkManager` | Yes |
| Password hashes (user + root) | `secrets/` (world-readable, mode `0644`) | Yes (repo is persisted) |
| System state | `/var/log`, `/var/lib/systemd`, `/var/lib/nixos` | Yes |
| Everything else (OS, packages, `/home` non-persisted) | `/` (btrfs subvol `@`) | **No — wiped on every boot** |

### Adversaries (who we're defending against)

1. **Repacked game executables** (Steam + ProtonGE) — the highest-probability threat.
   Windows PE payloads run under Wine, but Wine is **not** a sandbox: the game
   runs as your user and sees your real filesystem.
2. **Physical theft / brief unattended access** — a stolen or borrowed laptop.
   No disk encryption means anyone with the drive can read everything.
3. **Web/malicious downloads** — drive-by downloads, AppImages, fake installers.
4. **Network attackers** — brute-force on SSH if the laptop is ever reachable
   from an untrusted network (café Wi-Fi, port forwarding, etc.).

### Assumptions

- `/` is rolled back to a blank snapshot on every boot (impermanence), so
  rootkits, systemd backdoors, and cron persistence cannot survive a reboot.
- `/nix/store` is immutable.
- Single local user (`aaronmfs`), who is in `wheel` and uses password sudo.

---

## 2. Current Posture

### What's working well

- **Root wipe on boot** — `boot.nix` initrd rolls `/` back to a blank snapshot;
  `boot.tmp.cleanOnBoot` clears `/tmp`. Persistent compromise is structurally
  prevented.
- **Declarative + immutable** — everything is a Nix expression; `/nix/store` is
  read-only; config is auditable and rebuildable.
- **`users.mutableUsers = false`** with hashed passwords for user and root.
- **`PermitRootLogin = no`** over SSH.
- **Firewall enabled** (NixOS default, never disabled).
- **Proton limitation** — Windows kernel-level payloads can't run directly on
  Linux, limiting the worst-case repack damage to user-level.

### Known gaps (severity-ranked)

| # | Gap | Severity |
|---|---|---|
| G1 | No disk encryption (LUKS) — `/persist` and swap are readable at rest | **High** |
| G2 | Untrusted game repacks run with full user privileges | **High** |
| G3 | SSH allows password auth on port 22 | Medium (low while behind NAT) |
| G4 | No AppArmor enforcement, default sysctls, kernel modules unlocked | Low-Medium |
| G5 | AppImages auto-execute via binfmt, unsandboxed | Low-Medium |
| G6 | `secrets/` password hashes world-readable; not gitignored | Low (rises if repo is ever shared) |

---

## 3. Gap-by-Gap Breakdown

### G1 — No disk encryption (LUKS)

**What:** `/persist` (SSH keys, browser profiles, documents, games) and the swap
partition are stored unencrypted. Anyone with the physical drive can read them
without your password.

**Why it matters for you:** the whole point of impermanence is that the machine
holds no secrets at rest — but `/persist` breaks that promise by holding your
actual secrets. A stolen laptop = full disclosure.

**Pros of LUKS:**

- Stolen/borrowed laptop → data unreadable without passphrase
- Blocks forensic reading of the drive
- Nearly free performance cost (AES-NI)
- Well-supported in NixOS (initrd, TPM/FIDO2 unlock)

**Cons of LUKS:**

- Passphrase at boot (fixable with TPM + PIN auto-unlock via
  `systemd-cryptenroll`)
- Requires a reinstall (or risky `cryptsetup reencrypt`) — back up first
- Forget the passphrase → data loss (keep a LUKS recovery key)
- TPM-only auto-unlock can be defeated by someone who steals and boots the
  machine — use TPM + PIN, or passphrase-only

**Quick partial win (no reinstall):** encrypt **swap alone** with a random key —
`swapDevices = [{ device = "..."; options = ["encrypt"]; }]`. Swap currently
leaks unencrypted memory. Cheap, reversible, do it today.

**Fix:** LUKS2 on the next reinstall, protecting `/persist` (and `/nix`).
Consider Secure Boot (lanzaboote) to protect the boot path too.

---

### G2 — Untrusted game repacks run with full user privileges

**What:** Repacks you download and play run under Proton/Wine as `aaronmfs`,
with read access to your entire real home directory — including `.ssh` keys and
browser cookies.

**What limits the damage (good):**

- You only persist `~/Games` and `~/.local/share/Steam` — the repack's footprint
  is contained to those dirs across reboots.
- Proton emulates Windows, so Windows-only kernel payloads won't run natively.
- Impermanence means any persistence attempt on `/` is wiped.

**What does NOT limit the damage (the catch):**

- **Wine is not a sandbox.** A repack trojan is a user-mode `.exe`; it can read
  `.ssh`, browser cookies, `~/Documents`, and prompt for your sudo password.
- The persistence footprint is small, but **data exfiltration during a session**
  is not blocked by anything.

**Fix:**

- *Short term:* run the riskiest repacks in a sandbox wrapper (bubblewrap) or an
  ephemeral VM.
- *Always:* don't keep SSH keys in the default `~/.ssh` if you're paranoid (use a
  YubiKey / touch-required agent), and keep LUKS so at-rest theft is covered.

---

### G3 — SSH password auth on port 22

**What:** `network.nix` allows `PasswordAuthentication = true` and
`KbdInteractiveAuthentication = true`, SSH listening on port 22.

**How bad:** Low while the laptop sits behind home NAT; **High** the moment it's
reachable from an untrusted network (café Wi-Fi, forwarded port, future remote
use). Passwords are brute-forceable.

**Fix (10 minutes):**

```nix
services.openssh = {
  enable = true;
  settings = {
    PermitRootLogin = "no";
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
    AllowUsers = [ "aaronmfs" ];
  };
};
```

Prefer key-based access only, or use a WireGuard/Tailscale mesh instead of
exposing port 22 publicly.

---

### G4 — No AppArmor / default sysctls / unlocked kernel modules

**How bad:** Low-Medium, and **not your priority**. Because `/` is wiped on
reboot, a rooted session can't persist a rootkit. These settings only matter
for defense-in-depth *during* a compromised session:

- `security.lockKernelModules` — stops in-session rootkit module loading
- AppArmor on the browser — stops a compromised browser from reading `.ssh`
- Hardening sysctls — raises the bar on memory/exploit tricks

**Fix (optional, cheap):**

```nix
security.lockKernelModules = true;
security.hideProcessInformation = true;
```

Add sysctls (`kernel.kptr_restrict=2`, `kernel.yama.ptrace_scope=2`,
`net.core.bpf_jit_harden=2`, ...) in `boot.kernel.sysctl`. Do this *after* G1
and the repack sandbox.

---

### G5 — AppImages auto-execute via binfmt

**What:** `boot.nix` registers an AppImage interpreter with the kernel
(binfmt_misc). Any file whose magic bytes look like an AppImage
(`\x7fELF....AI`) is handed to `appimage-run` and executed with your user
privileges the moment something runs it.

**Why it's a concern:** it's a convenience feature, **not** a security boundary.
It widens the set of "things that can execute on your system" to include
AppImage-shaped files — e.g., a downloaded repack masquerading as one.

**Fix:** either wrap the interpreter in a sandbox, or remove the binfmt
registration and run AppImages explicitly (`appimage-run ./file.AppImage`).

---

### G6 — Secrets handling (password hashes)

**What:** `secrets/aaronmfs_hashed_password` and `secrets/root_hashed_password`
are mode `0644` (world-readable) and stored in the repo directory.

**How bad:** Low today — no Git remote, single local user. **Rises** the moment
you push the repo to GitHub or share it: hashed passwords become public and
offline dictionary attacks become possible.

**Fix (before ever pushing):**

- `chmod 600` the files and add `secrets/` to `.gitignore`, **or**
- adopt `sops-nix` + `age` (encrypt secrets in-repo, decrypt at build time — no
  plaintext hashes on disk).

---

## 4. Remediation Roadmap

### Tier 1 — Quick wins (do today, ~30 min)

| Task | Effort | Impact | Status |
|---|---|---|---|
| SSH key-only auth + `AllowUsers` | 10 min | Kills brute-force | ⬜ |
| `chmod 600` + gitignore `secrets/` | 2 min | Stops accidental leak | ⬜ |
| Encrypted swap (`options = ["encrypt"]`) | 5 min | Stops memory leak at rest | ⬜ |
| Explicit firewall policy + DNS-over-TLS | 10 min | Tighter network edge | ⬜ |

### Tier 2 — Short term (~1–2 hrs)

| Task | Effort | Impact | Status |
|---|---|---|---|
| bubblewrap sandbox wrapper for AppImages / non-Steam repacks | 1–2 hrs | Contains the main malware vector | ⬜ |
| YubiKey / touch-required SSH agent | 1 hr | Protects keys from user-level theft | ⬜ |

### Tier 3 — Medium (next reinstall)

| Task | Effort | Impact | Status |
|---|---|---|---|
| LUKS2 full-disk encryption (+ TPM/PIN auto-unlock) | High | Protects `/persist` at rest — the #1 upgrade | ⬜ |
| Secure Boot via lanzaboote | Med | Protects the boot path | ⬜ |

### Tier 4 — Advanced / optional

| Task | Effort | Impact | Status |
|---|---|---|---|
| VM isolation for the riskiest repacks (QEMU snapshot rollback) | Med-High | Near-zero host risk | ⬜ |
| AppArmor enforce profiles (browser) | Med | Contains browser compromise | ⬜ |
| Kernel hardening sysctls + `lockKernelModules` | Low | Defense-in-depth | ⬜ |
| `sops-nix` + `age` for secrets | Med | No plaintext secrets in repo | ⬜ |

---

## 5. Config Reference

Security-relevant options and where they live:

| Concern | File / location |
|---|---|
| Root rollback + tmp cleanup | `modules/core/boot.nix:27-85` |
| AppImage binfmt auto-exec | `modules/core/boot.nix:88-95` |
| Impermanence system persistence | `modules/core/impermanence.nix` |
| User persistence (home) | `modules/home/persistence.nix` |
| Steam / ProtonGE / persistence | `modules/core/steam.nix` |
| Browser persistence | `modules/home/applications/browsers.nix` |
| qBittorrent persistence | `modules/home/applications/qbittorrent.nix` |
| SSH settings | `modules/core/network.nix:5-13` |
| Sudo rules (wheel, SETENV) | `modules/core/security.nix:2-12` |
| GnuPG agent + SSH support | `modules/core/security.nix:14-17` |
| Users / passwords / `mutableUsers` | `modules/core/user.nix` |
| Password hash files | `secrets/` (world-readable — see G6) |
| Disk layout (no LUKS) | `hosts/msi-laptop/hardware.nix` |
| Firewall / DNS | `modules/core/network.nix` (default firewall on) |

---

## 6. Glossary

| Term | Plain meaning |
|---|---|
| **LUKS** | Linux disk encryption. Makes a partition unreadable without a passphrase. |
| **TPM** | Hardware chip on the motherboard that can securely store an encryption key and unlock LUKS at boot without typing it. |
| **AppArmor** | Per-program security policy — e.g., "Firefox may only read X, not `.ssh`." |
| **binfmt_misc** | Kernel feature that auto-runs certain file types (like AppImages) via an interpreter, based on file content. |
| **bubblewrap (bwrap)** | Lightweight tool that creates a sandbox: hide most of your files, cut the network, etc., for one process. |
| **Sandbox** | Running a program in an isolated environment so it can't touch the rest of your system. |
| **sops-nix / age** | Tools to store *encrypted* secrets in a Git repo, decrypted only during the Nix build. |
| **sysctl** | Kernel runtime settings; some reduce exploit/attack surfaces. |
| **Impermanence** | NixOS pattern where `/` resets on every boot; only explicitly listed data survives. |
| **Wine / Proton** | Compatibility layers that run Windows `.exe` files on Linux. Useful, but not security sandboxes. |

---

*Last reviewed: 2026-08-02. This is a living document — update it whenever the
config changes.*
