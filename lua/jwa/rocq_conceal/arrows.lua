-- The horizontal arrows, each drawn across TWO cells.
--
-- The arrow font draws a horizontal arrow about two columns wide; in one cell
-- the terminal shrinks it until it no longer reads, and given the space the
-- source writes after the word it runs into the next operand. So every
-- spelling here becomes a set of pieces (see Emitter:set): the arrow first,
-- and a SPACE over each character after it, which gives the arrow a second
-- cell of its own and keeps the source's space as a gap. kitty's font config
-- holds these glyphs to two cells, so a three-letter spelling leaves one blank
-- cell after its arrow. A row names the spelling whole, in plain text; the two
-- functions below make the pieces.
--
-- The pieces cannot catch a longer or shorter spelling. A word's first piece
-- carries the word boundary after its LAST letter, so `\iff` claims nothing in
-- `\if x` and a row for `\if` would claim nothing in `\iff`. An operator
-- carries the guards its row names instead, which an operator written without
-- spaces, `A->B`, needs: it would never satisfy a word boundary.
--
--   `->`   stays out of `<->`, `|->`, `-->` and `->>`
--   `<->`  stays out of `<-->`
--   `|->`  refuses a preceding bar, so `||->` stays entirely ASCII
--   `<-`   shares its `<` with `<->` and `<-|` and leaves them to their rows
--   `=>`   stays out of `==>`, `<=>`, `>=>` and `=>>`
--
-- `<=` is NOT an arrow: in Rocq it is less-than-or-equal, and it is left as
-- written. `-->`, `<--` and `-/>` are not drawn either.
--
-- The ASCII arrows draw the same glyphs as their backslash words: `->` as
-- `\cond`, `<->` as `\iff` and `\Biconditional`, `|->` as `\mapsto`. `<-` is the leftwards arrow,
-- as in `rewrite <- H`, and `<-|` the long maps-from sign, the mirror of
-- `|->`. `=>` and `<=>` are the double arrows: `=>` the one in a `match`
-- branch and in `fun x => ...`.

local pattern = require("jwa.rocq_conceal.pattern")

local SPACE = 0x20

-- A backslash word: the arrow over all of it but the last letter.
local function word(name, codepoint)
  if not name:match("^\\[%w_]+$") then
    error("rocq_conceal: not a backslash word: " .. name, 2)
  end
  return {
    pieces = { pattern.literal(name:sub(1, -2)), pattern.literal(name:sub(-1)) },
    codes = { codepoint, SPACE },
    backslash = true,
  }
end

-- An operator: the arrow over its first character, a space over each of the
-- rest, with the guards its row names in place of a word boundary.
local function operator(spelling, codepoint, guards)
  guards = guards or {}
  local pieces, codes = {}, {}
  for i = 1, #spelling do
    pieces[i] = pattern.literal(spelling:sub(i, i))
    codes[i] = i == 1 and codepoint or SPACE
  end
  pieces[1] = pattern.not_preceded_by(guards.not_preceded_by) .. pieces[1]
  return {
    pieces = pieces,
    codes = codes,
    backslash = true,
    trailing = pattern.not_followed_by(guards.not_followed_by),
  }
end

return {
  word([[\cond]], 0x2192),
  word([[\iff]], 0x2194),
  word([[\mapsto]], 0x27FC),
  word([[\Biconditional]], 0x2194),
  operator("->", 0x2192, { not_preceded_by = "-<|=", not_followed_by = ">" }),
  operator("<->", 0x2194, { not_preceded_by = "<", not_followed_by = ">" }),
  operator("|->", 0x27FC, { not_preceded_by = "|" }),
  operator("<-", 0x2190, { not_preceded_by = "<", not_followed_by = ">|-" }),
  operator("<-|", 0x27FB, { not_preceded_by = "<" }),
  operator("=>", 0x21D2, { not_preceded_by = "=<>", not_followed_by = ">" }),
  operator("<=>", 0x21D4, { not_preceded_by = "<", not_followed_by = ">" }),
}
