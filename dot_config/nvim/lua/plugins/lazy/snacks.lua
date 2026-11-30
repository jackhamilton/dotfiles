local pendingPickerCSI = false
local rawPickerCSI = string.char(0x80, 0xfd, 0x67)
local pickerEnterKeys = {
    ["\r"] = true,
    ["\n"] = true,
    [vim.keycode("<kEnter>")] = true,
}

local function jumpFromPicker(picker)
    local attempts = 0
    local function tryJump()
        if not picker or picker.closed then return end
        if vim.fn.mode():sub(1, 1) == "i" then
            attempts = attempts + 1
            vim.cmd.stopinsert()
            if attempts < 20 then vim.defer_fn(tryJump, 10) end
            return
        end
        require("snacks.picker.actions").jump(picker, nil, {})
    end
    tryJump()
end

vim.on_key(function(key)
    local snacks = rawget(_G, "Snacks")
    local picker = snacks and snacks.picker and snacks.picker.get()[1]
    if not picker or not picker.input or not picker.input.win then
        pendingPickerCSI = false
        return
    end

    local buf = vim.api.nvim_get_current_buf()
    if buf ~= picker.input.win.buf and buf ~= picker.list.win.buf then
        pendingPickerCSI = false
        return
    end

    local mode = vim.fn.mode():sub(1, 1)
    if key == rawPickerCSI then
        pendingPickerCSI = mode == "i" or pendingPickerCSI
    elseif pendingPickerCSI then
        pendingPickerCSI = false
        if pickerEnterKeys[key] then
            vim.schedule(function()
                local current = snacks and snacks.picker and snacks.picker.get()[1]
                if current and not current.closed then jumpFromPicker(current) end
            end)
        end
    end
end, vim.api.nvim_create_namespace("snacks_picker_confirm"))

