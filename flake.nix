{
  description = "Free-canvas TUI dashboards in Go: log/exec/http sources, regex rules, live editor";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        tesserae = pkgs.buildGoModule {
          pname = "tesserae";
          version = "1.1.0-unstable-${self.shortRev or self.dirtyShortRev or "dirty"}";
          src = ./.;
          vendorHash = "sha256-TnLRlX5m05ukXzgHqObVsxIfiV91FpdljIg1QbVRasY=";
          subPackages = [ "." ];
          env.CGO_ENABLED = 0;
          ldflags = [ "-s" "-w" ];
          postInstall = ''
            install -Dm644 packaging/desktop/szmelc-tesserae.desktop -t $out/share/applications
            install -Dm644 packaging/desktop/tesserae.svg -t $out/share/icons/hicolor/scalable/apps
            for s in 256 128 64 32; do
              install -Dm644 packaging/desktop/tesserae-$s.png $out/share/icons/hicolor/"$s"x"$s"/apps/tesserae.png
            done
            install -Dm644 README.md -t $out/share/doc/tesserae
            install -Dm644 configs/examples/*.toml -t $out/share/doc/tesserae/examples
          '';
          meta = {
            description = "Free-canvas TUI dashboards in Go: log/exec/http sources, regex rules, live editor";
            homepage = "https://github.com/Szmelc-INC/Tesserae";
            license = pkgs.lib.licenses.mit;
            mainProgram = "tesserae";
            platforms = pkgs.lib.platforms.linux;
          };
        };
        default = tesserae;
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/tesserae";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = [ self.packages.${pkgs.stdenv.hostPlatform.system}.default ];
          packages = with pkgs; [ gopls gotools ];
        };
      });
    };
}
