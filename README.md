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

## Vesper authentication prompts

This host uses the [Vesper binary release](https://github.com/pyrorhythm/vesper/releases/tag/v0.1.0),
not a source submodule. The locked `vesper-nix.tar.gz` selects a checked
ARM64 package without compiling Rust. To update, change the versioned URL,
run `nix flake lock` and review the new hash, modules and package before use.

`vesper settings` opens the desktop app. The passive sudo banner is only for
`pyro`; `!pam_silent` also permits other PAM messages for this account. Check
the request in the terminal before touching the reader. PAM still handles
fingerprints and password fallback. No enrollment or key loading is automatic.

The GnuPG and OpenSSH prompts are system-wide defaults for separate user
agents. GnuPG selects curses if Wayland layer-shell is unavailable before
the request. SSH keeps its normal terminal behavior; only askpass requests
use Vesper. A fingerprint is not a substitute for a key passphrase.

Keep an independent admin session available for the first switch. Plan for
SSH agent restarts to forget loaded keys and a fresh graphical login to pick
up the environment. Check `vesper status` and the user service:

```sh
systemctl --user is-active vesper-sudo-notices.service
```

To undo the integration, restore the previous generation as described above;
stopping the listener alone only hides banners.

## Apple media keys and Waybar

Use the icons on the top row: F1/F2 adjust the panel (minimum 1%), F6 toggles
Mako's Do Not Disturb, F7–F9 control MPRIS playback and F10–F12 mute or
adjust the default output. Holding a level key repeats it; toggles fire once.
The keys work even when Waybar is stopped.

Hover over the sun or speaker to reveal a slider, scroll either icon to step,
or click the speaker or moon to toggle mute or focus. The pill beside the
workspaces shows the playing or paused track, including browser video when
exposed via MPRIS. Click for play/pause, middle-click for previous, right-click
for next. Level and focus changes briefly replace the track in place.

## Working on embedded flakes

Normal builds use published inputs pinned in `flake.nix` and `flake.lock`.
A plain clone is enough. The Git submodules under `flakes/` are for browsing
and development. To test changes to [Sota Connect](https://github.com/pyrorhythm/sota-connect-flake):

```sh
make list-flakes
git submodule update --init -- flakes/sota-connect
# Create a branch inside the submodule before committing changes.
make check FROM_SOURCE=sota-connect
make build FROM_SOURCE=sota-connect
```

`FROM_SOURCE` accepts a quoted, space-separated list of input names. It
applies to checks, builds, diffs and switches. Only the selected inputs use
local code; the lock file is not rewritten. Use trusted checkouts and `git add`
new files inside the submodule so Nix sees them. Omit the option to return
to the published versions without discarding local edits.

For each new embedded source flake, use `git submodule add <public-url> flakes/<input-name>`
and declare the matching root input. Use letters, digits, `_` and `-` for
names. Publish child commits first, then update the parent gitlink and input
revision together, run `nix flake lock` and review the lock diff.

## Sota Connect

`make switch` installs `sotavpn` in the user profile and enables
`sota-connect.service` at boot. The privileged helper can start during the
switch. Only `pyro` is added to the group that can control the tunnel and
read its configuration. Log out of the desktop and back in after activation.
This does not configure VPN auto-connect. Do not connect alongside another
VPN without a routing and recovery plan.

Before rolling back to a generation without the helper, disconnect Sota
and stop `sota-connect.service`. Rollback does not erase `/var/lib/sota-connect`
or remove unmanaged files in `/usr`.
