-- Type and number-set names, and the algebraic structures: words drawn as
-- several glyphs, one per piece (see Emitter:set in emit.lua).
--
-- The B of the Bool structures, Type, Prop, Empty and Unit are
-- supplementary-plane codepoints. For the first two it is Unicode's history
-- showing through: a scattering of mathematical letters went into Letterlike
-- Symbols long before the full alphabets arrived at U+1D400, so each alphabet
-- has holes where its earlier spelling already lived. Double-struck skips
-- C H N P Q R Z - which is why every number set sits under U+FFFF and B does
-- not - and script skips B E F H I L M R, which is why List is U+2112 in
-- Letterlike while the script U of Type and Prop is U+1D4B0 in the block.
-- Empty and Unit are the double-struck DIGITS at U+1D7D8, a complete run with
-- no holes, so the cardinality of the type is simply its digit; not the ASCII
-- 0 and 1, which would read as numerals.
--
-- Type and Prop share one letter, the script U, and Prop adds a subscript p.
-- `\Proposition` and `\Prop` draw as Prop does; `\Universe` (latex.lua) as
-- Type. Each starts at its backslash, a column before the bare word inside
-- it, so neither Prop nor the vernacular keyword Proposition can take it.
-- Type refuses a preceding `Module`: in `Module Type T.` it is part of the
-- command, not the sort. Set is deliberately absent: it is also a vernacular
-- COMMAND - `Set Implicit Arguments.` - which Coqtail parses with a region
-- starting on the word, and a rule here would win that column and break it.
--
-- `List` is the type constructor, drawn as the bare script L with its
-- parameter left standing beside it as written: `List Nat` reads as the
-- script L followed by Nat's own symbol. Drawing the parameter inside
-- brackets is not reachable, since the closing bracket would need a source
-- character AFTER the argument to hang on. `List.Plus`, the non-empty list,
-- is the script L with a superscript plus: two pieces, `List` and the whole
-- `.Plus`. The bare `List` row steps aside for exactly that word; `List.cons`
-- and `List.Pluses` keep the script L before their own text. `\List` and
-- `\List.Plus` draw exactly as `List` and `List.Plus`, with the same guard
-- between them; in `\List[A]` the brackets and what is in them are left
-- standing.
--
-- The product projections and the sum injections are here rather than among
-- the Greek rows because each needs a second glyph for its subscript. They
-- cannot collide with the `\pi` and `\iota` rows: those rows' trailing
-- guard refuses the `_` following them, the same way `Nat` steps aside for
-- its structures. Like the Greek letters they are spelled with a backslash,
-- `\pi_1`, `\pi_2`, `\iota_1`, `\iota_2`, the backslash concealed with the
-- letter.
--
-- The algebraic structures draw a whole identifier as its carrier, operation
-- and unit in round brackets, with a space after each comma, and the rows that
-- state a property follow it with a spaced models sign and the property's
-- name. That takes a piece per glyph, so a drawing can never be longer than
-- its identifier. Brackets, commas, `+`, the digits and the letters of `Canc`
-- and `Comm` are ASCII from the terminal font. Multiplication is the dot
-- operator U+22C5, not the cross. The order rows name their property with the
-- symbol for the kind of order: precedes U+227A for a strict partial order,
-- `<` for a strict total one, precedes-or-equal U+2AAF for a total one on
-- `<=`, drawn as U+2264. min and max stay as the words.
--
-- These cannot collide with the plain rows even where they share their first
-- characters with one: `Nat` and `NatWithZero` refuse the `_` following them
-- here. `Bool` has no plain row at all, so its structures have nothing to step
-- around.

local pattern = require("jwa.rocq_conceal.pattern")

-- pieces: the word cut into pieces; codes: one codepoint per piece.
local function set(pieces, codes, options)
  options = options or {}
  return { pieces = pieces, codes = codes, backslash = options.backslash }
end

local BACKSLASH = { backslash = true }

local M = {}

