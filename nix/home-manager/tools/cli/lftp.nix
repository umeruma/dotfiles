{ pkgs, ... }:
{
  home.packages = [ pkgs.lftp ];
  my.configIgnore = [ "lftp" ];
}
