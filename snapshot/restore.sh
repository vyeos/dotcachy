#!/bin/sh
# Rebuilds the dotcachy (Graphite) desktop on a fresh CachyOS install.
#
#   git clone https://github.com/vyeos/dotcachy ~/.config-dotcachy
#   # move/merge it into ~/.config (or: back up ~/.config, then clone straight into it)
#   sh ~/.config/snapshot/restore.sh
#
# To go back to the exact pre-winux state from a working checkout:
#   git -C ~/.config checkout pre-winux
set -eu
S="$HOME/.config/snapshot"
L="$HOME/.local/share"

echo "== packages"
sudo pacman -S --needed - < "$S/packages/pacman-native.txt"
if command -v paru >/dev/null; then paru -S --needed - < "$S/packages/pacman-foreign.txt"
elif command -v yay >/dev/null; then yay -S --needed - < "$S/packages/pacman-foreign.txt"
else echo "no AUR helper; install by hand: $(tr '\n' ' ' < "$S/packages/pacman-foreign.txt")"; fi
[ -s "$S/packages/flatpak.txt" ] && xargs -r flatpak install -y flathub < "$S/packages/flatpak.txt" || true

echo "== icon & cursor themes that were installed by hand"
# Papirus (+ folder colours) and Bibata were downloaded, not packaged.
sudo pacman -S --needed papirus-icon-theme || true
command -v papirus-folders >/dev/null && [ -f "$HOME/.config/papirus-folders" ] && papirus-folders -C "$(cat "$HOME/.config/papirus-folders")" || true
echo "   Bibata-Modern-Ice: install bibata-cursor-theme (AUR) or from github.com/ful1e5/Bibata_Cursor"
# Graphite-Wedge cursor is built from ~/.config/cursors/wedge
echo "   Graphite-Wedge cursor: build it from ~/.config/cursors/wedge (Go generator over Bibata, see main.go)"

echo "== ~/.local/share and home files"
mkdir -p "$L/applications" "$L/icons" "$L/fonts" "$L/graphite" "$HOME/.icons/default"
cp "$S"/local-share/applications/*.desktop "$L/applications/"
cp -r "$S/local-share/icons/webapps" "$L/icons/"
cp -r "$S/local-share/color-schemes" "$L/"
cp -r "$S/local-share/graphite/." "$L/graphite/"
cp -r "$S/local-share/fonts/Recursive" "$L/fonts/"
ln -sfn ../../../.config/noctalia/fonts "$L/fonts/Graphite"
cp "$S/home/.zshrc" "$S/home/.bashrc" "$S/home/.bash_profile" "$HOME/"
cp "$S/home/.icons/default/index.theme" "$HOME/.icons/default/"
fc-cache -f >/dev/null

echo "== login screen (Quickshell greeter under greetd)"
sudo sh "$HOME/.config/noctalia/greeter/install-quickshell.sh"
sudo sh "$HOME/.config/noctalia/greeter/install-quickshell.sh" enable

echo "== boot (limine / plymouth): see ~/.config/boot/install.sh, run it by hand if wanted"
echo "done. log out and back in."
