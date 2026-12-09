-- ============================================================================
-- The Rocq themes: rocq-dark and rocq-light, what a Rocq source window is
-- drawn in.
--
-- There are two renderings in this editor. A window showing a Rocq source
-- file is drawn by the active Rocq theme; every other window is drawn by
-- whatever colourscheme is active. Neither reaches the other: a
-- colourscheme can be changed, reloaded or replaced without one cell of a
-- Rocq window moving, and nothing here touches a group that another window
-- draws with.
--
--   dark.lua      rocq-dark's colours, by role - the default
--   light.lua     rocq-light's colours, the same roles
--   groups.lua    which group gets which role, shared by both
--   init.lua      this file: which theme is active, where the colours are
--                 kept, which windows are drawn with them, and :RocqTheme
--
-- That is done with a highlight NAMESPACE rather than a colourscheme. A
-- colourscheme is editor-wide - choosing one for Rocq would repaint the
-- statusline, the tab bar and every other window with it. A namespace is a
-- private table of highlight groups that a single window can be told to
-- look in first; a group it does not define falls back to the editor's.
--
-- HOW THE COLOURS ARE KEPT. Each group of the theme exists twice:
--
--   * editor-wide, under a private name - `Normal` as RocqThemeNormal -
--     holding the active theme's colours;
--   * in the namespace, under its real name, as a LINK to that private one.
--
-- The namespace could hold the colours directly, and that is the obvious
-- design, but it does not survive: Neovim rebuilds its table of colour
-- attributes from time to time, and a namespace entry that holds colours
-- keeps pointing into the OLD table - the group then comes back as some
-- unrelated group's colours. A link is resolved by name every time and
-- cannot go stale, which is why 'winhighlight', built the same way, never
-- shows the problem. The private names are what keep the indirection from
-- costing any isolation: no colourscheme defines them. It is also what
-- makes switching themes cheap: only the private groups are rewritten.
-- ============================================================================

local M = {}

-- The themes there are, in the order they are listed to the user, and the
-- module holding each one's palette.
local THEME_NAMES = { "light", "dark" }
local THEME_MODULES = {
    light = "jwa.rocq_theme.light",
    dark = "jwa.rocq_theme.dark",
}

-- The theme a session starts in. :RocqTheme changes it until Neovim exits.
local DEFAULT_THEME = "dark"

local COMMAND_NAME = "RocqTheme"

-- Fired after :RocqTheme has repainted, for code outside the theme that
-- has to follow a Rocq window's page - the tab bar.
M.CHANGED_EVENT = "RocqThemeChanged"

-- The filetype a Rocq source is given. Today that is `coq`: Neovim, Coqtail,
-- the syntax files and the conceal rules are all keyed to the language's
-- former name. `rocq` is the name it goes by now, and is accepted as well so
-- that the theme keeps working the day the editor's filetype follows.
local COQ_FILETYPE = "coq"
local ROCQ_FILETYPE = "rocq"
local ROCQ_FILETYPES = {
    [COQ_FILETYPE] = true,
    [ROCQ_FILETYPE] = true,
}

local NAMESPACE_NAME = "jwa_rocq_theme"
local AUGROUP_NAME = "JwaRocqTheme"

-- Prefix of the editor-wide groups that hold the active theme's colours.
local PRIVATE_PREFIX = "RocqTheme"

-- The editor-wide table: what a window uses when no namespace is attached.
local EDITOR_NAMESPACE = 0

-- Every moment at which the buffer shown in some window may have changed,
-- or a window may have appeared. A window does NOT inherit the namespace of
-- the window it was split from, and it keeps the one it has when it is
-- given another buffer, so both directions have to be watched.
local WINDOW_EVENTS = { "FileType", "BufWinEnter", "BufEnter", "WinNew", "WinEnter" }

-- Loading a colourscheme runs `:highlight clear`, which empties every
-- editor-wide group no colourscheme owns - the private ones included. They
-- are put back straight after, so the theme outlives any scheme change.
local REPAINT_EVENTS = { "ColorScheme" }

local namespace = vim.api.nvim_create_namespace(NAMESPACE_NAME)
local active = DEFAULT_THEME

local function private_name(group)
    return PRIVATE_PREFIX .. group
end

local function palette()
    return require(THEME_MODULES[active])
end

