-- Started by init.lua. Opens a tab when a session loses its last one, so the app
-- does not jump to another host's session. Needs Workspace.lastTabCloseBehavior =
-- keepSession (nix/home-manager/tools/cli/rex.nix); otherwise the app ends the session.
rex.on("window_closed", function(ctx)
  local view = rex.session.view{ session_id = ctx.session_id }
  if view and #(view.windows or {}) == 0 then
    rex.session.new_window{
      session_id = ctx.session_id,
      layout     = rex.layout.block{ flavor = "com.superlogical.terminal.shell" },
    }
  end
end)
