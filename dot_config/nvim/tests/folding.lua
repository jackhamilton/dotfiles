local folding = require("core.folding")
folding.setup()

local function foldTexts(language, lines)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    local parser = vim.treesitter.get_parser(buf, language)
    local tree = parser:parse()[1]
    local query = assert(vim.treesitter.query.get(language, "folds"), language .. " folds query")
    local captures = {}

    for id, node in query:iter_captures(tree:root(), buf) do
        if query.captures[id] == "fold" then
            captures[#captures + 1] = vim.treesitter.get_node_text(node, buf)
        end
    end

    vim.api.nvim_buf_delete(buf, { force = true })
    return captures
end

local function assertCaptured(language, lines, expected, excluded)
    local captures = foldTexts(language, lines)
    local text = table.concat(captures, "\n")
    for _, pattern in ipairs(expected) do
        assert(text:find(pattern, 1, true), ("%s should fold %q"):format(language, pattern))
    end
    for _, pattern in ipairs(excluded or {}) do
        assert(not text:find(pattern, 1, true), ("%s should leave %q unfolded"):format(language, pattern))
    end
end

assertCaptured("c", {
    '#include "one.h"',
    '#include "two.h"',
    "int top() {",
    "    return 1;",
    "}",
}, { "one.h", "two.h", "int top()" })

assertCaptured("cpp", {
    '#include "one.hpp"',
    "namespace nested {",
    "int helper() { return 1; }",
    "class Widget {",
    "public:",
    "    void method() { work(); }",
    "};",
    "}",
    "void Widget::outOfLine() { work(); }",
    "int top() { return 2; }",
}, { "helper()", "method()", "outOfLine()", "int top()" })

assertCaptured("swift", {
    "import Foundation",
    "import Cocoa",
    "class Widget {",
    "    func method() {",
    '        print("member")',
    "    }",
    "}",
    "func top() {",
    '    print("top")',
    "}",
}, { "Foundation", 'print("member")', 'print("top")' })

assertCaptured("rust", {
    "use a::A;",
    "use b::B;",
    "mod nested {",
    "    fn scoped() { println!(\"nested\"); }",
    "}",
    "struct Widget;",
    "impl Widget {",
    "    fn method() { println!(\"member\"); }",
    "}",
    "fn top() { println!(\"top\"); }",
}, { "a::A", "scoped()", "method()", "fn top()" })

assertCaptured("javascript", {
    'import { A } from "a";',
    'import { B } from "b";',
    "class Widget {",
    "    method() { work(); }",
    "}",
    "function top() { work(); }",
}, { 'from "a"', "method()", "function top()" })

assertCaptured("typescript", {
    'import { A } from "a";',
    "namespace Nested {",
    "    function scoped() { work(); }",
    "}",
    "class Widget {",
    "    method() { work(); }",
    "}",
    "function top() { work(); }",
}, { 'from "a"', "scoped()", "method()", "function top()" })

assertCaptured("tsx", {
    'import { A } from "a";',
    "class Widget {",
    "    render() { return <div />; }",
    "}",
    "function top() { return <div />; }",
}, { 'from "a"', "render()", "function top()" })

assertCaptured("haskell", {
    "import Data.List",
    "import Data.Maybe",
    "class Foo a where",
    "  member :: a -> a",
    "instance Foo Int where",
    "  member x = x",
    "top :: Int -> Int",
    "top x = x",
}, { "Data.List", "member x = x", "top x = x" })

assertCaptured("lua", {
    "function M:member()",
    '    print("member")',
    "end",
    "function top()",
    '    print("top")',
    "end",
}, { "function M:member()", "function top()" })

assertCaptured("lua", {
        "local options = {",
        "    enabled = true,",
        "    nested = { value = 1 },",
        "}",
    }, { "enabled = true", "nested =" })

assert(#foldTexts("nix", {
    "{",
    "  value = 1;",
    "}",
}) > 0, "Nix should expose its Tree-sitter fold candidates")

