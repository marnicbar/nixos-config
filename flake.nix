{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "nixpkgs/nixpkgs-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # Community repackaging of Anthropic's official Linux .deb (nixpkgs has no
    # claude-desktop yet). Bump deliberately via flake.lock.
    claude-desktop.url = "github:aaddrick/claude-desktop-debian";
    claude-desktop.inputs.nixpkgs.follows = "nixpkgs-unstable";
    # hyprland = {
    #   url = "github:hyprwm/Hyprland";
    # };
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      nixos-hardware,
      home-manager,
      ...
    }:
    let
      lib = nixpkgs.lib;
      system = "x86_64-linux";
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config = {
          allowUnfree = true;
          allowUnfreePredicate = (_: true);
          # winboat bundles Electron 40, which is now EOL/insecure upstream.
          permittedInsecurePackages = [ "electron-40.10.5" ];
        };
      };
      specialArgs = {
        inherit inputs;
        inherit pkgs-unstable;
      };
      sharedModules = [
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useUserPackages = true;
            extraSpecialArgs = specialArgs;
          };
        }
      ];
    in
    {
      nixosConfigurations = {
        nixylap = lib.nixosSystem {
          inherit system;
          modules = sharedModules ++ [ ./hosts/nixylap.nix ];
          inherit specialArgs;
        };
        fw1325 = lib.nixosSystem {
          inherit system;
          modules = sharedModules ++ [
            ./hosts/fw1325.nix
            nixos-hardware.nixosModules.framework-amd-ai-300-series
          ];
          inherit specialArgs;
        };
        pc-marius = lib.nixosSystem {
          inherit system;
          modules = sharedModules ++ [ ./hosts/pc-marius.nix ];
          inherit specialArgs;
        };
      };
    };
}
