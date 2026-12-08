-- Migrated from tmux (prefix ctrl+space) and Ghostty

-- tmux: repeatable bindings (bind -r) live in a repeat mode
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+space>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

-- tmux
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+space>shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+space>shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+space>shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("alt+shift+h", "client.tab.previous")
rex.bind("alt+shift+l", "client.tab.next")
rex.bind("ctrl+space>shift+r", "client.tab.rename")
rex.bind("ctrl+space>r", "client.config.reload")

-- Ghostty
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("alt+l", "pane.focus", { direction = "right" })
rex.bind("cmd+z", "pane.zoom")

-- tmux: reorder tabs (swap-window -t -1/+1)
rex.bind("ctrl+space>ctrl+left", "client.tab.move.backward")
rex.bind("ctrl+space>ctrl+right", "client.tab.move.forward")

-- Ghostty: resize splits with alt+arrows
rex.bind("alt+left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("alt+down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("alt+up", "pane.resize", { amount = 5, direction = "up" })
rex.bind("alt+right", "pane.resize", { amount = 5, direction = "right" })
