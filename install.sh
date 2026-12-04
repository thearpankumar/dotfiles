#!/bin/bash
# Put these dotfiles on a fresh Omarchy install. Safe to rerun.
# Everything it overwrites in ~/.config is backed up to ~/.cache first.
#   ./install.sh            user configs, plugins, scripts, services, hyprtasking
#   ./install.sh --system   also the login/boot themes and lid behaviour (sudo)
set -euo pipefail
cd "$(dirname "$0")"

step() { printf '\n==> %s\n' "$*"; }

user_dirs=()
for d in */; do
  case "$d" in etc/|usr/|local/|systemd/) continue ;; esac
  user_dirs+=("${d%/}")
done
loose=(starship.toml xdg-terminals.list mimeapps.list chromium-flags.conf)

step "Backing up what will be replaced"
mkdir -p "$HOME/.cache"
backup="$HOME/.cache/dotfiles-backup-$(date +%Y%m%d-%H%M%S).tar.gz"
existing=()
for p in "${user_dirs[@]}" "${loose[@]}"; do [[ -e $HOME/.config/$p ]] && existing+=("$p"); done
if ((${#existing[@]})); then
  tar -czf "$backup" -C "$HOME/.config" "${existing[@]}"
  echo "    $backup"
fi

step "Configs into ~/.config"
for d in "${user_dirs[@]}"; do cp -r "$d" "$HOME/.config/"; done
cp "${loose[@]}" "$HOME/.config/"

step "Scripts and user services"
mkdir -p "$HOME/.local/bin" "$HOME/.config/systemd/user"
cp local/bin/* "$HOME/.local/bin/"
mkdir -p "$HOME/.local/share/hyprtasking"
cp local/share/hyprtasking/* "$HOME/.local/share/hyprtasking/"
cp systemd/user/* "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable --now omarchy-logind-lock.service omarchy-login-wallpaper.path

step "Shell: fish + tmux plugins"
[[ $(getent passwd "$USER" | cut -d: -f7) == /usr/bin/fish ]] || chsh -s /usr/bin/fish
[[ -d $HOME/.config/tmux/plugins/tpm ]] || git clone -q https://github.com/tmux-plugins/tpm "$HOME/.config/tmux/plugins/tpm"

step "Bar plugins"
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
for p in omarchy/plugins/*/; do
  omarchy plugin enable "$(basename "$p")" >/dev/null 2>&1 || echo "    could not enable $(basename "$p")"
done
omarchy restart shell >/dev/null 2>&1 || true

step "hyprtasking overview plugin (4-finger swipe up)"
omarchy pkg add meson ninja jq
if hyprtasking-build; then
  echo "    built; log out and back in to load it"
else
  echo "    not built (see above); the rest of the config works without it"
fi
hyprctl reload >/dev/null

if [[ ${1:-} == --system ]]; then
  step "System files (login theme, boot theme, lid behaviour)"
  sudo cp -r usr/share/sddm/themes/omarchy-wallpaper /usr/share/sddm/themes/
  sudo cp -r usr/share/plymouth/themes/omarchy-black /usr/share/plymouth/themes/
  sudo install -d /etc/sddm.conf.d /etc/systemd/logind.conf.d
  sudo cp etc/sddm.conf.d/zz-login-wallpaper.conf /etc/sddm.conf.d/
  sudo cp etc/systemd/logind.conf.d/30-lid-on-ac-lock.conf /etc/systemd/logind.conf.d/
  sudo install -d -o "$USER" -g "$USER" -m 755 /var/lib/omarchy-login-wallpaper
  sudo systemctl kill -s HUP systemd-logind   # reload, never restart logind
  sudo plymouth-set-default-theme omarchy-black && sudo limine-update
fi

step "Done. In tmux press prefix + I once. Log out and back in."
