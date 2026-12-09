-- ============================================================================
-- File explorer sidebar: what <C-t> opens, and what the sidebar leaves
-- behind when it closes. The tree itself is neo-tree, configured in
-- lua/jwa/plugins/spec/neo_tree.lua.
--
-- Who calls what (no setup() - the module is required on demand):
--   * keymappings/navigation.lua  <C-t> -> M.toggle()
--   * plugins/spec/neo_tree.lua   window open / close events ->
--                                 M.remember_sizes() / M.restore_sizes()
-- ============================================================================

local M = {}

-- Open the tree on the left, or close it when it is already open.
--
-- The root is the current file's project: the nearest .git above it, or
-- the file's own folder outside any repository, and the file itself is
-- revealed. Neo-tree's stock reveal roots the tree at the cwd instead and
-- asks to change the cwd for a file outside it; the cwd stays where nvim
-- was started, so a file opened from elsewhere would hit that prompt on
-- every press. A buffer that is not a file on disk (a terminal, a fresh
-- [No Name]) gets the tree at the cwd.
function M.toggle()
    local name = vim.api.nvim_buf_get_name(0)
    local file = vim.bo.buftype == "" and name ~= "" and vim.uv.fs_stat(name) and name or nil
    local root = file and (vim.fs.root(file, ".git") or vim.fs.dirname(file)) or vim.fn.getcwd()
    require("neo-tree.command").execute({
        toggle = true,
        source = "filesystem",
        position = "left",
        dir = root,
        reveal_file = file,
    })
end

-- Sizes of the other windows just before the tree opened. With
-- 'equalalways' on (the default), closing any window evens out every
-- window in the tab, which would throw away sizes set by hand; closing the
-- tree puts these back instead.
local saved_sizes = nil

local function window_sizes()
    local sizes = {}
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_config(w).relative == "" then
            sizes[w] = { vim.api.nvim_win_get_width(w), vim.api.nvim_win_get_height(w) }
        end
    end
    return sizes
end

function M.remember_sizes()
    saved_sizes = window_sizes()
end

function M.restore_sizes()
    local before = saved_sizes
    saved_sizes = nil
    if before == nil then
        return
    end
    -- Only the same set of windows can take the old sizes back; after a
    -- split or close in the meantime they no longer add up.
    local now = window_sizes()
    if vim.tbl_count(now) ~= vim.tbl_count(before) then
        return
    end
    for w in pairs(now) do
        if before[w] == nil then
            return
        end
    end
    -- Two passes, as winrestcmd() does: sizing one window moves its
    -- neighbours, so a window set early can be pushed off by a later one.
    for _ = 1, 2 do
        for w, size in pairs(before) do
            vim.api.nvim_win_set_width(w, size[1])
            vim.api.nvim_win_set_height(w, size[2])
        end
    end
end

return M
