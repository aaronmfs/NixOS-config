# Waydroid (Android container)

Running Android apps — PUBG Mobile, banking apps, game hacking research — in an
LXC container on this NixOS laptop, with an eye on Play Integrity and
anti-emulator detection.

> **Status (2026-08-06):**
> - ✅ **Implemented:** docs only. The `modules/core/waydroid.nix` module is
>   planned but not yet wired — wait for permission before enabling.
> - ❌ **Skipped for now:** NVIDIA GPU (documented in [NVIDIA section](#nvidia-not-implemented)),
>   kernel-level research (moved to `docs/todos.md`).

---

## 1. How it works

Waydroid is **not** a virtual machine. It is an LXC container running an Android
userspace (LineageOS-based image) **on the host kernel**.

| Layer | What runs it |
|---|---|
| Kernel | Your NixOS kernel (`linuxPackages_latest`) — Android has **no kernel of its own** |
| IPC | `binder` via `/dev/binder` (`ANDROID_BINDER_IPC` + binderfs) |
| GPU | Host DRM nodes bind-mounted into the container (`/dev/dri`); Android userspace Mesa renders on the **Intel iGPU** |
| Display | Requires a Wayland compositor (KDE Plasma/KWin on this box) |
| Net | `waydroid0` interface, nftables-friendly |

Because it shares your kernel, everything that runs inside Waydroid runs on the
same kernel you boot. This is a double-edged sword:

- **Good:** near-native graphics, no emulator overhead, Android apps run fast.
- **Bad:** a crash or kernel bug inside Android can take down the **host**, and
  anything the host kernel exposes (loaded modules, `/proc`, boot params) is
  visible to Android. This is why kernel-level hacking belongs in a **VM**, not
  here (see `docs/todos.md`).

### The two services

```
sudo systemctl start waydroid-container   # boots the LXC container (dbus-activated)
waydroid session start                    # per-user Wayland session
```

---

## 2. What to do (setup, Intel iGPU path)

This is the plan for `modules/core/waydroid.nix`. Nothing is live yet.

### 2.1 Module config (planned)

New `modules/core/waydroid.nix`, imported by `modules/core/default.nix`:

```nix
{ inputs, pkgs, ... }: {
  virtualisation.waydroid.enable = true;
  virtualisation.waydroid.package = pkgs.waydroid-nftables; # nftables firewall
  # virtualisation.lxc.enable = true;  # pulled in by the module

  boot.kernelModules = [ "udmabuf" ]; # not needed on Intel path, needed for NVIDIA

  # Feature persistence lives with the feature (AGENTS.md).
  environment.persistence."/persist".directories = [
    "/var/lib/waydroid"   # Android system + app data
    "/var/lib/misc"       # dnsmasq leases for waydroid0
  ];

  # 8 GB RAM guardrails — keep KWin alive while a game runs.
  zramSwap.enable = true;
  boot.kernel.sysctl."vm.swappiness" = 10;
  systemd.waydroid-container.serviceConfig = {
    MemoryAccounting = true;
    MemoryMax = "7G";
  };

  environment.systemPackages = [ pkgs.wl-clipboard ]; # clipboard sharing
}
```

### 2.2 First boot

```bash
sudo nixos-rebuild switch --flake .#msi-laptop
sudo waydroid init -s GAPPS        # fetch LineageOS + Google apps
sudo systemctl start waydroid-container
waydroid session start             # or: waydroid show-full-ui
```

### 2.3 Root + hiding stack (the important part)

The goal: banking apps and PUBG see a **certified Pixel device with no root**,
while you keep root for research.

```bash
# 1. Magisk inside the Android image (user-space root, no custom kernel)
cd ~
git clone https://github.com/casualsnek/waydroid_script
cd waydroid_script
python3 -m venv venv && venv/bin/pip install -r requirements.txt
nix-shell -p lzip --run "sudo venv/bin/python3 main.py install magisk"

# 2. ARM translation (Intel CPU -> libhoudini) so ARM-only APKs run
nix-shell -p lzip --run "sudo venv/bin/python3 main.py install libhoudini"

sudo systemctl restart waydroid-container
```

Inside Android (Magisk app):
1. Enable **Zygisk**.
2. Install modules:
   - **Play Integrity Fix** — `KOWX712` fork, `v4.7-inject-s`. Spoofs a certified
     fingerprint → passes BASIC + DEVICE integrity.
   - **Shamiko** — fully unmounts root from DenyList apps.
   - **HideMyAppList** — hides Magisk + modules from the DenyList apps.
   - *Optional:* **Tricky Store** — only if a specific bank demands
     hardware-attestation spoofing.
3. **Configure DenyList** for every target app **plus**:
   - `com.google.android.gms`
   - `com.android.vending`
   - `com.google.android.gsf`
4. Reboot the container, clear Play Services data (`Settings → Apps → Google
   Play services → Storage → Clear`), reopen target apps.

### 2.4 GPU string masking (why anti-cheat still knows)

Even with root hidden, the renderer string is a giveaway. Stock Waydroid reports
the host GL, so inside Android `GLES` reads `Mesa Intel(R) ...` — no real phone
reports that. Mask it per-app with a Mesa `drirc` override that claims a mobile
GPU:

```bash
sudo waydroid shell mkdir -p /data/vendor/drirc.d
# push a 00-mesa-defaults.conf containing, per app:
#
#   <application name="PUBG" executable="com.tencent.ig">
#     <option name="force_gl_renderer" value="Adreno (TM) 630"/>
#     <option name="force_gl_vendor" value="Qualcomm"/>
#   </application>
```

Masking only helps if the rest of the device fingerprint is coherent — a fake
Adreno backed by 8 GB RAM and 8 x86_64 threads still looks wrong to a strict
detector. Manage expectations (see [Pros & cons](#5-pros--cons)).

---

## 3. What gets detected (the threat model)

| Vector | What anti-cheat/banks check | Our counter |
|---|---|---|
| Play Integrity | BASIC / DEVICE / STRONG verdicts | PIF fingerprint spoof → DEVICE ✅; STRONG ❌ impossible |
| Uncertified device | `ro.build.fingerprint` is LineageOS/generic | PIF injects a certified Pixel fingerprint |
| Root presence | `su`, `/data/adb`, Magisk app, module mounts | Zygisk + Shamiko + HideMyAppList |
| Emulator props | `ro.kernel.qemu=1`, `generic`, `ro.hardware.egl=mesa` | Clear props; only set what a real device has |
| GPU string | `Mesa Intel ...` | Mesa `drirc` `force_gl_renderer/vendor` |
| ARM-translation tells | `libhoudini` dirs, `ro.dalvik.vm.isa.arm64` | Hard to fully hide; accept it |
| Hardware attestation | Key attestation / keybox | Not present in a container — no fix |

**The hard ceiling:** `MEETS_STRONG_INTEGRITY` requires hardware-backed
attestation from real silicon. An LXC container on a laptop has none. Apps that
*pin* to Strong (some crypto wallets, Google Wallet tap-to-pay) will never work
here. Banking apps that only require BASIC/DEVICE can work with maintenance.

---

## 4. 144 Hz

- **Intel path:** Android renders at the refresh rate of your Wayland output.
  Set KDE Plasma → Display to 144 Hz first; SurfaceFlinger follows the
  compositor. Nothing extra to configure in Waydroid.
- **NVIDIA path (skipped):** the renderer adds a ~333 Hz SurfaceFlinger ceiling
  that needs `waydroid-nvidia-setup --refresh 144` to lift. Only relevant once
  the NVIDIA track is un-skipped.
- **Verify:**
  ```bash
  echo "dumpsys SurfaceFlinger" | sudo waydroid shell | grep -i refresh
  ```

---

## 5. Pros & cons

| Pros | Cons |
|---|---|
| No VM overhead, shares host kernel | Shares host kernel — a guest crash can take the host down |
| Near-native GPU (Intel) | NVIDIA unsupported without a hack (see below) |
| Magisk + PIF is a proven 2026 hiding stack | Play Integrity is an arms race — **monthly PIF updates** or apps break |
| Data persists via `/persist` | 8 GB RAM is tight; need zram + cgroup limits |
| Works on Wayland/KDE out of the box | x86-only APKs by default; ARM apps need translation (slow, leaky) |
| Root stays usable for research | Heavy anti-cheat (PUBG's Tencent) may still catch the container |
| | MEETS_STRONG_INTEGRITY permanently unreachable |
| | Waydroid needs `nvidia-open` flip to touch the dGPU — currently skipped |

---

## 6. NVIDIA (not implemented — documented only)

`yigexuanmu/waydroid-nvidia-nix` is a NixOS packaging of `Shiro836/waydroid-nvidia`:
it proxies Android Vulkan (Mesa **Venus** wire protocol) over a unix socket to a
host `virglrenderer` that replays on the real NVIDIA driver. That's the only way
to game with the RTX 2050 from Android.

Requirements (none of this is wired yet):
- `hardware.nvidia.open = true` in `modules/drivers/nvidia-drivers.nix`
  (currently `false`). RTX 2050 = Ampere, fully supported by `nvidia-open`.
- Driver ≥ **610.x** (pin it).
- `nvidia-drm.modeset=1` (already implied by `modesetting.enable`).
- `udmabuf` kernel module.
- Flake input `waydroid-nvidia-nix` + `services.waydroid-nvidia.enable = true`.

Setup, once un-skipped:

```nix
inputs.waydroid-nvidia-nix.url = "github:yigexuanmu/waydroid-nvidia-nix";
# imports += [ inputs.waydroid-nvidia-nix.nixosModules.waydroid-nvidia ];
# services.waydroid-nvidia = { enable = true; refreshRate = 144; };
```

```bash
sudo waydroid init
sudo waydroid-nvidia-setup --refresh 144
```

**The catch on this laptop (why it's skipped):** this is PRIME offload — the
**Intel iGPU drives KWin/displays**, the NVIDIA GPU has no monitor. Waydroid
would render NVIDIA-native dmabufs that an Intel-composited KWin may fail to
import (`zwp_linux_buffer_params_v1 error 7`, see waydroid#2018). The stable
default stays **Intel iGPU rendering**; NVIDIA is an experiment with a real risk
of black-screen/import failures on an Optimus laptop.

---

## 7. Game hacking (research tooling — to-dos)

Container Android is fine for **app-level** tooling; kernel work is not (see
`docs/todos.md`). Research stack for authorized testing on your own accounts:

- **LSPosed** (Xposed for Magisk) — hooking framework for apps.
- **Frida** — `frida-server` (android-x86_64) inside the container, `frida-tools`
  on the host; dynamic instrumentation / memory inspection.
- **Memory editors** — run inside Android under Frida/GDB-style attach; don't
  ship game-cheat binaries on the host.
- **Anti-cheat warning:** PUBG's Tencent anti-cheat actively hunts hooks, Frida
  servers, and translation layers. Use throwaway accounts, expect bans, never
  mix research tooling with your banking apps in the same container profile.

Concrete build-out is tracked in `docs/todos.md` → "Game hacking tooling on
Waydroid".

---

## 8. Verification checklist

```bash
# Root hidden & renderer
echo "dumpsys SurfaceFlinger" | sudo waydroid shell | grep GLES
echo "getprop ro.build.fingerprint" | sudo waydroid shell
echo "getprop ro.hardware.egl" | sudo waydroid shell
echo "which su; ls /data/adb" | sudo waydroid shell   # hidden for DenyList apps

# Play Integrity
#   Install "Play Integrity API Checker" in Android.
#   Expected: BASIC ✅ DEVICE ✅ STRONG ❌

# Per-app test, in order:
#   1. install bank app, sign in, small transaction
#   2. PUBG Mobile: sign in + one match (barely playable via translation)
#   3. add failing package to DenyList, clear its data, retry
```

**Monthly maintenance (non-negotiable):** Google rotates Play Integrity logic
every 4–6 weeks. When apps start failing, update **Play Integrity Fix** to the
latest release, clear Play Services data, retry. A stale PIF is the #1 cause of
"it worked for three weeks then stopped."

---

## See also

- `docs/todos.md` — game hacking tooling + kernel-level research VM (QEMU/KVM).
- `modules/core/impermanence.nix` — system-level persistence (Waydroid's data
  lives in its own module).
- Upstream: <https://docs.waydro.id>, <https://kernelsu.org>,
  `waydroid_script` (casualsnek).
