{
  description = "Personal website generated with Lucid";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    haskell-flake.url = "github:srid/haskell-flake";
  };

  outputs = inputs@{ self
                   , nixpkgs
                   , flake-parts
                  , ...
                   }:
      flake-parts.lib.mkFlake { inherit inputs; } {
        systems = [ "x86_64-linux" ];
        imports = [ inputs.haskell-flake.flakeModule ];
        perSystem = {self', system, lib, config, pkgs, ...}: {
          haskellProjects.default = {
            projectRoot = ./.;
            basePackages = pkgs.haskell.packages.ghc96;
            devShell = {
              tools = hp: {
                cabal = hp.cabal-install;
                hlint = hp.hlint;
                haskell-language-server = hp.haskell-language-server;
                stylish-haskell = hp.stylish-haskell;
              };
              hlsCheck.enable = false;
            };
          };

          packages = {
            default = config.haskellProjects.default.outputs.packages.blog.package;

            static-site = pkgs.runCommand "static-site" {
              nativeBuildInputs = [ self'.packages.default ];
            } ''
              mkdir -p "$out"
              export SITE_OUT="$out"
              static-gen
            '';
            blog-dev = pkgs.writeShellApplication {
              name = "blog-dev";
              runtimeInputs = (with config.haskellProjects.default.outputs.devShell; 
                nativeBuildInputs ++ buildInputs
              ) ++ [ pkgs.cabal-install pkgs.watchexec pkgs.python3 ];
              text = ''
                out="$PWD/dist-newstyle/dev-site"
                port="''${BLOG_PORT:-3001}"
                mkdir -p "$out"
                python3 -m http.server "$port" --bind 127.0.0.1 --directory "$out" &
                server=$!
                trap 'kill "$server" 2>/dev/null || true' EXIT
                sleep 1
                kill -0 "$server" || { echo "port $port is not available" >&2; exit 1; }
                echo "http://localhost:$port"
                export SITE_OUT="$out"
                watchexec --on-busy-update queue --watch src --watch gen --watch content --watch static \
                  --watch config --watch blog.cabal \
                  -- cabal run -v1 static-gen
              '';
            };
          };
          apps = {
            default = self'.apps.dev;
            dev = {
              type = "app";
              program = "${self'.packages.blog-dev}/bin/blog-dev";
            };
            gen = {
              type = "app";
              program = "${self'.packages.default}/bin/static-gen";
            };
          };
          legacyPackages = pkgs;
        };
      };
  nixConfig = {
    allow-import-from-derivation = true; 
  };
}