# Omarchy dotfiles

My configs for [Omarchy](https://omarchy.org/) (Arch Linux + Hyprland), on an ASUS Zenbook S14.
The older Hyprland/Waybar/Rofi setup lives on the `master` branch.

Each config folder maps to `~/.config/<folder>`; the loose files go straight into `~/.config/`.
Exceptions: `local/bin/` → `~/.local/bin/`, `systemd/user/` → `~/.config/systemd/user/`,
`etc/` → `/etc/`, `usr/` → `/usr/`.

## What's here

| Path | What |
|---|---|
| `hypr/` | Hyprland (Lua) overrides on top of Omarchy: keybindings, input (natural scroll), autostart |
| `hypr/hyprtasking.lua`, `local/bin/hyprtasking-build` | [hyprtasking](https://github.com/raybbian/hyprtasking) overview (like Windows Task View): 4-finger swipe up opens a grid of all workspaces and windows, swipe down closes. Background follows the current Omarchy theme. Built by hand, see below |
| `hypr/ws-switcher.lua`, `omarchy/plugins/ultron.wsswitcher/` | Workspace switcher on a 3-finger swipe, see below. Pure Lua gesture + shell plugin, so nothing to rebuild after Hyprland updates |
| `fish/` | fish shell: vi mode, aliases, functions, mise/zoxide/fzf, Starship, auto-starts tmux; `CTRL+V` pastes (fzf variable search moved to `CTRL+ALT+V`) |
| `starship.toml` | Starship prompt (teal theme) |
| `tmux/` | tmux: `C-Space` prefix, Nova theme, vim-tmux-navigator, resurrect/continuum, fish panes, image passthrough |
| `nvim/` | LazyVim + Omarchy theme sync, my old shortcuts, Claude Code, DAP, Rust, Markdown, Diffview, images |
| `ghostty/` | Ghostty terminal (default): 3px padding, launches fish → tmux |
| `mise/` | mise: `disable_tools = ["uv", "codex"]` so the standalone `~/.local/bin` copies are used instead of Omarchy's lazy mise ones (it was re-downloading uv on every `uv` call); pnpm pin |
| `omarchy/` | Omarchy shell/bar (screensaver off, lock after 5 min; now playing at the start of the right group; mic mute next to the speaker; display icon turns red while screen sharing), menu extensions, hooks |
| `omarchy/plugins/ultron.lock/` | Custom lock screen: current wallpaper (sharp, dark tint), big clock + date, Omarchy password box |
| `omarchy/plugins/ultron.workspaces/` | Clone of the workspaces widget: a workspace with windows shows `N:` and its apps' icons (up to 3), empty it shows its number. Icons come from each window's desktop entry; new apps are picked up live (rescans when the app list changes or an icon is missing) |
| `omarchy/plugins/ultron.notifications/` | Clone of Omarchy's notification service: every non-critical notification disappears after 3 seconds (critical ones wait to be dismissed); adds a `clearHistory` IPC for the notification centre |
| `omarchy/plugins/ultron.notifycenter/` | Bell inside the `<` tray drawer: left click lists past notifications with a Do Not Disturb switch, "Show recent on screen" and "Clear all" (empties the list and the screen); right click toggles Do Not Disturb. Reads the history Omarchy already keeps |
| `omarchy/plugins/ultron.elsewhen/` | Clone of the world clock: its panel opens centred under the clock instead of under the globe icon |
| `omarchy/plugins/ultron.nowplaying/` | Bar: now-playing title scrolling as a marquee while music plays. Left click opens previous / play-pause / next, right click plays/pauses, scroll skips. Reads MPRIS directly (user bar widgets can't reach Omarchy's media service); the built-in service stays on, so media keys keep working |
| `omarchy/plugins/ultron.microphone/` | Clone of the mic widget: click mutes/unmutes, turns red while any app is recording. Red is the theme's `red`, or a plain red when the theme's is grey (monochrome themes) |
| `omarchy/plugins/custom.monitor/` | Display panel (bar, right): adds a Mode row — Extend / Mirror / External only — when an external display is connected. Its icon turns red while any app (Teams, Meet, Discord…) shares the screen, detected from the `xdg-desktop-portal-hyprland` PipeWire node; theme red, or plain red on monochrome themes |
| `local/bin/omarchy-gamemode` | Game mode (`SUPER+F1`): no animations/blur/shadows, opaque windows, VRR, performance power, notifications paused; wallpaper and shortcuts unchanged |
| `local/bin/omarchy-login-wallpaper-sync`, `systemd/user/omarchy-login-wallpaper.*` | Copies the current desktop wallpaper for the SDDM login screen on every wallpaper/theme change |
| `usr/share/sddm/themes/omarchy-wallpaper/` + `etc/sddm.conf.d/zz-login-wallpaper.conf` | SDDM login theme: Omarchy password box on the desktop wallpaper, no logo |
| `usr/share/plymouth/themes/omarchy-black/` | Boot / disk-unlock screen: pure black, no logo, centred password box |
| `local/bin/omarchy-logind-lock-listener`, `systemd/user/omarchy-logind-lock.service` | Locks Omarchy on logind lock requests (lid closed on AC) |
| `etc/systemd/logind.conf.d/` | Lid closed on charger = lock only (agents keep running); on battery = suspend |
| `pacman/makepkg.conf` | Faster AUR builds: all cores, no tests/debug/LTO |
| `foot/`, `alacritty/`, `kitty/` | Other terminals |
| `btop/`, `zed/`, `herdr/`, `imv/`, `fcitx5/`, `wireplumber/`, `xdg-desktop-portal/`, `environment.d/`, `autostart/` | App configs |
| `xdg-terminals.list`, `mimeapps.list`, `chromium-flags.conf` | Default terminal, default apps, Chromium flags |

## Key shortcuts (Hyprland)

| Keys | Action |
|---|---|
| `SUPER + SPACE` | Omarchy menu |
| `SUPER + D` | App list |
| `SUPER + ALT + L` | Lock screen |
| `SUPER + F1` | Game mode on/off |
| `SUPER + V` / `SUPER + SHIFT + V` | Clipboard history / universal paste |
| `SUPER + SHIFT + T` | Microsoft Teams |
| `SUPER + SHIFT + W` | WhatsApp |
| `CTRL + SHIFT + ESC` | btop (task manager) |
| `SUPER + SHIFT + scroll` | Cycle and raise windows on the workspace |
| `SUPER + W` | Disabled (`SUPER + Q` closes windows) |
| `ALT + TAB` / `ALT + SHIFT + TAB` | Next / previous workspace (replaces window cycling) |
| 3-finger flick left / right | Next / previous workspace |
| 3-finger swipe and hold (any direction) | Workspace switcher: move the fingers to pick, lift to go there |
| 3-finger swipe, lift without moving | Workspace switcher stays open: swipe again, click, or arrows + Enter; Esc closes |
| 4-finger swipe up / down | Open / close the overview (hyprtasking) |
| Overview: left-drag / right click | Move a window to another workspace / go to that workspace (closing lands on the hovered workspace) |
| 4-finger swipe | hyprtasking "move" gesture |

## Restore

On a fresh Omarchy install:

```bash
git clone -b omarchy https://github.com/thearpankumar/dotfiles.git ~/dotfiles-omarchy
cd ~/dotfiles-omarchy
./install.sh            # configs, bar plugins, scripts, user services, fish/tmux, hyprtasking
./install.sh --system   # same, plus login theme, boot theme and lid behaviour (asks for sudo)
```

It backs up everything it replaces in `~/.config` to `~/.cache/dotfiles-backup-<date>.tar.gz`
first, and is safe to rerun. Afterwards press tmux prefix + I once, then log out and back in.

## Workspace switcher (3-finger swipe)

A 3-finger swipe in any direction opens a grid of every workspace that has windows: big
number, app icons, window count and live previews of its windows. Colours follow the current
Omarchy theme.

- Keep the fingers down and move them: the selection follows. Lift to switch to it.
- Lift without moving: the grid stays open. Then swipe again, click a card, or use the arrow
  keys and Enter. Esc or a click outside closes it.
- A quick flick left or right skips the grid and goes to the next / previous workspace.

Needs Hyprland 0.56 or newer (Lua live gestures); `install.sh` warns on older versions.

`hypr/ws-switcher.lua` reads the touchpad through Hyprland's Lua live-gesture API (0.56+) and
writes the steps to `$XDG_RUNTIME_DIR/omarchy-ws-switcher`. The `ultron.wsswitcher` shell plugin
watches that file and draws the grid. No compiled plugin, so nothing to rebuild after updates.
Previews capture only while the grid is open.

Tune it for your touchpad in the `settings` block at the top of `hypr/ws-switcher.lua` (saving
reloads Hyprland):

| Setting | Default | What |
|---|---|---|
| `fingers` | `3` | Fingers for the swipe (hyprtasking uses 4) |
| `sensitivity` | `1.0` | Higher = less finger travel per card. ~1.5 for a small touchpad, ~0.7 if it feels jumpy |
| `step_x`, `step_y` | `110`, `90` | Finger travel per card sideways / vertically, at sensitivity 1.0 |
| `flick` | `true` | `false`: every swipe opens the grid |
| `flick_ms`, `flick_distance` | `300`, `60` | A flick is over within this time and moves at least this far sideways |
| `flick_direction` | `1` | `1`: fingers left = next workspace; `-1` reverses it |

After editing the plugin's QML, run `omarchy restart shell` (hot reload can leave it stale).
`node omarchy/plugins/ultron.wsswitcher/test.js` checks the selection logic.

## hyprtasking (overview plugin)

Hyprland plugins must match the running compositor exactly, and Omarchy ships no
`hyprpm` and there is no AUR package, so it is built from source:

```bash
sudo pacman -S --needed meson ninja jq
hyprtasking-build        # clones to ~/.local/src/hyprtasking, picks the commit pinned
                         # for your Hyprland in hyprpm.toml, installs
                         # ~/.local/lib/hyprland/libhyprtasking.so
```

Then log out and back in. `hypr/hyprtasking.lua` loads the plugin only if that file
exists, so the rest of the config works without it.

**Rerun `hyprtasking-build` after every Hyprland update**, then log out and in. Until then the
overview just doesn't open: Hyprland refuses a plugin built for another version ("API version
mismatch") instead of crashing. If upstream has no pin for the new Hyprland yet, the script says so.

The build applies a local fix, `local/share/hyprtasking/swipe-end.patch` (installed to
`~/.local/share/hyprtasking/`). Upstream cancels the swipe-end event, so Hyprland 0.56 never clears
its active trackpad gesture, and a 3-finger pinch right after a 3-finger swipe segfaults Hyprland.
Drop the patch once upstream fixes `on_swipe_end` in `src/main.cpp`.

If an Omarchy update ever breaks one of the cloned bar plugins (they're copies of built-ins),
`omarchy plugin disable <id>` (e.g. `ultron.workspaces`) brings the built-in back.

Symlinks such as `nvim/lua/plugins/theme.lua` and `btop/themes/current.theme` point into
`~/.local/state/omarchy/current/theme/`, so apps follow whatever Omarchy theme is active.

Not included on purpose: browser profiles, `gh` credentials, git identity, and app data.
