return {
    name = 'roc_lsp',
    cmd = { 'roc', 'experimental-lsp', '--debug-transport' },
    filetypes = { 'roc' },
    root_markers = {
        'main.roc',
        'app.roc'
    },
    single_file_support = true,
}
