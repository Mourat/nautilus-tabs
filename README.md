# nautilus-tabs

[Русская версия](README.ru.md)

![Nautilus with one tab and a "+" button in the top row](docs/one-tab.png)

nautilus-tabs puts the tabs of Nautilus (GNOME Files) in the top row of the window, as in File Explorer of Windows 11.

- The tab bar is visible even when only one tab is open.
- A "+" button next to the last tab opens a new tab.
- The address bar, the arrows, the search and the view buttons are below the tabs, because they act on the active tab.

If there are too many tabs for the window, the row scrolls. The "+" button stays visible:

![Nautilus with many tabs](docs/many-tabs.png)

This is not a fork. Nautilus on your disk does not change, and it still gets updates from your distribution.

## Requirements

- Nautilus 51. It was tested with version 51.0.1 on Ubuntu 26.10 (Wayland).
- `python3` and `gresource`. On Ubuntu, `gresource` is in the package `libglib2.0-bin`.

The launcher looks for libadwaita in `/usr/lib/*/`, where Debian and Ubuntu install it. On other distributions, change `ADWAITA` at the top of the file `nautilus`.

With another version of Nautilus the changes may not fit. In that case the usual Nautilus opens, without the new tab row.

## Install

```sh
git clone https://github.com/Mourat/nautilus-tabs.git
cd nautilus-tabs
./install.sh
nautilus -q
```

`nautilus -q` closes all windows of Files. Wait until file copies are complete before you run it. The next window has the new layout.

The installer does not need `sudo`. It adds three files to your home folder:

- `~/.local/bin/nautilus`
- `~/.local/share/dbus-1/services/org.gnome.Nautilus.service`
- `~/.local/share/dbus-1/services/org.freedesktop.FileManager1.service`

If one of these files exists and another program created it, the installer stops and does not change it.

## Uninstall

```sh
./install.sh --uninstall
/usr/bin/nautilus -q
```

## How it works

GTK programs keep their window layout in resources inside the program file. GLib can read a resource from another file if the variable `G_RESOURCE_OVERLAYS` names it.

1. The launcher `~/.local/bin/nautilus` reads the layout from the installed Nautilus and libadwaita.
2. It changes the layout and writes it to `$XDG_RUNTIME_DIR/nautilus-tabs`.
3. It starts `/usr/bin/nautilus` with the changed layout.

The launcher does this at each start, so it always uses the layout of the installed version. The D-Bus service files make the desktop and other programs use the launcher too.

Programs that you open from Nautilus do not see the changed files. File dialogs of other programs keep their usual layout.

## Problems

If the new tab row does not appear, look for the reason in the log:

```sh
journalctl --user | grep nautilus-tabs
```

After you change the launcher, run `python3 test.py`.

## License

GPL-3.0-or-later, the same as Nautilus. See [LICENSE](LICENSE).

This project is not affiliated with GNOME.
