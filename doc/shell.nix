{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  packages = [
    pkgs.pandoc
    pkgs.python3Packages.weasyprint
  ];

  # Polices identiques d'une machine à l'autre
  FONTCONFIG_FILE = pkgs.makeFontsConf {
    fontDirectories = [ pkgs.inter pkgs.jetbrains-mono pkgs.dejavu_fonts ];
  };

  shellHook = ''
    echo "pandoc virtupack.md -o virtupack.pdf --pdf-engine=weasyprint --css=style.css"
  '';
}
