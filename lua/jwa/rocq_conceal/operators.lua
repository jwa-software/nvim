-- ASCII operators drawn as one symbol each, and the named constants.
--
-- Every row is contained in every other, so a row whose spelling is the start
-- or the tail of another needs a guard, and the guards below are what keep a
-- spelling from being drawn half: a symbol with a leftover character stuck to
-- it reads worse than uniform ASCII.
--
-- The equivalences nest inside each other and inside the negation, so all
-- their rows carry guards and the set only works as a set. `~` refuses a
-- following equals, which keeps it out of `~=` and `~==`, and a following
-- dot, because `~.` is a spelling of its own that a not sign with a stray dot
-- beside it would misrepresent; `~=` refuses a second equals, which keeps it
-- out of `~==`; and `==` is drawn only with whitespace on both sides
-- (pattern.spaced), which keeps it out of every spelling a reader would
-- otherwise meet half-drawn: `~==`, `===`, `==>`, `<==`. `=/=` negates `==`
-- and refuses an equals on either side, so neither can start inside the
-- other.
--
-- `_\/_` contains `\/` and starts a column earlier, so the scan settles that
-- pair the way it settles `||-` against `|-`; the lookbehind on `\/` keeps the
-- outcome independent of this list's order.
--
-- The turnstiles `|-` and `|=` and the triangles `<|` and `|>` are drawn
-- only with whitespace on both sides (pattern.spaced), like an infix relation
-- is written: `G |- A`, `a <| b`. That one condition keeps `||-`, `|->`,
-- `<||`, `||>` and a match branch's `|` beside its pattern out of them.
-- `||-` refuses a following `>` itself, so `||->` stays entirely ASCII
-- rather than a forces sign beside a stray `>`.
--
-- The six bracket spellings `[[` `]]` `[=` `=]` `(=` `=)` are drawn only as
-- an infix relation is written, with whitespace on both sides (pattern.spaced):
-- `A [[ B`, never `A[[B`. Each of them is also a pair of brackets around
-- something else - a nested list or intro pattern `[[x y] z]`, the `]]` that
-- closes `f [g [x]]`, `(=)`, `[=]`, `(<=)`, `[==]`, a coqdoc quote - and in
-- all of those a bracket touches its neighbour, so the one condition keeps
-- them as written without a guard per spelling.
--
-- `[=` keeps one guard more, for the case where both sides ARE spaces:
-- Rocq's injection intro pattern, `intros [= H1 H2]`. There a bracket closes
-- what this one opened, so the rule refuses a `]` that arrives before any
-- other bracket on the line. The price is a relation inside a one-line list,
-- `[ a [= b ]`, which stays ASCII - the wrong guess in the harmless direction.
-- The collection is spelled `[^][]` because a backslash before `[` inside a
-- collection is a literal backslash, not an escape.
--
-- `:=` is absent and cannot be added: the `:=` that opens a definition body
-- is the start match of a region reached through nextgroup in Coqtail's
-- syntax, and a nextgroup target is forced rather than competed for. `::` is
-- left as written too. The bracket halves `{|` `|}` `[|` `|]` `(|` `|)` are
-- absent: a record literal is punctuation the eye skips.
--
-- `syn case match` is in force, so none of the capitalised constants touch
-- the bool constructors `true` and `false`, and the all-capital spellings are
-- rows of their own. The cardinals are written with a backslash, `\Alef`
-- to `\Dalet`, like the Greek letters, and use U+2135-U+2138, the four Hebrew
-- LETTERLIKE SYMBOLS, not the Hebrew letters, which are bidi class R and would
-- reorder the line around them.

local pattern = require("jwa.rocq_conceal.pattern")
local latex = require("jwa.rocq_conceal.latex")
local nat_fast = require("jwa.rocq_conceal.nat_fast")

local symbols = {
  { [[_\\/_]], 0x22BB },
  { [[\%(_\)\@<!\\/]], 0x2228 },
  { [[/\\]], 0x2227 },
  { [=[\~\%([=.]\)\@!]=], 0x00AC },
  { [[\~=\%(=\)\@!]], 0x2248 },
  { [[\~==]], 0x2245 },
  { pattern.spaced("=="), 0x2261 },
  { [[\%(=\)\@<!=/=\%(=\)\@!]], 0x2262 },
  { [[<>]], 0x2260 },
  { pattern.spaced("[["), 0x228F },
  { pattern.spaced("]]"), 0x2290 },
  { pattern.spaced("[=") .. [=[\%([^][]*\]\)\@!]=], 0x2291 },
  { pattern.spaced("=]"), 0x2292 },
  { pattern.spaced("(="), 0x2286 },
  { pattern.spaced("=)"), 0x2287 },
  { [[-/-]], 0x233F },
  { [[||-]] .. pattern.not_followed_by(">"), 0x22A9 },
  { pattern.spaced("|-"), 0x22A2 },
  { pattern.spaced("|="), 0x22A8 },
  { pattern.spaced("<|"), 0x25C1 },
  { pattern.spaced("|>"), 0x25B7 },
}

local constants = {
  { pattern.word("Verum"), 0x22A4 },
  { pattern.word("Falsum"), 0x22A5 },
  { pattern.backslash_identifier([[\Alef]]), 0x2135 },
  { pattern.backslash_identifier([[\Bet]]), 0x2136 },
  { pattern.backslash_identifier([[\Gimel]]), 0x2137 },
  { pattern.backslash_identifier([[\Dalet]]), 0x2138 },
}

-- In this order. Where two rows could begin at the same column the one
-- defined last wins, so the order is part of the behaviour - though every
-- overlap known today is settled by a guard rather than by position.
return vim.iter({ symbols, latex.operators, nat_fast, constants }):flatten():totable()
