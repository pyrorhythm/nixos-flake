# Before the first switch: nix shell nixpkgs#gnumake -c make help
HOST := aurora
# Each flakes/<name> submodule corresponds to a root flake input of that name.
FLAKES := $(notdir $(shell git config get --file .gitmodules --all --regexp \
  --value '^flakes/[A-Za-z0-9_-]+$$' '^submodule\..*\.path$$'))
FROM_SOURCE ?=
LOCAL_FLAKES := $(sort $(FROM_SOURCE))
UNKNOWN := $(filter-out $(FLAKES),$(LOCAL_FLAKES))
ifneq ($(UNKNOWN),)
$(error Unknown flake(s): $(UNKNOWN). Run make list-flakes)
endif

MISSING := $(foreach name,$(LOCAL_FLAKES),$(if $(wildcard flakes/$(name)/flake.nix),,flakes/$(name)))
ifneq ($(strip $(MISSING)),)
$(error Missing local flake(s). Run git submodule update --init -- $(strip $(MISSING)))
endif

FLAKE_FLAGS := --no-update-lock-file $(foreach name,$(LOCAL_FLAKES),--override-input $(name) ./flakes/$(name))
HOST_FLAGS := $(FLAKE_FLAGS) --override-input machine path:/etc/nixos/machine.nix

.PHONY: help list-flakes check build diff home-build generations test-switch boot switch rollback

help:
	@printf '%s\n' \
	  'make check        Run flake checks' \
	  'make build        Build NixOS and Home Manager without activating' \
	  'make diff         Build and compare with the running system' \
	  'make home-build   Build only your Home Manager generation' \
	  'make generations  List NixOS generations' \
	  'make list-flakes  List submodules available for local overrides' \
	  'FROM_SOURCE="..." Use local checkouts for space-separated input names' \
	  '' \
	  'make test-switch  Activate now without changing the boot default' \
	  'make boot         Set the next boot default without activating now' \
	  'make switch       Activate NixOS and Home Manager and set the boot default' \
	  'make rollback     Switch to the previous system generation'

list-flakes:
	@printf '%s\n' $(FLAKES)

check:
	nix flake check $(FLAKE_FLAGS)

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
