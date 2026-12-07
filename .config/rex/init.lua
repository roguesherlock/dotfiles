-- Rex configuration, migrated from tmux, Herdr, Ghostty, zellij, kitty, WezTerm and Alacritty.

-- tmux (~/.tmux.conf), prefix ctrl+b
rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })
-- Pressing the prefix twice sends ctrl+b to the program in the pane.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Ghostty (~/.config/ghostty/config)
rex.bind("cmd+j", "pane.focus", { direction = "down" })
rex.bind("cmd+k", "pane.focus", { direction = "up" })
rex.bind("cmd+l", "pane.focus_next")
rex.bind("cmd+enter", "pane.zoom")
rex.bind("shift+cmd+enter", "client.window.fullscreen.toggle")

-- zellij (~/.config/zellij/config.kdl), normal mode
rex.bind("cmd+0", "client.tab.goto", { index = 10 })
rex.bind("cmd+n", "pane.split", { direction = "right" })
rex.bind("cmd+r", "pane.rename")
rex.bind("ctrl+shift+left", "pane.resize", { direction = "left" })
rex.bind("ctrl+shift+right", "pane.resize", { direction = "right" })
rex.bind("ctrl+shift+up", "pane.resize", { direction = "up" })
rex.bind("ctrl+shift+down", "pane.resize", { direction = "down" })
rex.bind("alt+shift+up", "pane.move", { direction = "up" })
rex.bind("alt+shift+down", "pane.move", { direction = "down" })
rex.bind("alt+up", "client.tab.new")
rex.bind("alt+r", "client.tab.rename")
rex.bind("alt+w", "client.tab.close")
rex.bind("cmd+left", "client.tab.previous")
rex.bind("cmd+right", "client.tab.next")
rex.bind("alt+shift+left", "client.tab.move", { direction = "backward" })
rex.bind("alt+shift+right", "client.tab.move", { direction = "forward" })
rex.bind("cmd+up", "client.scroll.lines", { count = -1 })
rex.bind("cmd+down", "client.scroll.lines", { count = 1 })
rex.bind("shift+cmd+up", "client.scroll.pages", { count = -0.5 })
rex.bind("shift+cmd+down", "client.scroll.pages", { count = 0.5 })
rex.bind("shift+cmd+right", "client.scroll.page_up")
rex.bind("shift+cmd+left", "client.scroll.page_down")

-- kitty (~/.config/kitty/kitty.conf)
rex.bind("cmd+9", "client.tab.goto", { index = 9 })
rex.bind("shift+cmd+[", "client.tab.move", { direction = "backward" })
rex.bind("shift+cmd+]", "client.tab.move", { direction = "forward" })
rex.bind("cmd+\\", "pane.split", { direction = "auto" })
rex.bind("shift+cmd+h", "pane.move", { direction = "left" })
rex.bind("shift+cmd+l", "pane.move", { direction = "right" })
rex.bind("shift+cmd+k", "pane.move", { direction = "up" })
rex.bind("shift+cmd+j", "pane.move", { direction = "down" })
rex.bind("ctrl+cmd+h", "pane.resize", { direction = "left" })
rex.bind("ctrl+cmd+l", "pane.resize", { direction = "right" })
rex.bind("ctrl+cmd+k", "pane.resize", { direction = "up" })
rex.bind("ctrl+cmd+j", "pane.resize", { direction = "down" })
rex.bind("ctrl+cmd+=", "pane.balance")

-- Added by hand
-- cmd+h is macOS "Hide" by default; this claims it inside Rex, as kitty/zellij/WezTerm did.
rex.bind("cmd+h", "pane.focus", { direction = "left" })
rex.bind("shift+cmd+o", "session.switch")

-- WezTerm (~/.config/wezterm/wezterm.lua)
rex.bind("cmd+[", "client.tab.previous")
rex.bind("cmd+]", "client.tab.next")
