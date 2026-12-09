-- ============================================================================
-- Movement keymappings: scrolling, word motion, and line moving.
-- Split out of editor.lua (2026-08-15) to mirror docs/keymappings/
-- movement.md. Master index: ./init.lua.
-- ============================================================================

local M = {}

-- require("jwa.keymappings.movement").setup()
function M.setup()
    local function map(modes, lhs, rhs, opts)
        vim.keymap.set(modes, lhs, rhs, opts or {})
    end

    -- Word/cursor motion in n/i/v. The same RHS works in all three modes:
    --   n: built-in motion jumps the cursor (e.g. b/w move by word).
    --   i: the motion wrapped in <Cmd>normal! ...<CR>, which executes
    --      a normal-mode command without visibly switching modes --
    --      the mode indicator stays on "-- INSERT --" and the cursor
    --      keeps its insert shape throughout. The "<C-o>" .. motion
    --      alternative does the same jump but briefly enters the
    --      "-- (insert) --" one-shot sub-mode, which flashes the
    --      mode indicator (and, with our guicursor settings, the
    --      cursor shape). Readers tend to parse that flicker as
    --      "I was kicked back to normal mode" even though the
    --      buffer state is fine, so <Cmd> is the friendlier shape.
    --   v: the motion extends the active selection in that direction.
    -- Visual mode intentionally does NOT prepend <Esc>: dropping the
    -- selection mid-extend is the opposite of what these keys are for.
    local function word_motion(lhs, motion)
        map("n", lhs, motion, { silent = true })
        map("i", lhs, "<Cmd>normal! " .. motion .. "<CR>", { silent = true })
        map("v", lhs, motion, { silent = true })
    end

    -- Scroll cmd in n/i; extend selection by visual_motion in v.
    --   n/i: cmd (e.g. <C-e>/<C-y>) scrolls the viewport without
    --        moving the cursor. Insert mode wraps cmd in
    --        <Cmd>normal! ...<CR> so the scroll runs without
    --        dropping into the "-- (insert) --" sub-mode -- same
    --        reasoning as word_motion's insert variant above.
    --        The <C-e> / <C-y> notation inside the <Cmd> span is
    --        handled by Vim's `<>` notation pass and expands to the
    --        literal control character before the command executes,
    --        so :normal! sees the correct keystroke.
    --   v: visual_motion (e.g. <Up>/<Down>) extends the selection by
    --      one line. The raw scroll command would leave the selection
    --      range unchanged while pushing it off-screen, which is
    --      rarely what you want once a select is in progress.
    local function scroll(lhs, cmd, visual_motion)
        map("n", lhs, cmd)
        map("i", lhs, "<Cmd>normal! " .. cmd .. "<CR>")
        map("v", lhs, visual_motion, { silent = true })
    end

    -- --- Scrolling (Ctrl + Up/Down) -------------------------------------
    -- Normal/insert: scroll the viewport without moving the cursor.
    -- Visual: extend the selection by one line in that direction, so
    -- the same key keeps a live select growing instead of scrolling
    -- away from it.
    scroll("<C-Down>", "<C-e>", "<Down>")
    scroll("<C-Up>", "<C-y>", "<Up>")

    -- --- Word motion (Ctrl + Left/Right) --------------------------------
    -- Normal/insert: jump the cursor by one word in that direction.
    -- Visual: extend the selection by one word, keeping visual mode
    -- active across the press.
    word_motion("<C-Left>", "b")
    word_motion("<C-Right>", "w")

    -- --- Move line / block (Alt + Up/Down) ------------------------------
    map("n", "<A-Up>", ":m .-2<CR>==", {
        silent = true,
        desc = "Move line up",
    })
    map("n", "<A-Down>", ":m .+1<CR>==", {
        silent = true,
        desc = "Move line down",
    })
    map("v", "<A-Up>", ":m '<-2<CR>gv=gv", {
        silent = true,
        desc = "Move block up",
    })
    map("v", "<A-Down>", ":m '>+1<CR>gv=gv", {
        silent = true,
        desc = "Move block down",
    })
    map("i", "<A-Up>", "<Esc>:m .-2<CR>==gi", {
        silent = true,
        desc = "Move line up (insert)",
    })
    map("i", "<A-Down>", "<Esc>:m .+1<CR>==gi", {
        silent = true,
        desc = "Move line down (insert)",
    })
    -- --- Window resize (Alt + h/j/k/l) ------------------------------------
    -- Resize the CURRENT window; hold the key for continuous growth or
    -- shrinkage. Step of 2 keeps it quick without jumping. Alt+arrows
    -- are taken by line moving; the letter forms were free. One-shot
    -- alternatives stay built in: <C-w>= equalize, <C-w>_ / <C-w>|
    -- maximize, :resize N exact.
    map("n", "<M-h>", "<Cmd>vertical resize -2<CR>", { silent = true, desc = "Window narrower" })
    map("n", "<M-l>", "<Cmd>vertical resize +2<CR>", { silent = true, desc = "Window wider" })
    map("n", "<M-j>", "<Cmd>resize -2<CR>", { silent = true, desc = "Window shorter" })
    map("n", "<M-k>", "<Cmd>resize +2<CR>", { silent = true, desc = "Window taller" })

    -- --- Divider moves (tmux prefix C-arrow after <C-w>) ------------------
    -- tmux's resize-pane moves the divider in the arrow's direction, so
    -- the current window grows or shrinks depending on which side of the
    -- divider it sits: Left shrinks a window with a neighbour on its
    -- right and grows the rightmost one. :resize moves the right/bottom
    -- border when there is one and the left/top border otherwise, which
    -- is exactly that rule.
    --
    -- Like tmux's -r bindings, the prefix is typed once: after a move,
    -- a bare Ctrl-arrow keeps moving until 'timeoutlen' passes with no
    -- key or another key arrives, which is put back and runs as typed.
    -- tmux waits 500ms, but keyboard autorepeat commonly starts about
    -- then, so holding the arrow down would race the timeout.
    local divider_keys = { ["<C-Left>"] = "h", ["<C-Right>"] = "l", ["<C-Up>"] = "k", ["<C-Down>"] = "j" }

    local function move_divider(dir, step)
        local vertical = dir == "h" or dir == "l"
        local after = vertical and "l" or "j"
        local cur = vim.fn.winnr()
        local has_after = vim.fn.winnr(after) ~= cur
        -- No neighbour on this axis means no divider; :resize on the only
        -- window in a column would grow the command line instead.
        if not has_after and vim.fn.winnr(vertical and "h" or "k") == cur then
            return false
        end
        local grow = (dir == after) == has_after
        vim.cmd((vertical and "vertical " or "") .. "resize " .. (grow and "+" or "-") .. step)
        return true
    end

    local function divider_mode(dir)
        return function()
            -- Without a divider to move, do not hold on to the Ctrl-arrows:
            -- a word motion typed right after would be swallowed.
            if not move_divider(dir, vim.v.count1) then
                return
            end
            while true do
                vim.cmd.redraw()
                local ready = vim.wait(vim.o.timeoutlen, function()
                    return vim.fn.getchar(1) ~= 0
                end, 10)
                if not ready then
                    return
                end
                local key = vim.fn.getcharstr()
                local next_dir = divider_keys[vim.fn.keytrans(key)]
                if not next_dir then
                    vim.api.nvim_feedkeys(key, "it", false)
                    return
                end
                move_divider(next_dir, 1)
            end
        end
    end

    for key, dir in pairs(divider_keys) do
        map("n", "<C-w>" .. key, divider_mode(dir), { desc = "Move the divider (tmux " .. key .. ", repeats)" })
    end

    -- --- Window split (tmux prefix keys after <C-w>) ----------------------
    -- Aliases for tmux muscle memory; no built-in CTRL-W command uses
    -- these characters. The two tools name the direction oppositely:
    -- tmux's % is split-window -h (panes side by side), which Vim calls
    -- a vertical split after the divider line. The RHS is the built-in
    -- key rather than <Cmd>vsplit<CR> so a count still sets the width.
    map("n", "<C-w>%", "<C-w>v", { desc = "Split window side by side (tmux %)" })
    map("n", '<C-w>"', "<C-w>s", { desc = 'Split window top and bottom (tmux ")' })
end

return M
