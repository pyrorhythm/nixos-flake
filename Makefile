# Before the first switch: nix shell nixpkgs#gnumake -c make help
HOST := aurora
HOST_FLAGS := --no-update-lock-file --override-input machine path:/etc/nixos/machine.nix
ifeq ($(SOTA),1)
HOST_FLAGS += --override-input sota-connect ./flakes/sota-connect
endif

.PHONY: help check build diff home-build generations test-switch boot switch rollback

help:
	@printf '%s\n' \
	  'make check        Run flake checks' \
	  'make build        Build NixOS and Home Manager without activating' \
	  'make diff         Build and compare with the running system' \
	  'make home-build   Build only your Home Manager generation' \
	  'make generations  List NixOS generations' \
	  'SOTA=1            Include the Sota GUI and auto-start its system helper' \
	  '' \
	  'make test-switch  Activate now without changing the boot default' \
	  'make boot         Set the next boot default without activating now' \
	  'make switch       Activate NixOS and Home Manager and set the boot default' \
	  'make rollback     Switch to the previous system generation'

check:
	nix flake check --no-update-lock-file

build diff:
	nixos-rebuild build --flake .#$(HOST) $(HOST_FLAGS) --no-link $(if $(filter diff,$@),--diff)

home-build:
	nix build --no-link --print-out-paths $(HOST_FLAGS) \
	  .#nixosConfigurations.$(HOST).config.home-manager.users.$(USER).home.activationPackage

generations:
	nixos-rebuild list-generations

test-switch:
	nixos-rebuild test --flake .#$(HOST) $(HOST_FLAGS) --sudo

boot switch:
	nixos-rebuild $@ --flake .#$(HOST) $(HOST_FLAGS) --sudo

rollback:
	nixos-rebuild switch --rollback --no-reexec --sudo
