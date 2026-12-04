-- hyprtasking: workspace/window overview (like Windows Task View).
-- Swipe up with 4 fingers to open, swipe down to close.
--
-- The plugin is built by hand: it must match the running Hyprland exactly.
-- Rebuild after every Hyprland update (see dotfiles README, "hyprtasking").
local PLUGIN = os.getenv("HOME") .. "/.local/lib/hyprland/libhyprtasking.so"

local file = io.open(PLUGIN, "r")
if not file then
  return
end
file:close()

hl.plugin.load(PLUGIN)

-- First pass loads the plugin; its options exist only once it is in.
if not hl.plugin.hyprtasking then
  return
end

-- Overlay background follows the theme switcher: omarchy-theme-set reloads
-- Hyprland, which reruns this file. Plugin default 0x000000FF is ARGB blue.
local function theme_background()
  local file = io.open(os.getenv("HOME") .. "/.local/state/omarchy/current/theme/colors.toml", "r")
  if not file then
    return 0xff000000
  end
  local hex = file:read("a"):match('\n%s*background%s*=%s*"#(%x%x%x%x%x%x)"')
  file:close()
  return hex and tonumber("ff" .. hex, 16) or 0xff000000
end

hl.config({
  plugin = {
    hyprtasking = {
      layout = "grid",
      bg_color = theme_background(),
      -- Closing the overview lands on the workspace under the cursor.
      exit_on_hovered = true,
      gestures = {
        enabled = true,
        -- 3 fingers belong to the workspace switcher (hypr/ws-switcher.lua).
        open_fingers = 4,
        open_distance = 300,
        open_positive = true, -- swipe up opens
        move_fingers = 4,
        move_distance = 300,
      },
    },
  },
})
