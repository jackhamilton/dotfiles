local bufnr = vim.api.nvim_get_current_buf()
local function map(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { silent = true, buffer = bufnr, desc = desc })
end

vim.keymap.set(
	"n",
	"<leader>a",
	function()
		vim.cmd.RustLsp('codeAction') -- supports rust-analyzer's grouping
		-- or vim.lsp.buf.codeAction() if you don't want grouping.
	end,
	{ silent = true, buffer = bufnr, desc = "Rust code action" }
)

map("<leader>Dg", function()
	vim.cmd.RustLsp("debuggables")
end, "Choose Rust target to debug")

map("<leader>Dc", function()
	vim.cmd.RustLsp("debug")
end, "Debug Rust target at cursor")
