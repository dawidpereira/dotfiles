# Rex on macOS

`install.sh` links `init.lua` and `Catppuccin Mocha` into `~/.config/rex/`.
Run `rex config check` before
`rex config reload`. Use the default Cmd+/ for the sidebar, Ctrl+Cmd+/
for Quick Terminal inside Rex and Ctrl+Shift+Cmd+/ for Ghostty globally.
For global Rex access, record Ctrl+Cmd+/ in Settings → Interface → Quick Terminal.

After Ctrl+B, use v/s to split, hjkl to focus, z to zoom, c to close,
t for a floating pane and m for copy mode. Comma, period, minus and equals
move dividers by 10%. Ctrl+B twice sends the literal prefix.
Ctrl+C opens a tab. H/L cycle tabs, 1–9 select a tab, 0 selects the last.
Use r/R to rename a tab/session, n for a session, o/O/S to switch sessions,
w for Go to Anything and F for the palette. Ctrl+A follows focus history.
Rex handles Ctrl+H/J/K/L across terminal programs, including Claude and Codex.
Neovim and nested tmux receive the keys directly. In Neovim normal mode,
navigation crosses into Rex at the edge of a split. At a Zsh prompt or in
Neovim, Ctrl+Space and Ctrl+backslash move in layout order.

On a new Mac, press Ctrl+B then a then one of d (dark), m (import Mocha),
f (19 pt), o (Option as Alt), h (toolbar on hover). Repeat for each setting.

## Later

- URL picker on Ctrl+B u. Prefer a native Rex action when available.

Use JetBrainsMono Nerd Font Mono at 19 pt in Settings → Terminal → Typography.
