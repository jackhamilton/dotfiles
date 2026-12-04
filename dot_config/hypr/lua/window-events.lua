local browserClass = "librewolf"
local function isPlaceholder(title)
    return title == ""
        or title == "LibreWolf"
        or title == "about:blank"
        or title:match("^about:.*LibreWolf$") ~= nil
        or title:match("^about:.*Mozilla Firefox$") ~= nil
end

local function centerBitwardenWindow(window)
    hl.dispatch(hl.dsp.window.float({ action = "set", window = window }))
    hl.dispatch(hl.dsp.window.center({ window = window }))
    hl.dispatch(hl.dsp.focus({ window = window }))
end

hl.on("window.open", function(window)
    if window.class ~= browserClass then return end
    if #hl.get_windows({ class = browserClass }) <= 1 then return end

    local isBitwardenPopup = window.title:match("^Extension: Bitwarden") ~= nil
    local initialTitle = window.initial_title or ""
    if not isBitwardenPopup and not initialTitle:match("LibreWolf") and not initialTitle:match("Firefox") then return end

    if isBitwardenPopup then
        centerBitwardenWindow(window)
        return
    end

    if not isPlaceholder(window.title) then return end

    hl.dispatch(hl.dsp.window.float({ action = "set", window = window }))

    local titleSubscription
    titleSubscription = hl.on("window.title", function(changedWindow)
        if changedWindow.address ~= window.address then return end
        if isPlaceholder(changedWindow.title) then return end

        titleSubscription:remove()
        if changedWindow.title:match("^Extension: Bitwarden") then
            centerBitwardenWindow(changedWindow)
        else
            hl.dispatch(hl.dsp.window.float({ action = "unset", window = changedWindow }))
        end
    end)
end)
