# For looking up IDs (`mas list` / `mas search`); nix-darwin brings its own mas to install my.masApps
{ pkgs, ... }:
{
  home.packages = [ pkgs.mas ];
}