M.types = {
  set({ "List" .. pattern.not_followed_by_word(".Plus") }, { 0x2112 }),
  set({ "List", pattern.literal(".Plus") }, { 0x2112, 0x207A }),
  set({ [[\\List]] .. pattern.not_followed_by_word(".Plus") }, { 0x2112 }, BACKSLASH),
  set({ [[\\List]], pattern.literal(".Plus") }, { 0x2112, 0x207A }, BACKSLASH),
  -- A decidable setoid is double-struck S with a superscript d, LaTeX's
  -- \mathbb{S}^{\mathrm{d}}. Only the whole name is drawn: `Setoid` alone,
  -- `Setoid.T` and `Setoid.Decidables` stay as written.
  set({ "Setoid", pattern.literal(".Decidable") }, { 0x1D54A, 0x1D48 }),
  set({ "Empty" }, { 0x1D7D8 }),
  set({ "Unit" }, { 0x1D7D9 }),
  set({ [[\%(\<Module\s\+\)\@<!Type]] }, { 0x1D4B0 }),
  set({ "Pro", "p" }, { 0x1D4B0, 0x209A }),
  set({ [[\\Propositio]], "n" }, { 0x1D4B0, 0x209A }, BACKSLASH),
  set({ [[\\Pro]], "p" }, { 0x1D4B0, 0x209A }, BACKSLASH),
  set({ [[\\SPr]], "o", "p" }, { 0x1D4B0, 0x209A, 0x02E2 }, BACKSLASH),
  set({ [[\\pi]], "_1" }, { 0x03C0, 0x2081 }, BACKSLASH),
  set({ [[\\pi]], "_2" }, { 0x03C0, 0x2082 }, BACKSLASH),
  set({ [[\\iota]], "_1" }, { 0x03B9, 0x2081 }, BACKSLASH),
  set({ [[\\iota]], "_2" }, { 0x03B9, 0x2082 }, BACKSLASH),
  set({ "Nat" }, { 0x2115 }),
  set({ "NatWithZer", "o" }, { 0x2115, 0x2080 }),
  set({ "Nat", "0" }, { 0x2115, 0x2080 }),
  set({ "Integer" }, { 0x2124 }),
  set({ "PosInteg", "er" }, { 0x2124, 0x207A }),
  set({ "NegInteg", "er" }, { 0x2124, 0x207B }),
  set({ "NonNegInte", "g", "er" }, { 0x2124, 0x207A, 0x2080 }),
  set({ "Rational" }, { 0x211A }),
  set({ "PosRation", "al" }, { 0x211A, 0x207A }),
  set({ "NegRation", "al" }, { 0x211A, 0x207B }),
  set({ "Complex" }, { 0x2102 }),
  set({ "Real" }, { 0x211D }),
  set({ "PosRe", "al" }, { 0x211D, 0x207A }),
  set({ "NegRe", "al" }, { 0x211D, 0x207B }),
  -- Power, increment and decrement by name, drawn as the doubled ASCII
  -- operators of the C family: two glyphs each, so they sit here among the
  -- chunked rows rather than in latex.lua.
  set({ [[\\po]], "w" }, { 0x2A, 0x2A }, BACKSLASH),
  set({ [[\\incremen]], "t" }, { 0x2B, 0x2B }, BACKSLASH),
  set({ [[\\decremen]], "t" }, { 0x2D, 0x2D }, BACKSLASH),
  -- The sign and infinity need separate cells. Use the same word end as
  -- the unsigned spelling in latex.lua so all three match whole names.
  set({ [[\\p]], [[inf\>]] }, { 0x2B, 0x221E }, BACKSLASH),
  set({ [[\\n]], [[inf\>]] }, { 0x2212, 0x221E }, BACKSLASH),
}

-- Codepoints used below, named once.
local OPEN, CLOSE, COMMA, SPACE = 0x28, 0x29, 0x2C, 0x20
local B, N, N0 = 0x1D539, 0x2115, 0x2080
local TOP, BOTTOM, MODELS = 0x22A4, 0x22A5, 0x22A8
local PLUS, DOT, AMP, BAR, XOR = 0x2B, 0x22C5, 0x26, 0x7C, 0x2295
local LESS, LEQ, PRECEDES, PRECEDES_EQ = 0x3C, 0x2264, 0x227A, 0x2AAF
local ZERO, ONE = 0x30, 0x31
local CANC = { 0x43, 0x61, 0x6E, 0x63 }
local COMM = { 0x43, 0x6F, 0x6D, 0x6D }
local MIN = { 0x6D, 0x69, 0x6E }
local MAX = { 0x6D, 0x61, 0x78 }

