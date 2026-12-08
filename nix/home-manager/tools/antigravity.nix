# Google Antigravity CLI (`agy`). A cask, not nixpkgs `antigravity-cli`,
# because nixpkgs lags far behind (1.3.5 vs 1.5.25 at the time of adding).
{
  my.casks = [ "antigravity-cli" ];
  programs.zsh.shellAliases.ag = "agy";
}
