#!/bin/sh
# Usage: ./install.sh [--uninstall]. Changes only files of the current user.
set -eu
cd "$(dirname "$0")"
bin="${HOME:?}/.local/bin/nautilus"
services="${XDG_DATA_HOME:-$HOME/.local/share}/dbus-1/services"

# Never overwrite or delete files that this project did not create.
for file in "$bin" "$services/org.gnome.Nautilus.service" "$services/org.freedesktop.FileManager1.service"; do
    if [ -e "$file" ] && ! grep -q nautilus-tabs "$file"; then
        echo "Not created by nautilus-tabs, stopping: $file" >&2
        exit 1
    fi
done

if [ "${1:-}" = --uninstall ]; then
    rm -f "${services:?}/org.gnome.Nautilus.service"
    rm -f "${services:?}/org.freedesktop.FileManager1.service"
    rm -f "${HOME:?}/.local/bin/nautilus"
    result="Removed."
else
    command -v gresource >/dev/null || { echo "Install libglib2.0-bin first." >&2; exit 1; }
    mkdir -p "$HOME/.local/bin" "$services"
    install -m 755 nautilus "$bin"
    for name in org.gnome.Nautilus org.freedesktop.FileManager1; do
        printf '# nautilus-tabs\n[D-BUS Service]\nName=%s\nExec=%s --gapplication-service\n' "$name" "$bin" \
            >"$services/$name.service"
    done
    result="Installed."
fi
gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus \
    --method org.freedesktop.DBus.ReloadConfig >/dev/null
echo "$result Run 'nautilus -q' (it closes all Files windows) to apply."
