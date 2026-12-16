# Rosé Pine (main)

The active theme is Rosé Pine (main): foam window borders, iris SketchyBar
workspace highlights, and a rose accent in the tmux bar. Existing layouts,
fonts and rounded status pills are preserved. Rosé Pine Moon and Catppuccin
Mocha files remain available as alternatives.

| Component | Theme configuration |
| --- | --- |
| Neovim | Set `variant` in `config/nvim/lua/colorscheme.lua` |
| Ghostty | `config/ghostty/themes/rose-pine` |
| Kitty | `config/kitty/themes/rose-pine.conf` |
| Starship | `palettes.rose_pine` in `config/starship/starship.toml` |
| SketchyBar | `config/sketchybar/colors.sh` |
| JankyBorders | `active_color` in `config/borders/bordersrc` |
| OmniWM | `config/omniwm/settings.luau` and `config/omniwm/shell/default/shell.luau` (legacy: `settings.toml`) |
| tmux | `config/tmux/themes/rose-pine.conf` |
| Yazi | `config/yazi/flavors/rose-pine.yazi/` |
| Superfile | Built-in `rose-pine` theme |
| Herdr | `theme.custom` in `config/herdr/config.toml` |
| fzf / fzf-tab | `home/.zshrc` |
| bat | `config/bat/config` and `config/bat/themes/rose-pine.tmTheme` |
| btop | `config/btop/themes/rose-pine.theme` |
| Atuin | `config/atuin/themes/rose-pine.toml` |
| Lazygit | `config/lazygit/config.yml` |
| Fastfetch | `config/fastfetch/config.jsonc` |

Rosé Pine has no green. Where Catppuccin used green, the custom configs use
pine (`#31748f`).

Ghostty runs at 90% opacity and Kitty at 80%, both with their existing blur,
and both override the default foreground to pine (`#31748f`). Terminal apps use
the terminal's background wherever supported. Selections, graphs, and status
pills retain colors so their state stays visible. Neovim's colorscheme runs with
`transparency = true`. SketchyBar and OmniWM's overview backdrop remain
transparent. The Yazi flavor is our own Catppuccin layout recoloured, not the
upstream one, which paints opaque backgrounds; its `tmtheme.xml` is upstream.

Open a new shell to pick up fzf and bat environment changes. Ghostty reloads
configuration with Cmd+Shift+comma; Kitty uses Ctrl+Shift+F5. Reopen terminal
apps after changing their palettes. `bat cache --build` refreshes custom syntax
themes; `install.sh link` also builds this cache and links Lazygit's macOS config.

Upstream themes: [Ghostty](https://github.com/rose-pine/ghostty),
[Kitty](https://github.com/rose-pine/kitty),
[bat](https://github.com/rose-pine/tm-theme),
[btop](https://github.com/rose-pine/btop),
[Atuin](https://github.com/rose-pine/atuin),
[Lazygit](https://github.com/rose-pine/lazygit),
[fzf](https://github.com/rose-pine/fzf), and
[Yazi](https://github.com/rose-pine/yazi) (syntax theme).
Their MIT notices are retained in `theme-licenses/`.
Custom components use the [Rosé Pine main palette](https://rosepinetheme.com/palette/).
