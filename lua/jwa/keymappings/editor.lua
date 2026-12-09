-- ============================================================================
-- Editing keymappings: mainstream-editor conventions on top of Vim.
-- Split out of the old single keymap.lua (2026-08-15); the maps and
-- their rationale are verbatim from there. Master index: ./init.lua.
--
-- Sections (in order): Clipboard, Save / quit, Substitute, Undo,
-- Select all, Visual selection, Comment toggle. (Scrolling, word
-- motion and line moving moved to ./movement.lua, 2026-08-15.)
-- ============================================================================

local M = {}

-- require("jwa.keymappings.editor").setup()
function M.setup()
    -- The modern API (vim.keymap.set) defaults to noremap=true and silent=false,
    -- which is what we want for nearly every binding here. The opts table
    -- below is forwarded as-is for the few maps that need overrides
    -- (silent=true for maps that shouldn't echo, remap=true for the comment
    -- toggle that delegates to Neovim's built-in `gc` operator, desc=... for
    -- which-key UIs).
    local function map(modes, lhs, rhs, opts)
        vim.keymap.set(modes, lhs, rhs, opts or {})
    end

    -- Same RHS in normal AND insert; insert version prepends <Esc>.
    local function ni(lhs, rhs)
        map("n", lhs, rhs)
        map("i", lhs, "<Esc>" .. rhs)
    end

    -- Run an Ex command and, when it fails, show its error as the one line
    -- the command line would print. vim.cmd raises the error instead, and
    -- an error raised out of a mapping or a user command reaches the
    -- screen as an E5108 Lua stack traceback behind a hit-enter prompt.
    -- Returns whether the command succeeded.
    local function ex(cmd)
        local ok, err = pcall(vim.cmd, cmd)
        if not ok then
            vim.api.nvim_echo({ { (tostring(err):gsub("^.-Vim%(%a+%):", "")), "ErrorMsg" } }, true, {})
        end
        return ok
    end

    -- Forward declaration: the disk-aware save behind every Ctrl-S.
    -- Defined in the Save / quit section below; declared here because
    -- the visual-mode Ctrl-S in the Clipboard section calls it too.
    local smart_save

    -- --- Clipboard (system) ---------------------------------------------
    -- Copy and cut name the `+` register outright. With 'clipboard' set to
    -- unnamedplus a plain `y` already lands there, but these keys promise
    -- the system clipboard, and should keep that promise whatever the
    -- option says.
    --
    -- Ctrl-C takes over copy from Vim's own visual Ctrl-C, which only
    -- cancels the selection; that job moves to Ctrl-D just below.
    map("v", "<C-c>", '"+y')
    map("v", "<C-X>", '"+x')
    -- The same pair in normal mode, on the whole current line; a count
    -- typed first takes that many lines, `3<C-c>` running as `3"+yy`.
    --
    -- Ctrl-C costs nothing that matters: mapped, it applies only while Neovim
    -- waits for a key, and a command that is busy is still interrupted by it
    -- (:h map_CTRL-C). A Rocq buffer is the exception - Coqtail binds
    -- Ctrl-C there to interrupt Rocq, and a buffer-local mapping outranks
    -- this one. Ctrl-X costs Vim's decrement of the number under the cursor;
    -- Ctrl-A still increments.
    map("n", "<C-c>", '"+yy', { desc = "Copy the current line to the system clipboard" })
    map("n", "<C-x>", '"+dd', { desc = "Cut the current line to the system clipboard" })
    -- De-select: leave visual or select mode for normal, as <Esc> does. A
    -- callback rather than the string "<Esc>", for the reason given at the
    -- visual Ctrl-S below - as a mapping's string RHS, <Esc> does not leave
    -- Select mode entered from a snippet placeholder. Named because visual
    -- Ctrl-Q, with the quit maps further down, is the same action.
    local function leave_visual()
        local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
        vim.api.nvim_feedkeys(esc, "tx", false)
    end
    -- Ctrl-D takes Vim's half-page scroll in visual mode; normal-mode Ctrl-D
    -- is a different binding, in keymappings/navigation.lua.
    map("v", "<C-d>", leave_visual, { silent = true, desc = "Leave visual/select mode (same as <Esc>)" })
    -- Save (visual/select) needs a Lua callback rather than the obvious
    -- string RHS "<Esc>:w<CR>". Quirk: when Select mode was entered via
    -- <C-g> from Visual (the path snippet engines like vim.snippet take when
    -- jumping to a ${1:placeholder}), an <Esc> inside a mapping's string
    -- RHS reliably saves but does NOT exit Select mode. Vim's mapping-
    -- RHS processing diverges from typed-key processing for the mode-
    -- exit transition in this specific entry path; <Esc> typed directly
    -- exits, but <Esc> as the first byte of a RHS does not. (Other
    -- entry paths -- gh, gH, the visual-mode case -- worked fine with
    -- the string RHS.)
    --
    -- A Lua callback that calls vim.api.nvim_feedkeys('<Esc>', 'tx', ...)
    -- with the 't' flag (process as if typed) and 'x' (execute
    -- synchronously) routes the <Esc> through the typed-key path,
    -- which reliably exits any visual/select mode regardless of entry.
    -- Then smart_save() writes (disk-aware; see the Save / quit
    -- section below).
    map("v", "<C-s>", function()
        local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
        vim.api.nvim_feedkeys(esc, "tx", false)
        smart_save()
    end, { silent = true, desc = "Save file (exit visual/select first)" })
    -- (A visual-mode <C-l> alias for `gc` lived here until 2026-08-15;
    -- removed on user request to free the key - Ctrl-/ in the Comment
    -- toggle section below is the one comment binding.)

    -- --- Terminal mode --------------------------------------------------
    -- Esc leaves terminal mode for normal mode, where the output scrolls,
    -- searches and yanks like any buffer; i or a goes back in. The built-in
    -- <C-\><C-n> keeps working. The price is Esc itself for the program in
    -- the terminal: one that needs it gets it back with a buffer-local
    -- <Esc> map, as the lazygit float in lua/jwa/git.lua does.
    map("t", "<Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode for normal mode" })

    -- --- Save / quit ----------------------------------------------------
    -- Save (Ctrl-S) is bound in both normal and insert: hitting it
    -- mid-edit is common and you want the file written without first
    -- popping out to normal mode.
    --
    -- Quit (Ctrl-Q) is normal-mode only. While typing in insert mode
    -- it is far too easy to brush Ctrl-Q by accident, and having that
    -- close the window (potentially the whole editor if it is the
    -- last window) mid-sentence is the kind of surprise we want to
    -- avoid. Exit insert first, then quit.
    --
    -- The insert variant below is a deliberate no-op that raises a
    -- vim.notify ERROR ("Can't quit from insert mode; press <Esc>
    -- first"). Without it Ctrl-Q would fall through to Vim's default,
    -- "insert literal next char" (the same as Ctrl-V), which is
    -- silent. Reaching for Ctrl-Q expecting your normal-mode quit and
    -- getting nothing back feels like a swallowed keypress; the
    -- explicit error tells you what to do instead.
    --
    -- The visual variant steps OUT ONE LEVEL instead: it leaves visual
    -- or select mode for normal and quits nothing, where Vim's default
    -- would silently switch to blockwise visual. A selection is not
    -- text being typed, so there is no half-finished sentence to
    -- protect -- but it does mean a second Ctrl-Q, now in normal
    -- mode, quits the window.
    --
    -- vim.notify at ERROR level renders in red on the cmdline and is
    -- captured by :messages for later review. The message text does
    -- NOT match the ^rust_analyzer:%s*%-32%d+ filter installed in
    -- lsp/servers/rust_analyzer.lua, so it passes through unfiltered.
    -- --- Disk-aware Ctrl-S (2026-08-23, user request) ---------------
    -- "If someone else changed the file while we are inside it, a
    -- Ctrl-S should refresh the buffer to the newest state rather
    -- than overwrite the changes others made."
    --
    -- Every Ctrl-S therefore starts with :checktime, and the
    -- FileChangedShell handler below decides what an on-disk change
    -- means. Three cases:
    --   * only WE changed     -> ordinary write (the common path).
    --   * only the DISK moved -> the buffer is clean, so it reloads
    --     to the newest version and NOTHING is written; a WARN notice
    --     says the refresh happened.
    --   * BOTH changed        -> a real conflict no key can merge.
    --     Ctrl-S prompts (user request, same day): Mine overwrites
    --     the disk with your buffer, Theirs discards your edits and
    --     loads the disk version, Cancel (the default) leaves both
    --     versions where they are - yours in the buffer, theirs on
    --     disk - so nothing is lost by accident.
    --
    -- The handler is global (pattern *), so it also governs the
    -- checktime Neovim runs by itself (FocusGained etc.): clean
    -- buffers silently track the disk - same net effect as the
    -- 'autoread' default - and conflicted buffers are kept, warned
    -- about once, and left for Ctrl-S to explain at the moment that
    -- actually matters.
    --
    -- Bookkeeping lives in closure tables keyed by buffer number, NOT
    -- in b: variables: the reload that fcs_choice = "reload" triggers
    -- WIPES buffer-local variables (verified live - a flag set by the
    -- handler read back as nil after the reload, silently skipping the
    -- refresh notice and issuing a redundant write). disk_check holds
    -- the per-checktime result smart_save reads back; disk_warned
    -- dedupes the background conflict ERROR so focus-switching in a
    -- conflicted state does not spam. Entries clear on write, on
    -- taking the disk version, and on buffer wipeout.
    local disk_check = {}
    local disk_warned = {}
    local save_group = vim.api.nvim_create_augroup("JwaSmartSave", { clear = true })

    vim.api.nvim_create_autocmd("FileChangedShell", {
        group = save_group,
        pattern = "*",
        callback = function(args)
            local reason = vim.v.fcs_reason
            local modified = vim.bo[args.buf].modified
            if reason == "deleted" then
                -- File vanished from disk. Keep the buffer; a later
                -- save simply recreates the file.
                vim.v.fcs_choice = ""
            elseif reason == "mode" then
                -- Permission-only change; contents are untouched.
                vim.v.fcs_choice = ""
            elseif modified or reason == "conflict" then
                -- Disk changed AND the buffer holds local edits.
                vim.v.fcs_choice = ""
                disk_check[args.buf] = "conflict"
                if not disk_warned[args.buf] then
                    disk_warned[args.buf] = true
                    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(args.buf), ":.")
                    vim.schedule(function()
                        vim.notify(
                            string.format(
                                "%s changed on disk while this buffer holds unsaved edits - kept your version; Ctrl-S will ask which one wins",
                                name
                            ),
                            vim.log.levels.ERROR
                        )
                    end)
                end
            else
                -- "changed" / "time" with a clean buffer: track disk.
                vim.v.fcs_choice = "reload"
                disk_check[args.buf] = "reloaded"
                disk_warned[args.buf] = nil
            end
        end,
    })

    vim.api.nvim_create_autocmd({ "BufWritePost", "BufWipeout" }, {
        group = save_group,
        pattern = "*",
        callback = function(args)
            disk_check[args.buf] = nil
            disk_warned[args.buf] = nil
        end,
    })

    smart_save = function()
        local buf = vim.api.nvim_get_current_buf()
        -- A buffer with no file behind it yet: say what to do about it,
        -- rather than :write's bare "E32: No file name".
        if vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) == "" then
            vim.api.nvim_echo({
                { "Ctrl-S: this buffer has no file name yet - save it with :w <path>", "ErrorMsg" },
            }, true, {})
            return
        end
        -- Other non-file buffers: plain :write and its own one-line error.
        if vim.bo[buf].buftype ~= "" then
            ex("write")
            return
        end
        disk_check[buf] = nil
        -- Two reload detectors are needed: with 'autoread' on (the
        -- Neovim default) a clean buffer is reloaded WITHOUT firing
        -- FileChangedShell (verified live - the handler never ran for
        -- the clean-disk-change case), so disk_check stays empty and
        -- only the changedtick bump betrays that the buffer was
        -- replaced. The FCS "reloaded" marking still covers setups
        -- where 'autoread' is off.
        local tick = vim.api.nvim_buf_get_changedtick(buf)
        vim.cmd("silent! checktime " .. buf)
        if disk_check[buf] == "conflict" then
            local choice = vim.fn.confirm(
                "The file changed on disk while you edited it. Which version wins?",
                "&Mine (overwrite disk)\n&Theirs (discard my edits)\n&Cancel",
                3,
                "Warning"
            )
            if choice == 1 then
                if ex("silent write!") then
                    vim.notify("Ctrl-S: wrote your version over the on-disk changes", vim.log.levels.WARN)
                end
            elseif choice == 2 then
                if ex("silent edit!") then
                    disk_check[buf] = nil
                    disk_warned[buf] = nil
                    vim.notify("Ctrl-S: took the on-disk version; your edits were discarded", vim.log.levels.WARN)
                end
            else
                vim.notify(
                    "Ctrl-S: nothing done - your edits stay in the buffer, the other version stays on disk",
                    vim.log.levels.WARN
                )
            end
            return
        end
        local reloaded = disk_check[buf] == "reloaded"
            or vim.api.nvim_buf_get_changedtick(buf) ~= tick
        if reloaded and not vim.bo[buf].modified then
            vim.notify(
                "Ctrl-S: refreshed to the newer on-disk version (you had no unsaved edits)",
                vim.log.levels.WARN
            )
            return
        end
        -- :update, not :write. Ctrl-S gets pressed reflexively, often on a
        -- buffer nobody touched; an unconditional write would bump mtime
        -- every time and wake watchers, rebuilds and reload loops for a file
        -- whose bytes did not change. An explicit :w stays the way to force
        -- a write regardless.
        ex("update")
    end

    map("n", "<C-s>", smart_save, { desc = "Save (refreshes from disk if others changed the file)" })
    map("i", "<C-s>", function()
        vim.cmd("stopinsert")
        smart_save()
    end, { desc = "Save (refreshes from disk if others changed the file)" })
    -- Quit, refusing unsaved work with one line that says which buffer and
    -- what to do. Plain :q in the last window prints E37 and E162 together
    -- behind a hit-enter prompt; Ctrl-Q here and `:q` below (rewritten to
    -- :Q) both come through this instead.
    local function quit(bang)
        if bang then
            ex("quit!")
            return
        end
        local ok, err = pcall(vim.cmd, "quit")
        if ok then
            return
        end
        local cur = vim.api.nvim_get_current_buf()
        local blocker = vim.bo[cur].modified and cur or nil
        if not blocker then
            for _, b in ipairs(vim.api.nvim_list_bufs()) do
                if vim.bo[b].modified and vim.bo[b].buflisted then
                    blocker = b
                    break
                end
            end
        end
        if not blocker then
            -- Refused for another reason (a running terminal job, ...).
            vim.api.nvim_echo({ { (tostring(err):gsub("^.-Vim%(%a+%):", "")), "ErrorMsg" } }, true, {})
            return
        end
        local name = vim.api.nvim_buf_get_name(blocker)
        local what = blocker == cur and "This buffer"
            or string.format('"%s"', name == "" and "[No Name]" or vim.fn.fnamemodify(name, ":t"))
        local save = name == "" and "give it a name with :w <path>" or "save it with Ctrl-S"
        vim.api.nvim_echo({
            { string.format("%s has unsaved changes: %s, or quit without saving with :q!", what, save), "ErrorMsg" },
        }, true, {})
    end
    map("n", "<C-q>", function()
        quit(false)
    end, { desc = "Quit window" })
    vim.api.nvim_create_user_command("Q", function(opts)
        quit(opts.bang)
    end, { bang = true, desc = "Quit window; unsaved work is refused with one line" })
    map("ca", "q", function()
        return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "q") and "Q" or "q"
    end, { expr = true, desc = ":q refuses unsaved work with one readable line" })
    map("i", "<C-q>", function()
        vim.notify("Can't quit from insert mode; press <Esc> first", vim.log.levels.ERROR)
    end, { desc = "Reject quit-from-insert (use <Esc> first)" })
    map("v", "<C-q>", leave_visual, { silent = true, desc = "Leave visual/select mode (quits nothing)" })

    -- --- Save as (`:w <path>`) -------------------------------------------
    -- `:w <path>` saves the buffer as <path> and carries on editing <path>,
    -- the "Save As" of other editors; Vim's own `:w <path>` writes a copy
    -- and stays on the old file. That is :saveas, and it is reached by a
    -- command-line abbreviation turning a bare `w` at the start of the line
    -- into :W, which hands every other form straight back to :write - no
    -- argument, `:w !cmd`, `:w >> file` and `++opt` behave as they always
    -- did. A ranged `:'<,'>w file` never reaches it: the abbreviation
    -- fires only when the whole line so far is `w`.
    --
    -- The rewrite shows: `w` becomes `W` the moment the space is typed.
    -- :W is a command of its own, so :W alone also writes, the usual
    -- landing spot for a `:w` typed with Shift held.
    vim.api.nvim_create_user_command("W", function(opts)
        local args = opts.args
        local bang = opts.bang and "!" or ""
        if args == "" or args:match("^!") or args:match("^>>") or args:match("^%+%+") then
            ex("write" .. bang .. (args ~= "" and " " .. args or ""))
        else
            ex("saveas" .. bang .. " " .. args)
        end
    end, { nargs = "*", bang = true, complete = "file", desc = "Write; with a path, save as that path and edit it" })
    map("ca", "w", function()
        return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "w") and "W" or "w"
    end, { expr = true, desc = ":w <path> saves as <path>" })

    -- --- Substitute selection (Ctrl-R, visual only) ----------------------
    -- Yank the selection into register z, then pre-fill
    -- `:%s/\V<selection>//g` with the cursor parked between the slashes:
    -- type the replacement and press Enter, with inccommand previewing
    -- matches live. \V makes the selection match literally (escape covers
    -- \ and /), and newlines become \n so multi-line selections work.
    -- No `c` flag by default; add it before Enter to confirm per match.
    --
    -- Normal-mode <C-r> is Vim's BUILT-IN REDO, restored 2026-08-15 (a
    -- substitute-under-cursor map shadowed it before). Insert-mode <C-r>
    -- keeps its built-in insert-from-register.
    map(
        "v",
        "<C-r>",
        [["zy:%s/\V<C-r>=substitute(escape(@z, '\/'), '\n', '\\n', 'g')<CR>//g<Left><Left>]],
        { desc = "Substitute selection across file" }
    )

    -- --- Undo -----------------------------------------------------------
    -- Ctrl-U and Ctrl-Z both undo, mirroring mainstream-editor muscle
    -- memory, and both are normal-mode only (the insert-mode <C-z>
    -- variant was removed 2026-08-15). Mapping <C-u> shadows Vim's
    -- built-in half-page scroll; the Ctrl+Up/Down maps cover scrolling,
    -- so that is intentional. Insert-mode <C-u> keeps its built-in
    -- delete-to-line-start.
    map("n", "<C-u>", ":u<CR>", { silent = true, desc = "Undo" })
    map("n", "<C-z>", ":u<CR>", { silent = true, desc = "Undo" })

    -- --- Select all -----------------------------------------------------
    ni("<C-a>", "ggVG")

    -- --- Visual selection (Shift + arrows, n only) ----------------------
    -- Mainstream editors (VS Code, Sublime, browsers) use Shift+arrow
    -- to start a selection from the cursor and extend it as you move.
    -- These maps reproduce that gesture: enter character-wise visual
    -- mode (`v`) and then issue the matching arrow so the selection
    -- grows in that direction.
    --
    -- Once visual mode is active, the un-shifted arrow keys already
    -- continue extending the selection, so Shift is only needed for
    -- the initial keypress. <Esc> (or pressing `v` again) clears it.
    --
    -- Why character-wise (`v`) rather than line-wise (`V`): mainstream
    -- editors preserve the cursor's column when extending up/down, and
    -- character-wise visual matches that. Use `V` manually when you
    -- want whole-line selection.
    --
    -- Normal-mode only on purpose: in visual mode the un-shifted
    -- arrow keys already do the right thing (extend by one step), and
    -- in insert mode we leave Vim's defaults alone. The previous
    -- Shift+arrow bindings (scroll / word motion) were redundant with
    -- their Ctrl twins, so removing them frees these keys cleanly.
    map("n", "<S-Up>", "v<Up>", {
        silent = true,
        desc = "Start visual selection, extend up",
    })
    map("n", "<S-Down>", "v<Down>", {
        silent = true,
        desc = "Start visual selection, extend down",
    })
    map("n", "<S-Left>", "v<Left>", {
        silent = true,
        desc = "Start visual selection, extend left",
    })
    map("n", "<S-Right>", "v<Right>", {
        silent = true,
        desc = "Start visual selection, extend right",
    })

    -- --- Comment toggle (Ctrl + /) --------------------------------------
    --
    -- VS Code-style Ctrl+/ to toggle comment. Maps both <C-/> and
    -- <C-_> to the same RHS because terminals are inconsistent about
    -- which byte they send for Ctrl+/:
    --
    --   * Modern terminals with the CSI u / kitty keyboard protocol
    --     enabled (kitty, alacritty, wezterm, foot, recent xterm) can
    --     deliver a distinct <C-/> to Neovim 0.10+.
    --   * Older terminals, default tmux, default xterm -- Ctrl+/
    --     comes through as <C-_>, the original ASCII US (0x1F) byte
    --     produced by the historical Ctrl+/ keymap on ASCII keyboards.
    --
    -- Mapping both means the same physical keypress works regardless
    -- of which terminal Neovim is running under, with no per-machine
    -- branching.
    --
    -- RHS:
    --   * n: gcc  (toggle the current line; built-in operator since
    --             Neovim 0.10, language-aware via &commentstring --
    --             // for Rust / C / Go / JS, -- for Lua / Haskell /
    --             SQL, # for Python / shell, <!-- ... --> for HTML).
    --   * v: gc   (toggle the active visual selection).
    --
    -- remap = true is load-bearing: we are delegating to the gcc / gc
    -- operators, which are themselves mappings. Without remap, the
    -- RHS would be fed back as the literal keystrokes "gcc" / "gc"
    -- with no operator behind them, and nothing useful would happen.
    --
    -- Insert mode is deliberately unmapped. <C-_> in insert mode is
    -- Vim's built-in "language switch" (toggles the keymap set by
    -- :h 'keymap'; rarely used but real), and there's no clean
    -- VS Code parallel for Ctrl+/ in insert anyway -- exit insert
    -- first if you want to toggle a comment.
    --
    -- History: a visual-mode <C-l> alias (predating this section) also
    -- toggled comments until 2026-08-15; removed to keep Ctrl-/ as the
    -- ONE comment binding and free <C-l> for future use. <C-_> below is
    -- NOT a second binding in that sense: it is the same physical
    -- Ctrl+/ keypress as delivered by legacy terminal encodings (see
    -- the explanation above), so it can never be reassigned safely.
    for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
        map("n", lhs, "gcc", {
            remap = true,
            desc = "Toggle comment on current line",
        })
        map("v", lhs, "gc", {
            remap = true,
            desc = "Toggle comment on selection",
        })
    end
end

return M
