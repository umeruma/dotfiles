do
  local home = os.getenv("HOME")
  local ok, err = pcall(function()
    dofile(home .. "/.local/share/rex-ext/rex-undo/rex-undo/undo.lua").setup{
      dir = home .. "/.local/share/rex-ext/rex-undo/rex-undo",
      rex = home .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex",
      key = "cmd+shift+t",
      history = 50,
    }
  end)
  if not ok then rex.log("rex-undo: not loaded: " .. tostring(err)) end
end
