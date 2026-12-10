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
-- out of `~==`; and `==` refuses a tilde, an equals or a less-than before it
-- and an equals or a greater-than after it - the spellings a reader would
-- otherwise meet half-drawn: `~==`, `===`, `==>` and `<==`. `=/=` negates
-- `==` and refuses an equals on either side, so neither can start inside the
-- other.
--
-- `_\/_` contains `\/` and starts a column earlier, so the scan settles that
-- pair the way it settles `||-` against `|-`; the lookbehind on `\/` keeps the
-- outcome independent of this list's order.
--
-- `||-` and `|-` overlap, and the scan settles it: it runs left to right, so
-- at the first bar only `||-` can match and it consumes all three characters;
-- the lookbehind on `|-` makes that independent of the order anyway. Both
-- refuse a following `>`: `|->` is the maps-to arrow (arrows.lua), and
-- `||->` stays entirely ASCII. The two triangles keep their guards for the
-- same reason: `<|` refuses a following bar and `|>` a preceding one, so
-- `<||` and `||>` stay ASCII.
--
-- `[=` is drawn only where it can be an infix relation, because the same two
-- characters open two other things: Rocq's injection intro pattern,
-- `intros [= H]`, and a coqdoc inline quote of anything starting with an
-- equals - `[=]`, `[=?]`, `[==>]`. In both a bracket closes what this one
-- opened, so the rule refuses a `]` that arrives before any other bracket on
-- the line. The price is a relation inside a one-line list or a coqdoc quote,
-- `[a [= b]`, which stays ASCII - the wrong guess in the harmless direction.
-- The collection is spelled `[^][]` because a backslash before `[` inside a
-- collection is a literal backslash, not an escape. It also refuses a
-- following `=` or `>`, leaving `[=>` ASCII and the equals signs of `[==` to
-- the `==` row.
--
-- `[[` and `]]` are the strict forms of `[=` and `=]` and carry no guard at
-- all, deliberately: a nested intro pattern `[[x y] z]`, a nested list or a
-- coqdoc block is drawn too, and a space between the brackets, `[ [x y] z]`,
-- keeps one as written and leaves the choice visible in the source.
--
-- `(=`, `=)` and `=]` complete the set, and none can carry `[=`'s guard: for
-- round brackets a closing bracket further along is the ordinary case. `(=`
-- refuses only what can never be an infix relation: a following `=`, `>` or
-- `/`, and a following `)`. The two closers must stay out of the tail of
-- ANOTHER operator in front of a bracket - `(<=)`, `[>=]`, `[==]`, `(:=)`,
-- `(~=)`, `(|=)`, `(=/=)`, the bare `(=)` and `[=]` - and refuse those
-- characters before their equals. A section, `(= x)` or `(x =)`, cannot be
-- told apart and is drawn as a relation sign beside an unmatched bracket.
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
  { [[\%(\~\|=\|<\)\@<!==\%(=\|>\)\@!]], 0x2261 },
  { [[\%(=\)\@<!=/=\%(=\)\@!]], 0x2262 },
  { [[<>]], 0x2260 },
  { [=[\[\[]=], 0x228F },
  { [=[\]\]]=], 0x2290 },
  { [=[\[=\%([=>]\)\@!\%([^][]*\]\)\@!]=], 0x2291 },
  { [=[\%([<>=:~|/([]\)\@<!=\]]=], 0x2292 },
  { [=[(=\%([=>/)]\)\@!]=], 0x2286 },
  { [=[\%([<>=:~|/([]\)\@<!=)]=], 0x2287 },
  { [[-/-]], 0x233F },
  { [[||-]] .. pattern.not_followed_by(">"), 0x22A9 },
  { [[\%(|\)\@<!|-\%(>\)\@!]], 0x22A2 },
  { [[|=]], 0x22A8 },
  { [[<|\%(|\)\@!]], 0x25C1 },
  { [[\%(|\)\@<!|>]], 0x25B7 },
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
