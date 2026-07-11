boot:
	@nh os boot

check:
	@nix flake check

update:
	@nix flake update
	@cd nvfpkgs && nix run nixpkgs#nvfetcher

# Run nvfetcher without requiring it to be installed in the current profile
nvfetcher:
	@cd nvfpkgs && nix run nixpkgs#nvfetcher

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
