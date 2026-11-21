# breeze-onyx

Breeze with one neutral dark palette, used by every toolkit: Plasma/Qt,
qt5ct/qt6ct, GTK 2/3/4 and libadwaita.

```sh
./install.sh            # build, install into ~/.local and apply
./install.sh --no-apply # build and install only
./uninstall.sh          # revert and remove
```

A home install needs no root. For every user of the machine, install the
files once (as a package does) and let each user apply them:

```sh
sudo ./install.sh --prefix /usr   # or DESTDIR=pkg ./install.sh --prefix /usr
breeze-onyx apply                 # as each user; breeze-onyx revert undoes it
```

## Palette

All colors live in [`palette`](palette), including the 16 terminal colors. Edit it and run `./install.sh`
again. The templates in `src/` only contain `%%TOKEN%%` placeholders.

| Token        | Hex       | Used for                                   |
|--------------|-----------|--------------------------------------------|
| `VIEW`       | `#121212` | lists, text fields, editors                |
| `WINDOW`     | `#151515` | windows, toolbars, headers, titlebars      |
| `ALT`        | `#1e1e1e` | alternate rows, sidebars, dialogs          |
| `BUTTON`     | `#262626` | buttons, tooltips, popovers                |
| `INSENS_BG`  | `#1c1c1c` | disabled widgets                           |
| `BORDER`     | `#4f4f4f` | frames and outlines                        |
| `BORDER_DIM` | `#2b2b2b` | disabled outlines                          |
| `FG` / `FG_INACTIVE` / `FG_DISABLED` | `#fcfcfc` / `#a1a1a1` / `#636363` | text |
| `ACCENT` / `ACCENT_DIM` | `#3daee9` / `#1e5774` | selection, focus (Breeze blue) |

Surfaces go from deepest to highest: content → window → alternate → button.
Everything is plain gray with no blue tint. Upstream Breeze's blue-gray
buttons and tooltips are what made the first version look off on a black
background.

## What gets installed

`install.sh` puts the files under its prefix (`~/.local`, or `/usr`):

| Target          | File under `<prefix>/share`                       | Picked up by |
|-----------------|---------------------------------------------------|--------------|
| GTK 2/3/4       | `themes/Breeze-Onyx/`                             | every GTK app |
| Plasma / Qt     | `color-schemes/BreezeOnyx.colors`                 | Qt apps on Plasma (Plasma also passes it on to GTK) |
| qt5ct / qt6ct   | `qt{5,6}ct/colors/BreezeOnyx.conf`                | Qt apps on every other desktop |
| Konsole         | `konsole/Breeze-Onyx.colorscheme`                 | KDE terminal |
| Xfce Terminal   | `xfce4/terminal/colorschemes/BreezeOnyx.theme`    | pick it under Preferences → Colors |
| the rest        | `breeze-onyx/`: libadwaita CSS, Ptyxis palette, `palette` | `breeze-onyx apply` |

and `<prefix>/bin/breeze-onyx`. libadwaita and the terminals only read
what is in each user's home, so `breeze-onyx apply` adds that there:

| Target          | In your home                                      | Picked up by |
|-----------------|---------------------------------------------------|--------------|
| libadwaita      | `~/.config/gtk-4.0/breeze-onyx.css`, imported from `gtk.css` | Nautilus, Text Editor, Easy Effects... (Flatpak too) |
| Konsole         | `~/.local/share/konsole/Breeze-Onyx.profile`      | KDE terminal |
| GNOME Terminal  | a "Breeze Onyx" profile in dconf                  | GNOME Terminal |
| Ptyxis          | `~/.local/share/org.gnome.Ptyxis/palettes/breeze-onyx.palette` | GNOME's newer terminal (Flatpak too) |

Terminals are set up only when present. The Konsole and GNOME Terminal
profiles start as a copy of your current default profile (font,
scrollback...), with only the colors changed. GNOME Console (kgx) has no
custom colors, so it can't be themed. The libadwaita and Ptyxis files are
copies: after an update that changes colors, run `breeze-onyx apply` again.

## How it gets applied

Each desktop keeps the GTK theme setting in a different place, so
`breeze-onyx apply` sets all of them that exist:

| Where                                   | Covers |
|-----------------------------------------|--------|
| `~/.config/gtk-{3,4}.0/settings.ini`    | GTK 3/4 everywhere, including tiling WMs (Sway, Hyprland, i3) |
| `~/.gtkrc-2.0`                          | GTK 2 |
| `gsettings` (`org.gnome`, `org.cinnamon`, `org.mate`) | GNOME, Budgie, Pantheon, Cinnamon, MATE, and Flatpak apps through the portal; also sets dark mode for libadwaita |
| `xfconf-query`                          | Xfce |
| `plasma-apply-colorscheme`              | Plasma: Qt apps, plus GTK through kde-gtk-config |
| `qt5ct`/`qt6ct` config + `QT_QPA_PLATFORMTHEME` | Qt outside Plasma. The variable goes in `~/.config/environment.d/` (systemd) and `~/.profile` (everything else). Uses the Breeze style if installed, otherwise Fusion. Skipped if neither qt5ct nor qt6ct is installed. |
| Konsole / GNOME Terminal / Ptyxis       | the Onyx profile or palette becomes the default; `breeze-onyx revert` restores your previous one |
| `flatpak override --user`               | Flatpak apps get read-only access to the theme, the GTK config and `kdeglobals`. Flatpak apps can't see `/usr/share`, so with a `/usr` install they keep their own GTK 3 theme; libadwaita apps are still themed |

The libadwaita file is added to `~/.config/gtk-4.0/gtk.css` as a single
`@import` line, so anything else in that file stays as it is.
`breeze-onyx revert` (run by `uninstall.sh`) reverses all of the above
except the read-only Flatpak permissions.

## Notes

- Outside Plasma, Qt needs `qt6ct` (and `qt5ct` for Qt5 apps). Install
  them first, e.g. `apt install qt6ct qt5ct`, `pacman -S qt6ct qt5ct`,
  `dnf install qt6ct qt5ct`.
- Log out and back in after the first install. Later reinstalls only need
  apps restarted.
- GNOME Shell's own panel and menus aren't themed. They're already dark.
- The GTK2/titlebar PNGs in `src/gtk/assets` were recolored once to the
  palette's grays. Editing `palette` doesn't change them.

## License

LGPL-2.1-or-later, see `LICENSE`. `src/gtk/` is based on KDE's
[breeze-gtk](https://invent.kde.org/plasma/breeze-gtk), and the color
scheme follows KDE's [breeze](https://invent.kde.org/plasma/breeze)
Breeze Dark layout. Both are © The KDE development team, LGPL-2.1-or-later.
This project changes only their colors.