local function groups()
    return require("jwa.rocq_theme.groups")
end

-- The window rendering: colours under the private names, and the namespace
-- linking each real name to its private one.
local function paint_window()
    for group, def in pairs(groups().window(palette())) do
        vim.api.nvim_set_hl(EDITOR_NAMESPACE, private_name(group), def)
        vim.api.nvim_set_hl(namespace, group, { link = private_name(group) })
    end
end

-- The Rocq syntax colours the proof panels share, set editor-wide under the
-- groups' real names; see groups.panel_syntax().
local function paint_panels()
    for group, def in pairs(groups().panel_syntax(palette())) do
        vim.api.nvim_set_hl(EDITOR_NAMESPACE, group, def)
    end
end

local function paint()
    paint_window()
    paint_panels()
end

local function shows_rocq(win)
    return ROCQ_FILETYPES[vim.bo[vim.api.nvim_win_get_buf(win)].filetype] == true
end

-- Give one window the rendering its buffer calls for. Only ever undoes its
-- own work: a window carrying some other namespace is left alone.
local function sync_window(win)
    local current = vim.api.nvim_get_hl_ns({ winid = win })
    if shows_rocq(win) then
        if current ~= namespace then
            vim.api.nvim_win_set_hl_ns(win, namespace)
        end
    elseif current == namespace then
        vim.api.nvim_win_set_hl_ns(win, EDITOR_NAMESPACE)
    end
end

-- All windows rather than the one the event names. Coqtail builds its
-- panels by editing them inside the source window before moving them to a
-- split of their own, and not every one of those steps fires an event; a
-- full pass costs a handful of table reads and cannot miss one.
local function sync_all_windows()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        sync_window(win)
    end
end

-- The names a user can give :RocqTheme, quoted and joined for a message:
-- "'light' and 'dark'".
local function listed_names()
    local quoted = {}
    for _, name in ipairs(THEME_NAMES) do
        quoted[#quoted + 1] = "'" .. name .. "'"
    end
    return table.concat(quoted, ", ", 1, #quoted - 1) .. " and " .. quoted[#quoted]
end

-- The colours a Rocq window gives `group`, or nil when the theme does not
-- name it. For code outside the theme that has to match a Rocq window - the
-- tab bar paints itself on the current window's background.
function M.colours(group)
    if vim.api.nvim_get_hl(namespace, { name = group }).link == nil then
        return nil
    end
    return vim.api.nvim_get_hl(EDITOR_NAMESPACE, { name = private_name(group) })
end

-- Whether `win` is drawn by a Rocq theme.
function M.draws(win)
    return vim.api.nvim_get_hl_ns({ winid = win }) == namespace
end

-- Make `name` the active theme and repaint every Rocq window with it.
-- Returns false, changing nothing, for a name that is not a theme.
function M.use(name)
    if THEME_MODULES[name] == nil then
        return false
    end
    active = name
    paint()
    vim.api.nvim_exec_autocmds("User", { pattern = M.CHANGED_EVENT })
    return true
end

-- :RocqTheme light | dark. Defined at startup, from init.lua, so that it is
-- there before the first Rocq file is opened. A missing argument is refused
-- the same way an unknown one is, with the names there are.
function M.create_command()
    vim.api.nvim_create_user_command(COMMAND_NAME, function(opts)
        if not M.use(opts.args) then
            vim.notify(
                string.format("%s: only %s are available for now", COMMAND_NAME, listed_names()),
                vim.log.levels.ERROR
            )
        end
    end, {
        nargs = "?",
        complete = function()
            return vim.deepcopy(THEME_NAMES)
        end,
        desc = "Switch the Rocq windows between the dark and the light theme",
    })
end

-- Called from after/ftplugin/coq.lua each time a Rocq buffer loads. Safe to
-- call repeatedly: the groups are set to the same values, and the autocmd
-- group is cleared before it is registered again.
function M.setup()
    paint()

    local augroup = vim.api.nvim_create_augroup(AUGROUP_NAME, { clear = true })
    vim.api.nvim_create_autocmd(WINDOW_EVENTS, {
        group = augroup,
        callback = sync_all_windows,
    })
    vim.api.nvim_create_autocmd(REPAINT_EVENTS, {
        group = augroup,
        callback = paint,
    })
    sync_all_windows()
end

return M
