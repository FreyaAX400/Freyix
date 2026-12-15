{
  description = "Freyix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-zen.url = "github:NixOS/nixpkgs/7929f16806e06c78a81d297e04cc8d03551f59fc";
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    se-wine-fixes = {
      url = "github:JustNotesa/solid-edge-wine-fixes";
      flake = false;
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    eacnix = {
      url = "github:samos667/eacnix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.lanzaboote.follows = "lanzaboote";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprscreenshot = {
      url = "github:hyprwm/hyprscreenshot";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    {
      nixpkgs,
      nixpkgs-zen,
      disko,
      home-manager,
      lanzaboote,
      sops-nix,
      nix-vscode-extensions,
      eacnix,
      nix-index-database,
      hyprscreenshot,
      chaotic,
      nixos-hardware,
      ...
    }:
    let
      mkHost =
        {
          name,
          modules ? [ ],
          specialArgs ? { },
          system ? "x86_64-linux",
        }:
        nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = [
            ./hosts/${name}
            nix-index-database.nixosModules.nix-index # <-- enabled for all hosts
            home-manager.nixosModules.home-manager
            {

              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "bak";
                users.freyaax400 = import ./hosts/${name}/home.nix;
              };
              nixpkgs.overlays = [
                nix-vscode-extensions.overlays.default
                (final: prev: {
                  hyprscreenshot = hyprscreenshot.packages."x86_64-linux".default;
                })
              ];
            }
          ]
          ++ modules;
        };

      mkRpi4 =
        {
          hostName,
          diskDevice ? "/dev/sdb",
          extraModules ? [ ],
        }:
        mkHost {
          inherit hostName;
          system = "aarch64-linux";
          extraModules = [
            disko.nixosModules.disko
            nixos-hardware.nixosModules.raspberry-pi-4
            (import ./hosts/${hostName}/disko.nix { device = diskDevice; })
            { freyix.rpi4.enable = true; }
          ]
          ++ extraModules;
        };

      # MoLK
      zenPkgs = import nixpkgs-zen {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };

      target = mkHost {
        name = "molk";
        specialArgs.zenKernel = zenPkgs.linux_zen;
        modules = [
          disko.nixosModules.disko
          lanzaboote.nixosModules.lanzaboote
          eacnix.nixosModules.default
          chaotic.nixosModules.default
        ];
      };

      swapped = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          disko.nixosModules.disko
          (import ./hosts/molk/disko.nix {
            big = "/dev/nvme1n1";
            small = "/dev/nvme0n1";
          })
        ];
      };
    in
    # BladeRunner
    {
      nixosConfigurations = {
        MoLK = target;
        BladeRunner = mkHost {
          name = "bladerunner";
          modules = [
            sops-nix.nixosModules.sops
            lanzaboote.nixosModules.lanzaboote
          ];
        };
        #PoS RPi the first
        BoBbs = mkRpi4 {
          hostName = "BoBbs";
          diskDevice = "/dev/sdb";
          extraModules = [
            sops-nix.nixosModules.sops
          ];
        };
        #INSTALLER
        installer = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit target swapped; };
          modules = [ ./installer.nix ];
        };
      };
    };
}
