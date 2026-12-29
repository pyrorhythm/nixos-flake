# NixOS workstation

An Apple Silicon workstation configuration for NixOS, built on Aurora
Silicon with Hyprland. `hosts/` assembles the machine, `modules/` configures
NixOS, and `home-manager/` owns personal tools and desktop settings. A single
NixOS build includes Home Manager; no separate user switch is needed.

The default `aurora` profile is for checks only. It cannot switch the live
system. On an installed Mac, supply just the Aurora installer module to
preserve its filesystem identities. Do not pass the entire `/etc/nixos`
directory or a private `owner.nix`.

```sh
nix flake check --no-update-lock-file
nix build --no-link --no-update-lock-file \
  .#nixosConfigurations.aurora.config.system.build.toplevel
nix build --no-link --no-update-lock-file \
  --override-input machine path:/etc/nixos/machine.nix \
  .#nixosConfigurations.aurora.config.system.build.toplevel
```

These commands do not activate the build. Keep the installer configuration,
working generation and existing user profile until a fresh login is verified.
Before activation, close Pi and privately back up `~/.pi/agent/settings.json`.
Home Manager merges the npm sources into that writable file. Pi installs and
updates the extensions, so their versions are not pinned by `flake.lock`.

After a switch, `sudo nixos-rebuild switch --rollback` returns to the previous
generation. It can also be selected at boot. For a temporary test, switch
back using the saved original system path instead. Check home files separately:
restore `~/.config/hypr/hyprland.lua.pre-home-manager` if created and needed,
and restore the Pi backup if necessary. Rollback does not undo mutable merges.

Sota Connect is packaged independently. The host configuration must work
without a local checkout of that package.
