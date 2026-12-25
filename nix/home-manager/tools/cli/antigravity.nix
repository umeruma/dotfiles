# Google Antigravity CLI (`agy`). A cask, not nixpkgs `antigravity-cli`,
# because nixpkgs lags far behind (1.3.5 vs 1.5.25 at the time of adding).
{ lib, pkgs, ... }:
{
  my.casks = [ "antigravity-cli" ];
  programs.zsh.shellAliases.ag = "agy";

  # Merged, not linked: agy rewrites keybindings.json with every action on
  # startup and replaces a symlink with a real file. alt+m is agy's default,
  # kept for terminals that cannot report ctrl+enter.
  home.activation.agyKeybindings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    keys=~/.gemini/antigravity-cli/keybindings.json
    [ -s "$keys" ] && current=$(cat "$keys") || current='{}'
    if merged=$(${pkgs.jq}/bin/jq '."prompt.submit_alternate" = ["ctrl+enter", "alt+m"]' <<<"$current"); then
      run mkdir -p ~/.gemini/antigravity-cli
      [ -n "''${DRY_RUN:-}" ] || printf '%s\n' "$merged" >"$keys"
    else
      echo "agy: $keys is not valid JSON, left as is" >&2
    fi
  '';
}
