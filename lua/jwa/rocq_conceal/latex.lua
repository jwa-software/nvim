-- Backslash words: symbols written under a LaTeX-style name.
--
-- Each is guarded by pattern.backslash_word: the backslash in front, and the
-- end of the word behind, which keeps a longer name beginning the same way
-- whole - `\unions`, `\union_all` - rather than drawing a symbol with letters
-- stuck to it. For `\in` that is not optional: `\intersection` begins with the
-- same three characters. Nor can a word draw part of a longer one that holds
-- it without a backslash in front: `\notin`, `\sqsubset`, `\bigstar`.
--
-- Matching is case-sensitive, which is what keeps `\Product` and `\product`,
-- `\Uparrow` and `\uparrow`, `\Diamond` and `\diamond` apart.
--
-- The horizontal arrows are not here: they need two cells, see arrows.lua.

local pattern = require("jwa.rocq_conceal.pattern")

local function word(name, codepoint)
  return { pattern.backslash_word(name), codepoint }
end

local M = {}

-- Operators and relations.
--
-- `\sqrt` and `\cbrt` are the radical alone, without the vinculum that would
-- run over the argument in print: a conceal replaces the characters of the
-- word itself and reaches no further. The bare `sqrt` and `cbrt` are ordinary
-- identifiers - the library's own `Nat.sqrt` and `Z.sqrt` among them.
--
-- `\difference` is U+2216 SET MINUS, shaped like a backslash and not one.
-- `\cup` and `\cap` are LaTeX's names for `\union` and `\intersection` and
-- draw the same signs; `\sqcup` and `\sqcap` are their square forms.
--
-- `\product` and `\coproduct` are the plain multiplication sign and the plain
-- plus: between two operands the ordinary signs are what a product and a sum
-- are written with. The price is on the plus - a concealed `a \coproduct b`
-- cannot be told on screen from an `a + b` the source really wrote; the
-- cursor line in insert mode, or :RocqUnconceal, shows which it is.
-- `\Product` and `\Coproduct` are the n-ary signs.
--
-- The junctions `\conj` and `\disj` take the signs `/\` and `\/` are drawn
-- with, so the two spellings of a conjunction look alike; `\Conjunction` and
-- `\Disjunction` take the n-ary signs. The exclusive or, `\Sejunction`,
-- `\sej` and LaTeX's `\veebar`, is the one sign U+22BB that `_\/_` draws.
--
-- `\bra` and `\ket` are the angle brackets of Dirac notation, the only rows
-- that still draw angle brackets. `\because` and `\therefore` take the
-- backslash so that the English words in prose stay as written.
--
-- Each negated membership is a row of its own rather than a rule about a
-- `not` prefix, the negated signs being single codepoints.
--
-- `\bowtie` and `\Join` look alike in LaTeX; Unicode gives the join its own
-- codepoint, U+2A1D, so the two stay apart on screen.
--
-- The vertical arrows are narrow and fit one cell, so unlike the horizontal
-- ones they are ordinary rows; so are the vertical harpoons, `\Lsh`, `\Rsh`
-- and the circle arrows, measured narrower than a cell in the arrow font.
--
-- The inclusions are LaTeX's names drawn as LaTeX's glyphs. Six of the eight
-- share their glyph with a bracket spelling in operators.lua - `(=` `=)`
-- `[[` `]]` `[=` `=]` - and both spellings are kept: the bracket forms are
-- short to type, the backslash forms say what they mean.
--
-- `\lhd`, `\rhd`, `\unlhd`, `\unrhd` are the normal-subgroup relations
-- U+22B2-U+22B5, as unicode-math maps them, so the plain and the underlined
-- forms are one family. They are not the geometric triangles `<|` and `|>`
-- draw.
M.operators = {
  word([[\sqrt]], 0x221A),
  word([[\cbrt]], 0x221B),
  word([[\union]], 0x222A),
  word([[\intersection]], 0x2229),
  word([[\difference]], 0x2216),
  word([[\cup]], 0x222A),
  word([[\cap]], 0x2229),
  word([[\sqcup]], 0x2294),
  word([[\sqcap]], 0x2293),
  word([[\product]], 0x00D7),
  word([[\coproduct]], 0x002B),
  word([[\Product]], 0x220F),
  word([[\Coproduct]], 0x2210),
  word([[\conj]], 0x2227),
  word([[\disj]], 0x2228),
  word([[\Conjunction]], 0x22C0),
  word([[\Disjunction]], 0x22C1),
  word([[\Negation]], 0x00AC),
  word([[\neg]], 0x00AC),
  word([[\Sejunction]], 0x22BB),
  word([[\sej]], 0x22BB),
  word([[\veebar]], 0x22BB),
  -- The gates on bits and booleans, under the propositional signs they
  -- mirror: a boolean algebra is the same algebra. XNOR is equality on
  -- booleans, so it is the identity sign; NAND and NOR take Unicode's own
  -- barred wedge and vee, which leaves the up and down arrows free.
  word([[\not]], 0x00AC),
  word([[\and]], 0x2227),
  word([[\or]], 0x2228),
  word([[\xor]], 0x22BB),
  word([[\xnor]], 0x2261),
  word([[\nand]], 0x22BC),
  word([[\nor]], 0x22BD),
  word([[\bra]], 0x27E8),
  word([[\ket]], 0x27E9),
  word([[\because]], 0x2235),
  word([[\therefore]], 0x2234),
  word([[\in]], 0x2208),
  word([[\ni]], 0x220B),
  word([[\notin]], 0x2209),
  word([[\notni]], 0x220C),
  word([[\wr]], 0x2240),
  word([[\uparrow]], 0x2191),
  word([[\Uparrow]], 0x21D1),
  word([[\downarrow]], 0x2193),
  word([[\Downarrow]], 0x21D3),
  word([[\updownarrow]], 0x2195),
  word([[\Updownarrow]], 0x21D5),
  word([[\circlearrowleft]], 0x21BA),
  word([[\circlearrowright]], 0x21BB),
  word([[\Lsh]], 0x21B0),
  word([[\Rsh]], 0x21B1),
  word([[\upharpoonleft]], 0x21BF),
  word([[\upharpoonright]], 0x21BE),
  word([[\downharpoonleft]], 0x21C3),
  word([[\downharpoonright]], 0x21C2),
  word([[\precedes]], 0x227A),
  word([[\succeeds]], 0x227B),
  word([[\precedes_or_equal_to]], 0x2AAF),
  word([[\succeeds_or_equal_to]], 0x2AB0),
  -- The comparisons by name. The strict two are the ASCII signs themselves.
  word([[\less_than]], 0x003C),
  word([[\less_than_or_equal_to]], 0x2264),
  word([[\greater_than]], 0x003E),
  word([[\greater_than_or_equal_to]], 0x2265),
  word([[\ll]], 0x226A),
  word([[\gg]], 0x226B),
  word([[\parallel]], 0x2225),
  word([[\bowtie]], 0x22C8),
  word([[\Join]], 0x2A1D),
  word([[\ltimes]], 0x22C9),
  word([[\left]], 0x22C9),
  word([[\rtimes]], 0x22CA),
  word([[\right]], 0x22CA),
  word([[\smile]], 0x2323),
  word([[\frown]], 0x2322),
  word([[\subset]], 0x2282),
  word([[\supset]], 0x2283),
  word([[\subseteq]], 0x2286),
  word([[\included_in]], 0x2286),
  word([[\supseteq]], 0x2287),
  word([[\includes]], 0x2287),
  word([[\sqsubset]], 0x228F),
  word([[\sqsupset]], 0x2290),
  word([[\sqsubseteq]], 0x2291),
  word([[\sqsupseteq]], 0x2292),
  word([[\lhd]], 0x22B2),
  word([[\rhd]], 0x22B3),
  word([[\unlhd]], 0x22B4),
  word([[\unrhd]], 0x22B5),
}

-- LaTeX's miscellaneous symbols and binary operators.
--
-- `\emptyset` and `\varnothing` are two drawings of the empty set in LaTeX
-- and one codepoint in Unicode, U+2205. `\surd` is the radical `\sqrt` draws.
-- `\iiiint` is absent: its glyph is wider than a cell. The big operators
-- `\prod`, `\coprod`, `\bigvee` and `\bigwedge` draw the same signs as
-- `\Product`, `\Coproduct`, `\Disjunction` and `\Conjunction`.
M.symbols = {
  word([[\infty]], 0x221E),
  word([[\inf]], 0x221E),
  word([[\nabla]], 0x2207),
  word([[\partial]], 0x2202),
  word([[\eth]], 0x00F0),
  word([[\clubsuit]], 0x2663),
  word([[\diamondsuit]], 0x2662),
  word([[\heartsuit]], 0x2661),
  word([[\spadesuit]], 0x2660),
  word([[\cdots]], 0x22EF),
  word([[\vdots]], 0x22EE),
  word([[\ldots]], 0x2026),
  word([[\ddots]], 0x22F1),
  word([[\Im]], 0x2111),
  word([[\Re]], 0x211C),
  word([[\forall]], 0x2200),
  word([[\exists]], 0x2203),
  word([[\forsome]], 0x2203),
  word([[\fun]], 0x03BB),
  word([[\Universe]], 0x1D4B0),
  word([[\nexists]], 0x2204),
  -- The constant propositions.
  word([[\top]], 0x22A4),
  word([[\Verum]], 0x22A4),
  word([[\bot]], 0x22A5),
  word([[\Falsum]], 0x22A5),
  word([[\empty]], 0x03B5),
  word([[\emptyset]], 0x2205),
  word([[\varnothing]], 0x2205),
  word([[\imath]], 0x0131),
  word([[\jmath]], 0x0237),
  word([[\ell]], 0x2113),
  word([[\iiint]], 0x222D),
  word([[\iint]], 0x222C),
  word([[\sharp]], 0x266F),
  word([[\flat]], 0x266D),
  word([[\natural]], 0x266E),
  word([[\Bbbk]], 0x1D55C),
  word([[\bigstar]], 0x2605),
  word([[\diagdown]], 0x2572),
  word([[\diagup]], 0x2571),
  word([[\Diamond]], 0x25C7),
  word([[\Finv]], 0x2132),
  word([[\Game]], 0x2141),
  word([[\hbar]], 0x210F),
  word([[\hslash]], 0x0127),
  word([[\lozenge]], 0x25CA),
  word([[\mho]], 0x2127),
  word([[\prime]], 0x2032),
  word([[\square]], 0x25A1),
  word([[\Box]], 0x25A1),
  word([[\surd]], 0x221A),
  word([[\wp]], 0x2118),
  word([[\angle]], 0x2220),
  word([[\measuredangle]], 0x2221),
  word([[\sphericalangle]], 0x2222),
  word([[\complement]], 0x2201),
  word([[\triangledown]], 0x25BF),
  word([[\triangle]], 0x25B3),
  word([[\vartriangle]], 0x25B5),
  word([[\into]], 0x22D7),
  word([[\blacklozenge]], 0x29EB),
  word([[\blacksquare]], 0x25A0),
  word([[\blacktriangle]], 0x25B4),
  word([[\blacktriangledown]], 0x25BE),
  word([[\backprime]], 0x2035),
  word([[\circledS]], 0x24C8),
  word([[\ast]], 0x2217),
  word([[\star]], 0x22C6),
  word([[\verum]], 0x22C6),
  word([[\cdot]], 0x22C5),
  word([[\circ]], 0x2218),
  word([[\bullet]], 0x2219),
  word([[\bigcirc]], 0x25EF),
  word([[\diamond]], 0x22C4),
  word([[\times]], 0x00D7),
  word([[\div]], 0x00F7),
  -- The arithmetic operations by name. `\sub` is the MINUS SIGN, as wide as
  -- the plus, so it is told apart from an ASCII hyphen-minus in the source.
  word([[\add]], 0x002B),
  word([[\sub]], 0x2212),
  word([[\negate]], 0x2212),
  word([[\mul]], 0x22C5),
  word([[\modulo]], 0x0025),
  word([[\pm]], 0x00B1),
  word([[\mp]], 0x2213),
  word([[\sum]], 0x2211),
  word([[\prod]], 0x220F),
  word([[\coprod]], 0x2210),
  word([[\int]], 0x222B),
  word([[\oint]], 0x222E),
  word([[\biguplus]], 0x2A04),
  word([[\bigcap]], 0x22C2),
  word([[\bigcup]], 0x22C3),
  word([[\bigoplus]], 0x2A01),
  word([[\bigotimes]], 0x2A02),
  word([[\bigodot]], 0x2A00),
  word([[\bigvee]], 0x22C1),
  word([[\bigwedge]], 0x22C0),
  word([[\bigsqcup]], 0x2A06),
  -- The prefix, many-argument `\min x y z` and `\max x y z` as the n-ary
  -- meet and join: on a total order min is the meet and max the join.
  word([[\min]], 0x2A05),
  word([[\max]], 0x2A06),
  -- The size of a collection, `\cardinality c`, is written with lowercase xi.
  word([[\cardinality]], 0x03BE),
  -- Functor, applicative and monad, as one family of circled signs: the
  -- circle is "inside the structure". A dot applies there, an asterisk
  -- applies a structure of functions to a structure of values, a ring
  -- composes there - bind read as composition in the Kleisli sense.
  word([[\map]], 0x2299),
  word([[\ap]], 0x229B),
  word([[\bind]], 0x229A),
  word([[\pure]], 0x03B7),
}

return M
