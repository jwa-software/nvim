" Symbol concealing for Rocq. Display only: 'conceallevel' is a window option,
" so the file on disk, the buffer, grep and the git diff are all untouched.
"
" Replacement characters are built with nr2char() so this file stays pure
" ASCII. The window options and the :RocqConceal / :RocqUnconceal commands are
" in after/ftplugin/coq.lua; docs/keymappings/lsp/rocq.md has the full table
" and the reasoning behind what is in it and what is deliberately not.
"
" Coqtail's Goal and Info panels source this same file from
" after/syntax/coq-goals.vim and coq-infos.vim, so every rule here applies to
" them too, and b:current_syntax tells the three apart where that matters.
"
" Two engine rules shape everything below, and both cost a version of this
" file before they were understood:
"
"   * A region only matches the items its own contains= names, and Coqtail
"     wraps every interesting position in one. Without containedin=ALL a rule
"     here is created, listed by :syntax list, and never fires.
"   * Keywords outrank matches whatever the definition order, and only another
"     keyword can override one. Coqtail declares `forall` with :syn keyword,
"     so ours must be a keyword too.
"
" 'cchar' takes exactly one character, which is why anything needing two or
" three glyphs goes through the chunking in s:sets rather than a plain row.
"
" s:inside is that containedin, minus one group: a STRING. A notation string
" is the literal spelling the parser accepts, so drawing `Notation "~ A"` as
" `Notation "not A"` misreports the very line that declares the symbol -
" worse than cosmetic, since that line is where a reader goes to learn what
" to type. Comments keep their symbols: prose reads better with them, and a
" comment claims nothing about what the parser will accept. Adding
" `,coqComment` here is the whole change if that is ever wanted.
" Two group names, because the two syntax files disagree about what a
" notation's string is: the lexical file has one coqString, Coqtail gives a
" notation its own coqNotationString (syntax/coq.vim:215). Naming both leaves
" each file with one name it does not use, which costs nothing.
let s:inside = 'containedin=ALLBUT,coqString,coqNotationString'

" Keywords, so they outrank Coqtail's. Safe as bare words because each is
" RESERVED: none can be a module name, so none appears in a qualified name
" the way an ordinary identifier can. A keyword is also the only shape that
" works here - Coqtail declares these with :syn keyword too, and nothing but
" another keyword can take a column from one.
"
" `forsome` is the existential, written to match `forall`. `exists` is NOT
" here: it is an ordinary English word as well as Rocq's quantifier, and a
" comment saying "no such proof exists" came out with a symbol in the middle
" of the sentence. It was carved out of comments for a while and is now left
" alone entirely, `forsome` being the spelling that wants the symbol. The
" same trap took `contains`, `All` and `Any`, which were dropped outright.
let s:words = [
      \ ['forall', 0x2200],
      \ ['forsome', 0x2203],
      \ ['fun', 0x03BB],
      \ ]

" The two guards every word-shaped rule carries. Ordinary identifiers, unlike
" the reserved quantifiers above, turn up inside qualified names.
"
"   s:pre   not preceded by a dot. A LEADING dot can only be a qualifier
"           separator, so this alone kills `a.True.b` and `Nat.True`.
"   s:post  after the name allow apostrophes, then refuse an identifier
"           character or a dot that starts one. That draws three lines at
"           once: `beta'` is drawn and `beta'x` is not; `beta_conv` and
"           `betax` are not; and a TRAILING dot stays ambiguous as it is in
"           Rocq, where `.` before whitespace ends a sentence - so
"           `Lemma l : True.` is drawn - while `.` before an identifier
"           character separates a qualifier and is not.
"   s:setpost  the same, minus the qualifier half. It is used by the type and
"           number-set names in s:sets and by nothing else, because there the
"           word before the dot IS the type: Rocq's convention is that the
"           operations on a type live in a module of the same name, so
"           `Nat.add` and `Integer.add` are reached through the very word being
"           drawn. `alpha.b` is not the same shape - there `alpha` names a
"           module that happens to be spelled like a letter - so the constants
"           and the Greek letters keep the stricter guard.
"
" s:post needs a lookahead rather than a plain \>, because an apostrophe is in
" 'iskeyword' here and `beta'` is therefore ONE word to Vim. Note the doubled
" apostrophe: in a single-quoted Vim string `''` is one literal apostrophe.
"
" A module name is drawn like any other occurrence of the word: `Module Nat.`,
" `End Nat.`, `Import List.` and `Export Integer.` all show the symbol. No guard
" here is involved; what makes the first two reachable is a correction to
" Coqtail's module and section regions at the bottom of this file.
let s:pre = '\.\@<!\<'
let s:post = '\%(''*\%(\k\|\.\k\)\@!\)\@='
let s:setpost = '\%(''*\k\@!\)\@='

" Pattern helpers, so a table row can name a spelling and its guards in plain
" text rather than as a regular expression.
"
" A spelling matched character for character: under 'magic' only these are
" special. `<`, `>`, `|` and `-` are plain characters on their own.
function! s:Literal(text) abort
  return escape(a:text, '\.*$^~[]')
endfunction

" The characters of a guard as a collection. Inside brackets only these four
" are special, and each is made literal with a backslash.
function! s:Collection(chars) abort
  return '[' . escape(a:chars, '\]^-') . ']'
endfunction

" Neither guard consumes anything: each only looks at the character next to
" the match.
function! s:NotPrecededBy(chars) abort
  return a:chars ==# '' ? '' : '\%(' . s:Collection(a:chars) . '\)\@<!'
endfunction

function! s:NotFollowedBy(chars) abort
  return a:chars ==# '' ? '' : '\%(' . s:Collection(a:chars) . '\)\@!'
endfunction

