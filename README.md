# YavaOS dotfiles

A home-directory Hyprland and Quickshell desktop with personal rice and a bundled theme collection. The root `.config` and `.local` directories mirror paths under `$HOME`; it runs entirely from user configuration.

## Use

Copy the contents of `.config` and `.local` into the same directories in your home, preserving file permissions. Review files that already exist before replacing them. For example, from a clone:

```sh
cp -a .config/. "$HOME/.config/"
cp -a .local/. "$HOME/.local/"
```

Ensure `$HOME/.local/bin` is in your `PATH`. When launching Hyprland, select `~/.config/hypr/hyprland.lua` as its config. A UWSM session can read `~/.config/uwsm/env`, which sets the required paths. You need Hyprland with Lua config support, Quickshell, and the applications used by your chosen bindings and widgets; optional widgets can be disabled in `~/.config/yavaos/shell.json`.

## Customize

- Edit `~/.config/hypr` for monitors, input, window rules, bindings and autostart.
- Edit `~/.config/yavaos/shell.json` for the bar, launcher and desktop widgets.
- Add themes under `~/.config/yavaos/themes/<name>` and select one with `yavaos-theme-set <name>`. The bundled desktop starts with Catppuccin and Glass.
- Edit the menu at `~/.config/yavaos/yavaos-menu.jsonc`.
- Keep your own overrides in the personal configs; shared Hyprland defaults live in `~/.config/hypr/defaults` and theme templates in `~/.config/yavaos/themed`.

The copy commands overwrite matching files. Back up any existing configuration you want to keep before running them.

## Appearance

Theme switching requires Python 3.11 or newer. Install Inter, Vazirmatn,
VictorMono Nerd Font and Symbols Nerd Font Mono for the intended Latin,
Persian, terminal and icon glyphs. Yava Midnight specifies Papirus-Dark.

```sh
yavaos-theme-set yava-midnight
yavaos-appearance material
yavaos-appearance                 # show the active preset
```

| Preset     |   Bar | Window / panel radius | Surface opacity | Base motion |
| ---------- | ----: | --------------------: | --------------: | ----------: |
| `glass`    | 36 px |            12 / 18 px |             85% |      180 ms |
| `minimal`  | 28 px |              4 / 6 px |            100% |       90 ms |
| `material` | 40 px |            16 / 24 px |             96% |      240 ms |

The selected preset persists across palette changes.
To return to the bundled look, run `yavaos-theme-set catppuccin` followed by
`yavaos-appearance glass`. An existing wallpaper stays in place. Select
`01-lunar.jpg` in the background picker for the matching Midnight artwork.

Edit `~/.config/yavaos/appearance/<preset>.toml` and reapply the preset to
regenerate the shell and Hyprland settings. The shell still reads personal
overrides from `~/.config/yavaos/shell.toml` last. Bar dimensions scale with
font size. The opacity column applies to glassy bars and panel surfaces.
Explicit Hyprland toggles load last, including the reduced-motion setting.
Run `python3 tests/appearance.py` from the repository to check all palettes
and presets in a temporary home directory.

## Firefox theme

Run `yavaos-firefox-theme-setup` once to connect Firefox profiles to the
generated browser CSS. Firefox loads it on every start without an add-on or
signature. Restart Firefox once to enable `userChrome.css`; after later theme
changes, restart Firefox to pick up the new toolbar, tab, sidebar, and menu
colors.

For live colors without restarting Firefox, install the optional add-on in
`.config/yavaos/firefox-theme/`. It reads the generated
`~/.config/yavaos/current/theme/firefox-theme.json` through the native host
every two seconds and calls Firefox's theme API when it changes. Firefox
release builds require the add-on to be signed for permanent installation;
`about:debugging` can load it temporarily for development. The menu CSS is
separate from the live theme API and still needs a browser restart.

## Control center and wallpapers

