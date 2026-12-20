# Cask: nixpkgs lags behind and can't open self-updated data
{
  my.casks = [ "raycast" ];
  my.configIgnore = [ "raycast" ]; # extensions and caches Raycast writes at runtime
}
