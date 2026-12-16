# Suzuri (https://suzuri.ai): a Zed fork for writing. Not in nixpkgs or
# Homebrew, so this installs the release DMG. Bump version and hash together.
# Config: home/.config/suzuri (via the ~/.config link)
{ pkgs, ... }:
let
  version = "0.8.2";
in
{
  my.apps = [
    (pkgs.stdenvNoCC.mkDerivation {
      pname = "suzuri";
      inherit version;
      src = pkgs.fetchurl {
        url = "https://github.com/harrywang/suzuri/releases/download/suzuri-v${version}/suzuri-aarch64.dmg";
        hash = "sha256-bI+g4ovKhArWmK/EP4fyMDT6iY8m65ji7bRXLfq9qyE=";
      };
      sourceRoot = ".";
      nativeBuildInputs = [ pkgs._7zz ];
      # Fixup would rewrite the notarized binaries and break the signature
      dontFixup = true;
      installPhase = ''
        mkdir -p $out/Applications
        cp -R Suzuri.app $out/Applications/
      '';
    })
  ];

  my.configIgnore = [ "suzuri/prompts" ];
}
