return {
    {
        "bbjornstad/pretty-fold.nvim",
        lazy = false,
        opts = {
            keep_indentation = true,
            fill_char = " ",
            sections = {
                left = {
                    '+', function() return string.rep('-', vim.v.foldlevel) end,
                    ' ', 'number_of_folded_lines', ':', 'content',
                }
            }
        },
    },
}