local win = vim.api.nvim_get_current_win()
local luaTable = vim.api.nvim_create_buf(false, false)
vim.api.nvim_buf_set_lines(luaTable, 0, -1, false, {
    "",
    "local options = {",
    "    enabled = true,",
        "    nested = {",
        "        value = 1,",
        "    },",
    "}",
})
vim.api.nvim_win_set_buf(win, luaTable)
vim.bo[luaTable].filetype = "lua"
folding.apply(win, luaTable)
assert(vim.fn.foldclosed(2) == -1, "Lua table folds should start open")
assert(vim.fn.foldclosed(4) == -1, "nested Lua table folds should start open")
vim.api.nvim_win_set_cursor(win, { 2, 0 })
vim.cmd("normal! zc")
assert(vim.fn.foldclosed(2) == 2, "Lua table folds should remain manually closable")

local buf = vim.api.nvim_create_buf(false, false)
vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
    "class CursorTarget {",
    "    func member() {",
    '        print("visible")',
    "    }",
    "}",
    "func top() {",
    '    print("top")',
    "}",
})
vim.api.nvim_win_set_buf(win, buf)
vim.bo[buf].filetype = "swift"
vim.api.nvim_win_set_cursor(win, { 1, 0 })
folding.apply(win, buf)
assert(vim.fn.foldclosed(2) == 2, "member functions should start folded")
assert(vim.fn.foldclosed(7) == -1, "top-level functions should start open")
assert(vim.wo[win].foldmethod == "expr", "supported filetypes should use Tree-sitter folding")
vim.api.nvim_win_set_cursor(win, { 6, 0 })
vim.cmd("normal! zc")
assert(vim.fn.foldclosed(7) == 6, "top-level functions should remain manually foldable")

local preview = vim.api.nvim_create_buf(false, false)
vim.api.nvim_buf_set_lines(preview, 0, -1, false, {
    "class PreviewTarget {",
    "    func member() {",
    '        print("visible")',
    "    }",
    "}",
})
vim.bo[preview].buftype = "nofile"
local preview_win = vim.api.nvim_open_win(preview, false, {
    relative = "editor",
    row = 1,
    col = 1,
    width = 30,
    height = 5,
})
vim.w[preview_win].snacks_picker_preview = true
folding.applyPreview({
    closed = false,
    preview = {
        win = {
            buf = preview,
            win = preview_win,
            valid = function() return true end,
        },
    },
}, { file = "/tmp/PreviewTarget.swift" })
vim.wait(20)
assert(vim.bo[preview].filetype == "swift", "previews should adopt the selected filetype")
assert(vim.wo[preview_win].foldmethod == "expr", "previews should use normal language folding")

local documentation = vim.api.nvim_create_buf(false, false)
vim.api.nvim_buf_set_lines(documentation, 0, -1, false, {
    "class Documentation {",
    "    func member() { print(1) }",
    "}",
})
vim.bo[documentation].buftype = "nofile"
vim.bo[documentation].filetype = "swift"
local float = vim.api.nvim_open_win(documentation, false, {
    relative = "editor",
    row = 1,
    col = 1,
    width = 30,
    height = 4,
})
folding.apply(float, documentation)
assert(not vim.wo[float].foldenable, "documentation floats should remain fully expanded")

local nix = vim.api.nvim_create_buf(false, false)
vim.api.nvim_buf_set_lines(nix, 0, -1, false, {
    "{",
    "  value = 1;",
    "}",
})
vim.api.nvim_win_set_buf(win, nix)
vim.bo[nix].filetype = "nix"
folding.apply(win, nix)
assert(vim.wo[win].foldenable, "Nix should have folding enabled")
assert(vim.wo[win].foldmethod == "expr", "Nix should use its Tree-sitter query")
assert(vim.fn.foldclosed(1) == -1, "Nix folds should be open by default")
vim.cmd("normal! zM")
assert(vim.fn.foldclosed(1) == 1, "Nix folds should remain manually closable")
folding.apply(win, nix)
assert(vim.fn.foldclosed(1) == 1, "re-entering a buffer should preserve manual fold changes")

vim.api.nvim_buf_delete(buf, { force = true })
vim.api.nvim_buf_delete(luaTable, { force = true })
vim.api.nvim_win_close(preview_win, true)
vim.api.nvim_buf_delete(preview, { force = true })
vim.api.nvim_win_close(float, true)
vim.api.nvim_buf_delete(documentation, { force = true })
vim.api.nvim_buf_delete(nix, { force = true })
print("folding: ok")
