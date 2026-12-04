# Claude Code plugins

Plugins installed in Claude Code (user scope).

## Marketplaces

| Marketplace | Link |
|---|---|
| claude-plugins-official | https://github.com/anthropics/claude-plugins-official |
| ponytail | https://github.com/DietrichGebert/ponytail |
| caveman | https://github.com/JuliusBrussee/caveman |

## Plugins

| Plugin | Marketplace | What it does | Link |
|---|---|---|---|
| superpowers | claude-plugins-official (synced from claude.ai) | Skill library: brainstorming, TDD, debugging, plans | https://github.com/obra/superpowers |
| ponytail | ponytail | Makes Claude reuse existing code/stdlib before writing new code | https://github.com/DietrichGebert/ponytail |
| caveman | caveman | Ultra-terse replies to cut output tokens (`/caveman`, `/caveman-stats`); local hooks only, no telemetry | https://github.com/JuliusBrussee/caveman |
| frontend-design | claude-plugins-official | Distinctive, production-grade UI design | https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design |
| feature-dev | claude-plugins-official | Guided feature workflow with explore/architect/review agents | https://github.com/anthropics/claude-plugins-official/tree/main/plugins/feature-dev |
| code-review | claude-plugins-official | Multi-agent PR review | https://github.com/anthropics/claude-plugins-official/tree/main/plugins/code-review |
| security-guidance | claude-plugins-official | Warns about insecure code as it's written | https://github.com/anthropics/claude-plugins-official/tree/main/plugins/security-guidance |
| skill-creator | claude-plugins-official | Create and evaluate custom skills | https://github.com/anthropics/claude-plugins-official/tree/main/plugins/skill-creator |
| playwright | claude-plugins-official | Browser automation via Playwright MCP. **Disabled**: replaced by one shared server, see [Saving RAM](#saving-ram-one-shared-playwright-mcp) | https://github.com/microsoft/playwright-mcp |
| chrome-devtools-mcp | claude-plugins-official | Control/inspect live Chrome. **Disabled**: overlaps with Playwright, about 300 MB per session | https://github.com/ChromeDevTools/chrome-devtools-mcp |
| github | claude-plugins-official | GitHub MCP server (needs `GITHUB_PERSONAL_ACCESS_TOKEN`) | https://github.com/github/github-mcp-server |
| cc-plugin-you-should-know | builtin | Recommended: a side agent watches longer tasks and surfaces things you might miss above the prompt | Ships with Claude Code |

## Reinstall

```sh
claude plugin marketplace add anthropics/claude-plugins-official
claude plugin marketplace add DietrichGebert/ponytail
claude plugin marketplace add JuliusBrussee/caveman

claude plugin install ponytail@ponytail
claude plugin install caveman@caveman   # update: claude plugin update caveman@caveman
for p in superpowers frontend-design feature-dev code-review security-guidance skill-creator github; do
  claude plugin install "$p@claude-plugins-official"
done

# Built in: enable only, no install needed
claude plugin enable cc-plugin-you-should-know@builtin
```

GitHub plugin token (fish, `~/.config/fish/config.fish`):

```fish
set -gx GITHUB_PERSONAL_ACCESS_TOKEN (gh auth token)
```

## Saving RAM: one shared Playwright MCP

Every Claude Code session starts its own copy of each stdio MCP server. With the
`playwright` and `chrome-devtools-mcp` plugins that was about 500 MB per session (plus about
150 MB for headroom), so two sessions used about 1 GB on MCP servers alone.

Instead:

- `chrome-devtools-mcp` is not installed: it overlaps with Playwright.
- The `playwright` plugin is not installed either. One Playwright MCP server (about 220 MB)
  runs as a user service, and every session connects to it over HTTP.

```sh
cp claude/playwright-mcp.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now playwright-mcp.service
claude mcp add --transport http -s user playwright http://127.0.0.1:8931/mcp
claude mcp list   # playwright: http://127.0.0.1:8931/mcp (HTTP) - Connected
```

If the plugins are already installed, turn them off instead:
`claude plugin disable playwright@claude-plugins-official` and
`claude plugin disable chrome-devtools-mcp@claude-plugins-official`.

- It listens only on `127.0.0.1`, but any local program can drive the browser through it.
- Sessions share one browser, so two sessions automating at the same moment can collide.
- Upgrade: bump `@playwright/mcp@<version>` in the unit, then
  `systemctl --user daemon-reload && systemctl --user restart playwright-mcp`.
- Not working: `systemctl --user status playwright-mcp`.

## Headroom (context compression proxy)

[Headroom](https://github.com/chopratejas/headroom) sits between Claude Code and the API and compresses context.
Only the `proxy` extra is needed for Claude Code (`[all]` pulls OCR/embeddings/etc.).

```sh
uv tool install --python 3.13 "headroom-ai[proxy]"
headroom doctor          # health check
headroom wrap claude     # launch Claude Code through the proxy (127.0.0.1:8787)
```

Telemetry beacon is on by default; disabled in `~/.config/fish/config.fish`:

```fish
set -gx HEADROOM_TELEMETRY off
```

On Omarchy, `uv` is also a lazy mise tool; `disable_tools = ["uv"]` in `~/.config/mise/config.toml`
keeps the standalone `~/.local/bin/uv` (see the `omarchy` branch).

## Shift+Enter inside tmux

Terminals (alacritty/ghostty/foot) send Shift+Enter as CSI-u; tmux must pass it through.
Add to `~/.config/tmux/tmux.conf`:

```tmux
set -s extended-keys on
set -s extended-keys-format csi-u
set -as terminal-features ',*:extkeys'
```

## Status line

Shows `[CAVEMAN] model │ ctx % │  branch`. Script: [`statusline.sh`](statusline.sh)

The `[CAVEMAN]`/`[ULTRACAVE]`/`[MEGACAVE]` badge comes from the caveman plugin's own
`caveman-statusline.sh` (newest installed version); it is hidden when caveman is off or not installed.

```sh
cp claude/statusline.sh ~/.claude/statusline.sh && chmod +x ~/.claude/statusline.sh
```

Add to `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/statusline.sh"
}
```
