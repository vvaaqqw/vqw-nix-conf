# If you don't have flakes enabled globally, enter the dev shell first with:
# nix shell nixpkgs#git --extra-experimental-features nix-command --extra-experimental-features flakes -c nix develop --extra-experimental-features nix-command --extra-experimental-features flak
# set passwd
# wsl -d NixOS-WSL -u root
# passwd nixos
default:
	@just --list

boot:
	@nh os boot

check:
	@nix flake check

update:
	@cd nvfpkgs && nix develop . -c nvfetcher
	@nix flake update

nvfetcher:
	@cd nvfpkgs && nix develop . -c nvfetcher

history:
	@nix profile history --profile /nix/var/nix/profiles/system

clean:
	@sudo nix profile wipe-history --profile /nix/var/nix/profiles/system --older-than 2d

gc:
  @sudo nix store gc --debug
  @sudo nix-collect-garbage --delete-old

gitgc:
  @git reflog expire --expire=now --all
  @git gc --prune=now --aggressive

archive:
  @nix flake archive

# WSL specific recipes
wsl-build:
	@sudo nixos-rebuild build --flake .#wsl

wsl-build-prx:
	@sudo -E nixos-rebuild build --flake .#wsl --option proxy http://127.0.0.1:7897

wsl-switch:
	@sudo nixos-rebuild switch --flake .#wsl

wsl-boot:
	@sudo nixos-rebuild boot --flake .#wsl

wsl-rollback:
	@sudo nixos-rebuild switch --rollback

# Validate existing hosts are not broken by recent changes
validate-ghostrace:
	@sudo nixos-rebuild build --flake .#ghostrace

validate-leshy:
	@sudo nixos-rebuild build --flake .#leshy

# Full WSL validation workflow: flake check + build WSL + build an existing host
validate-wsl:
	@nix flake check
	@just wsl-build
	@just validate-ghostrace
