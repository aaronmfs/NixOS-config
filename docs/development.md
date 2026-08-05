# Per-Project Dev Environments (devShells + direnv)

A living guide to how Python, Java/Android, C++ and friends should live — not
as global installs, but per project. Each project declares its own toolchain,
and it appears in your shell only when you enter the project directory. Zero
global bloat, exact versions, fully reproducible.

---

## 1. Why Way 3

The alternative is dumping every language toolchain into the global profile,
where all of it is always present, always one global version, and never pinned
to what a project actually needs.

- **Per-project version pinning** — python 3.12 here, 3.11 there, no collisions.
- **Zero global bloat** — `clangd`, `pyright`, `jdtls`, compilers and SDKs only
  exist where they're used.
- **Reproducible** — a fresh checkout + `nix develop` gives you the exact
  toolchain the project was written against.
- **Most Nix-native** — `nix develop` / direnv are the intended way to get
  ephemeral, declarative dev environments.

## 2. How it works

- A project ships a flake with a `devShells.<system>.default` target built from
  `pkgs.mkShell { packages = [ ... ]; }`.
- A `.envrc` in the project root says `use flake`, and `direnv` drops you into
  that shell whenever you `cd` in (and back out when you leave).
- No direnv? `nix develop` does the same thing, just manually per terminal.

### The `.envrc`

```bash
use flake
```

### A project flake (Python example)

```nix
{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  outputs = { nixpkgs, ... }: {
    devShells.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.mkShell {
      packages = with nixpkgs.legacyPackages.x86_64-linux; [
        python312
        poetry
        ruff
        pyright
      ];
    };
  };
}
```

### A project flake (C++ example)

```nix
{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  outputs = { nixpkgs, ... }: {
    devShells.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.mkShell {
      packages = with nixpkgs.legacyPackages.x86_64-linux; [
        clang
        clang-tools
        cmake
        gdb
        pkg-config
      ];
    };
  };
}
```

## 3. Config wiring (how-to, not yet applied)

This is what moves this repo to Way 3. Nothing here is live yet.

1. **Add `modules/home/dev.nix`:**

   ```nix
   { ... }: {
     programs.direnv = {
       enable = true;
       nix-direnv.enable = true;
       enableBashIntegration = true;
     };

     home.persistence."/persist".directories = [".local/share/direnv"];
   }
   ```

2. **Wire it into `modules/home/default.nix`** imports: `./dev.nix`.

3. **Trim language LSPs/formatters from `modules/home/editors/nixvim.nix`**
   once they're supplied per project instead:
   - servers: `clangd`, `pyright`, `ruff`, `jdtls`
   - formatters: `clang-format`, `google-java-format`
   - `extraPackages`: `google-java-format`

## 4. Android

The Android SDK is notoriously awkward in Nix. Keep the pragmatic route:
Android Studio installs and manages its own SDK in `~/Android`, outside Nix.

Persist these so it survives the btrfs rollback:

```
~/Android
~/.android
~/.local/share/Google
```

## 5. Gotchas

- First time in a project: `direnv allow` — direnv refuses to run an
  unauthorized `.envrc`.
- `nix develop` is the no-direnv fallback, but the environment won't follow you
  out of that directory.
- `nix-direnv` garbage-collects old store paths aggressively; the first load in
  a while may rebuild the devShell.
- LSPs in nixvim won't find `clangd`/`pyright`/`jdtls` unless you're inside a
  devShell that provides them.
