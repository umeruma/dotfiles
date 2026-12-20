# Config: home/.config/micro (via the ~/.config link)
{ pkgs, ... }:
{
  home.packages = [ pkgs.micro ];
  my.configIgnore = [ "micro/backups" "micro/buffers" ]; # runtime state beside the tracked config
}
