# Rex keybindings

Rex ships with default shortcuts (menu-bar driven, ⌘-based). `init.lua` adds a
tmux/Ghostty-style layer on top. This file lists both so you can decide which
custom bindings to drop in favour of the defaults.

Notation: `⌘` cmd, `⌥` alt/option, `⌃` ctrl, `⇧` shift. `prefix` = `ctrl+space`.

> Defaults were read from the Rex.app menu bar (v0.1.0-preview.38). Rex has no
> command that lists them. Re-check after upgrades. Actions with no default key
> can still be bound in `init.lua`; list them with `rex -C <client> actions`.

## Defaults

### Sessions, windows, tabs

| Key | Action |
|---|---|
| ⌘N | New session |
| ⇧⌘N | New window |
| ⌘T | New tab |
| ⌘W | Close |
| ⌥⌘W | Close tab |
| ⇧⌘W | Close window |
| ⌥⇧H / ⌥⇧L | Previous / next tab |
| ⌃⇧↑ / ⌃⇧↓ | Move tab backward / forward |
| ⇧⌘G | Go to directory |
| ⌘K | Change session |
| ⌘R | Refresh sessions |

### Panes

| Key | Action |
|---|---|
| ⌘D | Split right |
| ⇧⌘D | Split down |
| ⇧⌘← / ⇧⌘↑ | Split left / up |
| ⌘↩ | Split best fit |
| ⌘[ / ⌘] | Focus previous / next pane |
| ⌥⌘↑ / ⌥⌘↓ | Focus up / down |
| ⌃H / ⌃L | Focus left / right (stored in Rex Settings → Shortcuts, not `init.lua`) |
| ⌥⇧⌘ + arrows | Move pane |
| ⌥⌘↩ | Float pane |
| ⌥⌘M / ⌥⇧⌘↩ | Minimize floating window / all floating windows |

No default key: zoom pane, resize pane.

### View, edit, find

| Key | Action |
|---|---|
| ⇧⌘P | Command palette |
| ⌘/ | Toggle sidebar |
| ⌘. | Toggle activity |
| ⌥⌘F | Focus tab filter |
| ⌥⌘T / ⌥⇧⌘T | Reveal toolbar / pane header |
| ⌘+ / ⌘- / ⌘0 | Increase / decrease / reset font size |
| ⌘F / ⌘G / ⇧⌘G | Find / next / previous (⇧⌘G also listed under Go to directory in File menu; check for a clash) |
| ⌘Z / ⇧⌘Z | Undo / redo |
| ⌘X ⌘C ⌘V ⌘A | Cut, copy, paste, select all |
| ⌃⌘I | Insert path |
| ⌘, | Settings |
| ⌘M / ⌘H / ⌘Q | Minimize / hide / quit |

## Custom (`init.lua`)

| Key | Action | tmux / Ghostty origin | Default alternative |
|---|---|---|---|
| `prefix ctrl+space` | Send literal ctrl+space to the pane | tmux `send-prefix` | none |
| `prefix -` | Split down | tmux | ⇧⌘D |
| `prefix \` | Split right | tmux | ⌘D |
| `prefix c` | New tab | tmux | ⌘T |
| `prefix R` | Rename tab | tmux | none |
| `prefix r` | Reload config | tmux | none |
| `prefix H/J/K/L` | Resize pane 5 cells | tmux | none |
| `prefix ctrl+r` | Enter repeat mode (H/J/K/L repeat; enter/esc exits) | tmux `bind -r` | none |
| `prefix ctrl+←/→` | Move tab backward / forward | tmux `swap-window` | ⌃⇧↑ / ⌃⇧↓ |
| `alt+shift+h/l` | Previous / next tab | tmux | **identical to the default**, can be deleted |
| `alt+h/j/k/l` | Focus pane left/down/up/right | Ghostty | ⌃H/⌃L, ⌥⌘↑/↓, ⌘[ / ⌘] |
| `alt+arrows` | Resize pane 5 cells | Ghostty | none |
| `cmd+z` | Zoom pane | Ghostty | none, but **shadows ⌘Z undo** |

## Notes

- `alt+shift+h/l` duplicates a built-in. Remove those two lines.
- `cmd+z` for zoom takes over from Undo. Consider another key, or a prefix binding such as `prefix z`.
- Reload with `prefix r` or the `client.config.reload` action. `rex config check` validates the file.
