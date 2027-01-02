# dotfiles

Personal config for my [Omarchy](https://omarchy.org/) machine, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Only files I've changed from Omarchy's defaults live here; everything else stays stock so Omarchy updates keep applying.

## Install

```bash
git clone git@github.com:pauljamesharper/dotfiles.git ~/dotfiles
cd ~/dotfiles
install/packages.sh   # apps the configs expect (below); safe to re-run
stow --adopt alacritty bash ssh git hypr omarchy protonvpn xremap vdirsyncer khard khal isync msmtp
stow --adopt --no-folding emacs     # link only my files; Emacs writes elpa/ etc. into the real ~/.config/emacs
stow --adopt --no-folding systemd   # systemd ignores a symlinked .d folder
git checkout .   # put my versions back over any defaults --adopt pulled in
```

### Apps the configs expect

`install/packages.sh` installs all of these, using Omarchy's installer where there is one:

| App | Needed by | Installed with |
|---|---|---|
| GNU Stow | Linking this repo into `~` | `omarchy pkg add stow` |
| keyd | Caps Lock tap = Escape, hold = Control | `omarchy pkg add keyd`, plus `/etc/keyd/default.conf` from `install/keyd.conf` |
| xremap | Emacs keybindings in Brave & Brave web apps (chained after `keyd`) | `omarchy pkg aur add xremap-hypr-bin`, plus `/etc/udev/rules.d/99-xremap.rules` and `input` group |
| Nautilus | `hypr`: `Super + Shift + F` | `omarchy pkg add nautilus`, after dropping Folio |
| Emacs | `hypr`: `Super + Shift + N`, `emacs`, `systemd` | `omarchy install editor emacs` |
| Hunspell `en_AU` | `emacs`: EWS spell-check | `omarchy pkg add hunspell-en_au` |
| TeX Live (full) | `emacs`: EWS PDF and paperback export | `omarchy pkg add texlive-meta` plus the `texlive-lang` group (several GB) |
| Inkscape | `emacs`: SVG images in paperback export | `omarchy pkg add inkscape` |
| GIMP | Image editing | `omarchy pkg add gimp` |
| aria2 | Downloads (`aria2c`) | `omarchy pkg add aria2` |
| Transmission | BitTorrent client | `omarchy pkg add transmission-gtk` |
| mpv | Media player (also Anki audio playback) | `omarchy pkg add mpv` |
| Anki | Spaced repetition flashcards | `omarchy pkg add anki` |
| Superwhisper | `omarchy`: tray panel | `omarchy install dictation superwhisper` |
| Focus Timer | `omarchy`: bar widget | Flatpak from Flathub (`io.github.focustimerhq.FocusTimer`) |
| Bazaar | Browsing and installing Flatpaks | Flatpak from Flathub (`io.github.kolunmi.Bazaar`) |
| ZapZap | WhatsApp desktop client | Flatpak from Flathub (`com.rtosta.zapzap`) |
| Claude Code | `omarchy`: default agent | `omarchy install ai cli claude` |
| Proton VPN | `protonvpn`, `systemd`: auto-connects to US at login via CLI | `omarchy pkg add proton-vpn-cli proton-vpn-gtk-app` |
| Syncthing | `~/Documents` sync (setup below) | `omarchy pkg add syncthing` |
| Antigravity CLI | Second coding agent | `omarchy install ai cli agy` |
| Steam | Games | `omarchy install gaming steam` (picks the graphics drivers) |
| GParted, usbutils, fwupd | Disk partitioning, `lsusb`, firmware updates | `omarchy pkg add gparted usbutils fwupd` |
| KDE Connect | Phone pairing, notifications, file sharing | `omarchy pkg add kdeconnect`, plus ufw rules (below) |
| EteSync-DAV | `systemd`: local CalDAV/CardDAV bridge for EteSync | GitHub release binary to `/usr/local/bin/etesync-dav` |
| vdirsyncer, khard, khal | CLI CalDAV/CardDAV sync, contacts and calendar (EteSync + Google) | `omarchy pkg add vdirsyncer python-aiohttp-oauthlib khard khal` |
| Proton Mail Bridge (core) | `systemd`: headless Proton Mail IMAP/SMTP bridge | `omarchy pkg add protonmail-bridge-core` |
| isync (`mbsync`), msmtp | `isync`, `msmtp`: IMAP/Maildir sync and SMTP sending (Proton Mail Bridge + Gmail) | `omarchy pkg add isync msmtp` |
| mu (`mu4e`) | `emacs`: Maildir indexer and Emacs email client | `omarchy pkg aur add mu` |
| Discord, Telegram | `hypr`: `Super + Shift + D`, `Super + Shift + T` | `omarchy pkg add discord telegram-desktop` (removes any Discord web app launcher) |
| Extra themes (`matrix`, `giants`, `cyber-steampunk`, `modus-vivendi`, `modus-operandi`) | Omarchy theme picker | `omarchy theme install <repo-url>` |

It also sets the same default apps on every machine: Brave (browser), Alacritty (terminal), Emacs (editor), Superwhisper (dictation) and Nautilus (folders),
and turns on Omarchy's SSH agent (`gcr-ssh-agent`), turning off OpenSSH's `ssh-agent.socket` if it's on.

Nautilus and Folio both ship `org.freedesktop.FileManager1.service`, so they can't coexist: the script removes Folio and makes Nautilus open folders. Without Folio, file-open dialogs fall back to the GTK portal.

Virtual machines (KVM/QEMU, libvirt, virt-manager; adds me to the `libvirt` and `kvm` groups):

```bash
~/dotfiles/install/virt-manager.sh   # then log out and back in
```

## Packages

| Package | Files | What's changed |
|---|---|---|
| `alacritty` | `~/.config/alacritty/alacritty.toml` | Omarchy's Alacritty defaults with font size set to `11.5` |
| `hypr` | `~/.config/hypr/hyprland.lua`, `bindings.lua`, `input.lua` | Workspace rules (WS 2: OpenCode/DSH/Antigravity, WS 3: mu4e, WS 4: Discord/Slack, WS 5: Telegram), Vim-style keys (below), Nautilus as file manager, Emacs on `Super + Shift + N`, mu4e on `Super + Shift + E`, Discord on `Super + Shift + D`, Telegram on `Super + Shift + T`; clears Omarchy's `omarchy:shift_caps_compose` XKB option so keyd owns Caps Lock |
| `omarchy` | `~/.config/omarchy/shell.json` | World clock cities (Phnom Penh, LA, NY, London, Dubai), Superwhisper in the tray, Tailscale widget, Focus Timer widget right of the weather |
| | `~/.config/omarchy/bar/scripts/focustimer` | Script behind the Focus Timer bar widget |
| | `~/.config/omarchy/defaults/agent` | Default AI agent: `claude` |
| | `~/.config/omarchy/extensions/omarchy-menu.jsonc` | `Install > Flatpak` and `Remove > Flatpak` menu entries launching Bazaar |
| `git` | `~/.config/git/config` | Omarchy's git defaults plus my name and email |
| `bash` | `~/.bashrc` | Omarchy's bashrc plus `SSH_AUTH_SOCK` for Omarchy's `gcr-ssh-agent` |
| `ssh` | `~/.ssh/config` | `AddKeysToAgent yes`, `alteredcarbon` host (only the config; keys are never in this repo) |
| `emacs` | `~/.config/emacs/init.el`, `ews.el`, `lisp/ox-epub.el` (+ EWS manual text in `documents/`, without the book's images) | [Emacs Writing Studio](https://github.com/pprevos/emacs-writing-studio) with Omarchy's theme and font sync loaded first; `C-c w p` (`ews-org-insert-screenshot`) uses Omarchy's region screenshot instead of X11-only `maim`; loads a patched local `ox-epub.el` (warning-clean on Emacs 31) instead of the unmaintained MELPA package; starts `atomic-chrome` for editing Brave text fields via GhostText |
| `xremap` | `~/.config/xremap/config.yml` | Emacs navigation, mark/region (`C-Space`), editing, and `C-x` tab chords scoped to Brave and Brave web apps (`/^brave/`) |
| `systemd` | `~/.config/systemd/user/emacs.service.d/graphical-session.conf`, `xremap.service`, `protonvpn.service`, `protonmail-bridge.service`, `etesync-dav.service`, `flatpak-update.{service,timer}` | Emacs daemon, `xremap`, Proton VPN CLI auto-connect, and Proton Mail Bridge start with the Hyprland session (`graphical-session.target`); `etesync-dav` starts with `default.target`; daily Flatpak auto-updates |
| `protonvpn` | `~/.local/bin/protonvpn-autoconnect` | Waits for keyring & network and runs `protonvpn connect --country US` |
| `vdirsyncer` | `~/.config/vdirsyncer/config` | Syncs EteSync (via `etesync-dav`) and Google calendars & contacts into `~/.local/share/{calendars,contacts}/`, fetching credentials from `pass` |
| `khard` | `~/.config/khard/khard.conf` | CLI address book discovering synced EteSync and Google contact vdirs |
| `khal` | `~/.config/khal/config` | CLI calendar discovering synced EteSync and Google calendar vdirs |
| `isync` | `~/.config/isyncrc` | Syncs Proton Mail (via Bridge) and Gmail into `~/Mail/{proton,gmail}`, fetching passwords from `pass` |
| `msmtp` | `~/.config/msmtp/config` | SMTP client for Proton Mail (via Bridge, default) and Gmail, fetching passwords from `pass` |

## Keybindings

| Key | Action |
|---|---|
| `Caps Lock` tap / hold | `Escape` / `Control` (via keyd) |
| `Super + H/J/K/L` | Focus window left / down / up / right |
| `Super + Shift + H/J/K/L` | Swap window left / down / up / right |
| `Super + /` | Keybindings cheatsheet (was `Super + K`) |
| `Super + Ctrl + /` | Monitor scaling up (was `Super + /`) |
| `Super + Y` / `Super + Alt + Y` | Cycle workspace layout forward / back (was `Super + L`) |
| `Super + U` | Toggle window split (was `Super + J`) |
| `Super + Shift + N` | `emacsclient -c` on the Emacs daemon (was the default editor) |
| `Super + Shift + E` | `mu4e` in an `emacsclient` frame (was HEY email) |
| `Super + Shift + Alt + E` | Compose new email in `mu4e` (was HEY new email) |
| `Super + Shift + D` | Native Discord (focus if already open) |
| `Super + Shift + T` | Native Telegram (focus if already open; Activity moved to `Super + Shift + Alt + T`) |
| `Super + Shift + Alt + T` | Activity (`btop`, was `Super + Shift + T`) |

## Focus Timer widget

Sits right of the weather in the bar. Shows an egg icon, plus the remaining time while a session runs.

- **Click**: start, pause or resume (opens Focus Timer if it isn't running)
- **Right-click**: open the Focus Timer window
- **Middle-click**: stop

Breaks take over the screen with Focus Timer's full-screen break overlay (its default `screen-overlay` setting).

## Machine setup not in this repo

- **SSH agent:** Omarchy's `gcr-ssh-agent`, turned on by `install/packages.sh` (same as Setup → Security → SSH Agent in the Omarchy menu).
  The first use of the key asks for its passphrase in a dialog that can remember it in the keyring.
- **Emacs daemon:** after stowing `systemd`, `systemctl --user daemon-reload && systemctl --user reenable --now emacs.service`
  (`reenable` moves the enable link from `default.target` to `graphical-session.target`).
- **xremap (Emacs keys in Brave):** log out and back in once after `install/packages.sh` so the `input` group takes effect, then `systemctl --user daemon-reload && systemctl --user enable --now xremap.service`. In Brave, install **Vimium** (for `f`/`F`/`yf` link hints) and **GhostText** (connects to `atomic-chrome` on port `4001` to edit text fields in Emacs).
- **Flatpak auto-updates:** after stowing `systemd`, `systemctl --user daemon-reload && systemctl --user enable --now flatpak-update.timer`
  (updates user Flatpaks daily and removes unused runtimes; `omarchy update` doesn't touch Flatpaks).
- **Proton VPN:** sign in once with `protonvpn signin`, then after stowing `protonvpn` and `systemd`: `systemctl --user daemon-reload && systemctl --user enable --now protonvpn.service`.
- **EteSync-DAV:** after `install/packages.sh` and stowing `systemd`, `systemctl --user daemon-reload && systemctl --user enable --now etesync-dav.service` (also enabled automatically if `systemd` is already stowed when running `install/packages.sh`), then open `http://localhost:37358/.web/login/` to sign in.
- **vdirsyncer / khard / khal:** ensure `pass` contains `etesync`, `google/vdirsyncer/client_id`, and `google/vdirsyncer/client_secret`, then run `vdirsyncer discover && vdirsyncer sync && vdirsyncer metasync`. Optionally enable periodic sync with `systemctl --user enable --now vdirsyncer.timer`.
- **Proton Mail Bridge (core):** sign in once with `protonmail-bridge-core --cli` (`login`, then `info` for IMAP/SMTP credentials, then `exit`), then after stowing `systemd`: `systemctl --user daemon-reload && systemctl --user enable --now protonmail-bridge.service`.
- **isync (`mbsync`) / msmtp / mu (`mu4e`):** ensure `pass` contains `pjharper@hardhatcriticalrisk.com` (Bridge password) and `harper.paul.j@gmail.com` (Gmail App Password), export the Bridge TLS certificate to `~/.config/protonmail/bridge-v3/cert.pem` (`openssl s_client -starttls imap -connect 127.0.0.1:1143 </dev/null 2>/dev/null | openssl x509 -outform PEM > ~/.config/protonmail/bridge-v3/cert.pem`), create `mkdir -p ~/Mail/{proton,gmail}`, run `mbsync -a`, then initialize the index with `mu init --maildir=~/Mail --my-address=pjharper@hardhatcriticalrisk.com --my-address=harper.paul.j@gmail.com && mu index`.
- **Emacs:** `omarchy-emacs-setup` writes `omarchy.el`, `shell-bashrc` and `themes/` into `~/.config/emacs`; they're Omarchy-managed, so they aren't stowed.
  First launch installs the EWS packages from MELPA, so give it a minute.
- **Syncthing:** `~/Documents` syncs with `alteredcarbon` (folder ID `documents`). On each machine: `systemctl --user enable --now syncthing.service`,
  then pair the devices and share the folder (`syncthing cli config ...` or the web UI at http://127.0.0.1:8384). The config holds the device keys, so it isn't stowed.
  `~/Documents/.stignore` (not synced, so on both machines) skips Emacs `#auto-save#`, `backup~` and `.#lock` files.
- **KDE Connect firewall:** `install/packages.sh` opens ports 1714–1764 TCP/UDP (ufw's `KDEConnect` profile) to `192.168.1.0/24` and on `tailscale0`.
  It works with Proton VPN connected: the kill switch is a route (`pvpnksintrf0`), and the LAN route is more specific, so phone traffic stays off the tunnel.
  Only broadcasts to `255.255.255.255` go into the tunnel. That doesn't matter: the phone's own broadcasts still reach this machine, and pairing goes over the LAN.
- **Default apps:** set by `install/packages.sh` with Omarchy's default-app settings (`mimeapps.list` gets rewritten, so it isn't stowed).
