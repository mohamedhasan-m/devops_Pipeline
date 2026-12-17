{
  description = "Unified AWS, OpenTofu, Terraform and Kubernetes development environment";

  inputs = {
    # Shared, pinned Nix channels
    channels.url = "github:dryvist/nix-devenv?ref=v0&dir=channels";

    nixpkgs.follows = "channels/nixpkgs";
    nixpkgs-unstable.follows = "channels/nixpkgs-unstable";

    # Homelab contracts
    homelab-contracts = {
      url = "github:jpe-ansible/homelab-contracts?ref=v5";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      homelab-contracts,
      ...
    }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f {
            pkgs = import nixpkgs {
              inherit system;
              config.allowUnfree = true;
            };

            pkgsUnstable = import nixpkgs-unstable {
              inherit system;
              config.allowUnfree = true;
            };
          }
        );
    in
    {
      devShells = forAllSystems (
        { pkgs, pkgsUnstable }:
        {
          default = import ./default.nix {
            inherit pkgs pkgsUnstable;

            extraPackages = [
              homelab-contracts.packages.${pkgs.stdenv.hostPlatform.system}.flow-lock
            ];
          };
        }
      );
    };
}