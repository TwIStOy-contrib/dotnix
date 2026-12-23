rec {
  concat-family-variant = {
    family,
    variant,
  }:
    if family == ""
    then variant
    else if variant == ""
    then family
    else family + "-" + variant;

  to-font-config = {
    family,
    variants,
    features,
    extra-config ? "",
  }: let
    full-names = builtins.map (x:
      concat-family-variant {
        inherit family;
        variant = x;
      })
    variants;
    full-names-features = builtins.map (x: x + " " + features) full-names;
    lines = builtins.map (x: "font_features " + x) full-names-features;
  in ''
    ${builtins.foldl' (x: y: x + "\n" + y) "" lines}
    ${extra-config}
  '';

  map-nerd-icon-ranges = {family}: let
    nerd-icon-ranges = [
      "U+E5FA-U+E6FF"

      "U+276C-U+2771"

      "U+2500-U+259F"

      "U+E700-U+E7C5"

      "U+E0A0-U+E0A2,U+E0B0-U+E0B3"
      "U+E0A3,U+E0B4-U+E0C8,U+E0CA,U+E0CC-U+E0D4,U+2630"

      "U+E000-U+E00A"

      "U+F000-U+F2E0"

      "U+E200-U+E2A9"

      "U+F0001-U+F1AF0"

      "U+23FB-U+23FE,U+2B58"

      "U+E300-U+E3EB"

      "U+F400-U+F505,U+2665,U+26A1,U+F4A9-U+F532,U+EA60-U+EBEB"

      "U+F300-U+F32F"
    ];
    lines = builtins.map (x: "symbol_map " + x + " " + family) nerd-icon-ranges;
  in
    builtins.foldl' (x: y: x + "\n" + y) "" lines;
}
