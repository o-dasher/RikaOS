# RikaOS

Personal NixOS and Home Manager configurations for my desktop and laptop, managed with Nix Flakes and Lix.

## Overview

- **Modules**: System and user configurations split into reusable `features` and `profiles` across `modules/nixos` and `modules/home`.
- **Nix implementation**: Evaluated using [Lix](https://lix.systems).
- **Desktop**: [Umbriel](https://noctalia.dev) configured with TOML (`dotfiles/umbriel/config.toml`).
- **Terminal & Shell**: [Ghostty](https://ghostty.org/) with [Fish](https://fishshell.com/) and [Starship](https://starship.rs/).
- **Editor**: Neovim managed via [`mnw`](https://github.com/Gerg-L/mnw) with Lua config in `dotfiles/nvim/` (and a standalone subflake in `flakes/neovim`).
- **Theming**: System-wide theming handled by [Stylix](https://github.com/nix-community/stylix).

## Hosts

| Host | Type | Users | Notes |
|---|---|---|---|
| `hinamizawa` | Desktop | `rika`, `satoko` | AMD GPU, Limine Secure Boot + LUKS/TPM2, Btrfs, Steam, Epic Games Launcher, CachyOS EAC (`Fortnite`). |
| `gensokyo` | Laptop | `thiago` | Power management via TLP, Tailscale, automounted `/mnt/data`, Umbriel. |

## Usage & Testing

### First Build (with Binary Caches)

When bootstrapping or testing against these configurations, pass the substituters and keys explicitly to avoid building from source:

```bash
nix build .#nixosConfigurations.hostname.config.system.build.toplevel \
  --option extra-substituters "https://cache.nixos.org https://nix-community.cachix.org https://hercules-ci.cachix.org https://cache.numtide.com https://cache.lantian.pub/lantian" \
  --option extra-trusted-public-keys "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY= nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs= hercules-ci.cachix.org-1:ZZeDl9Va+xe9j+KqdzoBZMFJHVQ42Uu/c/1/KMC5Lw0= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
```
*Replace `hostname` with `hinamizawa` or `gensokyo`.*

### Building Configurations

**Build a system toplevel:**
```bash
nix build .#nixosConfigurations.hostname.config.system.build.toplevel
```

**Build Home Manager activation package:**
```bash
nix build .#homeConfigurations."username@hostname".activationPackage
```
*Available user configurations: `rika@hinamizawa`, `satoko@hinamizawa`, `thiago@gensokyo`.*

### Easy Anti-Cheat (Fortnite) Setup on a New Machine

Hosts with `features.boot.eac.enable = true` (such as `hinamizawa`) use [`xddxdd/nix-cachyos-kernel`](https://github.com/xddxdd/nix-cachyos-kernel/blob/release/docs/eac.md) (`nixosModules.cachyos-eac` inside `specialisation.eac` and `nixosModules.epic-eac`) to deploy CachyOS's pre-signed `linux-cachyos-eac` kernel and `systemd-boot` alongside Limine.

**Prerequisites in UEFI:** Secure Boot enabled (with your existing `sbctl` + Microsoft keys plus the official CachyOS EAC CA added to UEFI `db` per the [CachyOS Secure Boot guide](https://wiki.cachyos.org/configuration/easy_anti_cheat/#if-you-already-use-secure-boot); keep your LUKS passphrase / Windows BitLocker recovery key handy), TPM 2.0 (AMD fTPM / Intel PTT), and IOMMU (AMD-Vi / Intel VT-d).

1. **Install the boot entries** (runs Limine and deploys `/boot/EFI/cachyos-eac/` + `/boot/loader/entries/cachyos-eac.conf` on both `switch` and `boot`):
   ```bash
   sudo nixos-rebuild switch --flake .#hinamizawa
   ```
   *(When currently booted into EAC, use `nixos-rebuild boot` instead of `switch`.)*
2. **Register the `CachyOS EAC` UEFI boot entry once** (if not already present in `efibootmgr`):
   ```bash
   sudo nix run nixpkgs#efibootmgr -- --create-only --disk /dev/<esp-disk> --part <esp-part> --label "CachyOS EAC" --loader '\EFI\cachyos-eac\systemd-bootx64.efi'
   ```
   *(For Limine's `efi_boot_entry`, append the `CachyOS EAC` boot number to the end of `BootOrder` with `sudo nix run nixpkgs#efibootmgr -- -o <current-order>,<eac-id>`.)*
3. **Boot into EAC and launch:**
   - Pick **Fortnite (CachyOS EAC)** in Limine.
   - Launch `epic-games-launcher` and approve Epic's EAC installation prompt. Check service status with `systemctl status easyanticheat_eos.socket`.

## Development & Tooling

- **Dev Shell**: Enter an environment with language servers, formatters, linters, and pre-commit hooks:
  ```bash
  nix develop
  ```
  *Includes `nixfmt`, `stylua`, `biome`, `deadnix`, `statix`, `marksman`, `nixd`, `lua-language-server`, and `vscode-json-languageserver`.*

- **Evaluation check**:
  ```bash
  nix flake check --no-build
  ```

- **Standalone Neovim**:
  ```bash
  nix run ./flakes/neovim#dev
  ```

## Repository Structure

| Path | Description |
|---|---|
| `flake.nix` | Flake entry point defining inputs, outputs, Lix packages, NixOS systems, and Colmena. |
| `hosts/` | Machine-specific configurations (`hinamizawa`, `gensokyo`) and user entries. |
| `modules/nixos/` | Reusable NixOS system modules (`features/` and `profiles/`). |
| `modules/home/` | Reusable Home Manager modules (`features/` and `profiles/`). |
| `modules/lib/` | Shared utility library (`theme.nix`, `utils.nix`). |
| `dotfiles/` | Configuration files (Umbriel setup, Neovim, IdeaVim, Zed). |
| `flakes/neovim/` | Standalone `mnw` Neovim wrapper package and devMode flake. |
| `assets/` | Wallpapers, OpenRGB profiles, QMK layouts, and ASCII artwork. |
| `AGENTS.md` | Guide and development instructions for AI agents and contributors. |
