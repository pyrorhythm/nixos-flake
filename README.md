# NixOS workstation

An Apple Silicon workstation configuration for NixOS, built on Aurora
Silicon with Hyprland. The system flake owns host configuration and Home
Manager manages user preferences.

The default `aurora` profile is for checks only. It cannot switch the live
system. On an installed Mac, supply just the Aurora installer module to
preserve its filesystem identities. Do not pass the entire `/etc/nixos`
directory or a private `owner.nix`.

```sh
nix flake check --no-update-lock-file
nix build --no-link --override-input machine path:/etc/nixos/machine.nix \
  .#nixosConfigurations.aurora.config.system.build.toplevel
```

Keep the original installer configuration and a working generation until the
new configuration has been tested. To return to the preceding generation,
use `sudo nixos-rebuild switch --rollback` or select it at boot.

Sota Connect is packaged independently. The host configuration must work
without a local checkout of that package.
