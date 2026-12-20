{ pkgs, ... }:
{
  home.packages = [ pkgs.rclone ];
  my.configIgnore = [ "rclone" ]; # credentials
}
