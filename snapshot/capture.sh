#!/bin/sh
# Copies everything the rice needs that lives OUTSIDE ~/.config into
# ~/.config/snapshot/, so the dotcachy repo alone can rebuild this machine.
# Re-run before committing:  sh ~/.config/snapshot/capture.sh
set -eu
S="$HOME/.config/snapshot"
L="$HOME/.local/share"

# Packages (explicitly installed). Native = repos, foreign = AUR / local builds.
mkdir -p "$S/packages"
pacman -Qqen > "$S/packages/pacman-native.txt"
pacman -Qqem > "$S/packages/pacman-foreign.txt"
command -v flatpak >/dev/null && flatpak list --app --columns=application > "$S/packages/flatpak.txt" || true

# ~/.local/share bits that aren't reinstallable from a package
rm -rf "$S/local-share" && mkdir -p "$S/local-share/applications" "$S/local-share/icons" "$S/local-share/fonts" "$S/local-share/graphite"
cp "$L"/applications/webapp-*.desktop "$S/local-share/applications/"
cp -r "$L/icons/webapps" "$S/local-share/icons/"
cp -r "$L/color-schemes" "$S/local-share/"
cp -r "$L/graphite/." "$S/local-share/graphite/"
cp -r "$L/fonts/Recursive" "$S/local-share/fonts/"

# Home dotfiles (no .gitconfig: it holds your email and credential helper)
rm -rf "$S/home" && mkdir -p "$S/home/.icons/default"
cp "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$S/home/"
cp "$HOME/.icons/default/index.theme" "$S/home/.icons/default/"

# System files the rice changed
rm -rf "$S/etc" && mkdir -p "$S/etc/greetd"
cp /etc/greetd/config.toml "$S/etc/greetd/"

echo "snapshot updated: $S"
