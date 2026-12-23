vim.diagnostic.config({
    virtual_lines = true,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = '',
            [vim.diagnostic.severity.WARN] = '',
            [vim.diagnostic.severity.INFO] = '󰌵',
            [vim.diagnostic.severity.HINT] = '',
        },
    }
})

-- adds blink.cmp capabilities to nvim-lspconfig defaults which should load automatically
vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities({}, true) })

vim.lsp.config('nixd', {
    settings = {
        nixd = {
            formatting = {
                command = { "nixfmt" },
            },
        },
    },
})

vim.lsp.config('html', {
    settings = {
        css = { validate = true },
        html = { validate = { styles = true } },
    },
})

vim.lsp.enable({
    'clangd',
    'sourcekit',
    'lua_ls',
    'nixd',
    'yamlls',
    'gh_actions_ls',
    'roc',
    'elmls',
    'ts_ls',
    'html',
    'cssls',
    'tailwindcss'
})

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client.name == 'sourcekit' then
            require('utils.lsp_references').wrap_client(client)
        end
    end,
})
