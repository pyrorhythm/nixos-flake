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

## Optional Sota Connect client

The default host needs no Sota checkout. Until the separate flake is
published, check it out at `flakes/sota-connect` (ignored, not a submodule).
Use a clean checkout at a trusted commit: the override evaluates local Nix
code. These commands do not launch the client or activate a system:

```sh
nix flake check ./flakes/sota-connect --no-update-lock-file
make home-build SOTA=1
make build SOTA=1
```

`make switch SOTA=1` installs `sotavpn` in the user profile and enables
`sota-connect.service` at boot. The privileged helper can start during the
switch. Only `pyro` is added to the group that can control the tunnel and
read its configuration. Log out of the desktop and back in after activation.
This does not configure VPN auto-connect. Do not connect alongside another
VPN without a routing and recovery plan.

Repeat the flag on future switches. To remove the integration, disconnect
Sota first, stop the helper and run `make switch` without the flag. This
does not erase `/var/lib/sota-connect` or remove unmanaged files in `/usr`.

After publication, replace `inputs.sota-connect.url` with the published
flake URL at a reviewed commit, update just that lock entry and remove
the empty `inputs/without-sota` fallback. Never commit a local checkout URL.
