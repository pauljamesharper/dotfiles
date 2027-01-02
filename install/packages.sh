#!/bin/bash
# Install every Arch and Flatpak package these dotfiles expect.
# Run before stowing. Safe to re-run: each step is skipped if already done.
# Virtual machines are separate: install/virt-manager.sh
set -euo pipefail

installed() { pacman -Q "$1" &>/dev/null; }
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

# Arch packages without an Omarchy installer
#   stow:               links this repo into ~
#   flatpak:            for Focus Timer, Bazaar and ZapZap (below)
#   syncthing:          ~/Documents sync with alteredcarbon
#   hunspell-en_au:     EWS spell-check (ews-hunspell-dictionaries is en_AU)
#   inkscape:           EWS paperback export: the LaTeX svg package converts SVGs with it
#   gimp:               image editing
#   aria2:              download manager (aria2c)
#   transmission-gtk:   BitTorrent client
#   mpv:                media player (also Anki audio playback)
#   anki:               spaced repetition flashcards
#   vdirsyncer:              CalDAV/CardDAV sync (pairs with EteSync-DAV and Google)
#   python-aiohttp-oauthlib: Google OAuth2 support for vdirsyncer
#   khard:                   CLI CardDAV address book
#   khal:                    CLI CalDAV calendar
#   protonmail-bridge-core:  headless Proton Mail IMAP/SMTP bridge (ships protonmail-bridge.service)
#   isync:                   IMAP/Maildir sync (mbsync)
#   msmtp:                   SMTP client for sending mail
omarchy-pkg-add stow flatpak syncthing hunspell-en_au inkscape gimp aria2 transmission-gtk mpv anki vdirsyncer python-aiohttp-oauthlib khard khal protonmail-bridge-core isync msmtp

# mu / mu4e: Maildir indexer and Emacs mail client (AUR).
# Remove the preinstalled HEY email web app launcher (hypr: Super + Shift + E).
omarchy-pkg-aur-add mu
if [[ -f ~/.local/share/applications/HEY.desktop ]]; then
  OMARCHY_REMOVE_NOTIFY=false omarchy webapp remove HEY
fi

# Full TeX Live (texlive-meta is every collection; texlive-lang is the language packs).
# EWS PDF export needs latex, pdflatex, bibtex, dvipng; the paperback class
# needs memoir (publishers), ebgaramond and ccicons (fontsextra). Several GB.
mapfile -t texlive_lang < <(pacman -Sgq texlive-lang)
omarchy-pkg-add texlive-meta "${texlive_lang[@]}"

# Nautilus replaces Folio (hypr: Super + Shift + F). Both ship
# org.freedesktop.FileManager1.service, so Folio has to go first.
# Without Folio, file-open dialogs fall back to the GTK portal.
if installed folio; then
  omarchy-pkg-drop folio
fi
omarchy-pkg-add nautilus
xdg-mime default org.gnome.Nautilus.desktop inode/directory

# Emacs with Omarchy theme and font sync (hypr: Super + Shift + N, emacs, systemd).
# The first daemon start downloads the EWS packages from MELPA: give it a minute.
if ! installed omarchy-emacs; then
  omarchy install editor emacs
fi

# Superwhisper (omarchy: tray panel). Only on first install: the installer
# resets the recording shortcut.
if ! installed superwhisper-bin; then
  omarchy install dictation superwhisper
fi

# Coding agents: Claude Code (omarchy: default agent) and Antigravity
omarchy install ai cli claude
omarchy install ai cli agy

# Focus Timer (omarchy: bar widget), from Flathub
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user --noninteractive flathub io.github.focustimerhq.FocusTimer

# Bazaar: app store for browsing and installing Flatpaks, from Flathub
flatpak install --user --noninteractive flathub io.github.kolunmi.Bazaar

# ZapZap: WhatsApp desktop client, from Flathub
flatpak install --user --noninteractive flathub com.rtosta.zapzap

# Other apps both machines have
#   gparted:  partition editor
#   usbutils: lsusb
#   fwupd:    firmware updates (omarchy update firmware)
omarchy-pkg-add gparted usbutils fwupd

# Caps Lock: tap = Escape, hold = Control via keyd.
# hypr/input.lua clears Omarchy's shift_caps_compose XKB option so keyd sees
# the raw key. keyd does not own /etc/keyd/default.conf, so updates leave it.
omarchy-pkg-add keyd
sudo install -Dm0644 "$script_dir/keyd.conf" /etc/keyd/default.conf
sudo systemctl enable --now keyd
sudo systemctl restart keyd

# Emacs keybindings in Brave (and Brave web apps) via xremap, chained after
# keyd's virtual keyboard. Runs as systemd/xremap.service after re-login.
omarchy-pkg-aur-add xremap-hypr-bin
sudo install -Dm0644 "$script_dir/xremap.rules" /etc/udev/rules.d/99-xremap.rules
sudo udevadm control --reload-rules
sudo udevadm trigger --sysname-match=uinput
sudo usermod -aG input "$USER"

