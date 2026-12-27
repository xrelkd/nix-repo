{
  description = "Nix repo";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";

    nixpkgs-lint = {
      url = "github:nix-community/nixpkgs-lint";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      flake-parts,
      nixpkgs-lint,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      perSystem =
        {
          lib,
          pkgs,
          system,
          ...
        }:
        let
          devshell = import ./devshell/builders.nix { inherit lib pkgs; };
          updatePackages = pkgs.callPackage ./devshell/update-packages { };
          checkWatchlist = pkgs.callPackage ./devshell/check-watchlist { };
        in
        {
          _module.args.pkgs = import nixpkgs {
            inherit system;
            overlays = [
              self.overlays.default
              nixpkgs-lint.overlays.default
            ];
          };

          packages = import ./default.nix {
            pkgs = import nixpkgs { inherit system; };
          };

          apps = {
            build-override-derivations = {
              type = "app";
              program = lib.getExe devshell.builders.override;
            };
            build-data-derivations = {
              type = "app";
              program = lib.getExe devshell.builders.data;
            };
            build-application-derivations = {
              type = "app";
              program = lib.getExe devshell.builders.application;
            };
            build-all-derivations = {
              type = "app";
              program = lib.getExe devshell.builders.all;
            };
            update-nix-packages = {
              type = "app";
              program = lib.getExe updatePackages;
            };
            check-watchlist = {
              type = "app";
              program = lib.getExe checkWatchlist;
            };
          };

          devShells.default = import ./devshell {
            inherit pkgs;
            builderPackages = devshell.builderPackages ++ [
              updatePackages
              checkWatchlist
            ];
          };

          formatter = pkgs.treefmt;

          checks = {
            check-format = pkgs.callPackage ./devshell/checks/format.nix { };
          };
        };

      flake = {
        overlays.default = final: prev: import ./default.nix { pkgs = prev; };

        nixosModules = {
          slock = import ./nixos/modules/programs/slock.nix;
          valo = import ./nixos/modules/programs/valo.nix;
        };

        homeModules = {
          services.aria2 = import ./home/modules/services/networking/aria2.nix;
          services.clipcat = import ./home/modules/services/misc/clipcat.nix;
          services.wired-notify = import ./home/modules/services/misc/wired-notify.nix;
        };
      };
    };
}
