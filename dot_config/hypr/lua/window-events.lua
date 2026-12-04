local awakenedTradeWindows = {}

hl.on("window.title", function(window)
    if window == nil or type(window.title) ~= "string" then
        return
    end

    local isAwakenedTrade = string.find(window.title, "Awakened PoE Trade", 1, true) ~= nil
    local wasAwakenedTrade = awakenedTradeWindows[window.address] == true
    awakenedTradeWindows[window.address] = isAwakenedTrade

    if string.find(window.title, "Path of Exile", 1, true) then
        hl.dispatch(hl.dsp.window.float({ action = "set", window = window }))
        hl.dispatch(hl.dsp.window.fullscreen({ action = "set", window = window }))
        hl.dispatch(hl.dsp.window.fullscreen_state({
            internal = 1,
            client = 1,
            action = "set",
            window = window,
        }))
    elseif isAwakenedTrade then
        hl.dispatch(hl.dsp.window.float({ action = "set", window = window }))
        hl.dispatch(hl.dsp.window.pin({ action = "set", window = window }))
        if not wasAwakenedTrade then
            hl.dispatch(hl.dsp.window.center({ window = window }))
        end
    end
end)

hl.on("window.destroy", function(window)
    if window ~= nil then
        awakenedTradeWindows[window.address] = nil
    end
end)
