# dotfiles

Personal config for my [Omarchy](https://omarchy.org/) machine, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Only files I've changed from Omarchy's defaults live here; everything else stays stock so Omarchy updates keep applying.

## Install

```bash
git clone git@github.com:pauljamesharper/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow --adopt bash ssh git hypr omarchy protonvpn emacs
stow --adopt --no-folding systemd   # systemd ignores a symlinked .d folder
git checkout .   # put my versions back over any defaults --adopt pulled in
```

Apps the configs expect:

```bash
omarchy pkg add flatpak proton-vpn-gtk-app
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub io.github.focustimerhq.FocusTimer
```

Virtual machines (KVM/QEMU, libvirt, virt-manager; adds me to the `libvirt` and `kvm` groups):

```bash
~/dotfiles/install/virt-manager.sh   # then log out and back in
```

## Packages

| Package | Files | What's changed |
|---|---|---|
| `hypr` | `~/.config/hypr/bindings.lua` | Vim-style keys (below), Nautilus as file manager, Emacs on `Super + Shift + N` |
| `omarchy` | `~/.config/omarchy/shell.json` | World clock cities (Phnom Penh, LA, NY, London, Dubai), Superwhisper in the tray, Focus Timer widget right of the weather |
| | `~/.config/omarchy/bar/scripts/focustimer` | Script behind the Focus Timer bar widget |
| | `~/.config/omarchy/defaults/agent` | Default AI agent: `claude` |
| `git` | `~/.config/git/config` | Omarchy's git defaults plus my name and email |
| `bash` | `~/.bashrc` | Omarchy's bashrc plus `SSH_AUTH_SOCK` for the systemd ssh-agent |
| `ssh` | `~/.ssh/config` | `AddKeysToAgent yes`, `alteredcarbon` host (only the config; keys are never in this repo) |
| `emacs` | `~/.config/emacs/init.el`, `ews.el` (+ EWS manual text in `documents/`, without the book's images) | [Emacs Writing Studio](https://github.com/pprevos/emacs-writing-studio) with Omarchy's theme and font sync loaded first |
| `systemd` | `~/.config/systemd/user/emacs.service.d/graphical-session.conf` | Emacs daemon starts with the Hyprland session (not at login), so it gets `WAYLAND_DISPLAY` and the session `PATH` |
| `protonvpn` | `~/.config/autostart/proton.vpn.app.gtk.desktop` | Starts Proton VPN minimized at login |

## Keybindings

| Key | Action |
|---|---|
| `Super + H/J/K/L` | Focus window left / down / up / right |
| `Super + Shift + H/J/K/L` | Swap window left / down / up / right |
| `Super + /` | Keybindings cheatsheet (was `Super + K`) |
| `Super + Ctrl + /` | Monitor scaling up (was `Super + /`) |
| `Super + Y` / `Super + Alt + Y` | Cycle workspace layout forward / back (was `Super + L`) |
| `Super + U` | Toggle window split (was `Super + J`) |
| `Super + Shift + N` | `emacsclient -c` on the Emacs daemon (was the default editor) |

## Focus Timer widget

Sits right of the weather in the bar. Shows an egg icon, plus the remaining time while a session runs.

- **Click**: start, pause or resume (opens Focus Timer if it isn't running)
- **Right-click**: open the Focus Timer window
- **Middle-click**: stop

Breaks take over the screen with Focus Timer's full-screen break overlay (its default `screen-overlay` setting).

## Machine setup not in this repo

- **SSH agent:** `systemctl --user enable --now ssh-agent.socket`
- **Emacs daemon:** after stowing `systemd`, `systemctl --user daemon-reload && systemctl --user reenable --now emacs.service`
  (`reenable` moves the enable link from `default.target` to `graphical-session.target`).
- **Proton VPN:** in the app's settings, set *Connect at app startup* to **US** and turn on *Start minimized*.
  The app rewrites its own config file, so it isn't stowed.
- **Emacs:** `omarchy-emacs-setup` writes `omarchy.el`, `shell-bashrc` and `themes/` into `~/.config/emacs`; they're Omarchy-managed, so they aren't stowed.
  First launch installs the EWS packages from MELPA, so give it a minute.
- **Syncthing:** `~/Documents` syncs with `alteredcarbon` (folder ID `documents`). On each machine: `systemctl --user enable --now syncthing.service`,
  then pair the devices and share the folder (`syncthing cli config ...` or the web UI at http://127.0.0.1:8384). The config holds the device keys, so it isn't stowed.
  `~/Documents/.stignore` (not synced, so on both machines) skips Emacs `#auto-save#`, `backup~` and `.#lock` files.
- **Default browser:** Brave, set with Omarchy's default-browser setting (`mimeapps.list` gets rewritten, so it isn't stowed).
