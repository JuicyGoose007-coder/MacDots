# MacDots

Dotfiles and setup for macOS (Apple Silicon).

Theme: **Rosé Pine Moon**, with transparent backgrounds and iris/rose
accents. See [theme settings and reload instructions](docs/theming.md).

## New Mac

```sh
curl -fsSL https://raw.githubusercontent.com/JuicyGoose007-coder/MacDots/main/bootstrap.sh | bash
```

This installs the Xcode Command Line Tools and Homebrew, clones this repo to
`~/MacDots`, and runs `install.sh`. Afterwards, grant Accessibility access to
OmniWM and skhd (and AeroSpace, if you switch to it) in System Settings >
Privacy & Security.

## Layout

| Path            | Goes to                                  |
| --------------- | ---------------------------------------- |
| `home/*`        | symlinked into `~` (`.zshrc`, ...)       |
| `config/<app>`  | symlinked to `~/.config/<app>`           |
| `launchagents/` | rendered into `~/Library/LaunchAgents`   |
| `Brewfile`      | `brew bundle`                            |

Because whole directories are symlinked, edits made by apps (or by you in
`~/.config`) land directly in this repo — just commit them.

## install.sh

```sh
./install.sh            # everything below, in this order
./install.sh brew       # only brew bundle
./install.sh link       # only (re)create symlinks and rebuild the bat cache
./install.sh tmux       # clone tmux plugins if missing
./install.sh yazi       # install yazi plugins pinned in package.toml
./install.sh defaults   # macOS defaults (turns off Zen's in-app updater)
./install.sh services   # sketchybar, skhd, custom LaunchAgents
```

It is idempotent. Anything it would overwrite is moved to
`~/.macdots-backup/<timestamp>/`.

## Window managers

OmniWM (with skhd for hotkeys) is the default. AeroSpace, with JankyBorders for
the focus border, is installed alongside it on trial. Switch between them with
`home/scripts/wm-switch.sh`. It quits one WM, starts the other, and swaps
login items and LaunchAgents, without deleting either setup:

```sh
~/scripts/wm-switch.sh aerospace
~/scripts/wm-switch.sh omniwm
~/scripts/wm-switch.sh            # show which one is running
```

SketchyBar works with whichever WM is running. The screenshot script supports
both, but its hotkeys live in skhd, which is off under AeroSpace; the AeroSpace
equivalents are commented out in `config/aerospace/aerospace.toml`.

## Scripts

`home/scripts` is linked to `~/scripts`, which is on `PATH`.

| Script              | Alias    | Does                                                       |
| ------------------- | -------- | ---------------------------------------------------------- |
| `brew-update.sh`    | `bup`    | update and upgrade everything (casks too), then autoremove |
| `brew-clean.sh`     | `bclean` | prune caches, then run brew missing and brew doctor        |
| `wm-switch.sh`      |          | switch between OmniWM and AeroSpace                        |

## Neovim

A native `vim.pack` config with no plugin manager. See
[config/nvim/README.md](config/nvim/README.md) for plugins, language servers,
and keymaps.

## Common tasks

- **Add a new app config:** `mv ~/.config/foo config/ && ./install.sh link`
- **Update the Brewfile after installing stuff:** `brew bundle dump --file=Brewfile --force --no-vscode`
- **Remove things not in the Brewfile:** `brew bundle cleanup --file=Brewfile` (add `--force` to actually do it)
- **Machine-specific shell config / secrets:** put them in `~/.zshrc.local` (sourced, not tracked)
