# Zen browser

Zen browser settings for my Omarchy laptop. Other configs live on the `omarchy` branch.

## Install

```bash
git clone -b zen https://github.com/thearpankumar/dotfiles.git ~/dotfiles-zen
~/dotfiles-zen/install.sh
```

It copies `user.js` into the profile Zen starts with (backing up a different existing
`user.js` first). Restart Zen afterwards.

## Memory settings (`user.js`)

Zen used 4 to 5 GB of RAM across 20+ processes. Its default never unloads tabs:

| Setting | Value | Why |
|---|---|---|
| `browser.tabs.unloadOnLowMemory` | `true` | Zen ships `false`, so background tabs are never unloaded, even when RAM runs out |
| `browser.tabs.min_inactive_duration_before_unload` | `300000` | Only tabs idle 5 minutes or more are unloaded; they reload when opened |
| `dom.ipc.processCount` | `4` | Fewer web content processes than Firefox's 8: less RAM, a little less isolation between tabs |

Unloading starts only when RAM gets low, so usage can stay high until then.

## Also

- Use one ad blocker. uBlock Origin and AdGuard together each keep their own filter
  lists in memory; uBlock Origin alone is enough.
- Right-click a tab > Unload tab frees it at once.
- For timed unloading (not only on low RAM), including tabs in other Workspaces:
  [Zen Auto Tab Unloader](https://addons.mozilla.org/firefox/addon/zen-auto-tab-unloader/)
  (third-party, few reviews).
