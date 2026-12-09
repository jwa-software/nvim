-- ============================================================================
-- Navigation keymappings: file tree toggle + buffer cycling.
-- Split out of the old single keymap.lua (2026-08-15). Master index:
-- ./init.lua.
-- ============================================================================

local M = {}

-- require("jwa.keymappings.navigation").setup()
function M.setup()
    local function map(modes, lhs, rhs, opts)
        vim.keymap.set(modes, lhs, rhs, opts or {})
    end

    -- --- File tree (neo-tree sidebar) ------------------------------------
    -- <C-t> opens the tree on the left, rooted at the current file's
    -- project with the file revealed, or closes it when it is open (focus
    -- anywhere). Root choice and size keeping live in lua/jwa/explorer.lua;
    -- the keys inside the tree are neo-tree's, configured in
    -- plugins/spec/neo_tree.lua. Neo-tree maps nothing on <C-t>, so this
    -- same key closes the tree from inside it.
    map("n", "<C-t>", function()
        require("jwa.explorer").toggle()
    end, {
        silent = true,
        desc = "Toggle the file tree at the current file's project",
    })

    -- --- Buffers --------------------------------------------------------
    -- A buffer is a file Neovim has loaded into memory; these keys move
    -- between buffers and close them. Opening a file, or picking a buffer
    -- from a list, is handled by telescope (<leader>ff / <leader>fb).
    --
    -- Returning after a jump: commands like gd (go-to-definition) can send
    -- you off into another file. Neovim records each such jump in the
    -- jumplist; press <C-o> to jump back to where you were and <C-i> to go
    -- forward again. <C-^> toggles between the current and previous buffer.
    -- (<C-o> / <C-i> / <C-^> are built-in Neovim keys, listed here for
    -- reference; this file does not map them.)
    -- With a single listed buffer, :bnext/:bprevious silently stay put;
    -- explain the no-op with a WARN notice instead (WARN, not ERROR: a
    -- short one-line notify interrupts nothing).
    local function cycle_buffer(cmd)
        if #vim.fn.getbufinfo({ buflisted = 1 }) <= 1 then
            vim.notify("Only one buffer is open", vim.log.levels.WARN)
            return
        end
        vim.cmd(cmd)
    end

    -- BufferLineCycleNext / Prev rather than :bnext / :bprevious. With
    -- bufferline's default ordering the two are the same walk, so this
    -- changes nothing today. It matters the day a tab gets dragged or
    -- `sort_by` is changed: bufferline's commands follow the order shown in
    -- the bar, while :bnext is hardcoded to buffer numbers and would start
    -- moving the highlight somewhere the eye did not expect. See the spec in
    -- plugins/spec/bufferline.lua.
    map("n", "]b", function()
        cycle_buffer("BufferLineCycleNext")
    end, {
        silent = true,
        desc = "Next buffer (warns when only one is open)",
    })
    map("n", "[b", function()
        cycle_buffer("BufferLineCyclePrev")
    end, {
        silent = true,
        desc = "Previous buffer (warns when only one is open)",
    })
    -- The same two walks on the arrow keys. Ctrl-Shift-arrow has to survive
    -- the terminal to arrive here at all: it is a modified key, encoded only
    -- where the terminal says so, and a terminal that binds it for itself
    -- eats it before Neovim sees anything - kitty's own tab keys are bound
    -- to exactly this pair in ~/.config/kitty/modules/tabs.conf.
    map("n", "<C-S-Right>", function()
        cycle_buffer("BufferLineCycleNext")
    end, {
        silent = true,
        desc = "Next buffer (same as ]b)",
    })
    map("n", "<C-S-Left>", function()
        cycle_buffer("BufferLineCyclePrev")
    end, {
        silent = true,
        desc = "Previous buffer (same as [b)",
    })
    -- Closing goes through lua/jwa/buffers.lua rather than :bdelete, so the
    -- window stays and shows another buffer instead of closing with the
    -- file (see that module's header).
    local function close_buffer()
        require("jwa.buffers").delete()
    end
    map("n", "<leader>bd", close_buffer, {
        silent = true,
        desc = "Close (delete) current buffer, keeping its window",
    })
    -- The same close on the key a tabbed editor puts it on, and it depends on
    -- the terminal the same way the arrow pair does: kitty binds this one to
    -- close_tab by default, which is removed in the same file as the arrows.
    map("n", "<C-S-w>", close_buffer, {
        silent = true,
        desc = "Close (delete) current buffer (same as <leader>bd)",
    })
    -- The same close again, on a key needing no terminal support at all.
    -- It takes Vim's half-page scroll down, and only that: Ctrl-F still
    -- scrolls a whole page down. Visual-mode Ctrl-D is a different binding,
    -- in keymappings/editor.lua.
    map("n", "<C-d>", close_buffer, {
        silent = true,
        desc = "Close (delete) current buffer (same as <leader>bd)",
    })
end

return M