" Not followed by this exact text ending a word: `List` steps aside for
" `List.Plus` but not for `List.Pluses`.
function! s:NotFollowedByWord(text) abort
  return '\%(' . s:Literal(a:text) . '''*\k\@!\)\@!'
endfunction

" Operators and guarded words.
"
" '\\/' is the three characters \ \ / - an escaped backslash then a slash,
" matching Rocq's \/ - and '/\\' the same the other way round. '\~' is escaped
" because a bare ~ in a Vim pattern means the previous substitute string.
" '<>' and '-/-' need no escaping: it is \< and \> that are
" the word boundaries, and the slash is only special as a pattern delimiter,
" which these patterns do not use. The bar in '|>' needs none either: 'magic'
" is in force, where a bar counts only as part of \|.
"
" The bracket halves - '{|' '|}' '[|' '|]' '(|' '|)' - were drawn as white
" brackets for part of 2026-09-17 and removed. They are absent rather than
" pending: a record literal is punctuation the eye skips, and replacing both
" of its halves moved every field one column without making the line say more.
"
" The two triangles keep their guards even though the doubled spellings they
" were written against are gone: `<|` refuses a following bar and `|>` refuses
" a preceding one, so `<||` and `||>` stay entirely ASCII rather than coming
" out as a triangle with a stray bar beside it. That is the same job the
" `\%(>\)\@!` on `|-` does for `|->`, and the reason is the same - a half
" substitution reads worse than none.
"
" `::` is NOT in the table. It is the class-field marker and the list cons,
" and it is left as written; the correction at the bottom of this file still
" applies, so that it arrives as one token in one colour rather than two.
"
" Reaching it in a class field takes the correction at the bottom of this
" file: Coqtail ends its coqRecField region on the colon, and a region's end
" match takes no contained items while a matchgroup is set on it, so before
" that correction the rule was never offered the column at all.
"
" The equivalences nest inside each other and inside the negation, so
" all their rows carry guards and the set only works as a set. `~` refuses a
" following equals, which is what keeps it out of `~=` and `~==`, and a
" following dot, because `~.` is a spelling of its own that a not sign with a
" stray dot beside it would misrepresent; `~=` refuses
" a second equals, which is what keeps it out of `~==`; and `==` refuses a
" tilde, an equals or a less-than before it and an equals or a greater-than
" after it. That last list is not symmetry for its own sake - it is the
" spellings a reader would otherwise meet half-drawn: `~==`, `===`, `==>` and
" `<==`. None of those is in the table, and uniform ASCII beats one
" symbol with a leftover character stuck to it.
"
" `=/=` negates `==`. It refuses an equals on either side, and not for the
" sake of a spelling anyone writes: every row is contained in every other, so
" without the refusal this one could start inside a `==` match, or `==` at
" its tail.
"
" The ASCII arrows '->', '<->', '|->', '<-', '<-|', '=>' and '<=>' are
" drawn, two cells wide, by the `s:wide` table further down rather than by a
" row here. '-->', '<--' and '-/>' are not drawn, nor is '<=', which is
" less-than-or-equal. '-/-' is the near miss worth naming: it shares its
" first character with the arrow but is a slash bar, and the two differ in
" the second character, so neither needs a guard against the other.
"
" `_\/_` contains `\/` and starts a column earlier, so the scan settles that
" pair the way it settles `||-` against `|-`; the lookbehind on `\/` is there
" to keep the outcome independent of this list's order.
"
" `||-` and `|-` overlap, and the scan settles it: it runs left to right, so
" at the first bar only `||-` can match and it consumes all three characters.
" The lookbehind on `|-` makes that independent of this list's order anyway.
" Its second guard, refusing a following `>`, leaves `|->` to the maps-to
" arrow rather than drawing a right tack plus a stray `>`, and
" half-substituted is worse than not substituted.
"
" `[=` is drawn only where it can be an infix relation, because the same two
" characters open two other things: Rocq's injection intro pattern, as in
" `intros [= H]`, and a coqdoc inline quote of anything that starts with an
" equals - `[=]`, `[=?]`, `[==>]`. In both, a bracket closes what this one
" opened, so the rule refuses a `]` that arrives before any other bracket on
" the line; drawn, those would be a relation sign facing an unmatched `]`.
" The price is a relation written inside a one-line list or a coqdoc quote,
" `[a [= b]`, which stays ASCII - the wrong guess in the harmless direction.
" The collection is spelled `[^][]` because a backslash before `[` inside a
" collection is a literal backslash, not an escape. The rule also refuses a
" following `=` or `>`. That leaves `[=>` entirely ASCII, and leaves the
" equals signs of `[==` to the `==` row, which draws them the way it does in
" a coqdoc `[==]`; taking the first of them here would break that pair.
"
" `[[` and `]]` are the strict forms of `[=` and `=]`, and unlike them carry
" no guard at all: both are drawn wherever they stand. That includes the
" places where they are not a relation - a nested intro pattern
" (`destruct h as [[x y] z]`), a nested list (`[[1; 2]; [3]]`), a coqdoc
" display-code block - and it is deliberate. Telling those apart lexically
" takes several tests and still misdraws some shapes, while a space between
" the brackets, `[ [x y] z]`, keeps a pattern as written and leaves the
" choice visible in the source.
"
" `(=`, `=)` and `=]` complete the set with `[=`, and none of them can carry
" its guard. For round brackets a closing bracket further along the line is
" the ordinary case - `(a (= b)` is a parenthesised relation - so `(=`
" refuses only what can never be an infix relation: a following `=`, `>` or
" `/`, which belong to other spellings, and a following `)`, which makes it
" `(=)`.
"
" The two closing spellings end in a character that closes ordinary brackets,
" so what they must stay out of is the tail of ANOTHER operator standing in
" front of one: `(<=)`, `[>=]`, `[==]`, `(:=)`, `(~=)`, `(|=)`, `(=/=)`, and
" the bare `(=)` and `[=]`. Each refuses those characters before its equals.
" The bar, the tilde and the slash are not there for tidiness alone: `|=`,
" `~=` and `=/=` are rows here and every row is contained in every other, so
" a closer could otherwise start inside their match.
"
" What no guard can tell apart is a section, where a development declares
" one: `(= x)` and `(x =)` are spelled with these same characters, and are
" drawn as a relation sign beside an unmatched bracket.
"
" `:=` is absent and cannot be added. The `:=` that opens a definition body is
" the start match of a region reached through nextgroup (coqDef ->
" coqDefContents1 in Coqtail's syntax/coq.vim), and a nextgroup target is
" forced rather than competed for, so no rule here is ever offered that column.
" It would conceal in ordinary term position only - the rarer half - and
" Coqtail has many such regions. Uniform ASCII beats half a substitution.
"
" `syn case match` is in force, so none of the capitalised words below touch
" the bool constructors `true` and `false`. That is also why the all-capital
" spellings are their own rows: relaxing case for VERUM would take TRUE and
" every other spelling with it.
"
" `\bra` and `\ket` draw the two angle brackets of Dirac notation, and they
" are the only rows that still do: the structures below moved to round
" brackets. They are backslash words, described below, and the end guard
" those carry is what keeps `\bracket` whole.
"
" `\because` and `\therefore` are backslash words like the rest. The bare
" English words are not rows, so a comment explaining why one thing follows
" from another keeps its wording without needing to be carved out.
"
" `\sqrt` and `\cbrt` are backslash words, described below. The bare `sqrt`
" and `cbrt` are ordinary identifiers - the library's own `Nat.sqrt` and
" `Z.sqrt` among them - and are left as written.
"
" `\sqrt` and `\cbrt` are drawn as the radical alone, without the vinculum that
" would run over the argument in print. Nothing here can draw that bar: a
" conceal replaces the characters of the word itself and reaches no further,
" and the argument after it is ordinary text of unknown length.
"
" The backslash words are operators spelled as words: the set operations
" `\union`, `\intersection` and `\difference`, the membership relations
" `\in`, `\ni`, `\notin` and `\notni`, the order relations `\precedes`,
" `\succeeds`, `\precedes_or_equal_to` and `\succeeds_or_equal_to`, the
" inclusions `\subset`, `\supset`, `\subseteq`, `\supseteq` and their square
" forms `\sqsubset`, `\sqsupset`, `\sqsubseteq`, `\sqsupseteq`,
" `\product` and `\coproduct`, the junctions `\conj` and `\disj`, the
" conditionals `\cond` and `\iff`, the Dirac brackets `\bra` and `\ket`, the
" radicals `\sqrt` and `\cbrt`, `\because` and `\therefore`, `\mapsto`, the
" wreath product `\wr` (U+2240), and the vertical arrows `\uparrow`,
" `\downarrow`, `\updownarrow` and their double forms `\Uparrow`,
" `\Downarrow`, `\Updownarrow`. The vertical arrows are narrow and fit one
" cell, so unlike the horizontal ones they are ordinary rows here rather than
" two-cell rows in `s:wide`.
" The backslash in front is all the leading guard they need: nothing else in
" the table starts with one followed by a letter. What they do carry is the
" END of the word. For most of them that keeps a longer name beginning the
" same way - `\unions`, `\union_all` - whole, rather than coming out as a
" symbol with letters stuck to it. For
" `\in` it is not optional: `\intersection` begins with those same three
" characters, and without the boundary the two rows would claim one column.
" `\\` is the escaped backslash, as in the two junctions at the top of the
" table. The difference is drawn as U+2216 SET MINUS, which is not the
" backslash the source spells it with, only shaped like one.
"
" `\product` and `\coproduct` are drawn as the plain multiplication sign and
" the plain plus, U+00D7 and U+002B: between two operands the ordinary signs
" are what a product and a sum are written with. The price is on the plus.
" A concealed `a \coproduct b` cannot be told on screen from an `a + b` the
" source really wrote; the cursor line in insert mode, or :RocqUnconceal,
" shows which it is.
"
" `\Product` and `\Coproduct`, capitalised, are separate names with rows of
" their own, and they are the ones drawn as the n-ary signs, U+220F and
" U+2210. `syn case match` is what keeps each apart from its lower-case
" neighbour: neither can match the other's spelling.
"
" The junctions follow the same pattern. `\conj` and `\disj` take the binary
" signs U+2227 and U+2228, the ones `/\` and `\/` are drawn with, so the two
" spellings of a conjunction look alike. `\Conjunction` and `\Disjunction`
" take the n-ary signs U+22C0 and U+22C1.
"
" The arrows - `\cond` U+2192, `\iff` U+2194, `\mapsto` U+27FC (LaTeX's
" `\longmapsto`) - are not rows here but in `s:wide` below, which draws each
" across two cells, together with their ASCII spellings `->`, `<->` and
" `|->`, the leftward `<-` and `<-|`, and the double `=>` and `<=>`.
"
" The inclusions are LaTeX's names drawn as LaTeX's glyphs. Six of the eight
" share their glyph with a bracket spelling above - `(=` `=)` `[[` `]]` `[=`
" `=]` - and both spellings are kept: the bracket forms are short to type,
" the backslash forms say what they mean. They cannot draw half of each
" other: each row ends on a word boundary, so `\subset` stops short of
" `\subseteq`, and `\subset` needs a backslash directly in front of it, which
" inside `\sqsubset` it does not have.
"
" Each negated membership is a row of its own rather than a rule about a
" `not` prefix, the negated signs being single codepoints. The four cannot
" draw half of each other: `\in` needs a backslash directly in front of it,
" and inside `\notin` there is none.
"
" `All` and `Any` were the n-ary operators U+22C0 and U+22C1 until 2026-09-20,
" removed because both are ordinary English words, the rules apply inside
" comments, and a sentence opening "All three cases" came out with a fold sign
" in front of it. The rule also needed a guard against `Unset Printing All.`,
" which Coqtail does not protect the way it protects the `Set` form.
"
" The cardinals use U+2135-U+2138, the four Hebrew LETTERLIKE SYMBOLS, not the
" Hebrew letters at U+05D0 onward. Those are bidi class R and would reorder the
" line around them, and the symbol fonts carry none of them. The block holds
" exactly four - there is no samekh.
"
" A binary literal in the fast-nat scope, `1010%nat_fast`, is drawn as
" `0b1010`. A conceal replaces characters where they stand and cannot insert
" any, so the prefix cannot be put in front of the digits. Instead the whole
" literal is SHIFTED two places to the right: the first source character is
" drawn as `0`, the second as `b`, and every character after that - each
" later digit, the `%`, and `nat_fast` as one piece - is drawn as the digit
" two places to its left. Eleven characters of `10%nat_fast` become the four
" of `0b10`. The digits vary, so no row can know its glyph from its own
" spelling; it reads it back, which is what the look-behinds below do, one
" row per bit value.
"
" Only the digits 0 and 1, because the scope holds binary literals and `0b`
" would misreport any other digit. Only a literal: `(a + b)%nat_fast` has no
" digits to shift and is left as written, and `%nat_fast_decimal` is a
" different scope that the closing word boundary keeps out. Every glyph is
" painted with Conceal, so the literal takes the ink rather than the number
" colour.
"
" s:nat_fast_reach bounds how far a look-behind searches back, in bytes, for
" the start of the literal. An unbounded one is tried from every earlier
" column, which is slow on long lines; the bound has to exceed the longest
" literal written, or its tail would be left half-shifted.
let s:nat_fast_reach = 256
let s:nat_fast_behind = '\@' . s:nat_fast_reach . '<='
" The rest of the literal ahead of a digit, and ahead of the `%`.
let s:nat_fast_ahead = '\%([01]*%nat_fast\>\)\@='
let s:nat_fast_word_ahead = '\%(nat_fast\>\)\@='
" The first digit of a literal, drawn as `0`.
let s:nat_fast_first = '\<[01]' . s:nat_fast_ahead
" The second character, drawn as `b`: the second digit, or the `%` of a
" one-digit literal.
let s:nat_fast_second = '\%('
      \ . '[01]\%(\<[01][01]\)' . s:nat_fast_behind . s:nat_fast_ahead
      \ . '\|%\%(\<[01]%\)' . s:nat_fast_behind . s:nat_fast_word_ahead
      \ . '\)'
" Every later character whose source two places to the left is `bit`.
function! s:NatFastShifted(bit) abort
  return '\%('
        \ . '[01]\%(\<[01]*' . a:bit . '[01][01]\)' . s:nat_fast_behind
        \ . s:nat_fast_ahead
        \ . '\|%\%(\<[01]*' . a:bit . '[01]%\)' . s:nat_fast_behind
        \ . s:nat_fast_word_ahead
        \ . '\|nat_fast\>\%(\<[01]*' . a:bit . '%nat_fast\)' . s:nat_fast_behind
        \ . '\)'
endfunction

let s:ops = [
      \ ['_\\/_', 0x22BB],
      \ ['\%(_\)\@<!\\/', 0x2228],
      \ ['/\\', 0x2227],
      \ ['\~\%([=.]\)\@!', 0x00AC],
      \ ['\~=\%(=\)\@!', 0x2248],
      \ ['\~==', 0x2245],
      \ ['\%(\~\|=\|<\)\@<!==\%(=\|>\)\@!', 0x2261],
      \ ['\%(=\)\@<!=/=\%(=\)\@!', 0x2262],
      \ ['<>', 0x2260],
      \ ['\[\[', 0x228F],
      \ ['\]\]', 0x2290],
      \ ['\[=\%([=>]\)\@!\%([^][]*\]\)\@!', 0x2291],
      \ ['\%([<>=:~|/([]\)\@<!=\]', 0x2292],
      \ ['(=\%([=>/)]\)\@!', 0x2286],
      \ ['\%([<>=:~|/([]\)\@<!=)', 0x2287],
      \ ['-/-', 0x233F],
      \ ['||-' . s:NotFollowedBy('>'), 0x22A9],
      \ ['\%(|\)\@<!|-\%(>\)\@!', 0x22A2],
      \ ['|=', 0x22A8],
      \ ['<|\%(|\)\@!', 0x25C1],
      \ ['\%(|\)\@<!|>', 0x25B7],
      \ ['\\sqrt\>', 0x221A],
      \ ['\\cbrt\>', 0x221B],
      \ ['\\union\>', 0x222A],
      \ ['\\intersection\>', 0x2229],
      \ ['\\difference\>', 0x2216],
      \ ['\\product\>', 0x00D7],
      \ ['\\coproduct\>', 0x002B],
      \ ['\\Product\>', 0x220F],
      \ ['\\Coproduct\>', 0x2210],
      \ ['\\conj\>', 0x2227],
      \ ['\\disj\>', 0x2228],
      \ ['\\Conjunction\>', 0x22C0],
      \ ['\\Disjunction\>', 0x22C1],
      \ ['\\bra\>', 0x27E8],
      \ ['\\ket\>', 0x27E9],
      \ ['\\because\>', 0x2235],
      \ ['\\therefore\>', 0x2234],
      \ ['\\in\>', 0x2208],
      \ ['\\ni\>', 0x220B],
      \ ['\\notin\>', 0x2209],
      \ ['\\notni\>', 0x220C],
      \ ['\\wr\>', 0x2240],
      \ ['\\uparrow\>', 0x2191],
      \ ['\\Uparrow\>', 0x21D1],
      \ ['\\downarrow\>', 0x2193],
      \ ['\\Downarrow\>', 0x21D3],
      \ ['\\updownarrow\>', 0x2195],
      \ ['\\Updownarrow\>', 0x21D5],
      \ ['\\precedes\>', 0x227A],
      \ ['\\succeeds\>', 0x227B],
      \ ['\\precedes_or_equal_to\>', 0x2AAF],
      \ ['\\succeeds_or_equal_to\>', 0x2AB0],
      \ ['\\subset\>', 0x2282],
      \ ['\\supset\>', 0x2283],
      \ ['\\subseteq\>', 0x2286],
      \ ['\\supseteq\>', 0x2287],
      \ ['\\sqsubset\>', 0x228F],
      \ ['\\sqsupset\>', 0x2290],
      \ ['\\sqsubseteq\>', 0x2291],
      \ ['\\sqsupseteq\>', 0x2292],
      \ [s:nat_fast_first, char2nr('0')],
      \ [s:nat_fast_second, char2nr('b')],
      \ [s:NatFastShifted('0'), char2nr('0')],
      \ [s:NatFastShifted('1'), char2nr('1')],
      \ [s:pre . 'True' . s:post, 0x22A4],
      \ [s:pre . 'Verum' . s:post, 0x22A4],
      \ [s:pre . 'VERUM' . s:post, 0x22A4],
      \ [s:pre . 'False' . s:post, 0x22A5],
      \ [s:pre . 'Falsum' . s:post, 0x22A5],
      \ [s:pre . 'FALSUM' . s:post, 0x22A5],
      \ [s:pre . 'Alef' . s:post, 0x2135],
      \ [s:pre . 'Bet' . s:post, 0x2136],
      \ [s:pre . 'Gimel' . s:post, 0x2137],
      \ [s:pre . 'Dalet' . s:post, 0x2138],
      \ ]

" LaTeX's miscellaneous symbols and binary operators, under their LaTeX
" names. Each is a backslash word like the ones above and gets the same
" treatment: the backslash is its leading guard and the end of the word its
" trailing one, so `\infty` is
" never part of `\in`, `\triangle` never part of `\triangledown`.
"
" `\emptyset` and `\varnothing` are two drawings of the empty set in LaTeX
" and one codepoint in Unicode, U+2205. `\surd` is the radical `\sqrt` draws.
" `\iiiint` is absent: its glyph is wider than a cell.
function! s:BackslashWord(word, code) abort
  if a:word !~# '^\\\a\+$'
    throw 'after/syntax/coq.vim: not a backslash word: ' . a:word
  endif
  return [s:Literal(a:word) . '\>', a:code]
endfunction

call extend(s:ops, [
      \ s:BackslashWord('\infty',             0x221E),
      \ s:BackslashWord('\nabla',             0x2207),
      \ s:BackslashWord('\partial',           0x2202),
      \ s:BackslashWord('\eth',               0x00F0),
      \ s:BackslashWord('\clubsuit',          0x2663),
      \ s:BackslashWord('\diamondsuit',       0x2662),
      \ s:BackslashWord('\heartsuit',         0x2661),
      \ s:BackslashWord('\spadesuit',         0x2660),
      \ s:BackslashWord('\cdots',             0x22EF),
      \ s:BackslashWord('\vdots',             0x22EE),
      \ s:BackslashWord('\ldots',             0x2026),
      \ s:BackslashWord('\ddots',             0x22F1),
      \ s:BackslashWord('\Im',                0x2111),
      \ s:BackslashWord('\Re',                0x211C),
      \ s:BackslashWord('\forall',            0x2200),
      \ s:BackslashWord('\exists',            0x2203),
      \ s:BackslashWord('\nexists',           0x2204),
      \ s:BackslashWord('\emptyset',          0x2205),
      \ s:BackslashWord('\varnothing',        0x2205),
      \ s:BackslashWord('\imath',             0x0131),
      \ s:BackslashWord('\jmath',             0x0237),
      \ s:BackslashWord('\ell',               0x2113),
      \ s:BackslashWord('\iiint',             0x222D),
      \ s:BackslashWord('\iint',              0x222C),
      \ s:BackslashWord('\sharp',             0x266F),
      \ s:BackslashWord('\flat',              0x266D),
      \ s:BackslashWord('\natural',           0x266E),
      \ s:BackslashWord('\Bbbk',              0x1D55C),
      \ s:BackslashWord('\bigstar',           0x2605),
      \ s:BackslashWord('\diagdown',          0x2572),
      \ s:BackslashWord('\diagup',            0x2571),
      \ s:BackslashWord('\Diamond',           0x25C7),
      \ s:BackslashWord('\Finv',              0x2132),
      \ s:BackslashWord('\Game',              0x2141),
      \ s:BackslashWord('\hbar',              0x210F),
      \ s:BackslashWord('\hslash',            0x0127),
      \ s:BackslashWord('\lozenge',           0x25CA),
      \ s:BackslashWord('\mho',               0x2127),
      \ s:BackslashWord('\prime',             0x2032),
      \ s:BackslashWord('\square',            0x25A1),
      \ s:BackslashWord('\surd',              0x221A),
      \ s:BackslashWord('\wp',                0x2118),
      \ s:BackslashWord('\angle',             0x2220),
      \ s:BackslashWord('\measuredangle',     0x2221),
      \ s:BackslashWord('\sphericalangle',    0x2222),
      \ s:BackslashWord('\complement',        0x2201),
      \ s:BackslashWord('\triangledown',      0x25BF),
      \ s:BackslashWord('\triangle',          0x25B3),
      \ s:BackslashWord('\vartriangle',       0x25B5),
      \ s:BackslashWord('\blacklozenge',      0x29EB),
      \ s:BackslashWord('\blacksquare',       0x25A0),
      \ s:BackslashWord('\blacktriangle',     0x25B4),
      \ s:BackslashWord('\blacktriangledown', 0x25BE),
      \ s:BackslashWord('\backprime',         0x2035),
      \ s:BackslashWord('\circledS',          0x24C8),
      \ s:BackslashWord('\ast',               0x2217),
      \ s:BackslashWord('\star',              0x22C6),
      \ s:BackslashWord('\cdot',              0x22C5),
      \ s:BackslashWord('\circ',              0x2218),
      \ s:BackslashWord('\bullet',            0x2219),
      \ s:BackslashWord('\bigcirc',           0x25EF),
      \ s:BackslashWord('\diamond',           0x22C4),
      \ s:BackslashWord('\times',             0x00D7),
      \ s:BackslashWord('\div',               0x00F7),
      \ s:BackslashWord('\pm',                0x00B1),
      \ s:BackslashWord('\mp',                0x2213),
      \ ])

" The 24 Greek letters in both cases, generated rather than listed so a
" codepoint can only be got wrong in one place instead of forty-eight. Both
" blocks run in the order below, which makes the codepoint the index - with
" one irregularity: U+03A2 is unassigned and U+03C2 is FINAL sigma, so both
" blocks shift by one from index 17, and they shift at the same index.
let s:greek = ['alpha', 'beta', 'gamma', 'delta', 'epsilon', 'zeta', 'eta',
      \ 'theta', 'iota', 'kappa', 'lambda', 'mu', 'nu', 'xi', 'omicron', 'pi',
      \ 'rho', 'sigma', 'tau', 'upsilon', 'phi', 'chi', 'psi', 'omega']

let s:i = 0
for s:name in s:greek
  let s:skip = s:i >= 17 ? 1 : 0
  let s:Name = toupper(s:name[0]) . s:name[1:]
  call add(s:ops, [s:pre . s:Name . s:post, 0x0391 + s:i + s:skip])
  call add(s:ops, [s:pre . s:name . s:post, 0x03B1 + s:i + s:skip])
  let s:i += 1
endfor

" Type and number-set names. Most want more than one glyph and 'cchar' takes
" one, so the word is cut into as many adjacent pieces as there are glyphs and
" each piece gets its own rule. The glyphs appear in the order the PIECES do,
" not in any order the word implies, so where the cut falls is arbitrary.
"
" Pieces chain with contained + nextgroup. The two obvious alternatives fail:
" \zs moves where a match is reported but not where the engine starts trying
" it, so a second rule still has to begin at a column the first already
" consumed and never fires at all; a lookbehind is correct but drops Vim onto
" its backtracking engine and is then attempted at every column of every line,
" which doubled the buffer's whole syntax cost.
"
" The B of the Bool structures, Type, Prop, Empty and Unit are the
" supplementary-plane codepoints.
"
" For the first two it is Unicode's history showing through. A scattering of
" mathematical letters went into Letterlike Symbols long before the full
" alphabets arrived at U+1D400, so each alphabet now has holes where its
" earlier spelling already lived, and a letter is in the block or in the hole
" depending only on which side of that split it fell. Double-struck skips
" C H N P Q R Z - which is why every number set above sits under U+FFFF and B
" does not - and script skips B E F H I L M R, which is why List is U+2112 down
" in Letterlike while the script U of Type and Prop is U+1D4B0 up in the
" block.
"
" Empty and Unit have no such history: the double-struck DIGITS at U+1D7D8 are
" a complete run of ten with no earlier spellings and therefore no holes, so
" the cardinality of the type is simply its digit. That is also why they are
" these and not the ASCII 0 and 1 - those would read as numerals rather than
" as the types, next to the ASCII 0 the monoid rows already draw.
"
" nr2char() returns a four-byte single character for all of them, and cchar
" accepts it.
"
" Type and Prop share one letter, the script U, and Prop adds a subscript p.
" Type refuses a preceding `Module`: in `Module Type T.` it is part of the
" command, not the sort. Coqtail's region normally keeps it in the start
" match out of reach, but only where that region can open - not inside a
" comment, nor in any context whose region does not contain it.
" Set is deliberately absent. It was drawn with a subscript zero for part of
" 2026-09-18 and removed: Set is also a vernacular COMMAND - `Set Implicit
" Arguments.` - which Coqtail parses with a region starting on the word, and a
" rule here wins that column by definition order and breaks the command. A
" guard refusing a following capitalised word kept the command whole, but the
" word is common enough in both roles that it was not worth carrying.
"
" Prop's subscript p is U+209A. Both terminals route it, with every other
" super- and subscript drawn here, to a font that carries all of them, so it
" matches the number sets' subscript zero rather than borrowing from whatever
" fallback answers.
"
" The algebraic structures stretch the same machinery further: a whole
" identifier is drawn as its carrier, operation and unit in round brackets,
" with a space after each comma, and the rows that state a property follow it
" with a spaced models sign and the property's name. That takes a piece per
" glyph and so a source character for each to hang on: a drawing can never be
" longer than its identifier. Brackets, commas, `+`, the digits and the
" letters of `Canc` and `Comm` are ASCII from the terminal font; only the
" carriers, the constants and the operators it lacks come from the symbol
" font.
"
" Every character of the drawing is a cchar of its own, spaces included: a
" cchar is one character, but it may be any character, not only a symbol. A
" plain U+0020 survives as the value of `cchar=` at the end of the command,
" which was checked rather than assumed, since whitespace ends every other
" argument on that line.
"
" Multiplication is the dot operator U+22C5 in every row it appears in, not
" the cross U+00D7. Unlike `+`, the terminal font does not carry it, so it is
" routed to the symbol font.
"
" The order rows name their property with a symbol rather than an
" abbreviation, and the symbol encodes which kind of order it is: the
" precedes sign U+227A for a strict partial order, `<` itself for a strict
" total one, and the precedes-or-equal sign U+2AAF for a total one on `<=`,
" which is drawn as U+2264. The terminal font lacks both precedes signs and
" so they are routed like the dot; it does carry U+2264, which is routed all
" the same so that one row is not drawn in two fonts.
"
" min and max stay as the words, one letter per piece, rather than becoming
" the lattice meet and join: the words are what the reader already reads, and
" a square cap and cup were tried for part of 2026-09-19 and put back.
"
" The product projections and the sum injections are here rather than among
" the Greek rows because each needs a second glyph for its subscript. They
" cannot collide with the plain `pi` and `iota` rows that the Greek loop
" generates: those rows' trailing guard refuses the `_` following them here,
" the same way `Nat` steps aside for its structures. Their subscripts are the
" only two codepoints in the table that no single-glyph row uses.
"
" The projections are spelled `\pi_1` and `\pi_2`, and the backslash is part
" of the name: it is concealed with the letters, so the pair still draws as
" two glyphs. Those two rows carry a third element, which the loop below
" reads as "this name begins with a backslash": the leading guard every other
" row gets is a word start, and a word cannot start on a backslash, so with
" the guard in place the rule would exist and never fire. The trailing guard
" is unchanged, which is what leaves `\pi_3` and `\pi_1x` alone. The
" injections keep the bare spelling `iota_1`, `iota_2`.
"
" `List` is the type constructor and is drawn as the bare script L, with its
" parameter left standing beside it as written: `List Nat` reads as the script
" L followed by Nat's own symbol. Drawing the parameter inside brackets was
" tried and dropped - a literal `A` there cannot follow the real argument, and
" following it is not reachable anyway, since the closing bracket would need a
" source character AFTER the argument to hang on.
"
" `List.Plus`, the non-empty list, is the script L with a superscript plus:
" two pieces, `List` and the whole `.Plus` drawn as U+207A. The bare `List`
" row steps aside for exactly that word; `List.cons` and `List.Pluses` keep
" the script L before their own text.
"
" These cannot collide with the plain rows above even where they share their
" first characters with one: `Nat` and `NatWithZero` have a trailing guard
" that refuses the `_` following them here, so neither row matches in the
" first place. `Bool` has no plain row at all - the bare type is left as
" written - so its structures have nothing to step around.
"
"          word, cut into pieces            one codepoint per piece
let s:sets = [
      \ [['List' . s:NotFollowedByWord('.Plus')], [0x2112]],
      \ [['List', s:Literal('.Plus')],     [0x2112, 0x207A]],
      \ [['Empty'],                        [0x1D7D8]],
      \ [['Unit'],                         [0x1D7D9]],
      \ [['\%(\<Module\s\+\)\@<!Type'],    [0x1D4B0]],
      \ [['Pro', 'p'],                     [0x1D4B0, 0x209A]],
      \ [['\\pi', '_1'],                   [0x03C0, 0x2081], 1],
      \ [['\\pi', '_2'],                   [0x03C0, 0x2082], 1],
      \ [['iota', '_1'],                   [0x03B9, 0x2081]],
      \ [['iota', '_2'],                   [0x03B9, 0x2082]],
      \ [['Nat'],                          [0x2115]],
      \ [['NatWithZer', 'o'],              [0x2115, 0x2080]],
      \ [['Nat', '0'],                     [0x2115, 0x2080]],
      \ [['Integer'],                      [0x2124]],
      \ [['PosInteg', 'er'],               [0x2124, 0x207A]],
      \ [['NegInteg', 'er'],               [0x2124, 0x207B]],
      \ [['NonNegInte', 'g', 'er'],        [0x2124, 0x207A, 0x2080]],
      \ [['Rational'],                     [0x211A]],
      \ [['PosRation', 'al'],              [0x211A, 0x207A]],
      \ [['NegRation', 'al'],              [0x211A, 0x207B]],
      \ [['Complex'],                      [0x2102]],
      \ [['Real'],                         [0x211D]],
      \ [['PosRe', 'al'],                  [0x211D, 0x207A]],
      \ [['NegRe', 'al'],                  [0x211D, 0x207B]],
      \
      \ [['B', 'o', 'o', 'l', '_', 'a', 'n', 'd', '_', 'monoid'],
      \  [0x28, 0x1D539, 0x2C, 0x20, 0x26, 0x26, 0x2C, 0x20, 0x22A4, 0x29]],
      \ [['B', 'o', 'o', 'l', '_', 'o', 'r', '_', 'm', 'onoid'],
      \  [0x28, 0x1D539, 0x2C, 0x20, 0x7C, 0x7C, 0x2C, 0x20, 0x22A5, 0x29]],
      \ [['B', 'o', 'o', 'l', '_', 'x', 'o', 'r', '_monoid'],
      \  [0x28, 0x1D539, 0x2C, 0x20, 0x2295, 0x2C, 0x20, 0x22A5, 0x29]],
      \ [['N', 'a', 't', 'W', 'i', 't', 'h', 'Z', 'e', 'ro_add_monoid'],
      \  [0x28, 0x2115, 0x2080, 0x2C, 0x20, 0x2B, 0x2C, 0x20, 0x30, 0x29]],
      \ [['N', 'a', 't', '_', 'a', 'dd_semigroup'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x2B, 0x29]],
      \ [['N', 'a', 't', '_', 'a', 'd', 'd', '_', 'c', 'a', 'n', 'c', 'ellative'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x2B, 0x29, 0x20, 0x22A8, 0x20,
      \   0x43, 0x61, 0x6E, 0x63]],
      \ [['N', 'a', 't', '_', 'm', 'u', 'l', '_', 'c', 'a', 'n', 'c', 'ellative'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x22C5, 0x29, 0x20, 0x22A8, 0x20,
      \   0x43, 0x61, 0x6E, 0x63]],
      \ [['N', 'a', 't', '_', 'm', 'u', 'l', '_', 'monoid'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x22C5, 0x2C, 0x20, 0x31, 0x29]],
      \ [['N', 'a', 't', '_', 'a', 'd', 'd', '_', 'c', 'o', 'm', 'm', 'utative'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x2B, 0x29, 0x20, 0x22A8, 0x20,
      \   0x43, 0x6F, 0x6D, 0x6D]],
      \ [['N', 'a', 't', '_', 'm', 'u', 'l', '_', 'c', 'o', 'm', 'm', 'utative'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x22C5, 0x29, 0x20, 0x22A8, 0x20,
      \   0x43, 0x6F, 0x6D, 0x6D]],
      \ [['N', 'a', 't', '_', 'm', 'i', 'n', '_', 'c', 'o', 'm', 'm', 'u', 't',
      \   'ative'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x6D, 0x69, 0x6E, 0x29, 0x20, 0x22A8, 0x20,
      \   0x43, 0x6F, 0x6D, 0x6D]],
      \ [['N', 'a', 't', '_', 'm', 'a', 'x', '_', 'c', 'o', 'm', 'm', 'u', 't',
      \   'ative'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x6D, 0x61, 0x78, 0x29, 0x20, 0x22A8, 0x20,
      \   0x43, 0x6F, 0x6D, 0x6D]],
      \ [['N', 'a', 't', '_', 'm', 'a', 'x', '_', 'm', 'o', 'noid'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x6D, 0x61, 0x78, 0x2C, 0x20, 0x31, 0x29]],
      \ [['N', 'a', 't', '_', 'm', 'i', 'n', '_semigroup'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x6D, 0x69, 0x6E, 0x29]],
      \ [['N', 'a', 't', '_', 'l', 't', '_', 's', 't', 'rict_partial_order'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x3C, 0x29, 0x20, 0x22A8, 0x20, 0x227A]],
      \ [['N', 'a', 't', '_', 'l', 't', '_', 's', 't', 'rict_total_order'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x3C, 0x29, 0x20, 0x22A8, 0x20, 0x3C]],
      \ [['N', 'a', 't', '_', 'l', 'e', '_', 't', 'o', 'tal_order'],
      \  [0x28, 0x2115, 0x2C, 0x20, 0x2264, 0x29, 0x20, 0x22A8, 0x20, 0x2AAF]],
      \ ]

" The arrows, each drawn across TWO cells. The symbol font draws a horizontal
" arrow about two columns wide; in one cell the terminal shrinks it until it
" no longer reads, and given the space the source writes after the word it
" runs into the next operand. So every spelling here becomes a set of
" pieces: the arrow first, and a SPACE over each character after it, which
" gives the arrow a second cell of its own and keeps the source's space as a
" gap. kitty's font config holds these glyphs to two cells, so a three-letter
" spelling leaves one blank cell after its arrow. A row names the spelling
" whole, in plain text; the two functions below make the pieces.
"
" The pieces cannot catch a longer or shorter spelling. A word's first piece
" carries the word boundary after its LAST letter, so `\iff` claims nothing
" in `\if x` and a row for `\if` would claim nothing in `\iff`. An operator
" carries the guards its row names instead, so `->` stays out of `<->`, `|->`,
" `-->` and `->>`, and `<->` out of `<-->`. `|->` refuses a preceding bar, and
" the forces sign `||-` a following `>`, so `||->` stays entirely ASCII. `<-`,
" `<->` and `<-|` all start on the same `<`, so `<-` refuses a following `>`,
" `|` or `-` and leaves the longer two to their own rows. `=>` refuses a
" preceding `=`, `<` or `>` and a following `>`, which keeps it out of `==>`,
" `<=>`, `>=>` and `=>>`; `<=>` refuses a `<` before and a `>` after. `<=` is
" NOT an arrow here: in Rocq it is less-than-or-equal, and it is left as
" written.
"
" The ASCII arrows draw the same glyphs as their backslash words: `->` as
" `\cond`, `<->` as `\iff`, `|->` as `\mapsto`. `<-` is the leftwards arrow,
" as in `rewrite <- H`, and `<-|` the long maps-from sign, the mirror of
" `|->`. `=>` and `<=>` are the double arrows: `=>` the one in a `match`
" branch and in `fun x => ...`.

" A backslash word: the arrow over all of it but the last letter.
function! s:WideWord(word, code) abort
  if a:word !~# '^\\\k\+$'
    throw 'after/syntax/coq.vim: not a backslash word: ' . a:word
  endif
  let l:pieces = [s:Literal(a:word[: -2]), s:Literal(a:word[-1 :])]
  return [l:pieces, [a:code, char2nr(' ')], 1]
endfunction

" An operator: the arrow over its first character, a space over each of the
" rest. The guards replace the word boundary, which an operator written
" without spaces, `A->B`, would never satisfy.
function! s:WideOp(spelling, code, guards) abort
  let l:chars = split(a:spelling, '\zs')
  let l:pieces = map(copy(l:chars), 's:Literal(v:val)')
  let l:pieces[0] = s:NotPrecededBy(get(a:guards, 'not_preceded_by', ''))
        \ . l:pieces[0]
  let l:codes = [a:code] + repeat([char2nr(' ')], len(l:chars) - 1)
  return [l:pieces, l:codes, 1,
        \ s:NotFollowedBy(get(a:guards, 'not_followed_by', ''))]
endfunction

let s:wide = [
      \ s:WideWord('\cond',   0x2192),
      \ s:WideWord('\iff',    0x2194),
      \ s:WideWord('\mapsto', 0x27FC),
      \ s:WideOp('->',  0x2192, {'not_preceded_by': '-<|=', 'not_followed_by': '>'}),
      \ s:WideOp('<->', 0x2194, {'not_preceded_by': '<',    'not_followed_by': '>'}),
      \ s:WideOp('|->', 0x27FC, {'not_preceded_by': '|'}),
      \ s:WideOp('<-',  0x2190, {'not_preceded_by': '<',    'not_followed_by': '>|-'}),
      \ s:WideOp('<-|', 0x27FB, {'not_preceded_by': '<'}),
      \ s:WideOp('=>',  0x21D2, {'not_preceded_by': '=<>',  'not_followed_by': '>'}),
      \ s:WideOp('<=>', 0x21D4, {'not_preceded_by': '<',    'not_followed_by': '>'}),
      \ ]
call extend(s:sets, s:wide)

" The colour of a module or section name, which the corrected regions at the
" bottom of this file no longer give it (see there). Defined BEFORE the
" conceal rules because both start on the name's first column and the later
" definition wins it: a name with a symbol is drawn as the symbol, any other
" keeps the command colour it had. The lookahead skips the Type, Import or
" Export that may follow `Module`, as Coqtail's own start pattern does.
if get(b:, 'current_syntax', '') ==# 'coq'
  syntax match rocqModName
        \ "\%(\<\%(Module\%(\s\+\%(Type\|Import\|Export\)\)\?\|Section\|End\)\s\+\)\@<=\%(\%(Type\|Import\|Export\)\s\)\@!\k\+"
  highlight default link rocqModName coqVernacCmd
endif

" Emitted back to front so every nextgroup target exists before it is named,
" and numbered per set so two sets sharing a chunk spelling - "al" ends both
" PosRational and PosReal - cannot chain into each other's tail. Piece one
" carries both guards and, through \ze, requires the rest of the word to
" follow, which is what leaves the later pieces nothing to re-check.
"
" A row may carry more elements; the `; s:marks` in the :let below collects
" whatever follows the two lists, so rows without them need no placeholder. A
" true first mark means the name begins with a backslash and takes no leading
" guard - see the note on the projections above. A second mark replaces the
" trailing guard: the operators among the arrows bring their own, possibly
" none.
let s:s = 0
for s:set in s:sets
  let [s:chunks, s:codes; s:marks] = s:set
  let s:s += 1
  let s:k = len(s:chunks) - 1
  while s:k >= 0
    let s:after = join(s:chunks[s:k + 1 :], '')

    if s:k == 0
      let s:pat = (get(s:marks, 0, 0) ? '' : s:pre) . s:chunks[0]
      let s:opts = s:inside
    else
      let s:pat = s:chunks[s:k]
      let s:opts = 'contained'
    endif

    if s:after !=# ''
      let s:pat .= '\ze' . s:after
      let s:opts .= printf(' nextgroup=rocqNumSet%d_%d', s:s, s:k + 1)
    endif
    if s:k == 0
      let s:pat .= get(s:marks, 1, s:setpost)
    endif

    execute printf('syntax match rocqNumSet%d_%d "%s" conceal %s cchar=%s',
          \ s:s, s:k, s:pat, s:opts, nr2char(s:codes[s:k]))
    let s:k -= 1
  endwhile
endfor

let s:n = 0
for [s:word, s:code] in s:words
  let s:n += 1
  execute 'syntax keyword rocqConcealed' . s:n . ' ' . s:word
        \ . ' conceal ' . s:inside
        \ . ' cchar=' . nr2char(s:code)
endfor

for s:row in s:ops
  let s:n += 1
  execute 'syntax match rocqConcealed' . s:n . ' "' . s:row[0]
        \ . '" conceal ' . s:inside
        \ . ' cchar=' . nr2char(s:row[1])
endfor

unlet! s:words s:ops s:n s:word s:code s:row
unlet! s:pre s:post s:setpost s:inside
unlet! s:greek s:i s:skip s:name s:Name
unlet! s:sets s:set s:chunks s:codes s:marks s:s s:k s:after s:pat s:opts
unlet! s:wide
unlet! s:nat_fast_reach s:nat_fast_behind s:nat_fast_ahead
unlet! s:nat_fast_word_ahead s:nat_fast_first s:nat_fast_second

" One correction to Coqtail's parsing rather than an addition to it.
"
" Rocq lets a class field be written `field :: T`, which declares it an
" instance as well as a projection. Coqtail predates that form: its
" coqRecField region ends on a single colon, so the first colon closes the
" region as coqVernacPunctuation and the second falls through to the term
" inside as coqTermPunctuation. One token, drawn in two different colours.
"
" The two regions below are Coqtail's own, at syntax/coq.vim:385-386, with two
" changes. The end pattern is widened to take both colons, ordered longest
" first so a single colon parses exactly as it did. And the end carries
" `matchgroup=NONE`, so that anything defined here can reach those columns at
" all: a region's end match accepts no contained items while a matchgroup is
" set on it.
"
" The cost of matchgroup=NONE is that the colon takes the region's
" own colour instead of coqVernacPunctuation. That is why coqRecField is
" linked to it below - the colour is preserved by naming it rather than by
" the matchgroup.
"
" This file is also sourced for the Info and Goal panels. The Info panel's
" syntax carries the same two regions word for word (coq-infos.vim:122-123),
" so the correction applies there as well; the Goal panel's has no records at
" all, and `syntax clear` on a group it has never defined fails with E28.
"
" The second half of the guard is for the lexical syntax file in syntax/,
" which has no region for a record at all. Every correction below is written
" against Coqtail's group names and applies only where Coqtail's file loaded.
if index(['coq', 'coq-infos'], get(b:, 'current_syntax', '')) >= 0
      \ && !get(b:, 'rocq_lexical_syntax', 0)
  syntax clear coqRecField
  syntax region coqRecField contained contains=coqField keepend
        \ matchgroup=coqVernacPunctuation start="{" matchgroup=NONE end="::\|:"
  syntax region coqRecField contained contains=coqField keepend
        \ matchgroup=coqVernacPunctuation start=";" matchgroup=NONE end="::\|:"
  highlight! link coqRecField coqVernacPunctuation
endif

" The second correction, and the same shape of problem in a different place.
"
" Coqtail matches its operators with one long alternation of single and double
" characters (syntax/coq.vim:75). `-/>` is in none of its branches, so the
" three characters are drawn as three runs: `-` and `>` each match the `-` and
" `>` branches as coqKwd, and the slash between them is in no branch at all
" and falls through to whatever region encloses it. One operator, two colours,
" split down the middle.
"
" One match over the whole spelling replaces all three. It is a match against
" Coqtail's match, which definition order settles, and an after/syntax file is
" sourced last - the same reason every conceal rule above wins its column.
"
" `Type` because this is a type-level operator: `a -/> b` is the proposition
" that a does not imply b, so it reads as a constructor of propositions rather
" than as punctuation. The link is a `default` one, so naming the group again
" elsewhere overrides it without touching this file.
syntax match rocqNotImplies "-/>" containedin=ALL
highlight default link rocqNotImplies Type

" The third correction, so that a module name can be drawn at all.
"
" Coqtail wraps a module in one region and a section in another, and puts the
" name inside both matchgroups: `Module Nat` is the start match and
" `End Nat.` the end match. Matchgroup text accepts no contained items, so no
" rule here could reach the name. It was worse than never: Coqtail sets
" `syn sync minlines=50`, so in a module longer than fifty lines the region is
" forgotten whenever the screen is reached by a jump rather than by scrolling
" down, the End line is then ordinary text, and it drew the symbol or not
" depending on how the cursor had arrived.
"
" The three regions below are Coqtail's own, at syntax/coq.vim:62-63 and 101,
" with one change each: a \ze before the name, in the start and in the end.
" The name is still required to follow and is still captured by \z( ) for the
" end to match against - text after \ze is matched, only not included - but
" the match now stops before it. So the name is ordinary text in every parse
" state, drawn the same whether or not the region is known.
"
" The name's colour was the matchgroup's, and it is kept by naming it
" instead: rocqModName, defined before the conceal rules for the reason given
" there, and rocqModDot below for the dot that closes a section's opening and
" any End, which the matchgroup also covered. A module's opening dot was
" never in its matchgroup and is left to Coqtail.
"
" Only the source buffer: the Info panel's module region is a different one,
" for printed modules, with only the word Module as its start match.
if get(b:, 'current_syntax', '') ==# 'coq' && !get(b:, 'rocq_lexical_syntax', 0)
  syntax clear coqModule coqSection
  syntax region coqModule contains=TOP matchgroup=coqVernacCmd fold
        \ start="\<Module\%(\_s\+\%(Type\|Import\|Export\)\)\?\_s\+\ze\z(\%(\%(Type\|Import\|Export\)\_s\)\@![[:digit:]']\@!\k\k*\)\%([^=]*\.\_s\)\@="
        \ end="\<End\_s\+\ze\z1\_s*\.\_s"
  syntax region coqModule contains=TOP matchgroup=coqVernacCmd nextgroup=coqModVal
        \ start="\<Module\%(\_s\+\%(Type\|Import\|Export\)\)\?\_s\+\ze\z(\%(\%(Type\|Import\|Export\)\_s\)\@![[:digit:]']\@!\k\k*\)\%(.*:=\)\@="
        \ end=":="me=e-2
  syntax region coqSection contains=TOP matchgroup=coqVernacCmd fold
        \ start="\<Section\_s\+\ze\z(\S\+\)\_s*\.\_s"
        \ end="\<End\_s\+\ze\z1\_s*\.\_s"
  syntax match rocqModDot "\%(\<\%(Section\|End\)\s\+\k\+\s*\)\@80<=\."
  highlight default link rocqModDot coqVernacCmd
endif

" The fourth correction: a dot that belongs to a NOTATION rather than to the
" end of a sentence.
"
" `Notation "'fun' x '.' y"` is legal - it compiles - and it puts a spaced dot
" in the middle of a term. Every Coqtail region ends on `\.\_s`, a dot
" followed by whitespace, so the region closed there: the rest of the term
" fell out to the top level, where anything unrecognised is coqError, and
" `A -> Falsum` came out on a red background with the arrow's colour gone.
"
" The match below is what keeps the region open, and it works by DELIBERATELY
" doing the thing keepend exists to prevent: a contained item that starts
" before the region's end match swallows it, and the region carries on. That
" is why the pattern takes the space in front of the dot. A dot-only pattern,
" however guarded with lookarounds, starts at the same column as the end
" match and loses to it - measured, not assumed.
"
" Two costs. A sentence whose final dot is written with a space in front of
" it - `Definition x := y .` - is no longer seen as ending, and prose in a
" comment that happens to read `word . word` is drawn as punctuation there.
" Both are rare enough to accept; the alternative was redefining every
" Coqtail region that ends on a dot, which is a long list of them.
syntax match rocqNotationDot "\_s\.\_s" containedin=ALL
highlight default link rocqNotationDot coqTermPunctuation

" The match above cannot reach a region declared `keepend`, and the exception
" is exactly what keepend means: a contained item may NOT extend past the end.
" Many of Coqtail's regions carry it together with a dot end, and the
" ones that hold a term - Definition, Inductive, Record, Class, Instance,
" Fixpoint and the rest - all closed on the notation's dot.
"
" So those regions get the guard where the match could not go: in the end
" pattern itself, `\_s\@<!` in front of the dot, which refuses a dot with
" whitespace before it and still ends on an ordinary sentence.
"
" Done by rewriting Coqtail's own lines rather than by copying them. Every
" definition in that file is a single line, so each one can be read, patched
" and re-executed as it stands; a copy would be the same text frozen at
" today's version and would rot silently the next time Coqtail changes. A
" group is cleared before it is re-added, and ALL of its definitions are
" re-added, not only the ones being patched - several groups are defined more
" than once, and clearing takes every definition with it.
"
" The Info panel has regions of its own, for printed terms, which end on a
" blank line rather than a dot - hence the guard on the syntax name. The
" lexical syntax file has no region that ends on a dot, so it needs none of
" this either.
if get(b:, 'current_syntax', '') ==# 'coq' && !get(b:, 'rocq_lexical_syntax', 0)
  " Coqtail's copy, not one of this config's two: the lexical syntax file
  " sits in syntax/ and would be read here otherwise, quietly turning the
  " patch below into a no-op the moment someone switches back.
  let s:config = resolve(stdpath('config'))
  let s:src = filter(globpath(&runtimepath, 'syntax/coq.vim', 0, 1),
        \ 'resolve(v:val) !~# "^" . s:config')
  if !empty(s:src)
    let s:defs = {}
    let s:patch = []
    for s:line in readfile(s:src[0])
      let s:g = matchstr(s:line, '^syn\%[tax]\s\+\%(region\|match\|keyword\)\s\+\zs\k\+')
      if empty(s:g)
        continue
      endif
      let s:defs[s:g] = get(s:defs, s:g, []) + [s:line]
      if s:line =~# 'keepend' && s:line =~# 'end="\\\.' && index(s:patch, s:g) < 0
        call add(s:patch, s:g)
      endif
    endfor
    for s:g in s:patch
      execute 'syntax clear' s:g
      for s:line in s:defs[s:g]
        execute substitute(s:line, 'end="\\\.', 'end="\\_s\\@<!\\.', 'g')
      endfor
    endfor
  endif
  unlet! s:config s:src s:defs s:patch s:line s:g
endif
