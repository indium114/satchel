{
  description = "satchel devshell and package";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in {
        devShells.default = pkgs.mkShell {
          name = "satchel-devshell";

          packages = with pkgs; [
            go
            gopls
            gotools
            delve
          ];
        };

        packages.satchel = pkgs.buildGoModule {
          pname = "satchel";
          version = "2026.04.28-a";

          src = self;

          vendorHash = "sha256-4+5GMYQ7q2tCOTgac8xmcLr0tHu8j6e0Ay1s7Pz3SqA=";

          subPackages = [ "." ];
          ldflags = [ "-s" "-w" ];

          meta = with pkgs.lib; {
            description = "A simple command-line file clipboard to make file management easier";
            license = licenses.mit;
            platforms = platforms.all;
          };
        };

        apps.satchel = {
          type = "app";
          program = "${self.packages.${system}.satchel}/bin/satchel";
        };
      });
}
