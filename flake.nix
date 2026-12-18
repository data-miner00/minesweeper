{
  description = "minesweeper in the terminal, written in C";

  # flake.lock pins the exact nixpkgs commit; `nix flake update` moves it to
  # the newest commit on this branch.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      # Runs `f pkgs` once per system and collects the results into
      # { x86_64-linux = ...; aarch64-linux = ...; ... }.
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # `nix develop`: the same shell as `nix-shell`, but with nixpkgs from
      # flake.lock instead of the tarball pinned in shell.nix.
      devShells = forAllSystems (pkgs: {
        default = import ./shell.nix { inherit pkgs; };
      });

      # `nix build` builds the game into ./result; `nix run` builds and starts it.
      packages = forAllSystems (pkgs: {
        default = pkgs.stdenv.mkDerivation {
          pname = "minesweeper";
          version = "1.0.0";

          # Only the files the build reads, so editing README.md
          # doesn't trigger a rebuild.
          src = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions [
              ./meson.build
              ./src
            ];
          };

          # With meson and ninja here, nixpkgs runs `meson setup`,
          # `meson compile` and `meson install` by itself.
          nativeBuildInputs = [
            pkgs.meson
            pkgs.ninja
            pkgs.pkg-config
          ];

          buildInputs = [ pkgs.ncurses ];

          # nixpkgs overrides meson.build's buildtype with "plain" unless told
          # otherwise; this keeps the release build meson.build asks for.
          mesonBuildType = "release";

          # The binary `nix run` starts.
          meta.mainProgram = "minesweeper";
        };
      });
    };
}
