{
  description = "The arcade version of Battle City (Namco, 1985), with one click on today's systems";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        battle-city = pkgs.callPackage ./package.nix { };
        default = battle-city;
      });

      overlays.default = final: _prev: {
        battle-city = final.callPackage ./package.nix { };
      };

      # programs.battle-city.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./battle-city} ${./make-zip}
          touch $out
        '';
      });
    };
}
