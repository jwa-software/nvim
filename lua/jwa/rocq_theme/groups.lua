-- ============================================================================
-- The Rocq themes: which highlight group gets which colour.
--
-- Shared by rocq-light and rocq-dark. One function per layer of the window,
-- each taking a palette (light.lua or dark.lua) and returning a table of
--     group name -> highlight definition
-- built only from that palette's roles and styles. M.window() merges the
-- layers into the full set a Rocq source window is drawn with;
-- M.panel_syntax() is the part of it the proof panels share.
--
-- A group is named here EVEN WHEN it only repeats what another group it
-- links to would give it. The theme is applied through a highlight
-- namespace, where a group that is not named falls back to the editor's
-- colourscheme - so naming it is what keeps it from following that scheme.
-- ============================================================================

local M = {}

-- Prefix of the error raised when two layers name the same group.
local ERROR_PREFIX = "rocq theme: highlight group defined twice: "

-- The same definition for several groups.
local function each(names, def)
    local out = {}
    for _, name in ipairs(names) do
        out[name] = def
    end
    return out
end

-- Merge layers into one table, refusing a group named twice. Two layers
-- disagreeing about a group would otherwise be settled by merge order, and
-- silently.
local function merge(layers)
    local out = {}
    for _, layer in ipairs(layers) do
        for name, def in pairs(layer) do
            if out[name] ~= nil then
                error(ERROR_PREFIX .. name)
            end
            out[name] = def
        end
    end
    return out
end

-- A definition with a role's attributes from the palette's `styles` added.
local function styled(style, def)
    return vim.tbl_extend("error", def, style)
end

-- The sheet: everything no syntax item claims, and the background behind
-- all of it. The sign column and the colour column are the page too.
local function page(p)
    local sheet = { fg = p.page.ink, bg = p.page.paper }
    return merge({
        each({ "Normal", "NormalNC", "SignColumn", "CursorLineSign", "ColorColumn" }, sheet),
        { EndOfBuffer = { fg = p.margin.end_of_buffer } },
    })
end

-- What stands beside the text: numbers, guides, markers, folds.
local function margin(p)
    return merge({
        each({ "LineNr", "LineNrAbove", "LineNrBelow" }, { fg = p.margin.line_number }),
        {
            CursorLineNr = styled(p.styles.current_line_number, { fg = p.margin.current_line_number }),
            -- Whitespace draws every 'listchars' item, the indent guides
            -- among them, so trailing-space dots share the guides' colour.
            Whitespace = { fg = p.margin.indent_guide },
            NonText = { fg = p.margin.wrap_marker },
            SpecialKey = { fg = p.margin.special_key },
            Folded = { fg = p.margin.folded_line },
            WinSeparator = { fg = p.margin.window_separator },
        },
        -- Present and empty: the fold column draws on the page as it is.
        each({ "FoldColumn", "CursorLineFold" }, {}),
    })
end

local function cursor(p)
    return {
        CursorLine = { bg = p.cursor.line },
        CursorColumn = { bg = p.cursor.column },
        Visual = { bg = p.cursor.selection },
        VisualNOS = { fg = p.cursor.selection },
        MatchParen = styled(p.styles.matching_bracket, { fg = p.cursor.matching_bracket }),
    }
end

local function search(p)
    local match = { fg = p.search.match_text, bg = p.search.match_background }
    return merge({
        each({ "Search", "Substitute" }, match),
        {
            CurSearch = { fg = p.search.current_text, bg = p.search.current_background },
            IncSearch = { fg = p.search.typing_text, bg = p.search.typing_background },
            QuickFixLine = { fg = p.search.quickfix_text, bg = p.search.quickfix_background },
        },
    })
end

-- Rocq's own syntax groups, from syntax/coq.vim and lua/jwa/rocq_conceal/,
-- grouped by the role each plays. These are the look of a theme; the layers
-- around them keep the rest of the window still.
local function rocq_syntax(p)
    local s = p.syntax
    return merge({
        each({ "coqKwd", "coqTermPunctuation", "coqProofTermKwd", "rocqNotationDot" }, { fg = s.term_keyword }),
        each({ "coqTactic", "coqLtac", "coqProofKwd", "coqProofPunctuation" }, { fg = s.tactic }),
        each({ "coqConstructor", "coqProofConstructor" }, { fg = s.constructor }),
        each({ "coqVernacCmd", "coqProofDot", "rocqModName", "rocqModDot" }, { fg = s.vernacular }),
        {
            coqString = { fg = s.string },
            coqComment = { fg = s.comment },
            coqNumber = { fg = s.number },
            coqIdent = { fg = s.declared_name },
            coqProofDelim = styled(p.styles.proof_delimiter, { fg = s.proof_delimiter }),
            coqTodo = styled(p.styles.todo, { fg = s.todo }),
            rocqNotImplies = { fg = s.not_implies },
        },
    })
end

-- A concealed symbol is ALWAYS painted with Conceal, whatever group its
-- syntax item has, so this one entry colours every substituted glyph. Kept
-- apart from the syntax layer because it must never be set editor-wide:
-- Conceal is shared by every filetype.
local function conceal(p)
    return { Conceal = { fg = p.syntax.conceal } }
end