# Proton VPN: CLI auto-connects to US at login via systemd/protonvpn.service.
# Ensure the daemon is enabled, remove any old GUI autostart entry, and enable
# the user service if systemd dotfiles are already stowed.
omarchy-pkg-add proton-vpn-cli proton-vpn-gtk-app
sudo systemctl enable --now proton.VPN.service
rm -f ~/.config/autostart/proton.vpn.app.gtk.desktop
if [[ -f ~/.config/systemd/user/protonvpn.service ]]; then
  systemctl --user daemon-reload
  systemctl --user enable protonvpn.service
fi

# Native Discord and Telegram (hypr: Super + Shift + D, Super + Shift + T).
# Remove any Discord web app launcher so only the native client appears.
for desktop in ~/.local/share/applications/[Dd]iscord.desktop; do
  if [[ -f $desktop ]] && grep -q '^Exec=.*\(omarchy-launch-webapp\|omarchy-webapp-handler\)' "$desktop"; then
    OMARCHY_REMOVE_NOTIFY=false omarchy webapp remove "$(basename "${desktop%.desktop}")"
  fi
done
omarchy-pkg-add discord telegram-desktop

# KDE Connect: phone pairing, notifications, clipboard and file sharing.
# ufw blocks it by default: open its ports (1714-1764 TCP/UDP, the KDEConnect
# app profile the package ships) to the home LAN and Tailscale only.
# Proton VPN needs nothing extra: its kill switch is a route, not a firewall
# rule, and the 192.168.1.0/24 route still wins over it, so LAN traffic never
# enters the tunnel. Re-running skips rules that already exist.
omarchy-pkg-add kdeconnect
sudo ufw allow from 192.168.1.0/24 to any app KDEConnect comment kdeconnect-lan
sudo ufw allow in on tailscale0 to any app KDEConnect comment kdeconnect-tailscale

# EteSync-DAV: local CalDAV/CardDAV bridge for EteSync (http://localhost:37358).
# Downloads the prebuilt binary from GitHub Releases per
# https://github.com/etesync/etesync-dav/wiki/Installing-EteSync-DAV-on-Linux.
# Runs via systemd/etesync-dav.service; enable and start if systemd is stowed.
if [[ ! -x /usr/local/bin/etesync-dav ]]; then
  case "$(uname -m)" in
    x86_64)  etesync_arch=amd64 ;;
    aarch64) etesync_arch=arm64 ;;
    *) echo "Unsupported architecture for etesync-dav: $(uname -m)" >&2; exit 1 ;;
  esac
  (
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT
    echo "Downloading etesync-dav (linux-${etesync_arch})..."
    curl -fL --progress-bar "https://github.com/etesync/etesync-dav/releases/latest/download/linux-${etesync_arch}-etesync-dav" -o "$tmp"
    sudo install -Dm0755 "$tmp" /usr/local/bin/etesync-dav
  )
fi
if [[ -f ~/.config/systemd/user/etesync-dav.service ]]; then
  systemctl --user daemon-reload
  systemctl --user enable --now etesync-dav.service
fi

# Steam, with the graphics drivers for this machine. Only on first install:
# the installer launches Steam when it's done.
if ! installed steam; then
  omarchy install gaming steam
fi

# Extra Omarchy themes. Skip if already installed so re-runs don't re-clone
# or switch the active theme.
for spec in \
  "matrix https://github.com/bjarneo/omarchy-matrix-theme" \
  "giants https://github.com/dhh/omarchy-giants-theme" \
  "cyber-steampunk https://github.com/vanntastic/omarchy-cyber-steampunk-theme" \
  "modus-vivendi https://github.com/codingquark/omarchy-modus-vivendi-theme" \
  "modus-operandi https://github.com/codingquark/omarchy-modus-operandi-theme"
do
  read -r name url <<<"$spec"
  if [[ ! -d ~/.config/omarchy/themes/$name ]]; then
    omarchy theme install "$url"
  fi
done

# Default apps: Brave, Alacritty, Emacs, Superwhisper; Nautilus for folders (above)
if [[ $(omarchy default browser) != brave ]]; then
  omarchy default browser --install brave
fi
if [[ $(omarchy default terminal) != alacritty ]]; then
  omarchy default terminal --install alacritty
fi
if [[ $(omarchy default editor) != emacs ]]; then
  omarchy default editor --install emacs
fi
if [[ $(omarchy default dictation) != superwhisper ]]; then
  omarchy default dictation superwhisper
fi

# SSH agent: Omarchy's gcr-ssh-agent (bash/.bashrc points SSH_AUTH_SOCK at it).
# OpenSSH's own agent would be a second, unused one.
if systemctl --user -q is-enabled ssh-agent.socket 2>/dev/null; then
  systemctl --user disable --now ssh-agent.socket
fi
if ! systemctl --user -q is-enabled gcr-ssh-agent.socket 2>/dev/null; then
  omarchy-setup-security-ssh-agent
fi

echo "Done. Next: stow the configs (see README), then the machine setup steps."
