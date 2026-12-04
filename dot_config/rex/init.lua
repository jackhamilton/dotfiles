rex.mode("window-mg", { exclusive = true })
rex.bind("window-mg/escape", "client.mode.exit")
rex.mode("resize", { exclusive = true })
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/enter", "client.mode.exit")

-- Let window-manager shortcuts reach AeroSpace (Super is Command on macOS).
local window_manager_keys = {
  "tab", "enter", "left", "down", "up", "right",
  "1", "2", "3", "4", "5", "6", "7", "8", "9", "0",
  "a", "c", "d", "e", "f", "h", "j", "p", "q", "r", "s", "v", "w",
  "minus", "space",
}

for _, key in ipairs(window_manager_keys) do
  rex.unbind("cmd+" .. key)
  rex.unbind("cmd+shift+" .. key)
end

for _, key in ipairs({ "f", "q" }) do
  rex.unbind("cmd+alt+" .. key)
end

rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>f", "client.find.open")
rex.bind("ctrl+b>r", "session.refresh")
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("ctrl+b>0", "client.font.reset")
rex.bind("ctrl+b>up", "client.prompt.previous")
rex.bind("ctrl+b>down", "client.prompt.next")
rex.bind("ctrl+b>left", "pane.send_key", { key = "cmd+left" })
rex.bind("ctrl+b>right", "pane.send_key", { key = "cmd+right" })
rex.bind("ctrl+b>alt+left", "pane.send_key", { key = "alt+left" })
rex.bind("ctrl+b>alt+right", "pane.send_key", { key = "alt+right" })
rex.bind("ctrl+b>alt+shift+left", "pane.send_key", { key = "alt+shift+left" })
rex.bind("ctrl+b>alt+shift+right", "pane.send_key", { key = "alt+shift+right" })
rex.bind("ctrl+b>alt+f", "client.sidebar.filter.focus")
rex.bind("ctrl+b>shift+r", "client.config.reload")
rex.bind("alt+w", "client.mode.enter", { name = "window-mg" })
rex.bind("window-mg/left", "pane.split", { direction = "left" })
rex.bind("window-mg/right", "pane.split", { direction = "right" })
rex.bind("window-mg/up", "pane.split", { direction = "up" })
rex.bind("window-mg/down", "pane.split", { direction = "down" })
rex.bind("window-mg/enter", "pane.split.auto")
rex.bind("window-mg/t", "pane.move_to_tab")
rex.bind("window-mg/n", "pane.move_to_new_tab")
rex.bind("window-mg/[", "client.tab.move.backward")
rex.bind("window-mg/]", "client.tab.move.forward")
rex.bind("alt+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("alt+left", "pane.focus", { direction = "left" })
rex.bind("alt+right", "pane.focus", { direction = "right" })
rex.bind("alt+up", "pane.focus", { direction = "up" })
rex.bind("alt+down", "pane.focus", { direction = "down" })
rex.bind("alt+shift+left", "pane.move", { direction = "left" })
rex.bind("alt+shift+right", "pane.move", { direction = "right" })
rex.bind("alt+shift+up", "pane.move", { direction = "up" })
rex.bind("alt+shift+down", "pane.move", { direction = "down" })
rex.bind("alt+tab", "client.tab.next")
rex.bind("alt+shift+tab", "client.tab.previous")
rex.bind("alt+1", "client.tab.goto", { index = 1 })
rex.bind("alt+2", "client.tab.goto", { index = 2 })
rex.bind("alt+3", "client.tab.goto", { index = 3 })
rex.bind("alt+4", "client.tab.goto", { index = 4 })
rex.bind("alt+5", "client.tab.goto", { index = 5 })
rex.bind("alt+6", "client.tab.goto", { index = 6 })
rex.bind("alt+7", "client.tab.goto", { index = 7 })
rex.bind("alt+8", "client.tab.goto", { index = 8 })
rex.bind("alt+9", "client.tab.goto", { index = 9 })
rex.bind("alt+0", "client.tab.goto", { index = 10 })