Press **Super + F12** or click the network and audio cluster for quick settings.
The Wi-Fi and Bluetooth tiles toggle the radios. The tiles below them open
the full device panels. The volume label toggles mute. Brightness appears
when the focused display supports it. Keep the four compact device widgets
in `shell.json` so their controls and shortcuts remain available. Remove
`"compact": true` to show their individual bar buttons again.

Right-click the cluster or select **Notifications** to browse the ten most
recent archived notifications grouped by app. Click a group to expand it.
Clearing the archive leaves live popups alone.

**Super + Ctrl + Space** opens the searchable wallpaper picker. It includes
bundled theme backgrounds, `~/Pictures/Wallpapers` and per-theme folders
under `~/.config/yavaos/backgrounds/`. The regular picker preserves colors.

Choose **Wallpaper colors** in the control center or Style menu to generate
a dark palette from a still image. This requires Python Pillow
(`python-pillow` on Arch). The generated colors use Yava Midnight as a base
and survive appearance changes. Selecting a named theme restores its stock
colors. You can also apply a file directly with
`yavaos-wallpapers --dynamic "/path/to/image.jpg"`.

## Desktop tools

| Shortcut                 | Action                                                 |
| ------------------------ | ------------------------------------------------------ |
| Alt + Tab                | Switch windows across workspaces. Hold Alt and tap Tab to advance, Shift + Tab to go back, then release Alt to focus. Escape cancels. |
| Super + Tab or Super + F7 | Open the ten-workspace overview on the focused display |
| Super + F8               | Search desktop commands, settings and applications     |
| Super + Ctrl + H         | Choose a monitor profile                               |
| Super + V, then Ctrl + P | Pin or unpin the selected clipboard entry              |

In the overview press 1–9 or 0, click a window to focus it, or drag a window
to another workspace. Escape closes the overview. The grid takes a snapshot
of the window list when opened. Live thumbnails require Quickshell's
ScreencopyView and Hyprland toplevel export. Ambiguous titles use labels.
Clipboard pins stay above new copies. Delete and Clear History remove pins too.

Session and monitor profiles are independent. Run either command without
a profile name to print the current selection.

```sh
yavaos-profile session development
yavaos-profile monitor extend
```

- Session choices include `development` for compact tiling, `gaming` for
  borderless windows, `presentation` for stronger borders and a visible
  pointer, and `battery` for fewer effects. These adjust Hyprland visuals only.
- Monitor choices include `auto` for compositor placement, `extend` and
  `mirror` for the laptop panel and first external connector detected when
  selected. Reselect after changing docks. Existing monitor toggles can
  override these settings.
- Use `default` for either profile to restore your normal configuration.
  Profile selections persist in `$XDG_STATE_HOME/yavaos` or
  `~/.local/state/yavaos` and trigger a Hyprland reload.

## Maintenance

Python 3.11+ is required. With the symlink installer, run `./install.sh`
again to link new commands. Existing destinations are kept. Symlinked
configuration changes, including generated themes, affect the checkout.
Restart the YavaOS shell and reload Hyprland after updating existing configs.

| Command                       | Purpose                                                                                    |
| ----------------------------- | ------------------------------------------------------------------------------------------ |
| `./install.sh --check`        | Check core desktop executables                                                             |
| `./install.sh --install-deps` | Install missing core packages through sudo and pacman on Arch                              |
| `yavaos-doctor --validate`    | Check shell, menu, palettes, presets and current generated theme offline                   |
| `yavaos-doctor`               | Check dependencies, configuration and available live services                              |
| `yavaos-doctor --profile`     | Measure median latency over five CLI calls per service and show process CPU and RSS in KiB |
| `yavaos-doctor --report`      | Save and open the latest profiling report in the YavaOS cache                              |
| `yavaos-theme-rollback`       | Swap the current and previous generated theme, appearance and wallpaper reference          |

Theme switches validate generated files before activation and keep one undo
snapshot under `current/.theme-undo`. External wallpapers must remain on disk.
The first switch with the new tools creates the undo snapshot. Live theme
refresh is best effort. Run `tests/desktop.sh` with Node.js available for
isolated regression tests. The tests use a simulated compositor.
