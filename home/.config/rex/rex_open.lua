do
  local ok, err = pcall(function()
    local path = os.getenv("HOME") .. "/.local/share/rex-ext/rex-open/rex/rex_open.lua"
    local f = assert(io.open(path))
    local src = f:read("*a")
    f:close()
    -- shortcut: rex-open always opens a file in a new pane, so this patches its picker script to
    -- open media inside the floating picker instead (no layout change); drop if upstream adds an option
    local n
    src, n = src:gsub('\nif %[ "%$to" != here %]; then\n', [[

case $kind:$(printf %%s "$path" | tr A-Z a-z) in
  file:*.png|file:*.jpg|file:*.jpeg|file:*.gif|file:*.webp|file:*.heic|file:*.pdf|file:*.mov|file:*.mp4) to=here ;;
esac%0]], 1)
    if n == 0 then rex.log("rex-open: media patch did not apply; media open in a new pane") end
    local tmp = os.tmpname()
    local out = assert(io.open(tmp, "w"))
    out:write(src)
    out:close()
    local loaded, m = pcall(dofile, tmp)
    os.remove(tmp)
    if not loaded then error(m, 0) end
    m.setup{
      picker = {
        key = "alt+cmd+o", open = "float",
        view = [[
case $(printf %s "$1" | tr A-Z a-z) in
  *.png|*.jpg|*.jpeg|*.gif|*.webp|*.heic|*.pdf|*.mov|*.mp4) (
    # Outlives the float, which closes right away
    trap '' HUP
    sleep 0.3
    # Rex focuses the right-hand pane when the float closes; $anchor is the picker's pane
    rex focus -s "$REX_SESSION" "$anchor"
    qlmanage -p "$1" >/dev/null 2>&1 & ql=$!
    # qlmanage opens its panel behind the frontmost app
    osascript -e "set held to 0
    repeat 50 times
      try
        tell application \"System Events\" to tell (first process whose unix id is $ql)
          if frontmost then
            set held to held + 1
            if held = 5 then exit repeat
          else
            set held to 0
            set frontmost to true
          end if
        end tell
      end try
      delay 0.1
    end repeat"
  ) &
    exit ;;
esac
]] .. m.DEFAULT_VIEW,
      },
    }
  end)
  if not ok then rex.log("rex-open: not loaded: " .. tostring(err)) end
end
