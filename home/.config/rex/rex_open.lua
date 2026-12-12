do
  local ok, err = pcall(function()
    local m = dofile(os.getenv("HOME") .. "/.local/share/rex-ext/rex-open/rex/rex_open.lua")
    m.setup{
      picker = {
        key = "alt+cmd+o", open = "float",
        view = [[
case $(printf %s "$1" | tr A-Z a-z) in
  *.png|*.jpg|*.jpeg|*.gif|*.webp|*.heic|*.pdf|*.mov|*.mp4) qlmanage -p "$1" >/dev/null 2>&1; exit ;;
esac
]] .. m.DEFAULT_VIEW,
      },
    }
  end)
  if not ok then rex.log("rex-open: not loaded: " .. tostring(err)) end
end
