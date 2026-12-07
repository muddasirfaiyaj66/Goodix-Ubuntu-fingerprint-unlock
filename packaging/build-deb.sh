#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
version=$(sed -n 's/^readonly TOOL_VERSION="\([^"]*\)"/\1/p' "$repo_dir/fingerprint-setup" | head -n1)
[[ -n $version ]] || { echo "Could not detect TOOL_VERSION" >&2; exit 1; }

pkg="goodix-ubuntu-fingerprint-unlock"
dist_dir="$repo_dir/dist"
work=$(mktemp -d --tmpdir "${pkg}.XXXXXX")
trap 'rm -rf -- "$work"' EXIT

stage="$work/stage"
mkdir -p "$stage/DEBIAN" "$stage/usr/bin" "$stage/usr/share/applications" "$dist_dir"

install -m 0755 "$repo_dir/fingerprint-setup" "$stage/usr/bin/fingerprint-setup"
install -m 0755 "$repo_dir/fingerprint-gui"   "$stage/usr/bin/fingerprint-gui"

cat >"$stage/usr/share/applications/fingerprint-setup.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Fingerprint Setup
Comment=Manage Goodix 27c6:5503 fingerprint unlock on Ubuntu
Exec=/usr/bin/fingerprint-gui
Icon=auth-fingerprint
Terminal=false
Categories=Settings;System;
EOF
chmod 0644 "$stage/usr/share/applications/fingerprint-setup.desktop"

cat >"$stage/DEBIAN/control" <<EOF
Package: ${pkg}
Version: ${version}
Section: utils
Priority: optional
Architecture: all
Maintainer: Muddasir Faiyaj <muddasirfaiyaj66@gmail.com>
Homepage: https://github.com/muddasirfaiyaj66/Goodix-Ubuntu-fingerprint-unlock
Depends: bash, python3, python3-gi, gir1.2-gtk-3.0, gir1.2-gdkpixbuf-2.0, usbutils, git, curl, pkexec | policykit-1
Description: Touch-ID-style fingerprint unlock setup & GUI for Goodix 27c6:5503 on Ubuntu
 Guided installer and GTK3 GUI to enable fingerprint unlock, login, and sudo
 authentication on Ubuntu laptops with the Goodix 27c6:5503 sensor.
EOF

out_deb="$dist_dir/${pkg}_${version}_all.deb"
dpkg-deb --build --root-owner-group "$stage" "$out_deb"
dpkg-deb --info "$out_deb"
printf 'Built: %s\n' "$out_deb"
