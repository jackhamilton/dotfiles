return {
    {
        "dlyongemallo/diffview-plus.nvim",
        keys = {
            { "<leader>jC", "<Cmd>DiffviewClose<CR>", desc = "Close diff view" },
        },
        opts = {
            preferred_adapter = "jj",
            enhanced_diff_hl = true,
            view = {
                default = {
                    layout = "diff1_inline",
                },
                file_history = {
                    layout = "diff1_inline",
                },
                inline = {
                    style = "overleaf",
                    fold_unchanged = true,
                },
                cycle_layouts = {
                    default = {
                        "diff2_horizontal",
                        "diff1_inline",
                        "diff2_vertical",
                        "diff1_plain",
                    },
                },
            },
            keymaps = {
                diff1_inline = {
                    { "n", "<PageDown>", "<Cmd>lua require('diffview.actions').next_inline_hunk()<CR>", { desc = "Next inline diff hunk" } },
                    { "n", "<PageUp>", "<Cmd>lua require('diffview.actions').prev_inline_hunk()<CR>", { desc = "Previous inline diff hunk" } },
                    { "n", "]c", "<Cmd>lua require('diffview.actions').next_inline_hunk()<CR>", { desc = "Next inline diff hunk" } },
                    { "n", "[c", "<Cmd>lua require('diffview.actions').prev_inline_hunk()<CR>", { desc = "Previous inline diff hunk" } },
                },
            },
            file_panel = {
                listing_style = "tree",
                win_config = { position = "left", width = 35 },
            },
        },
    },
}
