# Fonts for Ghostty and Rex. home-manager copies them into ~/Library/Fonts/HomeManager.
# Moralerspace (SIL OFL): the whole family; Ghostty uses Neon.
# UDEV Gothic (SIL OFL): Rex uses it because Moralerspace draws ⌘ two cells
# wide while Claude Code lays it out in one; avoid its JPDOC variant.
{ pkgs, ... }:
{
  home.packages = [
    pkgs.moralerspace
    pkgs.udev-gothic
  ];
}
