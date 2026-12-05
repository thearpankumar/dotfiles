-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Omarchy 4.6 default gestures claim 3-finger swipes; the ws-switcher plugin uses them instead.
omarchy_default_gestures = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")
-- hypr-ws-switcher: 3-finger workspace switcher, installed with `omarchy plugin add`
-- (settings in hypr/ws-switcher.conf.lua).
local ws_switcher = os.getenv("HOME") .. "/.config/omarchy/plugins/io.github.thearpankumar.ws-switcher/hypr/ws-switcher.lua"
local ws_file = io.open(ws_switcher)
if ws_file then ws_file:close(); dofile(ws_switcher) end

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Todo App (Super+N) opens as a centred floating window.
o.window("^(todo_app)$", { float = true, center = true, size = { 800, 600 } })

-- This machine's own settings (not in the dotfiles repo), loaded only when present.
local local_conf = os.getenv("HOME") .. "/.config/hypr/local.lua"
local local_file = io.open(local_conf)
if local_file then local_file:close(); dofile(local_conf) end