-- Coqtail's marks over the source: how far the proof has been checked, and
-- the differences it shows between two goals.
local function proof_progress(p)
    return merge({
        {
            CoqtailChecked = { bg = p.proof.checked },
            CoqtailSent = { bg = p.proof.sent },
            CoqtailError = { fg = p.proof.error },
            -- Present and empty: an omitted proof keeps the text's colours.
            CoqtailOmitted = {},
            CoqtailDiffAdded = { fg = p.diff.changed_text },
            CoqtailDiffAddedBg = { fg = p.diff.changed },
        },
        each({ "CoqtailDiffRemoved", "CoqtailDiffRemovedBg" }, { fg = p.diff.removed }),
    })
end

local function diff(p)
    return {
        DiffAdd = { fg = p.diff.added_text, bg = p.diff.added_background },
        DiffChange = { fg = p.diff.changed },
        DiffDelete = { fg = p.diff.removed },
        DiffText = { fg = p.diff.changed_text },
    }
end

-- gitsigns: a sign in the margin, the same colour on the line number when
-- that view is on, and a whole-line highlight when that one is.
local function git(p)
    local kinds = {
        Add = { colour = p.git.added, staged = p.git.staged_added, line = p.git.line_added },
        Change = { colour = p.git.changed, staged = p.git.staged_changed, line = p.git.line_changed },
        Delete = { colour = p.git.removed, staged = p.git.staged_removed, line = p.git.line_removed },
    }
    -- A change that also deletes lines, and a deletion above the first
    -- line, are drawn as their plain kinds.
    local alias = { Changedelete = "Change", Topdelete = "Delete" }
    local sign_suffixes = { "", "Nr", "Cul" }

    local out = {}
    local function add(name, def)
        out[name] = def
    end
    local function signs(kind, source)
        for _, suffix in ipairs(sign_suffixes) do
            add("GitSigns" .. kind .. suffix, { fg = kinds[source].colour })
            add("GitSignsStaged" .. kind .. suffix, { fg = kinds[source].staged })
        end
    end
    for kind in pairs(kinds) do
        signs(kind, kind)
        add("GitSigns" .. kind .. "Ln", { fg = p.git.line_text, bg = kinds[kind].line })
    end
    for kind, source in pairs(alias) do
        signs(kind, source)
    end
    add("GitSignsChangedeleteLn", { fg = p.git.line_text, bg = kinds.Change.line })
    add("GitSignsCurrentLineBlame", { fg = p.git.blame })
    return out
end

-- Nothing reports diagnostics for Rocq today. Named anyway, so that a tool
-- which one day does is drawn in this theme's colours.
local function diagnostics(p)
    local severities = {
        Error = p.diagnostic.error,
        Warn = p.diagnostic.warning,
        Info = p.diagnostic.info,
        Hint = p.diagnostic.hint,
    }
    local text_forms = { "", "Sign", "VirtualText", "VirtualLines" }

    local out = {}
    for severity, colour in pairs(severities) do
        for _, form in ipairs(text_forms) do
            out["Diagnostic" .. form .. severity] = { fg = colour }
        end
        out["DiagnosticUnderline" .. severity] = styled(p.styles.diagnostic_underline, { sp = colour })
    end
    return out
end

local function spelling(p)
    return merge({
        { SpellBad = styled(p.styles.misspelled, { fg = p.spelling.misspelled }) },
        each({ "SpellCap", "SpellLocal", "SpellRare" }, { fg = p.spelling.doubtful }),
    })
end

-- The standard groups a syntax file links to. See the note in light.lua:
-- Rocq's groups are all named above, so these are a floor, not the look.
local function standard_syntax(p)
    local s = p.standard
    return merge({
        each({ "Type", "Keyword", "Identifier", "Label", "Boolean", "PreCondit" }, { fg = s.sky }),
        each({ "Title", "Directory" }, { fg = s.sky }),
        each({ "Constant", "String", "Function", "PreProc", "Structure", "Typedef" }, { fg = s.straw }),
        each({ "Statement", "Operator", "Include", "Define", "Macro", "Exception" }, { fg = s.lilac }),
        each({ "Conditional", "Repeat", "StorageClass" }, { fg = s.rose }),
        each({ "Character", "Special", "SpecialChar", "Tag", "Debug" }, { fg = s.mint }),
        each({ "Number", "Float" }, { fg = s.apricot }),
        each({ "Error", "ErrorMsg" }, { fg = s.coral }),
        {
            WarningMsg = { fg = s.straw },
            Comment = { fg = s.ash },
            SpecialComment = { fg = s.slate },
            Delimiter = { fg = s.silver },
            Underlined = styled(p.styles.underlined, { fg = s.sky }),
            Todo = styled(p.styles.todo, { fg = p.syntax.todo }),
        },
    })
end

-- Everything a Rocq source window is drawn with.
function M.window(p)
    return merge({
        page(p),
        margin(p),
        cursor(p),
        search(p),
        rocq_syntax(p),
        conceal(p),
        proof_progress(p),
        diff(p),
        git(p),
        diagnostics(p),
        spelling(p),
        standard_syntax(p),
    })
end

-- The Rocq syntax groups, for Coqtail's Goal and Info panels. The panels
-- are not Rocq source windows and keep the editor's page, but their own
-- syntax files use many of the same group names; these are set editor-wide
-- so the code shown in them reads in the active theme's inks. The whole
-- syntax layer, not only the groups with a colour of their own: the Rocq
-- syntax file gives none of them a link to fall back on.
function M.panel_syntax(p)
    return rocq_syntax(p)
end

return M
