local M = {}

local supported_filetypes = {
    c = "c",
    cpp = "cpp",
    haskell = "haskell",
    javascript = "javascript",
    lua = "lua",
    nix = "nix",
    rust = "rust",
    swift = "swift",
    typescript = "typescript",
    typescriptreact = "tsx",
    javascriptreact = "tsx",
}

local initialFoldLevels = { nix = 99 }
local custom_queries = {
    c = "c",
    cpp = "cpp",
    haskell = "haskell",
    javascript = "javascript",
    lua = "lua",
    rust = "rust",
    swift = "swift",
    tsx = "typescript",
    typescript = "typescript",
}

local warned_languages = {}
local initialized_windows = {}
local installed_queries = {}

local foldexpr = "v:lua.vim.treesitter.foldexpr()"

local function forgetWindowBuffer(win, buf)
    if initialized_windows[win] then initialized_windows[win][buf] = nil end
end

local function isFloatingWindow(win)
    return vim.api.nvim_win_get_config(win).relative ~= ""
end

local function disableFolding(win)
    if not vim.api.nvim_win_is_valid(win) then return end
    forgetWindowBuffer(win, vim.api.nvim_win_get_buf(win))
    vim.api.nvim_win_call(win, function()
        vim.wo.foldmethod = "manual"
        vim.wo.foldenable = false
    end)
end

local function warnOnce(language, reason)
    if warned_languages[language] then return end
    warned_languages[language] = true
    vim.notify(("Folding disabled for %s: %s"):format(language, reason), vim.log.levels.WARN)
end

local function foldingQuery(buf, language)
    if custom_queries[language] and not installed_queries[language] then
        warnOnce(language, "the curated folds query could not be loaded")
        return false
    end

    local ok, parser = pcall(vim.treesitter.get_parser, buf, language)
    if not ok or not parser then
        warnOnce(language, "Tree-sitter parser is unavailable")
        return false
    end

    local queryOk, query = pcall(vim.treesitter.query.get, language, "folds")
    if not queryOk or not query then
        warnOnce(language, "a valid folds query is unavailable")
        return false
    end

    return true
end

local function installQueries()
    for language, queryLanguage in pairs(custom_queries) do
        local path = vim.fs.joinpath(
            vim.fn.stdpath("config"),
            "queries",
            queryLanguage,
            "folds.scm"
        )
        if vim.fn.filereadable(path) ~= 1 then path = nil end
        if not path then
            installed_queries[language] = false
        else
            local source = table.concat(vim.fn.readfile(path), "\n")
            installed_queries[language] = pcall(vim.treesitter.query.set, language, "folds", source)
        end
    end
end

local function initializeFoldState(win, buf, language)
    local ok, parser = pcall(vim.treesitter.get_parser, buf, language)
    if not ok or not parser then return end

    local queryOk, query = pcall(vim.treesitter.query.get, language, "folds")
    if not queryOk or not query then return end

    local folds = {}
    local initiallyOpenRows = {}
    for _, tree in ipairs(parser:parse()) do
        for id, node in query:iter_captures(tree:root(), buf) do
            local capture = query.captures[id]
            local startRow, _, endRow = node:range()
            if endRow > startRow then
                if capture == "fold" then
                    folds[#folds + 1] = { row = startRow + 1, size = endRow - startRow }
                elseif capture == "initially_open" then
                    initiallyOpenRows[startRow + 1] = true
                end
            end
        end
    end

    table.sort(folds, function(a, b) return a.size < b.size end)
    local orderedOpenRows = {}
    for row in pairs(initiallyOpenRows) do
        orderedOpenRows[#orderedOpenRows + 1] = row
    end
    table.sort(orderedOpenRows)

    vim.api.nvim_win_call(win, function()
        local view = vim.fn.winsaveview()
        for _, fold in ipairs(folds) do
            local row = fold.row
            if
                row <= vim.api.nvim_buf_line_count(buf)
                and vim.fn.foldlevel(row) > 0
                and vim.fn.foldclosed(row) < 0
            then
                vim.api.nvim_win_set_cursor(win, { row, 0 })
                vim.cmd("normal! zc")
            end
        end
        for _, row in ipairs(orderedOpenRows) do
            if
                row <= vim.api.nvim_buf_line_count(buf)
                and vim.fn.foldlevel(row) > 0
                and vim.fn.foldclosed(row) >= 0
            then
                vim.api.nvim_win_set_cursor(win, { row, 0 })
                vim.cmd("normal! zo")
            end
        end
        vim.fn.winrestview(view)
    end)
end

function M.apply(win, buf)
    if not vim.api.nvim_win_is_valid(win) or not vim.api.nvim_buf_is_valid(buf) then return end
    if vim.api.nvim_win_get_buf(win) ~= buf then return end

    local filetype = vim.bo[buf].filetype
    local language = supported_filetypes[filetype]
    local isPickerPreview = vim.w[win].snacks_picker_preview == true
    if
        not language
        or (vim.bo[buf].buftype ~= "" and not isPickerPreview)
        or vim.wo[win].diff
        or (isFloatingWindow(win) and not isPickerPreview)
    then
        disableFolding(win)
        return
    end

    if not foldingQuery(buf, language) then
        disableFolding(win)
        return
    end

    if
        initialized_windows[win]
        and initialized_windows[win][buf] == language
        and vim.wo[win].foldmethod == "expr"
        and vim.wo[win].foldexpr == foldexpr
    then
        return
    end

    vim.api.nvim_win_call(win, function()
        vim.wo.foldenable = true
        vim.wo.foldexpr = foldexpr
        vim.wo.foldmethod = "expr"
        vim.wo.foldlevel = 99
        vim.cmd("normal! zx")
        if initialFoldLevels[filetype] then
            vim.cmd("normal! zR")
        end
        vim.cmd("normal! zv")
    end)
    if not initialFoldLevels[filetype] then initializeFoldState(win, buf, language) end
    initialized_windows[win] = initialized_windows[win] or {}
    initialized_windows[win][buf] = language
end

function M.applyPreview(picker, item)
    vim.schedule(function()
        if not picker or picker.closed or not picker.preview or not item then return end
        local preview = picker.preview
        if not preview.win or not preview.win:valid() then return end

        local buf = preview.win.buf
        local file = item.file or (item.buf and vim.api.nvim_buf_get_name(item.buf))
        local filetype = file and vim.filetype.match({ filename = file, buf = buf })
        forgetWindowBuffer(preview.win.win, buf)
        if not filetype then
            vim.bo[buf].filetype = "snacks_picker_preview"
            disableFolding(preview.win.win)
            return
        end

        vim.bo[buf].filetype = filetype
        M.apply(preview.win.win, buf)
    end)
end

function M.setup()
    vim.treesitter.language.register("tsx", { "javascriptreact", "typescriptreact" })
    installQueries()
    local group = vim.api.nvim_create_augroup("native_language_folding", { clear = true })
    vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
        group = group,
        callback = function(event)
            local buf = event.buf
            for _, win in ipairs(vim.fn.win_findbuf(buf)) do
                vim.schedule(function() M.apply(win, buf) end)
            end
        end,
    })
    vim.api.nvim_create_autocmd("WinClosed", {
        group = group,
        callback = function(event) initialized_windows[tonumber(event.match)] = nil end,
    })
    vim.api.nvim_create_autocmd("BufWipeout", {
        group = group,
        callback = function(event)
            for _, buffers in pairs(initialized_windows) do
                buffers[event.buf] = nil
            end
        end,
    })

    for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        vim.schedule(function() M.apply(win, buf) end)
    end
end

return M
