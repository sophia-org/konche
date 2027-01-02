{
  description = "Konche: Omarchy's Quickshell shell for Sophia";

  inputs = {
    # The shell needs Qt 6.11. This is the revision the niltempus desktop pins,
    # so that both use one copy of every library.
    nixpkgs.url = "github:NixOS/nixpkgs/c59305bab2065cfecc4944690d9eedbb56f3a9fa";
    quickshell = {
      url = "github:sophia-org/quickshell/sophia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, quickshell }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    # Only the faces the shell uses: a bar has 128 MiB, and indexing a whole
    # font family costs memory at its first start.
    faces = pkgs.runCommand "konche-fonts" {} ''
      mkdir -p "$out"
      for style in Regular Bold; do
        cp "$(find ${pkgs.nerd-fonts.jetbrains-mono}/share -name "JetBrainsMonoNerdFont-$style.ttf" | head -1)" "$out/"
        cp "$(find ${pkgs.liberation_ttf}/share -name "LiberationSans-$style.ttf" | head -1)" "$out/"
      done
      cp ${./omarchy/config/omarchy.ttf} "$out/omarchy.ttf"
      for f in "$out"/*; do [ -s "$f" ] || { echo "empty font: $f"; exit 1; }; done
    '';
    # Never the host's fonts: indexing them can take most of the bar's memory.
    # Omarchy asks for "monospace"; name its face, or a proportional one is taken.
    fontsConf = pkgs.makeFontsConf {
      fontDirectories = [ faces ];
      impureFontDirectories = [];
      includes = [ (pkgs.writeText "konche-fonts.conf" ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
        <fontconfig>
          <alias binding="same"><family>monospace</family><prefer><family>JetBrainsMono Nerd Font</family></prefer></alias>
          <alias binding="same"><family>sans-serif</family><prefer><family>Liberation Sans</family></prefer></alias>
        </fontconfig>
      '') ];
    };
    # fontconfig reads /usr/share/fonts for prefix="xdg" when XDG_DATA_DIRS is unset.
    fonts = pkgs.runCommand "konche-fonts.conf" {} ''
      grep -v '<dir prefix="xdg">' ${fontsConf} > "$out"
    '';
  in {
    packages.${system} = rec {
      # Each component runs as its own process with its own adapter.
      konche = pkgs.runCommand "konche" {} ''
        mkdir -p "$out/bin" "$out/share/konche"
        cp -r ${./omarchy} "$out/share/konche/omarchy"
        # Derive the private bar layout from Omarchy's defaults at build time.
        ${pkgs.jq}/bin/jq '
          .bar.layout[] |= map(select(.id != "omarchy.agents"))
          | .disabledPlugins |= (map(select(. != "omarchy.agents")) + ["omarchy.agents"])
        ' \
          ${./omarchy/config/omarchy/shell.json} > "$out/share/konche/bar-without-agents.json"
        substitute ${./bin/konche.in} "$out/bin/konche" \
          --subst-var-by omarchy "$out/share/konche/omarchy" \
          --subst-var-by zones ${pkgs.tzdata}/share/zoneinfo \
          --subst-var-by fonts ${fonts} \
          --subst-var-by coreutils ${pkgs.coreutils} \
          --subst-var-by shell ${pkgs.runtimeShell} \
          --subst-var-by path ${pkgs.lib.makeBinPath [ pkgs.bash pkgs.coreutils pkgs.findutils pkgs.gnugrep pkgs.gnused ]} \
          --subst-var-by quickshell ${quickshell.packages.${system}.sophia-openings}/bin/quickshell
        substitute ${./bin/konche-launcher.in} "$out/bin/konche-launcher" \
          --subst-var-by omarchy "$out/share/konche/omarchy" \
          --subst-var-by menu "$out/share/konche/omarchy/shell/launcher.qml" \
          --subst-var-by fonts ${fonts} \
          --subst-var-by shell ${pkgs.runtimeShell} \
          --subst-var-by path ${pkgs.coreutils}/bin \
          --subst-var-by quickshell ${quickshell.packages.${system}.sophia}/bin/quickshell
        substitute ${./bin/konche-dock.in} "$out/bin/konche-dock" \
          --subst-var-by omarchy "$out/share/konche/omarchy" \
          --subst-var-by fonts ${fonts} \
          --subst-var-by shell ${pkgs.runtimeShell} \
          --subst-var-by path ${pkgs.coreutils}/bin \
          --subst-var-by quickshell ${quickshell.packages.${system}.sophia-dock}/bin/quickshell-sophia-dock
        chmod +x "$out/bin/konche" "$out/bin/konche-launcher" "$out/bin/konche-dock"
      '';
      default = konche;
    };
  };
}
