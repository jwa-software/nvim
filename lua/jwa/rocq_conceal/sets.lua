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
local function set(pieces, codes, options)
  if #pieces ~= #codes then
    error(("rocq_conceal: %d pieces but %d codepoints in %s"):format(
      #pieces, #codes, table.concat(pieces)))
  end
  options = options or {}
  return { pieces = pieces, codes = codes, backslash = options.backslash }
end

local BACKSLASH = { backslash = true }
local plain_list = [[\\List]] .. pattern.not_followed_by_word(".Plus") .. [[\%(\.Heterogeneous\[\)\@!]]

local M = {}

M.types = {
  set({ plain_list }, { 0x2112 }, BACKSLASH),
  set({ [[\\List]], pattern.literal(".Plus") }, { 0x2112, 0x207A }, BACKSLASH),
  -- A decidable setoid is double-struck S with a superscript d, LaTeX's
  -- \mathbb{S}^{\mathrm{d}}. Only the whole name is drawn: `Setoid` alone,
  -- `Setoid.T` and `Setoid.Decidables` stay as written.
  set({ "Setoid", pattern.literal(".Decidable") }, { 0x1D54A, 0x1D48 }),
  set({ "Empty" }, { 0x1D7D8 }),
  set({ "Unit" }, { 0x1D7D9 }),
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
  set({ "PInteg", "er" }, { 0x2124, 0x207A }),
  set({ "NInteg", "er" }, { 0x2124, 0x207B }),
  set({ "NonNegInte", "g", "er" }, { 0x2124, 0x207A, 0x2080 }),
  set({ "Rational" }, { 0x211A }),
  set({ "PRation", "al" }, { 0x211A, 0x207A }),
  set({ "NRation", "al" }, { 0x211A, 0x207B }),
  set({ "Complex" }, { 0x2102 }),
  set({ "Real" }, { 0x211D }),
  set({ "PRe", "al" }, { 0x211D, 0x207A }),
  set({ "NRe", "al" }, { 0x211D, 0x207B }),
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

return M
