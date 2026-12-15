-- Type and number-set names drawn in pieces, one glyph per syntax match.
--
-- The backslash sorts share a script U. \Prop adds a subscript p, and
-- \SProp also adds a superscript s. Their bare Rocq names stay literal.
--
-- The plain \List rule must yield the entire prefix to the heterogeneous
-- list renderer; otherwise its script L survives before the opening bracket.
--
-- The projections and injections need a second glyph for their subscript.
-- The Greek rows for \pi and \iota reject the following underscore.

local pattern = require("jwa.rocq_conceal.pattern")

-- pieces: the word cut into pieces; codes: one codepoint per piece.
local function set(pieces, codes)
  if #pieces ~= #codes then
    error(("rocq_conceal: %d pieces but %d codepoints in %s"):format(
      #pieces, #codes, table.concat(pieces)))
  end
  pieces[1] = [[\\]] .. pieces[1]
  return { pieces = pieces, codes = codes }
end

local plain_list = "List" .. pattern.not_followed_by_word(".Plus") .. [[\%(\.Heterogeneous\[\)\@!]]

local M = {}

M.types = {
  set({ plain_list }, { 0x2112 }),
  set({ "List", pattern.literal(".Plus") }, { 0x2112, 0x207A }),
  -- A decidable setoid is double-struck S with a superscript d, LaTeX's
  -- \mathbb{S}^{\mathrm{d}}. Only the whole name is drawn: `Setoid` alone,
  -- `Setoid.T` and `Setoid.Decidables` stay as written.
  set({ "Setoid", pattern.literal(".Decidable") }, { 0x1D54A, 0x1D48 }),
  set({ "Bool" }, { 0x1D539 }),
  set({ "Void" }, { 0x1D7D8 }),
  set({ "Unit" }, { 0x1D7D9 }),
  set({ "Propositio", "n" }, { 0x1D4B0, 0x209A }),
  set({ "Pro", "p" }, { 0x1D4B0, 0x209A }),
  set({ "SPr", "o", "p" }, { 0x1D4B0, 0x209A, 0x02E2 }),
  set({ "pi", "_1" }, { 0x03C0, 0x2081 }),
  set({ "pi", "_2" }, { 0x03C0, 0x2082 }),
  set({ "iota", "_1" }, { 0x03B9, 0x2081 }),
  set({ "iota", "_2" }, { 0x03B9, 0x2082 }),
  set({ "Nat" }, { 0x2115 }),
  set({ "Nat", "0" }, { 0x2115, 0x2080 }),
  set({ pattern.literal("Nat.Fast") }, { 0x2115 }),
  set({ "Nat", pattern.literal("0.Fast") }, { 0x2115, 0x2080 }),
  set({ "Integer" }, { 0x2124 }),
  set({ "PInteg", "er" }, { 0x2124, 0x207A }),
  set({ "NInteg", "er" }, { 0x2124, 0x207B }),
  set({ "NonNegInte", "g", "er" }, { 0x2124, 0x207A, 0x2080 }),
  set({ "Rational" }, { 0x211A }),
  set({ pattern.literal("Rational.Fast") }, { 0x211A }),
  set({ "PRation", "al" }, { 0x211A, 0x207A }),
  set({ "NRation", "al" }, { 0x211A, 0x207B }),
  set({ "Complex" }, { 0x2102 }),
  set({ "Real" }, { 0x211D }),
  set({ "PRe", "al" }, { 0x211D, 0x207A }),
  set({ "NRe", "al" }, { 0x211D, 0x207B }),
  set({ "assig", [[n\>]] }, { 0x3A, 0x3D }),
  set({ "Assignmen", [[t\>]] }, { 0x3A, 0x3D }),
  set({ "compose" }, { 0x2218 }),
  set({ "compose", pattern.literal(".strong") }, { 0x2218, 0xA7F1 }),
  -- The crossing arrows fit one cell in the fallback font.
  set({ "swap" }, { 0x2928 }),
  -- Power, increment and decrement by name, drawn as the doubled ASCII
  -- operators of the C family: two glyphs each, so they sit here among the
  -- chunked rows rather than in latex.lua.
  set({ "po", "w" }, { 0x2A, 0x2A }),
  set({ "incremen", "t" }, { 0x2B, 0x2B }),
  set({ "decremen", "t" }, { 0x2D, 0x2D }),
  -- The sign and infinity need separate cells. Use the same word end as
  -- the unsigned spelling in latex.lua so all three match whole names.
  set({ "p", [[inf\>]] }, { 0x2B, 0x221E }),
  set({ "n", [[inf\>]] }, { 0x2212, 0x221E }),
}

return M
