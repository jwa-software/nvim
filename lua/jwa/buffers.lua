-- ============================================================================
-- Closing a buffer without closing the windows it is in.
--
-- Plain :bdelete closes every window that shows the buffer. With the file
-- tree open beside a single editing window, closing the file there closed
-- the editing window too and left the tree alone on screen. This keeps the
-- layout: each such window is first given another buffer - the alternate
-- one, else the previous one in the list, else a fresh empty buffer when
-- the closed file was the last - and only then is the buffer deleted.
--
-- Who calls what (no setup() - the module is required on demand):
--   * keymappings/navigation.lua      <C-d>, <C-S-w>, <leader>bd -> M.delete()
--   * plugins/spec/bufferline.lua     click on a tab's close icon, right
--                                     click on a tab -> M.delete(bufnr)
--   * plugins/spec/neo_tree.lua       file opened from the tree ->
--                                     M.drop_empty()
-- ============================================================================

local M = {}

-- :bdelete from Lua, with a refusal shown as the one line the command line
-- would print rather than an E5108 stack traceback.
local function bdelete(buf)
    local ok, err = pcall(vim.cmd, "bdelete " .. buf)
    if not ok then
        vim.api.nvim_echo({ { (tostring(err):gsub("^.-Vim%(%a+%):", "")), "ErrorMsg" } }, true, {})
    end
end

-- Close `buf` (default: the current buffer), keeping every window open.
--
-- A buffer with unsaved changes is refused, as :bdelete refuses it,
-- before any window is touched. Special buffers (terminals, the file tree,
-- help, ...) are left to plain :bdelete, which already knows their rules -
-- a terminal with a running job, for one, asks for the bang.
function M.delete(buf)
    if buf == nil or buf == 0 then
        buf = vim.api.nvim_get_current_buf()
    end
    if vim.bo[buf].buftype ~= "" then
        bdelete(buf)
        return
    end
    if vim.bo[buf].modified then
        vim.api.nvim_echo({
            {
                string.format("E89: No write since last change for buffer %d (save it, or :bdelete! %d to discard)", buf, buf),
                "ErrorMsg",
            },
        }, true, {})
        return
    end
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.api.nvim_win_call(win, function()
            local alt = vim.fn.bufnr("#")
            if alt > 0 and alt ~= buf and vim.bo[alt].buflisted then
                vim.api.nvim_win_set_buf(win, alt)
                return
            end
            pcall(vim.cmd, "bprevious")
            if vim.api.nvim_win_get_buf(win) == buf then
                vim.cmd("enew")
            end
        end)
    end
    bdelete(buf)
end

-- Wipe listed buffers that are unnamed, empty, unchanged and in no window.
--
-- Starting on a directory (`nvim .`) or with no file at all leaves such a
-- [No Name] buffer behind, and a file opened from the tree takes a buffer
-- of its own rather than reusing it, the way :edit would. Nothing can be
-- lost here: a buffer with any text, a name or a change is never touched.
function M.drop_empty()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if
            vim.api.nvim_buf_is_valid(buf)
            and vim.bo[buf].buflisted
            and vim.bo[buf].buftype == ""
            and vim.api.nvim_buf_get_name(buf) == ""
            and not vim.bo[buf].modified
            and vim.api.nvim_buf_line_count(buf) == 1
            and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
            and #vim.fn.win_findbuf(buf) == 0
        then
            vim.api.nvim_buf_delete(buf, {})
        end
    end
end

return M
