hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

hl.window_rule({
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Native dialogs include browser extension passkey prompts and app file pickers.
hl.window_rule({ match = { modal = true }, float = true, center = true })

hl.window_rule({
    match = { title = "^(Open File|Select a File|Open Folder|Save As|File Upload)(.*)$" },
    float = true,
    center = true,
})

local floatingClasses = {
    "^blueman-manager$",
    "^pavucontrol$",
    "^nm-connection-editor$",
    "^nwg-displays$",
    "^fcitx5-configtool$",
    "^fcitx5-config-qt$",
    "^org.fcitx.fcitx5-config-qt$",
    "^lxappearance$",
    "^qt6ct$",
    "^dconf-editor$",
    "^ca.desrt.dconf-editor$",
    "^org.freedesktop.Piper$",
    "^steam$",
    "^Paradox Launcher$",
    "^gnome-calculator$",
    "^org.gnome.Calculator$",
}

for _, class in ipairs(floatingClasses) do
    hl.window_rule({ match = { class = class }, tag = "+float" })
end

hl.window_rule({ match = { tag = "float" }, float = true, center = true })

hl.window_rule({
    match = { class = "^(xwaylandvideobridge)$" },
    opacity = "0.0 override",
    no_anim = true,
    no_initial_focus = true,
    max_size = "1 1",
    no_blur = true,
    no_focus = true,
})

hl.window_rule({ match = { title = ".*Path of Exile.*" }, tag = "+poe" })
hl.window_rule({ match = { class = "^(steam_app_238960)$" }, tag = "+poe" })
hl.window_rule({ match = { tag = "poe" }, float = true, fullscreen = true, fullscreen_state = "1 1" })

hl.window_rule({ match = { title = ".*Awakened PoE Trade.*" }, tag = "+apt" })
hl.window_rule({
    match = { tag = "apt" },
    float = true,
    no_blur = true,
    no_shadow = true,
    border_size = 0,
    size = { "100%", "100%" },
    center = true,
    pin = true,
})
