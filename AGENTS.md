# AGENTS.md

## Repository Purpose

This is a NixOS system configuration repository using dendritic composition patterns with flake-parts and import-tree. It configures Wayland desktop environments for multiple hosts.

## Directory Structure

- `modules/` - Nix modules imported via import-tree
  - `apps/` - GUI applications (Steam, ghostty, etc.)
  - `drivers/` - Hardware drivers (NVIDIA GPU)
  - `hosts/` - Host configurations: `desktop/`, `laptop/`, `vm/`, `template/`
  - `profiles/` - Module presets combining system configs
  - `scripts/` - Custom shell scripts installed as packages
  - `shell/` - Terminal apps (zsh, git, lazygit, ssh)
  - `system/` - System services (audio, bluetooth, network)

## Module Import Pattern

Modules follow this structure in `flake.nix`:

```nix
flake.nixosModules.MODULE = { config, ... }: {
  home-manager.users.${config.my.username}.imports = [
    self.homeModules.MODULE
  ];
  # NixOS options
};

flake.homeModules.MODULE = { pkgs, lib, my, ... }: {
  # Home Manager options
};
```

## Machine-Specific Configuration

Each host in `modules/hosts/<hostname>/` has:
- `default.nix` - Module imports and profile selection
- `configuration.nix` - NixOS and Home Manager options with hardware setup
- `hardware.nix` - Copied from `/etc/nixos/hardware-configuration.nix`

## Home Manager Integration

Home Manager is automatically imported via:
```nix
home-manager.users.${config.my.username}.imports = [ self.homeModules.MODULE ]
```

This avoids differentiating between NixOS and Home Manager modules.

## Build and Validation

To rebuild after changes:
```bash
nix-rs
```

## Coding Conventions

- Modules export both NixOS and Home Manager options under `flake.nixosModules.*` and `flake.homeModules.*`
- The `flake.homeModules.*` are usually imported by a `flake.nixosModules.*` of
the same name.
- Use `writeScriptBin` for shell scripts in `modules/scripts/`
- External dependencies tracked in `flake.lock` alongside `nixpkgs-unstable`

## Important Constraints

1. Always rebuild using the `nix-rs` alias which handles host selection automatically
2. For disk encryption, include `modules/system/luks-fido2.nix`
3. Hardware configuration must be copied from `/etc/nixos/hardware-configuration.nix` before switching
4. Use `nixfmt-tree` formatter defined in `parts.nix`

## External Dependencies

- `nvf-config` for Neovim: https://github.com/jonwin1/nvf-config
- `jwmenu` custom application
- Own packages tracked as flake inputs
