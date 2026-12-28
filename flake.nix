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
            basePackages = pkgs.haskell.packages.ghc910;
            settings.blog.custom = drv: pkgs.haskell.lib.compose.overrideCabal {
              preCheck = ''export PATH="$PWD/dist/build/static-gen:$PATH"'';
            } drv;
            devShell = {
              tools = hp: {
                cabal-install = pkgs.cabal-install;
                hlint = hp.hlint;
                haskell-language-server = hp.haskell-language-server;
                stylish-haskell = hp.stylish-haskell;
              };
              hlsCheck.enable = false;
              hoogle = false;
            };
          };

          packages = {
            default = config.haskellProjects.default.outputs.packages.blog.package;

            static-site = pkgs.runCommand "static-site"
              {
                nativeBuildInputs = [ self'.packages.default pkgs.python3 pkgs.poppler-utils ];
                CHROMIUM = "${pkgs.playwright-driver.passthru.components.chromium-headless-shell}/chrome-headless-shell-linux64/chrome-headless-shell";
                FONTCONFIG_FILE = pkgs.makeFontsConf { fontDirectories = [ pkgs.lato ]; };
              } ''
              mkdir -p "$out"
              export SITE_OUT="$out"
              static-gen

              export HOME="$TMPDIR"
              python3 -m http.server 8704 --bind 127.0.0.1 --directory "$out" &
              server=$!
              until (exec 3<>/dev/tcp/127.0.0.1/8704) 2>/dev/null; do
                kill -0 "$server"
                sleep 0.1
              done
              pdf="$out/cv/cv-oswaldo-moper.pdf"
              "$CHROMIUM" --no-sandbox --no-pdf-header-footer --print-to-pdf="$pdf" http://127.0.0.1:8704/cv/
              kill "$server"
              # Fixed dates of the same length keep the PDF reproducible and its offsets valid.
              LC_ALL=C sed -i -E 's/D:[0-9]{14}/D:20000101000000/g' "$pdf"
              pages=$(pdfinfo "$pdf" | awk '/^Pages:/ { print $2 }')
              if [ "$pages" != 2 ]; then
                echo "The CV must print on 2 pages, got $pages" >&2
                exit 1
              fi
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