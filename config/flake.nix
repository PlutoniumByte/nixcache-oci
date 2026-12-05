{
  description = "NixOS system configuration";

  # ---------------------------------------------------------------------------
  # INPUTS
  # External flakes this configuration depends on.
  # ---------------------------------------------------------------------------
  inputs = {

    # NixOS package repository (unstable channel).
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nixcache-oci fork; provides the OCI-backed binary cache proxy.
    nixcache = {
      url = "github:PlutoniumByte/nixcache-oci";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative Flatpak management module.
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak/?ref=latest";
    };

    flake-programs-sqlite = {
      url = "github:wamserma/flake-programs-sqlite";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tether =  {
      url = "github:zackb/tether";
      inputs.nixpkgs.follows = "nixpkgs";
    }

  # ---------------------------------------------------------------------------
  # OUTPUTS
  # Builds the NixOS system configuration from the declared inputs.
  # ---------------------------------------------------------------------------
  outputs = { self, nixpkgs, ... }@inputs:
  {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      # This is what makes `inputs` available in configuration.nix
      specialArgs = { inherit inputs; };

      modules = [
        # Local system configuration files.
        ./configuration.nix
        ./hardware-configuration.nix
        # Package overlay; sets nixpkgs.overlays.
        ./overlays

        # Disko module.
        inputs.disko.nixosModules.disko

        # nixcache-oci module.
        inputs.nixcache.nixosModules.default

        # sops-nix module.
        inputs.sops-nix.nixosModules.sops

        # nix-flatpak module.
        inputs.nix-flatpak.nixosModules.nix-flatpak

        # Provides programs.sqlite for programs.command-not-found.
        inputs.flake-programs-sqlite.nixosModules.programs-sqlite

      ];
    };
  };
}
