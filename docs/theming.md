# Catppuccin Mocha

The active theme is Catppuccin Mocha, with mauve/lavender accents. Existing
layouts, fonts, keybindings, and rounded status pills are preserved.

| Component | Theme configuration |
| --- | --- |
| Neovim | `config/nvim/lua/plugins/course-theme.lua` |
| Ghostty | `config/ghostty/themes/catppuccin-mocha` |
| Kitty | `config/kitty/themes/catppuccin-mocha.conf` |
| Starship | `palettes.catppuccin_mocha` in `config/starship/starship.toml` |
| SketchyBar | `config/sketchybar/colors.sh` |
| OmniWM | Border, overview, and workspace accent colors in `config/omniwm/settings.toml` |
| tmux | `config/tmux/themes/catppuccin-mocha.conf` |
| Yazi | `config/yazi/flavors/catppuccin-mocha.yazi/` |
| Superfile | Built-in `catppuccin-mocha` theme |
| Herdr | `theme.custom` in `config/herdr/config.toml` |
| fzf / fzf-tab | `home/.zshrc` |
| bat | `config/bat/config` and `config/bat/themes/Catppuccin Mocha.tmTheme` |
| btop | `config/btop/themes/catppuccin_mocha.theme` |
| Atuin | `config/atuin/themes/catppuccin-mocha-mauve.toml` |
| Lazygit | `config/lazygit/config.yml` |
| Fastfetch | `config/fastfetch/config.jsonc` |

Ghostty and Kitty retain 80% opacity and their existing blur. Terminal apps use
the terminal's background wherever supported. Selections, graphs, and status
pills retain colors so their state stays visible. Neovim's shared transparency
override runs on every colorscheme change. SketchyBar and OmniWM's overview
backdrop remain transparent.

Open a new shell to pick up fzf and bat environment changes. Ghostty reloads
configuration with Cmd+Shift+comma; Kitty uses Ctrl+Shift+F5. Reopen terminal
apps after changing their palettes. `bat cache --build` refreshes custom syntax
themes; `install.sh link` also builds this cache and links Lazygit's macOS config.

Upstream themes: [Kitty](https://github.com/catppuccin/kitty),
[bat](https://github.com/catppuccin/bat),
[btop](https://github.com/catppuccin/btop),
[Atuin](https://github.com/catppuccin/atuin), and
[Lazygit](https://github.com/catppuccin/lazygit).
Their MIT notices are retained in `theme-licenses/`.
Custom components use the [Mocha palette](https://github.com/catppuccin/catppuccin).
