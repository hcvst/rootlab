{
  description = "NixOS infrastructure for rootlab";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, disko, impermanence, agenix, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      nixosConfigurations = {
        external-core = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            disko.nixosModules.disko
            impermanence.nixosModules.impermanence
            agenix.nixosModules.default
            ./machines/external-core.nix
          ];
        };

        adroplet = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            disko.nixosModules.disko
            impermanence.nixosModules.impermanence
            agenix.nixosModules.default
            ./machines/adroplet.nix
          ];
        };
      };

      # Development shell with deployment tools
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nixos-anywhere
          agenix.packages.${system}.default
          git
        ];

        shellHook = ''
          echo "NixOS deployment environment loaded"
          echo "Available commands:"
          echo "  nixos-anywhere - Deploy NixOS to remote machines"
          echo "  agenix - Manage secrets"
        '';
      };
    };
}
