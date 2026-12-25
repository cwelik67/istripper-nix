{
  description = "iStripper port for Nix/NixOS (Wine wrapper, installer not redistributed)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      istripper = pkgs.callPackage ./package.nix { };
      istripper-native = pkgs.callPackage ./package-native.nix { };
    in
    {
      packages.${system} = {
        inherit istripper istripper-native;
        default = istripper-native;
      };

      apps.${system}.default = {
        type = "app";
        program = "${istripper-native}/bin/istripper-native";
      };

      nixosModules.default = { config, lib, ... }: {
        options.programs.istripper.enable =
          lib.mkEnableOption "iStripper (Wine wrapper)";
        config = lib.mkIf config.programs.istripper.enable {
          environment.systemPackages = [ istripper ];
        };
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ istripper ];
      };
    };
}
