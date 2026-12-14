# Lyven Calendar on Linux

The main window uses Qt Quick and runs independently of Plasma. The optional **desktop widget** needs KDE Plasma 6. You can use the main app on a desktop without a system tray. On those desktops, leave the window open for reminders. Starting in the background will show the window if there is no tray.

## Choosing an installation

- On Bazzite and other image-based systems, the [Flatpak bundle](../flatpak/README.md) avoids changing the host system. It needs a compatible runtime and desktop portals.
- For a native installation, use Python 3.10–3.14 with venv and pip. On x86_64 the pinned Qt wheels require glibc 2.34 or later. Run `python3 installieren.py` from the extracted source directory as your regular user. Add `--with-widget` only for Plasma 6.
- Existing native and Flatpak installations use separate databases by default. Keep the same installation type when updating. Export a JSON backup before switching.

## Native system dependencies

These are package names for typical x86_64 desktop installations. Many will already be installed. The installer downloads PySide6 into its own virtual environment. Native reminders use `notify-send` and a running notification service.

### Ubuntu 24.04 and Debian 13

```bash
sudo apt install python3-venv libglib2.0-0t64 libdbus-1-3 libegl1 libgl1 libopengl0 libfontconfig1 libxkbcommon-x11-0 libxcb-cursor0 libxcb-icccm4 libxcb-keysyms1 libxcb-shape0 libxcb-randr0 libxcb-xfixes0 libxcb-sync1 libx11-xcb1 libxcb-xkb1 libxcb-render-util0 libnotify-bin
```

For Wayland, also check `libwayland-client0`, `libwayland-cursor0` and `libwayland-egl1`.

### Fedora 43

```bash
sudo dnf install python3 python3-pip glib2 dbus-libs libglvnd-glx libglvnd-egl libglvnd-opengl libxkbcommon-x11 libxcb xcb-util-cursor xcb-util-wm xcb-util-keysyms xcb-util-image xcb-util-renderutil fontconfig libnotify
```

### Arch Linux

On an up-to-date system with a supported Python version, install missing dependencies with pacman.

```bash
sudo pacman -S --needed python python-pip libglvnd libxkbcommon-x11 xcb-util-cursor xcb-util-wm xcb-util-keysyms xcb-util-image xcb-util-renderutil fontconfig libnotify
```

## Checking the installed app

Run the following inside your desktop session. The smoke test opens a window briefly and uses a temporary database.

```bash
~/.local/share/liquid-glass-planner/launch.sh --smoke-test
```

If Qt reports an xcb or Wayland plugin error, run the same command with `QT_DEBUG_PLUGINS=1` to identify missing shared libraries. On a Wayland session with XWayland available, try `QT_QPA_PLATFORM=xcb` for one launch. See [test coverage](../TESTING.md#linux-installation-checks) for the limits of automated testing.
