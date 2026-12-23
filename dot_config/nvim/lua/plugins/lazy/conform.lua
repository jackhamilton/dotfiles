return {
    {
        "stevearc/conform.nvim",
        event = { "BufReadPre", "BufNewFile" },
        keys = {
            {
                "<leader>mp",
                function()
                    require("conform").format({
                        lsp_format = "fallback",
                        async = false,
                        timeout_ms = 500,
                    })
                end,
                mode = { "n", "x" },
                desc = "Format file or range (in visual mode)",
            },
        },
        config = function()
            local conform = require("conform")

            conform.setup({
                formatters_by_ft = {
                    c = { "clang-format" },
                    ["c.doxygen"] = { "clang-format" },
                    cpp = { "clang-format" },
                    ["cpp.doxygen"] = { "clang-format" },
                    objc = { "clang-format" },
                    objcpp = { "clang-format" },
                    cuda = { "clang-format" },
                    swift = { "swiftformat" },
                    lua = { "stylua" },
                    nix = { "nixfmt" },
                    yaml = { "prettier" },
                    ["yaml.docker-compose"] = { "prettier" },
                    ["yaml.gitlab"] = { "prettier" },
                    ["yaml.helm-values"] = { "prettier" },
                    elm = { "elm_format" },
                    javascript = { "prettier" },
                    javascriptreact = { "prettier" },
                    typescript = { "prettier" },
                    typescriptreact = { "prettier" },
                    html = { "prettier" },
                    css = { "prettier" },
                    scss = { "prettier" },
                    less = { "prettier" },
                },
                formatters = {
                    swiftformat = {
                        prepend_args = {
                            "--allman", "false",
                            "--disable", "wrapMultilineStatementBraces",
                            "--max-width", "120",
                            "--wrap-parameters", "preserve",
                            "--allow-partial-wrapping", "false",
                            "--wrap-arguments", "preserve",
                        },
                    },
                },
                -- format_on_save = function(bufnr)
                --     return { timeout_ms = 500, lsp_format = "fallback" }
                -- end,
                log_level = vim.log.levels.ERROR,
            })
        end,
    },
}
