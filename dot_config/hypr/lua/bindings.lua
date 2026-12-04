local mod = "SUPER"
local terminal = "ghostty"
local browser = "librewolf"
local fileManager = "nautilus"
local launcher = "~/.config/rofi/launchers/type-6/launcher.sh -icon-theme \"Numix-Circle\""

local function bind(key, dispatcher, description, options)
    options = options or {}
    options.description = description
    hl.bind(key, dispatcher, options)
end

bind(mod .. " + Return", hl.dsp.exec_cmd(terminal), "Open terminal")
bind(mod .. " + Q", hl.dsp.window.close(), "Close window")
bind(mod .. " + W", hl.dsp.exec_cmd(browser), "Open browser")
bind(mod .. " + E", hl.dsp.exec_cmd(fileManager), "Open file manager")
bind(mod .. " + V", hl.dsp.window.float(), "Toggle floating")
bind(mod .. " + D", hl.dsp.exec_cmd(launcher), "Open application launcher")
bind(mod .. " + P", hl.dsp.window.pseudo(), "Toggle pseudotile")
bind(mod .. " + J", hl.dsp.layout("togglesplit"), "Toggle split direction")
bind("CTRL + SHIFT + V", hl.dsp.exec_cmd("cliphist list | rofi -dmenu -display-columns 2 | cliphist decode | wl-copy"), "Open clipboard history")

local directions = { left = "left", right = "right", up = "up", down = "down" }
for key, direction in pairs(directions) do
    bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }), "Focus " .. direction)
end

for key, workspace in pairs({ ["1"] = 1, ["2"] = 2, ["3"] = 3, ["4"] = 4, ["5"] = 5, ["6"] = 6, ["7"] = 7, ["8"] = 8, ["9"] = 9, ["0"] = 10 }) do
    bind(mod .. " + " .. key, hl.dsp.focus({ workspace = workspace }), "Switch to workspace " .. workspace)
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }), "Move window to workspace " .. workspace)
end

bind(mod .. " + Minus", hl.dsp.workspace.toggle_special("magic"), "Toggle scratchpad")
bind(mod .. " + SHIFT + Minus", hl.dsp.window.move({ workspace = "special:magic" }), "Move window to scratchpad")
bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")
bind(mod .. " + mouse:272", hl.dsp.window.drag(), "Move window", { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), "Resize window", { mouse = true })

local mediaKeys = {
    XF86AudioRaiseVolume = { "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", true },
    XF86AudioLowerVolume = { "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", true },
    XF86AudioMute = { "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", true },
    XF86AudioMicMute = { "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", true },
    XF86MonBrightnessUp = { "brightnessctl -e4 -n2 set 5%+", true },
    XF86MonBrightnessDown = { "brightnessctl -e4 -n2 set 5%-", true },
    XF86AudioNext = { "playerctl next" },
    XF86AudioPause = { "playerctl play-pause" },
    XF86AudioPlay = { "playerctl play-pause" },
    XF86AudioPrev = { "playerctl previous" },
}

for key, action in pairs(mediaKeys) do
    bind(key, hl.dsp.exec_cmd(action[1]), action[1], { repeating = action[2], locked = true })
end

bind("Print", hl.dsp.exec_cmd("grimblast copy active"), "Screenshot active window")
bind("CTRL + Print", hl.dsp.exec_cmd("grimblast copy window"), "Screenshot focused window")
bind("CTRL + SHIFT + Print", hl.dsp.exec_cmd("grimblast copy output"), "Screenshot output")
bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("grimblast -f copy area"), "Screenshot selected area")
