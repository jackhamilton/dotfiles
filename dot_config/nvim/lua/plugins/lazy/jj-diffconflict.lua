return {
    {
        'rafikdraoui/jj-diffconflicts',
        lazy = false,
        config = function()
            vim.keymap.set("n", "<leader>rn", "]c", { desc = "Next change" })
            vim.keymap.set("n", "<leader>rp", "[c", { desc = "Previous change" })
            vim.keymap.set("n", "<leader>rg", "<Cmd>diffget<CR>", { desc = "Get change from other side" })
            vim.keymap.set("n", "<leader>ru", "<Cmd>diffupdate<CR>", { desc = "Update diff" })
            vim.keymap.set("n", "<leader>rw", "<Cmd>write<CR>", { desc = "Save resolution" })
            vim.keymap.set("n", "<leader>rq", "<Cmd>write | qa<CR>", { desc = "Save and finish" })
            vim.keymap.set("n", "<leader>ra", "<Cmd>cq<CR>", { desc = "Abort resolution" })
            require("which-key").add({
                { "<leader>r", group = "Resolve conflict" },
            })
        end,
    }
}
