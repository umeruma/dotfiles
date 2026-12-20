# Cua Driver (https://cua.ai/cua-driver): background GUI control for agents
# through the macOS Accessibility API, shared by every agent on this Mac.
# Its skill is not installed: the MCP server serves it as resources and get_guide.
{ config, lib, pkgs, ... }:
let
  # The cask's app binary, so GUI-launched agents need no Homebrew PATH
  bin = "/Applications/CuaDriver.app/Contents/MacOS/cua-driver";
in
{
  my.casks = [ "cuadriver" ];

  home.file.".cursor/mcp.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.my.repo}/home/.cursor/mcp.json";

  # ~/.claude.json and agy's mcp_config.json are the tools' own, so this only adds what is missing
  home.activation.cuaDriverMcp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    jq=${pkgs.jq}/bin/jq
    if ! $jq -e '.mcpServers // {} | has("cua-driver")' ~/.claude.json >/dev/null 2>&1; then
      run ${pkgs.claude-code}/bin/claude mcp add -s user cua-driver -- ${bin} mcp || echo "claude: mcp add cua-driver failed" >&2
    fi
    agy=/opt/homebrew/bin/agy
    if [ -x $agy ] && ! $jq -e '.mcpServers // {} | has("cua-driver")' ~/.gemini/config/mcp_config.json >/dev/null 2>&1; then
      run $agy mcp add cua-driver ${bin} mcp || echo "agy: mcp add cua-driver failed" >&2
    fi
    if [ -x ${bin} ] && ! ${bin} telemetry status 2>/dev/null | grep -q '^Telemetry: disabled'; then
      run ${bin} telemetry disable >/dev/null || echo "cua-driver: telemetry disable failed" >&2
    fi
  '';
}
