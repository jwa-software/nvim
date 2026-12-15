-- The horizontal arrows, each drawn across TWO cells.
--
-- The arrow font draws a horizontal arrow about two columns wide; in one cell
-- the terminal shrinks it until it no longer reads, and given the space the
-- source writes after the word it runs into the next operand. So every
-- spelling here becomes a set of pieces (see Emitter:set): the arrow first,
-- then a SPACE that gives it a second cell of its own, and whatever is left
-- of the spelling hidden, so every arrow takes exactly two cells and the
-- source's space stays a gap. kitty's font config holds these glyphs to two
-- cells. A row names the spelling whole, in plain text; the two functions
-- below make the pieces.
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
--   `-/>`  stays out of `--/>` and `-/>>`; `-/-` differs in its third
--          character and is its own row in operators.lua
--
-- `<=` is NOT an arrow: in Rocq it is less-than-or-equal, and it is left as
-- written. `-->` and `<--` are not drawn either.
--
-- The ASCII arrows draw the same glyphs as their backslash words: `->` as
-- `\cond`, `<->` as `\iff` and `\Biconditional`, `|->` as `\mapsto`. `<-` is the leftwards arrow,
-- as in `rewrite <- H`, and `<-|` the long maps-from sign, the mirror of
-- `|->`. `=>` and `<=>` are the double arrows: `=>` the one in a `match`
-- branch and in `fun x => ...`. `-/>` is the struck-out arrow, as
-- `\Abjunction`.

local emit = require("jwa.rocq_conceal.emit")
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
  }
end

-- An operator: the arrow over its first character, a space over the second,
-- and every character after that hidden outright, with the guards its row
-- names in place of a word boundary. The arrow always takes exactly two
-- cells, so `<->` and `-/>` line up with `->`: a space over a third character
-- would leave a blank cell after the arrow that `->` does not have.
local function operator(spelling, codepoint, guards)
  guards = guards or {}
  local pieces, codes = {}, {}
  for i = 1, #spelling do
    pieces[i] = pattern.literal(spelling:sub(i, i))
    if i == 1 then
      codes[i] = codepoint
    elseif i == 2 then
      codes[i] = SPACE
    else
      codes[i] = emit.HIDDEN
    end
  end
  pieces[1] = pattern.not_preceded_by(guards.not_preceded_by) .. pieces[1]
  return {
    pieces = pieces,
    codes = codes,
    trailing = pattern.not_followed_by(guards.not_followed_by),
  }
end

return {
  word([[\cond]], 0x2192),
  word([[\iff]], 0x2194),
  word([[\mapsto]], 0x27FC),
  word([[\Biconditional]], 0x2194),
  word([[\Conditional]], 0x2192),
  -- The abjunction, "does not imply", is the struck-out arrow, as is its
  -- ASCII spelling `-/>` below.
  word([[\Abjunction]], 0x219B),
  -- The boolean implications, as their propositional counterparts.
  word([[\implies]], 0x2192),
  word([[\nimplies]], 0x219B),

  -- LaTeX's arrows under their LaTeX names. The long ones (`\longrightarrow`
  -- and the rest) are left out on purpose; so are the vertical harpoons,
  -- `\Lsh`, `\Rsh` and the circle arrows, which fit one cell (latex.lua).
  word([[\leftarrow]], 0x2190),
  word([[\Leftarrow]], 0x21D0),
  word([[\rightarrow]], 0x2192),
  word([[\Rightarrow]], 0x21D2),
  word([[\leftrightarrow]], 0x2194),
  word([[\Leftrightarrow]], 0x21D4),
  word([[\hookleftarrow]], 0x21A9),
  word([[\hookrightarrow]], 0x21AA),
  word([[\leftharpoonup]], 0x21BC),
  word([[\leftharpoondown]], 0x21BD),
  word([[\rightharpoonup]], 0x21C0),
  word([[\Into]], 0x21C0),
  word([[\rightharpoondown]], 0x21C1),
  word([[\rightleftharpoons]], 0x21CC),
  word([[\Isomorphic]], 0x21CC),
  word([[\leftrightharpoons]], 0x21CB),
  word([[\leadsto]], 0x2933),
  word([[\rightsquigarrow]], 0x21DD),
  word([[\leftrightsquigarrow]], 0x21AD),
  word([[\nearrow]], 0x2197),
  word([[\searrow]], 0x2198),
  word([[\swarrow]], 0x2199),
  word([[\nwarrow]], 0x2196),
  word([[\swap]], 0x2928),
  word([[\dashrightarrow]], 0x21E2),
  word([[\dashleftarrow]], 0x21E0),
  word([[\leftrightarrows]], 0x21C6),
  word([[\rightleftarrows]], 0x21C4),
  word([[\leftleftarrows]], 0x21C7),
  word([[\rightrightarrows]], 0x21C9),
  word([[\upuparrows]], 0x21C8),
  word([[\downdownarrows]], 0x21CA),
  word([[\leftarrowtail]], 0x21A2),
  word([[\rightarrowtail]], 0x21A3),
  word([[\twoheadleftarrow]], 0x219E),
  word([[\twoheadrightarrow]], 0x21A0),
  word([[\Lleftarrow]], 0x21DA),
  word([[\Rrightarrow]], 0x21DB),
  word([[\looparrowleft]], 0x21AB),
  word([[\looparrowright]], 0x21AC),
  word([[\curvearrowleft]], 0x21B6),
  word([[\curvearrowright]], 0x21B7),
  word([[\nleftarrow]], 0x219A),
  word([[\nrightarrow]], 0x219B),
  word([[\nLeftarrow]], 0x21CD),
  word([[\nRightarrow]], 0x21CF),
  word([[\nleftrightarrow]], 0x21AE),
  word([[\nLeftrightarrow]], 0x21CE),

  operator("->", 0x2192, { not_preceded_by = "-<|=", not_followed_by = ">" }),
  operator("<->", 0x2194, { not_preceded_by = "<", not_followed_by = ">" }),
  operator("|->", 0x27FC, { not_preceded_by = "|" }),
  operator("<-", 0x2190, { not_preceded_by = "<", not_followed_by = ">|-" }),
  operator("<-|", 0x27FB, { not_preceded_by = "<" }),
  operator("=>", 0x21D2, { not_preceded_by = "=<>", not_followed_by = ">" }),
  operator("<=>", 0x21D4, { not_preceded_by = "<", not_followed_by = ">" }),
  operator("-/>", 0x219B, { not_preceded_by = "-<", not_followed_by = ">" }),
}
