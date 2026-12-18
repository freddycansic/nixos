{
  description = "Nixos config flake";

  inputs = {
    # Unstable packages which have been tested specifically for NixOs
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland.url = "github:hyprwm/Hyprland";

    sf-mono-nerd-font.url = "github:austinliuigi/sf-mono-nerd-font";

    nix-flatpak.url = "github:gmodena/nix-flatpak";

    nix-jetbrains-plugins.url = "github:nix-community/nix-jetbrains-plugins";

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    waybar = {
      url = "github:alexays/waybar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    compose2nix = {
      url = "github:aksiksi/compose2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    freesm = {
      url = "github:FreesmTeam/FreesmLauncher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    nix-flatpak,
    sops-nix,
    ...
  } @ inputs: {
    nixosConfigurations = let
      system = "x86_64-linux";

      pkgs-unstable = import inputs.nixpkgs-unstable {
        inherit system;
      };

      mkSystem = configFile: extraModules:
        nixpkgs.lib.nixosSystem {
          inherit system;

          specialArgs = {
            inherit inputs pkgs-unstable;
          };

          modules = [configFile] ++ extraModules;
        };
    in {
      pc = mkSystem ./hosts/pc/configuration.nix [
        inputs.home-manager.nixosModules.default
        nix-flatpak.nixosModules.nix-flatpak
      ];
      laptop = mkSystem ./hosts/laptop/configuration.nix [
        inputs.home-manager.nixosModules.default
        nix-flatpak.nixosModules.nix-flatpak
      ];
      server = mkSystem ./hosts/server/configuration.nix [
        sops-nix.nixosModules.sops
      ];
    };
  };
}
