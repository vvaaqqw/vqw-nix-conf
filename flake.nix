{
  description = "copid from FrostPhoenix's nixos configuration";

  nixConfig = {
    abort-on-warn = true;
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-unstable-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nur.url = "github:nix-community/NUR";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    #nixnix-flatpak 還在開發階段，所以ref=是用來固定版本的。
    hyprpicker.url = "github:hyprwm/hyprpicker";
    # vicinae.url = "github:vicinaehq/vicinae";
    # xremap-flake.url = "github:xremap/nix-flake";
    nix-gaming.url = "github:fufexan/nix-gaming";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kimi-code-nix.url = "github:jerryfound/kimi-code-nix";
    nixvim = {
      url = "github:nix-community/nixvim";
    };
    # nixos-conf-editor.url = "github:snowfallorg/nixos-conf-editor";
    # nix-software-center.url = "github:snowfallorg/nix-software-center";

    alejandra.url = "github:kamadorueda/alejandra/3.0.0";

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    #   spicetify-nix.url = "github:gerg-l/spicetify-nix";
    #   spicetify-nix.inputs.nixpkgs.follows = "nixpkgs";

    niri-scratchpad-flake = {
      url = "github:gvolpe/niri-scratchpad";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # hyprland = {
    #   type = "git";
    #   url = "https://github.com/hyprwm/Hyprland";
    #   submodules = true;
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # hypr-contrib.url = "github:hyprwm/contrib";
    # Hyprspace = {
    #   url = "github:KZDKM/Hyprspace";
    #   # Hyprspace uses latest Hyprland. We declare this to keep them in sync.
    #   inputs.hyprland.follows = "hyprland";
    # };

    # hyprland-easymotion = {
    # url = "github:zakk4223/hyprland-easymotion";
    # inputs.hyprland.follows = "hyprland";
    # };

    # hyprland-plugins = {
    #   url = "github:hyprwm/hyprland-plugins";
    #   inputs.hyprland.follows = "hyprland";
    # };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nur,
    nixos-hardware,
    nix-flatpak,
    nixos-wsl,
    fenix,
    kimi-code-nix,
    # vicinae,
    ...
  } @ inputs: let
    username = "spectre";
    system = "x86_64-linux";
    generated = import ./nvfpkgs/_sources/generated.nix {
      # 关键：传递参数
      inherit (pkgs) fetchgit fetchurl fetchFromGitHub dockerTools;
      # 其他参数根据实际需要传递（如 fetchgit, dockerTools）
    };
    selfPkgs = import ./nvfpkgs;
    packages.x86_64-linux.default = fenix.packages.x86_64-linux.minimal.toolchain;
    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-rfc-style; #https://github.com/NixOS/nixfmt 用来 nix fmt, could also use "alejandra ." to do the fmt
    unstable-small-pkgs = import inputs.nixos-unstable-small {inherit system;};
    unstsmallOverlay = final: prev: {
      inherit (unstable-small-pkgs) xdg-desktop-portal-hyprland swaylock-effects;
    };
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      #overlays = [unstsmallOverlay];
    };

    # lib = nixpkgs.lib;
    # Extend nixpkgs.lib with custom lib and HM lib
    # Custom `./lib` will exposed as `lib.mine`
    # NOTE merge with `home-manager.lib` otherwise build will fail.
    # mkLib = nixpkgs:
    #   nixpkgs.lib.extend
    #   (self: super: {mine = import ./lib {lib = self;};} // home-manager.lib);
    # lib = mkLib inputs.nixpkgs;
    lib = nixpkgs.lib;
    mylib = import ./lib {lib = pkgs.lib;};
  in {
    nixosConfigurations = {
      wsl = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          nixos-wsl.nixosModules.default
          {
            wsl.enable = true;
            wsl.defaultUser = "${username}";
          }
          (import ./hosts/wsl)
          {nixpkgs.overlays = [selfPkgs.overlay fenix.overlays.default ];}
          nur.modules.nixos.default
        ];
        specialArgs = {
          host = "wsl";
          inherit self inputs username lib mylib generated;
        };
      };
      leshy = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          (import ./hosts/leshy)
          {nixpkgs.overlays = [selfPkgs.overlay fenix.overlays.default kimi-code-nix.overlays.default];}
          nix-flatpak.nixosModules.nix-flatpak
          # inputs.xremap-flake.nixosModules.default
          # Adds the NUR overlay
          nur.modules.nixos.default
        ];
        specialArgs = {
          host = "leshy";
          inherit self inputs username lib mylib generated;
        };
      };
      ghostrace = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          (import ./hosts/ghostrace)
          {nixpkgs.overlays = [selfPkgs.overlay fenix.overlays.default kimi-code-nix.overlays.default];}
          nix-flatpak.nixosModules.nix-flatpak
          # inputs.xremap-flake.nixosModules.default
          # Adds the NUR overlay
          nur.modules.nixos.default
        ];
        specialArgs = {
          host = "ghostrace";
          inherit self inputs username lib mylib generated;
        };
      };
      # vm = nixpkgs.lib.nixosSystem {
      #   inherit system;
      #   modules = [(import ./hosts/vm)];
      #   specialArgs = {
      #     host = "vm";
      #     inherit self inputs username;
      #   };
      # };
    };

    # 用来nix develop，在一台新电脑上配置的时候用得到
    # nix shell nixpkgs#git --extra-experimental-features nix-command --extra-experimental-features flakes -c nix develop --extra-experimental-features nix-command --extra-experimental-features flakes

    devShells.${pkgs.stdenv.hostPlatform.system}.default = pkgs.mkShell {
      packages = with pkgs; [
        git
        just
        neovim
        helix
        nh
        age
        sops
        nvfetcher
      ];
    };
  };
}
