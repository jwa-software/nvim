-- ============================================================================
-- typewriter: blue ink on cream paper, for every filetype.
--
-- colors/typewriter.lua is the entry point Neovim looks for; it resets the
-- highlights and calls load() below. The colours are in palette.lua.
--
-- The rules are written against TREESITTER captures, because those are the
-- one vocabulary every language here shares: `@keyword.function` means the
-- same thing in Rust, OCaml and Python. A language server's semantic tokens
-- are a second layer drawn over that one, different for every server and
-- late to arrive, so they are muted where they would undo a choice made
-- here rather than used as the base.
--
-- Rocq is the one language this module does not reach. It has no treesitter
-- grammar in use and its windows are painted by the Rocq themes
-- (lua/jwa/rocq_theme/, `:RocqTheme`) through a highlight namespace of their
-- own, so a rule changed here changes every language EXCEPT Rocq, and that
-- is intended.
--
-- What gets a colour:
--
--   keyword         every keyword - control flow as much as the words that
--                   open a declaration - and preprocessor lines
--   declared_name   a function or type name where it is DEFINED
--   number, comment as named
--   ink             everything else
-- ============================================================================

local M = {}

local function hl(name, def)
    vim.api.nvim_set_hl(0, name, def)
end

local function paint(names, def)
    for _, name in ipairs(names) do
        hl(name, def)
    end
end

-- The page itself and the few marks drawn on it that are not code.
local function page(p)
    hl("Normal", { fg = p.ink, bg = p.paper })
    hl("Visual", { bg = p.selection })
    hl("CursorLine", { bg = p.cursor_line })
    hl("LineNr", { fg = p.comment })
    hl("CursorLineNr", { fg = p.ink })
    -- Whitespace draws every 'listchars' item, the indent guides among
    -- them; NonText the wrap markers and the `~` past the end of a buffer.
    -- The pair is set together here because lua/jwa/init.lua, which owns
    -- them under every other scheme, steps aside for this one.
    paint({ "Whitespace", "NonText" }, { fg = p.indent_guide })
    -- Named because its default is a link to NonText, which would give a
    -- hint the indent guides' colour and make the two indistinguishable.
    hl("LspInlayHint", { fg = p.inlay_hint })
    -- Both default to NonText as well. The separator is the indent before a
    -- lens and the bar between two on one line; it takes the lens colour so
    -- the line reads as one thing.
    paint({ "LspCodeLens", "LspCodeLensSeparator" }, { fg = p.code_lens })
end

-- The standard syntax groups, which regex syntax files link to and which
-- the top-level treesitter captures fall back on.
--
-- Every group is named rather than left to its default link. After
-- `highlight clear` several of them carry a colour of their own - Function,
-- String, Statement in bold - and a link that happens to reach an ink group
-- today is one runtime update away from reaching something else.
local function standard(p)
    paint({
        "Constant",
        "String",
        "Character",
        "Boolean",
        "Identifier",
        "Function",
        "Label",
        "Operator",
        "Type",
        "StorageClass",
        "Structure",
        "Typedef",
        "Special",
        "SpecialChar",
        "Tag",
        "Delimiter",
        "Debug",
    }, { fg = p.ink })
    paint({ "Comment", "SpecialComment" }, { fg = p.comment })
    paint({ "Number", "Float" }, { fg = p.number })
    -- Keyword alone would miss most keywords in a file drawn by a regex
    -- syntax: those put `if` under Conditional, `for` under Repeat, `return`
    -- under Statement and `try` under Exception, and only the leftovers
    -- under Keyword.
    paint({ "Keyword", "Statement", "Conditional", "Repeat", "Exception" }, { fg = p.keyword })
    paint({ "PreProc", "Include", "Define", "Macro", "PreCondit" }, { fg = p.keyword })
end

-- A capture with no definition falls back along its dots, `@keyword.repeat`
-- to `@keyword`, and the top-level captures link to the standard groups
-- above. So only the captures that must DIFFER from their fallback are
-- named.
local function treesitter(p)
    -- The exception that has to be named to stay ink: Neovim gives
    -- @variable a fixed foreground of its own rather than a link, so it
    -- would be the one thing on the page in the default text colour.
    hl("@variable", { fg = p.ink })

    -- Every keyword. Only the top capture is named: `@keyword.function`,
    -- `@keyword.conditional`, `@keyword.import` and the rest have no
    -- definition of their own and fall back to it.
    hl("@keyword", { fg = p.keyword })

    -- The name at its definition. Grammars capture a defined function as
    -- `@function` and a called one as `@function.call`; without the second
    -- list a call would fall back to the first and every use would be cyan.
    -- The builtin and macro forms are uses too.
    paint({ "@function", "@function.method", "@type.definition" }, { fg = p.declared_name })
    paint({
        "@function.call",
        "@function.method.call",
        "@function.builtin",
        "@function.macro",
        "@constant.macro",
        "@attribute",
    }, { fg = p.ink })
end

-- Semantic tokens are drawn OVER treesitter, and by default link to the
-- same groups a definition uses: `@lsp.type.function` to `@function`, with
-- no difference between a definition and a call. Left alone they would turn
-- every call cyan as soon as a server attached.
--
-- Emptied rather than set to ink. An empty group draws nothing, so the
-- treesitter capture underneath shows through and the definition/call
-- distinction it already makes survives. Setting ink here would flatten
-- the definitions as well.
local function semantic_tokens()
    paint({
        "@lsp.type.function",
        "@lsp.type.method",
        "@lsp.type.macro",
        "@lsp.type.class",
        "@lsp.type.struct",
        "@lsp.type.enum",
        "@lsp.type.interface",
        "@lsp.type.type",
    }, {})
end

-- Called by colors/typewriter.lua on every :colorscheme typewriter, after
-- the highlights have been cleared. Everything is set from inside this
-- function rather than at module level, because `require` runs a module
-- once and a colourscheme has to repaint each time it is chosen.
function M.load()
    local p = require("jwa.typewriter.palette")
    page(p)
    standard(p)
    treesitter(p)
    semantic_tokens()
end

return M