return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
        bigfile = { enabled = true },
        explorer = { enabled = true },
        indent = { enabled = true },
        input = { enabled = true },
        notifier = {
            enabled = true,
            timeout = 3000,
        },
        picker = {
            enabled = true,
            win = {
                input = {
                    keys = {
                        ["<CR>"] = { "confirm", mode = { "n", "i" } },
                        ["<C-J>"] = { "confirm", mode = { "n", "i" } },
                        ["<C-kEnter>"] = { "confirm", mode = { "n", "i" } },
                    },
                },
                list = {
                    keys = {
                        ["<CR>"] = { "confirm", mode = { "n", "i" } },
                        ["<C-J>"] = { "confirm", mode = { "n", "i" } },
                        ["<C-kEnter>"] = { "confirm", mode = { "n", "i" } },
                    },
                },
                preview = {
                    wo = {
                        -- Avoid creating a parser-less Tree-sitter fold cache
                        -- before the previewer has detected the item's language.
                        foldmethod = "manual",
                    },
                },
            },
            config = function(opts)
                local onChange = opts.on_change
                opts.on_change = function(picker, item)
                    if onChange then onChange(picker, item) end
                    require("utils.origami_outline").refreshPicker(picker)
                end

                local onShow = opts.on_show
                opts.on_show = function(picker)
                    if onShow then onShow(picker) end

                end
                return opts
            end,
            matcher = {
                smartcase = true,
                ignorecase = true,
                cwd_bonus = true,
                sort_empty = true,
                frecency = true,
                history_bonus = true
            },
            sources = {
                diagnostics = { layout = { preset = "ivy", preview = "main" } },
                diagnostics_buffer = { layout = { preset = "ivy", preview = "main" } },
                grep = { layout = { preset = "ivy", preview = "main" } },
                grep_buffers = { layout = { preset = "ivy", preview = "main" } },
                grep_word = { layout = { preset = "ivy", preview = "main" } },
                jumps = { layout = { preset = "ivy", preview = "main" } },
                marks = { layout = { preset = "ivy", preview = "main" } },
                loclist = { layout = { preset = "ivy", preview = "main" } },
                qflist = { layout = { preset = "ivy", preview = "main" } },

                smart = { layout = { preset = "vscode" } },
                buffers = { layout = { preset = "vscode" } },
                files = { layout = { preset = "vscode" } },
                git_files = { layout = { preset = "vscode" } },
                recent = { layout = { preset = "vscode" } },
                projects = { layout = { preset = "vscode" } },
                zoxide = { layout = { preset = "vscode" } },

                colorschemes = { layout = { preset = "select" } },
            },
        },
        quickfile = { enabled = true },
        scope = { enabled = true },
        scroll = { enabled = false },
        statuscolumn = {
            left = { "mark", "sign" }, -- priority of signs on the left (high to low)
            right = { "fold", "git" }, -- priority of signs on the right (high to low)
            folds = {
                open = false, -- show open fold icons
                git_hl = false, -- use Git Signs hl for fold icons
            },
            git = {
                -- patterns to match Git signs
                patterns = { "GitSign", "MiniDiffSign" },
            },
            refresh = 50, -- refresh at most every 50ms
            enabled = true
        },
        words = { enabled = true },
        dashboard = {
            enabled = true,
              sections = {
                { section = "header" },
                {
                  pane = 2,
                  section = "terminal",
                  cmd = { "colorscript", "-e", "square" },
                  height = 5,
                  padding = 1,
                },
                { section = "keys", gap = 1, padding = 1 },
                { pane = 2, icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
                { pane = 2, icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
                {
                  pane = 2,
                  icon = " ",
                  title = "Git Status",
                  section = "terminal",
                  enabled = function()
                    return Snacks.git.get_root() ~= nil
                  end,
                  cmd = "git status --short --branch --renames",
                  height = 5,
                  padding = 1,
                  ttl = 5 * 60,
                  indent = 3,
                },
                { section = "startup" },
              },
        }
    },
    keys = {
        {
            "<leader>gg",
            mode = { "n" },
            function()
                ---@param opts? snacks.lazygit.Config
                Snacks.lazygit.open(opts)
            end,
            desc = "Lazygit"
        },
        {
            "<leader>fr",
            mode = { "n" },
            function()
                Snacks.rename.rename_file()
            end,
            desc = "Rename file"
        },
        { "<leader>fs", function() Snacks.picker.smart() end, desc = "Smart Find Files" },
        { "<leader>,", function() Snacks.picker.buffers() end, desc = "Buffers" },
        { "<leader>/", function() Snacks.picker.grep() end, desc = "Grep" },

        { "<leader>hn", function() Snacks.picker.notifications() end, desc = "Notification History" },
        { "<leader>hc", function() Snacks.picker.command_history() end, desc = "Command History" },
        -- find
        { "<leader>fe", function() Snacks.explorer() end, desc = "File Explorer" },
        { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
        { "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find Config File" },
        { "<leader><space>", function() Snacks.picker.files() end, desc = "Find Files" },
        { "<leader>fg", function() Snacks.picker.git_files() end, desc = "Find Git Files" },
        { "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
        { "<leader>fR", function() Snacks.picker.recent() end, desc = "Recent" },
        { "<leader>fC", function() Snacks.explorer.reveal() end, desc = "Reveal current" },
        -- git
        { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Git Branches" },
        { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git Log" },
        { "<leader>gL", function() Snacks.picker.git_log_line() end, desc = "Git Log Line" },
        { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git Status" },
        { "<leader>gS", function() Snacks.picker.git_stash() end, desc = "Git Stash" },
        { "<leader>gd", function() Snacks.picker.git_diff() end, desc = "Git Diff (Hunks)" },
        { "<leader>gf", function() Snacks.picker.git_log_file() end, desc = "Git Log File" },
        { "<leader>gr", function() Snacks.gitbrowse.open() end, desc = "Open repository" },
        { "<leader>gi", function() Snacks.picker.gh_issue() end, desc = "GitHub Issues" },
        { "<leader>gP", function() Snacks.picker.gh_pr() end, desc = "GitHub Pull Requests" },
        -- Grep
        { "<leader>sb", function() Snacks.picker.lines() end, desc = "Buffer Lines" },
        { "<leader>sB", function() Snacks.picker.grep_buffers() end, desc = "Grep Open Buffers" },
        { "<leader>sg", function() Snacks.picker.grep() end, desc = "Grep" },
        { "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Visual selection or word", mode = { "n", "x" } },
        -- search
        { '<leader>s"', function() Snacks.picker.registers() end, desc = "Registers" },
        { '<leader>s/', function() Snacks.picker.search_history() end, desc = "Search History" },
        { "<leader>sa", function() Snacks.picker.autocmds() end, desc = "Autocmds" },
        -- { "<leader>sc", function() Snacks.picker.command_history() end, desc = "Command History" },
        { "<leader>sC", function() Snacks.picker.commands() end, desc = "Commands" },
        { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
        -- { "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer Diagnostics" },
        { "<leader>sh", function() Snacks.picker.help() end, desc = "Help Pages" },
        { "<leader>sH", function() Snacks.picker.highlights() end, desc = "Highlights" },
        { "<leader>si", function() Snacks.picker.icons() end, desc = "Icons" },
        { "<leader>sj", function() Snacks.picker.jumps() end, desc = "Jumps" },
        { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
        { "<leader>sl", function() Snacks.picker.loclist() end, desc = "Location List" },
        { "<leader>sm", function() Snacks.picker.marks() end, desc = "Marks" },
        { "<leader>sM", function() Snacks.picker.man() end, desc = "Man Pages" },
        { "<leader>sp", function() Snacks.picker.lazy() end, desc = "Search for Plugin Spec" },
        {
          "<leader>qe",
          function()
            Snacks.picker.qflist({
              transform = function(item)
                return item.severity == vim.diagnostic.severity.ERROR
              end,
            })
          end,
          desc = "Quickfix Errors",
        },
        { "<leader>qa", function() Snacks.picker.qflist() end, desc = "Quickfix List (All)" },
        { "<leader>sR", function() Snacks.picker.resume() end, desc = "Resume" },
        { "<leader>s.", function() Snacks.picker.scratch() end, desc = "Scratch Buffers" },
        { "<leader>su", function() Snacks.picker.undo() end, desc = "Undo History" },
        { "<leader>sz", function() Snacks.picker.zoxide() end, desc = "Zoxide" },
        -- buffers
        { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete buffer" },
        { "<leader>bl", function() Snacks.picker.buffers() end, desc = "List buffers" },
        { "<leader>ba", function() Snacks.bufdelete.all() end, desc = "Delete all buffers" },
        { "<leader>bo", function() Snacks.bufdelete.other() end, desc = "Delete other buffers" },
        { "<leader>uC", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
        -- intent
        { "<leader>ie", function() Snacks.indent.enable() end, desc = "Enable indents" },
        { "<leader>id", function() Snacks.indent.disable() end, desc = "Disable indents" },
        -- Words
        { "<leader>ln", function() Snacks.words.jump(1, true) end, desc = "Next ref instance" },
        { "<leader>lp", function() Snacks.words.jump(-1, true) end, desc = "Previous ref instance" },
        -- scope
        { "<leader>lSa", function() Snacks.scope.attach() end, desc = "Attach" },
        { "<leader>lSg", function() Snacks.scope.get() end, desc = "Get scope" },
        { "<leader>lSj", function() Snacks.scope.jump() end, desc = "Jump scope" },
        -- scratch
        { "<leader>.",  function() Snacks.scratch() end, desc = "Toggle Scratch Buffer" },
        -- toggle
        { "<leader>ta", function() Snacks.toggle.animate():toggle() end, desc = "Toggle animation" },
        { "<leader>td", function() Snacks.toggle.diagnostics():toggle() end, desc = "Toggle diagnostics" },
        { "<leader>tD", function() Snacks.toggle.dim():toggle() end, desc = "Toggle dimming" },
        { "<leader>ti", function() Snacks.toggle.indent():toggle() end, desc = "Toggle indent guides" },
        { "<leader>tI", function() Snacks.toggle.inlay_hints():toggle() end, desc = "Toggle inlay hints" },
        { "<leader>tl", function() Snacks.toggle.line_number():toggle() end, desc = "Toggle line numbers" },
        { "<leader>tp", function() Snacks.toggle.profiler():toggle() end, desc = "Toggle profiler" },
        { "<leader>tH", function() Snacks.toggle.profiler_highlights():toggle() end, desc = "Toggle profiler highlights" },
        { "<leader>ts", function() Snacks.toggle.scroll():toggle() end, desc = "Toggle smooth scroll" },
        { "<leader>tt", function() Snacks.toggle.treesitter():toggle() end, desc = "Toggle Treesitter" },
        { "<leader>tw", function() Snacks.toggle.words():toggle() end, desc = "Toggle LSP words" },
        { "<leader>tz", function() Snacks.toggle.zen():toggle() end, desc = "Toggle Zen mode" },
        { "<leader>tZ", function() Snacks.toggle.zoom():toggle() end, desc = "Toggle zoom" },
        -- LSP
        { "<leader>lgd", function() Snacks.picker.lsp_definitions() end, desc = "Goto Definition" },
        { "<leader>lgD", function() Snacks.picker.lsp_declarations() end, desc = "Goto Declaration" },
        { "<leader>lgr", function() Snacks.picker.lsp_references() end, desc = "References" },
        { "<leader>lgi", function() Snacks.picker.lsp_implementations() end, desc = "Goto Implementation" },
        { "<leader>lgt", function() Snacks.picker.lsp_type_definitions() end, desc = "Goto Type Definition" },
        { "<leader>lgc", function() require("utils.type_constructions").show() end, desc = "Find Type Constructions" },
        -- { "<leader>ss", function() Snacks.picker.lsp_symbols() end, desc = "LSP Symbols" },
        -- { "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, desc = "LSP Workspace Symbols" },
    },
    init = function()
        vim.api.nvim_create_autocmd("User", {
            pattern = "VeryLazy",
            callback = function()
                -- Setup some globals for debugging (lazy-loaded)
                _G.dd = function(...)
                    Snacks.debug.inspect(...)
                end
                _G.bt = function()
                    Snacks.debug.backtrace()
                end
                vim.print = _G.dd -- Override print to use snacks for `:=` command
            end,
        })
    end,
    dependencies = {
		"nvim-tree/nvim-web-devicons",
    }
}