-- A drawing written as a sequence of codepoints and lists of codepoints.
local function glyphs(...)
  return vim.iter({ ... }):flatten():totable()
end

-- `(carrier, op)` followed by ` |= property`.
local function property(carrier, op, name)
  return glyphs(OPEN, carrier, COMMA, SPACE, op, CLOSE, SPACE, MODELS, SPACE, name)
end

M.structures = {
  set({ "B", "o", "o", "l", "_", "a", "n", "d", "_", "monoid" },
    glyphs(OPEN, B, COMMA, SPACE, AMP, AMP, COMMA, SPACE, TOP, CLOSE)),
  set({ "B", "o", "o", "l", "_", "o", "r", "_", "m", "onoid" },
    glyphs(OPEN, B, COMMA, SPACE, BAR, BAR, COMMA, SPACE, BOTTOM, CLOSE)),
  set({ "B", "o", "o", "l", "_", "x", "o", "r", "_monoid" },
    glyphs(OPEN, B, COMMA, SPACE, XOR, COMMA, SPACE, BOTTOM, CLOSE)),
  set({ "N", "a", "t", "W", "i", "t", "h", "Z", "e", "ro_add_monoid" },
    glyphs(OPEN, N, N0, COMMA, SPACE, PLUS, COMMA, SPACE, ZERO, CLOSE)),
  set({ "N", "a", "t", "_", "a", "dd_semigroup" },
    glyphs(OPEN, N, COMMA, SPACE, PLUS, CLOSE)),
  set({ "N", "a", "t", "_", "a", "d", "d", "_", "c", "a", "n", "c", "ellative" },
    property(N, PLUS, CANC)),
  set({ "N", "a", "t", "_", "m", "u", "l", "_", "c", "a", "n", "c", "ellative" },
    property(N, DOT, CANC)),
  set({ "N", "a", "t", "_", "m", "u", "l", "_", "monoid" },
    glyphs(OPEN, N, COMMA, SPACE, DOT, COMMA, SPACE, ONE, CLOSE)),
  set({ "N", "a", "t", "_", "a", "d", "d", "_", "c", "o", "m", "m", "utative" },
    property(N, PLUS, COMM)),
  set({ "N", "a", "t", "_", "m", "u", "l", "_", "c", "o", "m", "m", "utative" },
    property(N, DOT, COMM)),
  set({ "N", "a", "t", "_", "m", "i", "n", "_", "c", "o", "m", "m", "u", "t", "ative" },
    property(N, MIN, COMM)),
  set({ "N", "a", "t", "_", "m", "a", "x", "_", "c", "o", "m", "m", "u", "t", "ative" },
    property(N, MAX, COMM)),
  set({ "N", "a", "t", "_", "m", "a", "x", "_", "m", "o", "noid" },
    glyphs(OPEN, N, COMMA, SPACE, MAX, COMMA, SPACE, ONE, CLOSE)),
  set({ "N", "a", "t", "_", "m", "i", "n", "_semigroup" },
    glyphs(OPEN, N, COMMA, SPACE, MIN, CLOSE)),
  set({ "N", "a", "t", "_", "l", "t", "_", "s", "t", "rict_partial_order" },
    glyphs(OPEN, N, COMMA, SPACE, LESS, CLOSE, SPACE, MODELS, SPACE, PRECEDES)),
  set({ "N", "a", "t", "_", "l", "t", "_", "s", "t", "rict_total_order" },
    glyphs(OPEN, N, COMMA, SPACE, LESS, CLOSE, SPACE, MODELS, SPACE, LESS)),
  set({ "N", "a", "t", "_", "l", "e", "_", "t", "o", "tal_order" },
    glyphs(OPEN, N, COMMA, SPACE, LEQ, CLOSE, SPACE, MODELS, SPACE, PRECEDES_EQ)),
}

-- Every set must name one codepoint per piece; a mismatch would otherwise
-- surface as an unconcealed tail with no error.
for _, group in ipairs({ M.types, M.structures }) do
  for _, s in ipairs(group) do
    if #s.pieces ~= #s.codes then
      error(("rocq_conceal: %d pieces but %d codepoints in %s"):format(
        #s.pieces, #s.codes, table.concat(s.pieces)))
    end
  end
end

return M
