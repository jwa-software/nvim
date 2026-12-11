# Rocq (Coq)

*Interactive proofs via Coqtail (`lua/jwa/plugins/spec/coqtail.lua`). The one language page here that is **not** about a language server - see [Why not an LSP](#why-not-an-lsp).*

## The problem this solves

Writing a proof is not like writing a function. A function you can read and judge; a proof is a sequence of tactics where each one transforms an invisible thing - the **goal state** - and the only question that matters while you are typing is *what does the goal look like right now*. Syntax highlighting cannot answer it. Neither can a diagnostic that appears after you have written the whole thing.

So the editor has to run Rocq alongside you, feed it your file one sentence at a time, and show you what came back. That is what Coqtail does, and it is why proof assistants have always needed more than an ordinary editor plugin.

## The three windows

Opening a `.v` file and starting Coqtail splits the screen:

| Window | Holds |
|--------|-------|
| Your source | The proof, with the **checked region** highlighted - everything Rocq has accepted so far |
| **Goal** | The goal state at the end of the checked region: hypotheses above the line, what remains to prove below |
| **Info** | Whatever Rocq said - error messages, query answers, warnings |

The checked region is the thing to watch. It advances as you send sentences and retreats as you take them back, and the Goal panel always shows the state at its edge.

## The loop

Start with `<leader>cc`, then it is these keys:

| Key | Command | What it does |
|-----|---------|--------------|
| `<leader>cj` | `RocqNext` | Send the next sentence. The checked region grows by one |
| `<leader>ck` | `RocqUndo` | Take one back. The checked region shrinks, and Rocq forgets it |
| `<leader>cl` | `RocqToLine` | Jump the checked region to the cursor - forward or backward, whichever is needed |

`<leader>cl` is the one you will use most: put the cursor where you are working and let Rocq catch up.

More for finding your place after scrolling:

| Key | Command | What it does |
|-----|---------|--------------|
| `<leader>cG` | `RocqJumpToEnd` | Cursor to the end of the checked region |
| `<leader>cE` | `RocqJumpToError` | Cursor to where Rocq objected |

And some that sit outside the rhythm:

| Key | Command | What it does |
|-----|---------|--------------|
| `<leader>cT` | `RocqToTop` | Rewind the whole file - the checked region goes back to nothing |
| *(no mapping)* | `RocqOmitToLine` | Like `RocqToLine`, but **skips the proof bodies** rather than checking them. Much faster when you only want to reach a later point in a long file and do not care whether the proofs behind you still go through |
| `<leader>cd` | `RocqToggleDebug` | Coqtail's own debug log, on and off |

## Counts

**Pressing a key on its own runs it once.** That is already the default; nothing extra is needed, and most of the time it is what you want.

A count is an **optional prefix typed before the key**, exactly like `5j` or `3dd` in ordinary Vim - the digits come first, ahead of the Space that starts `<leader>`. So `5<leader>cj` is typed `5`, `Space`, `c`, `j`.

Two different defaults are in play, and the difference matters:

| Key | On its own | With a count |
|-----|------------|--------------|
| `<leader>cj` | send 1 sentence | `5<leader>cj` sends 5 |
| `<leader>ck` | take 1 back | `3<leader>ck` takes 3 back |
| `<leader>cgg` | scroll to goal 1 | `3<leader>cgg` scrolls to goal 3 |
| `<leader>cl` | move to the **line the cursor is on** | `42<leader>cl` moves to line 42 |

Every key but `<leader>cl` counts *sentences* or *goals* and falls back to **1**. `<leader>cl` counts *lines* and falls back to **0**, which Coqtail reads as "wherever the cursor is" - that is why the bare key does the useful thing rather than jumping to line 1.

The commands take a count the same way, in front of the name: `:5RocqNext`, `:3RocqUndo`, `:42RocqToLine`.

## Asking Rocq questions

These answer in the Info panel, using the term under the cursor (or the visual selection):

| Key | Command | Question |
|-----|---------|----------|
| `<leader>ch` | `Rocq Check` | What is the type of this? |
| `<leader>ca` | `Rocq About` | Tell me about this - type, implicit arguments, where it came from |
| `<leader>cp` | `Rocq Print` | Show me its definition |
| `<leader>cf` | `Rocq Locate` | Where is this defined, and what does the notation mean? |
| `<leader>cs` | `Rocq Search` | What theorems mention this? |

`:Rocq <anything>` sends an arbitrary query, so vernacular commands with no mapping - `Print Assumptions foo`, `Search (_ + 0 = _)` - go through the same channel. Every `Rocq*` command also answers to a `Coq*` alias.

`<leader>cgd` (`RocqGotoDef`) jumps to a definition and fills the quickfix list with the candidates. `CTRL-]` works too, through `'tagfunc'`.

## Panels and goals

| Key | Command | What it does |
|-----|---------|--------------|
| `<leader>cr` | `RocqRestorePanels` | Re-open the Goal and Info windows after closing them |
| `]g` / `[g` | `RocqGotoGoalNext` / `Prev` | Scroll the Goal panel between goals when a tactic left several |
| `<leader>cgg` | `RocqGotoGoal` | Scroll to the nth goal |
| `<leader>cq` | `RocqStop` | Quit Rocq for this buffer |

## Things worth knowing before they surprise you

**Every key on this page is normal or visual mode only.** Coqtail maps some of its commands in **insert** mode as well, and that half is switched off here (`g:coqtail_noimap`, set in `lua/jwa/plugins/spec/coqtail.lua`). The reason is that `<leader>` is Space: an insert-mode `<Space>cj` makes every space you type the prefix of a mapping, so Vim waits the full `'timeoutlen'` - a whole second - before committing it, and typing a proof stalls on every word boundary. Nothing on this page changes, because stepping a proof from insert mode was never useful.

**`CTRL-C` is bound to `RocqInterrupt`** in Rocq buffers - it sends SIGINT to Rocq, which is what you want when a tactic is spinning, and is not what your fingers expect. To free it: `map <leader>ci <Plug>RocqInterrupt` before Coqtail loads.

**Undo is not free.** `<leader>ck` makes Rocq forget the sentence, which for anything nontrivial means re-checking on the way forward. Rewinding across a long proof and replaying it is genuinely slow; `<leader>cl` to the line you care about is usually cheaper than stepping.

**Project settings come from `_CoqProject`.** Load paths, `-Q` and `-R` mappings, and flags belong in that file at the project root, not in this config. Coqtail reads it; so does `rocq compile`, so the two agree by construction.

**`.rocq` is mapped to the `coq` filetype** outright, in `lua/jwa/lsp/init.lua`, since nothing else claims it. The filetype name stays `coq`: Coqtail, the conceal rules and the panels are all keyed to it, and a second name would leave every one of them silent.

**`.v` is a contested extension.** Verilog, Rocq and V all use it. This config no longer forces it to Verilog - Neovim reads the first 500 lines and decides, which gets both right. If it ever guesses wrong on a real file, `vim.g.filetype_v` overrides it outright.

## Symbols

Pieces of ASCII are drawn as the symbols they stand for, plus every Greek letter name in both cases, written with a backslash ([below](#greek-letters)), so a statement reads closer to how it would be written on paper. It is on by default, and it applies everywhere in the file - inside theorem statements, inside definitions, and inside comments alike - with one exception: **a string**. `Notation "~ A" := (Negation A)` keeps its tilde, because that string is the literal spelling the parser accepts and the line is where a reader goes to learn what to type; drawing it as the symbol would make the declaration claim something it does not. Comments are left concealed on purpose - prose reads better with the symbols, and a comment claims nothing about what parses - with no exceptions. A word that is also ordinary **English** is the trap here: a comment explaining why one thing follows from another came out with a proof sign in the middle of it. The answer is the backslash: `\because` and `\therefore` are the spellings that draw, and the bare words are left alone everywhere. **`exists`** is left alone entirely: it is the tactic that introduces a witness, and `forsome` is the spelling that wants the quantifier. The same trap took `contains`, `All` and `Any`, which were dropped outright.

**[rocq-conceal-preview.v](rocq-conceal-preview.v)** shows every rule at once: open it in Neovim and each topic has a line that is drawn and a line named `..._no` that must read exactly as written. The font samples that need the characters themselves are in [rocq-conceal-fonts.v](rocq-conceal-fonts.v).

| Written | Drawn | Codepoint |
|---------|-------|-----------|
| `List` | script L | U+2112 |
| `List.Plus` | script L with a superscript plus, the non-empty list | U+2112 U+207A |
| `\List` | script L, as `List`; in `\List[A]` the brackets and `A` stay | U+2112 |
| `\List.Plus` | as `List.Plus` | U+2112 U+207A |
| `Setoid.Decidable` | double-struck S with a superscript d, `\mathbb{S}^{\mathrm{d}}`; `Setoid` alone stays as written | U+1D54A U+1D48 |
| `Type` | script U - the universe | U+1D4B0 |
| `Prop` | script U, subscript p | U+1D4B0 U+209A |
| `\Universe` | script U, as `Type` | U+1D4B0 |
| `\Proposition` `\Prop` | script U, subscript p, as `Prop` | U+1D4B0 U+209A |
| `\SProp` | script U, subscript p, superscript s for strict propositions | U+1D4B0 U+209A U+02E2 |
| `Empty` | double-struck zero | U+1D7D8 |
| `Unit` | double-struck one | U+1D7D9 |
| `\pi_1` | pi with a subscript one | U+03C0 U+2081 |
| `\pi_2` | pi with a subscript two | U+03C0 U+2082 |
| `\iota_1` | iota with a subscript one | U+03B9 U+2081 |
| `iota_2` | iota with a subscript two | U+03B9 U+2082 |
| `forall` | the universal quantifier | U+2200 |
| `forsome` | the existential quantifier | U+2203 |
| `fun` | lower-case lambda | U+03BB |
| `\/` | logical OR | U+2228 |
| `/\` | logical AND | U+2227 |
| `_\/_` | exclusive OR | U+22BB |
| `~` | the not sign | U+00AC |
| `<>` | not equal to | U+2260 |
| `[[` | square image of | U+228F |
| `]]` | square original of | U+2290 |
| `[=` | square image of or equal to | U+2291 |
| `=]` | square original of or equal to | U+2292 |
| `(=` | subset of or equal to | U+2286 |
| `=)` | superset of or equal to | U+2287 |
| `~=` | almost equal to | U+2248 |
| `~==` | approximately equal to | U+2245 |
| `==` | identical to | U+2261 |
| `=/=` | not identical to | U+2262 |
| `-/-` | slash bar | U+233F |
| `\|-` | right tack - entails | U+22A2 |
| `\|=` | double turnstile - models | U+22A8 |
| `\|\|-` | forces | U+22A9 |
| `<\|` | white left-pointing triangle | U+25C1 |
| `\|>` | white right-pointing triangle | U+25B7 |
| `\union` | union | U+222A |
| `\intersection` | intersection | U+2229 |
| `\difference` | set minus | U+2216 |
| `\cup` `\cap` | union, intersection, as `\union` and `\intersection` | U+222A U+2229 |
| `\sqcup` `\sqcap` | square cup and cap | U+2294 U+2293 |
| `\product` | multiplication sign | U+00D7 |
| `\coproduct` | plus sign | U+002B |
| `\Product` | product sign | U+220F |
| `\Coproduct` | coproduct sign | U+2210 |
| `\conj` | logical AND | U+2227 |
| `\disj` | logical OR | U+2228 |
| `\Conjunction` | n-ary logical AND | U+22C0 |
| `\Disjunction` | n-ary logical OR | U+22C1 |
| `\Sejunction` `\sej` `\veebar` | exclusive OR, as `_\/_` | U+22BB |
| `\Negation` `\neg` | the not sign, as `~` | U+00AC |
| `\not` `\and` `\or` `\xor` | the boolean gates, as their propositional signs | U+00AC U+2227 U+2228 U+22BB |
| `\xnor` | identical to: XNOR is equality on booleans | U+2261 |
| `\nand` `\nor` | NAND and NOR, the barred wedge and vee | U+22BC U+22BD |
| `\cond` | rightwards arrow | U+2192 |
| `\iff` | left-right arrow | U+2194 |
| `\Biconditional` | left-right arrow, as `\iff` | U+2194 |
| `\Conditional` | rightwards arrow, as `\cond` | U+2192 |
| `\Abjunction` | rightwards arrow with stroke, "does not imply" | U+219B |
| `\implies` `\nimplies` | the boolean implications, two cells, as `\Conditional` and `\Abjunction` | U+2192 U+219B |
| `\leftarrow` `\rightarrow` `\leftrightarrow` | arrows, two cells | U+2190 U+2192 U+2194 |
| `\Leftarrow` `\Rightarrow` `\Leftrightarrow` | double arrows, two cells | U+21D0 U+21D2 U+21D4 |
| `\hookleftarrow` `\hookrightarrow` | hooked arrows, two cells | U+21A9 U+21AA |
| `\leftharpoonup` `\leftharpoondown` `\rightharpoonup` `\rightharpoondown` | harpoons, two cells | U+21BC U+21BD U+21C0 U+21C1 |
| `\rightleftharpoons` `\leftrightharpoons` | paired harpoons, two cells | U+21CC U+21CB |
| `\leadsto` `\rightsquigarrow` `\leftrightsquigarrow` | wave and squiggle arrows, two cells | U+2933 U+21DD U+21AD |
| `\nearrow` `\searrow` `\swarrow` `\nwarrow` | diagonal arrows, two cells | U+2197 U+2198 U+2199 U+2196 |
| `\dashrightarrow` `\dashleftarrow` | dashed arrows, two cells | U+21E2 U+21E0 |
| `\leftrightarrows` `\rightleftarrows` `\leftleftarrows` `\rightrightarrows` | paired arrows, two cells | U+21C6 U+21C4 U+21C7 U+21C9 |
| `\upuparrows` `\downdownarrows` | paired vertical arrows, two cells | U+21C8 U+21CA |
| `\leftarrowtail` `\rightarrowtail` | arrows with tail, two cells | U+21A2 U+21A3 |
| `\twoheadleftarrow` `\twoheadrightarrow` | two-headed arrows, two cells | U+219E U+21A0 |
| `\Lleftarrow` `\Rrightarrow` | triple arrows, two cells | U+21DA U+21DB |
| `\looparrowleft` `\looparrowright` | arrows with loop, two cells | U+21AB U+21AC |
| `\curvearrowleft` `\curvearrowright` | semicircle arrows, two cells | U+21B6 U+21B7 |
| `\nleftarrow` `\nrightarrow` `\nleftrightarrow` | struck-out arrows, two cells | U+219A U+219B U+21AE |
| `\nLeftarrow` `\nRightarrow` `\nLeftrightarrow` | struck-out double arrows, two cells | U+21CD U+21CF U+21CE |
| `\circlearrowleft` `\circlearrowright` | circle arrows | U+21BA U+21BB |
| `\Lsh` `\Rsh` | up arrows with tip | U+21B0 U+21B1 |
| `\upharpoonleft` `\upharpoonright` `\downharpoonleft` `\downharpoonright` | vertical harpoons | U+21BF U+21BE U+21C3 U+21C2 |
| `1010%nat_fast` | `0b1010` - any binary literal in that scope | ASCII |
| `\in` | element of | U+2208 |
| `\ni` | contains as member | U+220B |
| `\notin` | not an element of | U+2209 |
| `\notni` | does not contain as member | U+220C |
| `\mapsto` | long maps to | U+27FC |
| `\wr` | wreath product | U+2240 |
| `\uparrow` | upwards arrow | U+2191 |
| `\Uparrow` | upwards double arrow | U+21D1 |
| `\downarrow` | downwards arrow | U+2193 |
| `\Downarrow` | downwards double arrow | U+21D3 |
| `\updownarrow` | up-down arrow | U+2195 |
| `\Updownarrow` | up-down double arrow | U+21D5 |
| `->` | rightwards arrow, as `\cond` | U+2192 |
| `<->` | left-right arrow, as `\iff` | U+2194 |
| `\|->` | long maps to, as `\mapsto` | U+27FC |
| `<-` | leftwards arrow | U+2190 |
| `<-\|` | long maps from | U+27FB |
| `=>` | rightwards double arrow | U+21D2 |
| `<=>` | left-right double arrow | U+21D4 |
| `-/>` | rightwards arrow with stroke, as `\Abjunction` | U+219B |
| `\precedes` | precedes | U+227A |
| `\succeeds` | succeeds | U+227B |
| `\precedes_or_equal_to` | precedes or equal to | U+2AAF |
| `\succeeds_or_equal_to` | succeeds or equal to | U+2AB0 |
| `\less_than` `\less_than_or_equal_to` | less than, and or equal to | U+003C U+2264 |
| `\greater_than` `\greater_than_or_equal_to` | greater than, and or equal to | U+003E U+2265 |
| `\ll` `\gg` | much less than, much greater than | U+226A U+226B |
| `\parallel` | parallel to | U+2225 |
| `\bowtie` `\Join` | bowtie, join (its own codepoint, so the two differ) | U+22C8 U+2A1D |
| `\ltimes` `\rtimes` | left and right semidirect product | U+22C9 U+22CA |
| `\smile` `\frown` | smile, frown | U+2323 U+2322 |
| `\subset` | subset of | U+2282 |
| `\supset` | superset of | U+2283 |
| `\subseteq` | subset of or equal to | U+2286 |
| `\supseteq` | superset of or equal to | U+2287 |
| `\sqsubset` | square image of | U+228F |
| `\sqsupset` | square original of | U+2290 |
| `\sqsubseteq` | square image of or equal to | U+2291 |
| `\sqsupseteq` | square original of or equal to | U+2292 |
| `\lhd` `\rhd` | normal subgroup of, contains as normal subgroup | U+22B2 U+22B3 |
| `\unlhd` `\unrhd` | the same, or equal to | U+22B4 U+22B5 |
| `\sqrt` | the radical | U+221A |
| `\cbrt` | the cube radical | U+221B |
| `\bra` | left angle bracket | U+27E8 |
| `\ket` | right angle bracket | U+27E9 |
| `\because` | because | U+2235 |
| `\therefore` | therefore | U+2234 |
| `Verum` | verum / top | U+22A4 |
| `Falsum` | falsum / bottom | U+22A5 |
| `\Alef` | alef | U+2135 |
| `\Bet` | bet | U+2136 |
| `\Gimel` | gimel | U+2137 |
| `\Dalet` | dalet | U+2138 |

**Eleven spellings are drawn only with whitespace on both sides**, the way an infix relation is written: the six bracket spellings `[[`, `]]`, `[=`, `=]`, `(=` and `=)`, the turnstiles `|-` and `|=`, the triangles `<|` and `|>`, and `==`. So `A [[ B`, `G |- A` and `a == b` are drawn, while `A[[B`, `G|-A` and `a==b` are left as written. One condition keeps all of them out of the places where the same characters mean something else, because there a character always touches its neighbour: a nested list or intro pattern `[[x y] z]`, the `]]` that closes `f [g [x]]`, `(=)`, `[=]`, `(<=)`, `[==]`, `<||`, `||>`, `|->`, `===`, `==>` and a match branch's `|` beside its pattern. Where a drawing still goes wrong, a space in the source settles it: `\List[ \List[ A ] ]`.

`\sqrt` and `\cbrt` are backslash words (below); the bare `sqrt` and `cbrt` are ordinary identifiers, the library's own `Nat.sqrt` and `Z.sqrt` among them, and are left as written. They are drawn as the **radical alone**, with the argument beside it rather than under it. Nothing here can draw the bar that would run over the argument in print: a conceal replaces the characters of the word itself and reaches no further, and the argument is ordinary text of unknown length.

`\because` and `\therefore` are backslash words like the others (below). The bare English words are not rows, so prose keeps them as written without needing a carve-out.

`\bra` and `\ket` draw the angle brackets of Dirac notation - since the [structures](#algebraic-structures) moved to round brackets, they are the only rows that still do. They are backslash words (below), and the end guard those carry keeps `\bracket` whole.

The **equivalences** nest inside each other and inside the negation, so `~`, `~=`, `~==` and `==` only work as a set. `~` refuses a following equals, which keeps it out of the others, and a following dot, so `~.` - a spelling of its own - stays as written rather than becoming a not sign with a stray dot; `~=` refuses a second equals, which keeps it out of `~==`; and `==` needs whitespace on both sides (above), which keeps it out of the spellings a reader would otherwise meet half-drawn: `~==`, `===`, `==>` and `<==`. None of those is in the table, and uniform ASCII beats one symbol with a leftover character stuck to it. A tilde that is *not* part of an equivalence is still the negation, so `~=~` draws as two symbols side by side.

`=/=` is the **negation of `==`** and is guarded against it: it refuses an equals directly before or after, so the two rows can never start inside each other.

`[=` carries **one guard more**, for the one place where both its sides are spaces and it is still not a relation: Rocq's injection intro pattern, as in `intros [= H1 H2]`. There a bracket closes what this one opened, so the rule refuses a `]` that arrives before any other bracket on the line - `xs [= [a; b]` is drawn, `intros [= H]` is not. The price is a relation written inside a one-line list, `[ a [= b ]`, which stays ASCII - the wrong guess in the harmless direction.

`[[` and `]]` are the strict forms of `[=` and `=]`, and `(=` and `=)` the round-bracket inclusions; all of them rely on the whitespace condition alone.

> [!NOTE]
> A **section** is spelled with the same characters, where a development declares one: `(= x)` for "equal to `x`" and `(x =)` the other way round. The whitespace condition does not tell it apart - in `f (= x)` the bracket has a space before it and the equals one after - so both are still drawn as a relation sign beside an unmatched bracket.

The **backslash words** are operators spelled as words: the set operations `\union`, `\intersection` and `\difference` (and LaTeX's `\cup`, `\cap`, `\sqcup`, `\sqcap`), the normal-subgroup relations `\lhd`, `\rhd`, `\unlhd`, `\unrhd` (the relation signs U+22B2-U+22B5, not the triangles `<|` and `|>` draw), the membership relations `\in`, `\ni`, `\notin` and `\notni`, the order relations `\precedes`, `\succeeds`, `\precedes_or_equal_to` and `\succeeds_or_equal_to`, the comparisons `\less_than`, `\less_than_or_equal_to`, `\greater_than` and `\greater_than_or_equal_to`, `\ll` and `\gg`, `\parallel`, `\bowtie`, `\Join`, `\ltimes`, `\rtimes`, `\smile`, `\frown`, the inclusions `\subset`, `\supset`, `\subseteq` and `\supseteq` with their square forms `\sqsubset`, `\sqsupset`, `\sqsubseteq` and `\sqsupseteq`, `\product` and `\coproduct`, the junctions `\conj` and `\disj`, the exclusive or `\Sejunction`, `\sej` and `\veebar`, the negation `\Negation` and `\neg`, the boolean gates `\not`, `\and`, `\or`, `\xor`, `\xnor`, `\nand` and `\nor`, the conditionals `\cond` and `\iff` and the boolean implications `\implies` and `\nimplies`, the Dirac brackets `\bra` and `\ket`, the radicals `\sqrt` and `\cbrt`, `\because` and `\therefore`, `\mapsto`, the wreath product `\wr`, and the vertical arrows `\uparrow`, `\downarrow`, `\updownarrow` and their double forms `\Uparrow`, `\Downarrow`, `\Updownarrow`. The vertical arrows are narrow and take one cell each, unlike the horizontal ones. Each is drawn only where the word **ends**: `A \union B` is, while a longer name that merely begins the same way, such as `\unions` or `\union_all`, is left whole rather than coming out as a symbol with letters stuck to it. For `\in` that boundary is not optional - `\intersection` begins with the same three characters, and without it the two rules would claim one column. The backslash in front is the only leading guard they need. The difference is drawn as the set-minus sign, U+2216, which is shaped like a backslash and is not one.

`\product` and `\coproduct` are drawn as the **plain** multiplication sign and the plain plus: between two operands the ordinary signs are what a product and a sum are written with. `\Product` and `\Coproduct`, capitalised, are separate names and are the ones drawn as the big product and coproduct signs; matching is case-sensitive, which is what keeps each apart from its lower-case neighbour.

**LaTeX's miscellaneous symbols and binary operators** are drawn under their LaTeX names, as backslash words with the same guards. `\emptyset` and `\varnothing` are two drawings of the empty set in LaTeX and one codepoint in Unicode, so both show `U+2205`; `\surd` is the radical `\sqrt` draws. `\iiiint` is left out: its glyph is wider than a cell. The ones that are ordinary text characters - eth, the dotless i and j, h with stroke, the low ellipsis, the prime, the bullet, the multiplication and division signs and plus-minus - come from the terminal font like any other text and are not routed.

| Write | Drawn as | Codepoint |
|:---|:---|:---|
| `\infty`, `\inf` | infinity | U+221E |
| `\pinf` | plus sign followed by infinity | U+002B U+221E |
| `\ninf` | minus sign followed by infinity | U+2212 U+221E |
| `\nabla` | nabla | U+2207 |
| `\partial` | partial differential | U+2202 |
| `\eth` | eth | U+00F0 |
| `\clubsuit` `\diamondsuit` `\heartsuit` `\spadesuit` | card suits | U+2663 U+2662 U+2661 U+2660 |
| `\cdots` `\vdots` `\ldots` `\ddots` | ellipses: midline, vertical, low, diagonal | U+22EF U+22EE U+2026 U+22F1 |
| `\Im` `\Re` | black-letter I and R | U+2111 U+211C |
| `\forall` `\exists` `\forsome` `\nexists` | quantifiers (`\forsome` as `forsome`) | U+2200 U+2203 U+2203 U+2204 |
| `\top` `\Verum` | verum, as `Verum` | U+22A4 |
| `\bot` `\Falsum` | falsum, as `Falsum` | U+22A5 |
| `\emptyset` `\varnothing` | empty set | U+2205 |
| `\imath` `\jmath` | dotless i and j | U+0131 U+0237 |
| `\ell` | script small l | U+2113 |
| `\iint` `\iiint` | double and triple integral | U+222C U+222D |
| `\sharp` `\flat` `\natural` | music signs | U+266F U+266D U+266E |
| `\Bbbk` | double-struck k | U+1D55C |
| `\bigstar` | black star | U+2605 |
| `\diagup` `\diagdown` | diagonals | U+2571 U+2572 |
| `\Diamond` `\lozenge` `\blacklozenge` | diamond, lozenge, black lozenge | U+25C7 U+25CA U+29EB |
| `\Finv` `\Game` | turned F, turned sans-serif G | U+2132 U+2141 |
| `\hbar` `\hslash` | h-bar, h with stroke | U+210F U+0127 |
| `\mho` | inverted ohm | U+2127 |
| `\prime` `\backprime` | prime, reversed prime | U+2032 U+2035 |
| `\square` `\Box` `\blacksquare` | white square (twice) and black square | U+25A1 U+25A1 U+25A0 |
| `\surd` | the radical | U+221A |
| `\wp` | Weierstrass p | U+2118 |
| `\angle` `\measuredangle` `\sphericalangle` | angles | U+2220 U+2221 U+2222 |
| `\complement` | complement | U+2201 |
| `\triangle` `\vartriangle` `\triangledown` | white triangles: up, small up, small down | U+25B3 U+25B5 U+25BF |
| `\blacktriangle` `\blacktriangledown` | small black triangles | U+25B4 U+25BE |
| `\circledS` | circled S | U+24C8 |
| `\ast` `\star` | asterisk operator, star operator | U+2217 U+22C6 |
| `\cdot` `\circ` `\bullet` | dot, ring and bullet operators | U+22C5 U+2218 U+2219 |
| `\bigcirc` `\diamond` | large circle, diamond operator | U+25EF U+22C4 |
| `\times` `\div` | multiplication and division signs | U+00D7 U+00F7 |
| `\add` `\sub` `\mul` `\modulo` | the arithmetic operations: plus, the minus sign (not the hyphen), dot, percent | U+002B U+2212 U+22C5 U+0025 |
| `\negate` | the minus sign, as `\sub` | U+2212 |
| `\min` `\max` | n-ary meet and join, for the prefix `\min x y z`: on a total order min is the meet | U+2A05 U+2A06 |
| `\cardinality` | lowercase Greek xi, as `\xi`, for the size of a collection | U+03BE |
| `\map` `\ap` `\bind` | functor map, applicative apply and monadic bind as one circled family: apply inside the structure, apply a structure of functions, compose inside the structure | U+2299 U+229B U+229A |
| `\pure` | lowercase Greek eta, as `\eta` | U+03B7 |
| `\pow` `\increment` `\decrement` | the doubled ASCII operators `**`, `++`, `--`; on screen they read the same as a `**` or `++` written in the source | U+002A U+002B U+002D, twice each |
| `\pm` `\mp` | plus-minus, minus-plus | U+00B1 U+2213 |
| `\sum` `\prod` `\coprod` | n-ary sum, product, coproduct (the last two as `\Product`, `\Coproduct`) | U+2211 U+220F U+2210 |
| `\int` `\oint` | integral, contour integral | U+222B U+222E |
| `\bigcap` `\bigcup` `\biguplus` `\bigsqcup` | n-ary intersection, union, multiset union, square union | U+22C2 U+22C3 U+2A04 U+2A06 |
| `\bigoplus` `\bigotimes` `\bigodot` | n-ary circled plus, times, dot | U+2A01 U+2A02 U+2A00 |
| `\bigvee` `\bigwedge` | n-ary or, and (as `\Disjunction`, `\Conjunction`) | U+22C1 U+22C0 |

The **junctions** follow the same pattern. `\conj` and `\disj` are drawn with the binary signs `/\` and `\/` already use, so both spellings of a conjunction look alike. `\Conjunction` and `\Disjunction` are drawn with the **n-ary** signs, U+22C0 and U+22C1.

The **arrows** - `\cond` and `\Conditional` the rightwards arrow U+2192, `\Abjunction` the struck-out one U+219B, `\iff` and `\Biconditional` the left-right arrow U+2194, `\mapsto` the long maps-to U+27FC - are each drawn across **two cells**. The arrow font draws a horizontal arrow about two columns wide: in one cell the terminal shrinks it until it no longer reads, and given the space written after the word it runs into the next operand. So the arrow covers all of the word but its last letter, and that letter is drawn as a space, which gives the arrow a second cell of its own and leaves the source's space as a gap. The words are listed whole in one table, `lua/jwa/rocq_conceal/arrows.lua`, and a small function makes the two pieces; the pieces carry the word's own boundaries, so `\iff` never claims part of a `\if`, nor the other way round. The ASCII spellings draw the same glyphs the same way: `->` as `\cond`, `<->` as `\iff`, `|->` as `\mapsto`; `<-` is the leftwards arrow, so `rewrite <- H` shows a leftwards arrow on screen, and `<-|` the long maps-from sign, the mirror of `|->`; `=>` and `<=>` are the double arrows, `=>` being the one in a `match` branch and in `fun x => ...`. The arrow takes exactly two cells whatever the spelling: its first character is the arrow, its second a space, and a third character, as in `<->`, is hidden outright, so every arrow lines up with `->`. Each carries guards so it is never drawn half: `->` stays out of `<->`, `|->`, `-->` and `->>`, `<->` out of `<-->`, and `|->` refuses a preceding bar, so `||->` stays ASCII. `<-`, `<->` and `<-|` start on the same `<`, so `<-` refuses a following `>`, `|` or `-`. `=>` refuses a preceding `=`, `<` or `>` and a following `>`, keeping it out of `==>`, `<=>`, `>=>` and `=>>`; `<=>` refuses a `<` before and a `>` after. These rows are written in plain text - `operator("->", 0x2192, { not_preceded_by = "-<|=", not_followed_by = ">" })` - and helper functions build the patterns.

> [!NOTE]
> A concealed `a \coproduct b` looks exactly like an `a + b` the source really wrote. The cursor line in insert mode, or `:RocqUnconceal`, shows which it is.

A **binary literal in the fast-nat scope**, `1010%nat_fast`, is drawn as `0b1010`. A conceal replaces characters where they stand and cannot insert any, so the prefix cannot be put in front of the digits; the whole literal is **shifted two places** instead. The first character is drawn as `0`, the second as `b`, and every character after that - each later digit, the `%`, and `nat_fast` as one piece - as the digit two places to its left. A one-digit literal works the same way: `1%nat_fast` is `0b1`.

> [!NOTE]
> Only literals of the digits 0 and 1 are drawn. `(a + b)%nat_fast` has no digits to shift and reads as written, and so do `12%nat_fast` and `%nat_fast_decimal`. The drawn literal takes the ink rather than the number colour, because every concealed glyph is painted with one group. The rules look back at most 256 characters for the start of a literal, far more than any written so far.

The **inclusions** are LaTeX's names drawn as LaTeX's glyphs. Six of the eight share their glyph with a bracket spelling - `(=`, `=)`, `[[`, `]]`, `[=` and `=]` - and both spellings are kept: the bracket forms are short to type, the backslash forms say what they mean. They cannot draw half of each other: every row ends on a word boundary, so `\subset` stops short of `\subseteq`, and `\subset` needs a backslash directly in front of it, which inside `\sqsubset` it does not have.

The **membership relations** are infix, `x \in s`, so each symbol is drawn where it conventionally stands. Each negation is a row of its own, `\notin` and `\notni`, rather than a rule about a `not` prefix; the four cannot draw half of each other, because `\in` needs a backslash directly in front of it and inside `\notin` there is none. The spelling has to match whatever the Rocq source actually calls the relation - concealing draws the text, it does not rename it.

**`All` and `Any` are gone** as of 2026-09-20. They took the n-ary operators U+22C0 and U+22C1 - the doubled U+2A07 and U+2A08 first, dropped on width - and they went out because both are ordinary **English words**, the rules apply inside comments, and a sentence opening "All three cases" came out with a fold sign in front of it. Two pieces of machinery went with them: a guard refusing a preceding `Printing`, for the `Unset Printing All.` debugging command that Coqtail leaves unprotected, and kitty's `narrow_symbols` entry, which held the two widest glyphs on the routed line to a single cell.

**The bracket halves are deliberately absent.** `{|`, `|}`, `[|`, `|]`, `(|` and `|)` were drawn as white brackets for part of 2026-09-17 and taken back out. A record literal is punctuation the eye skips over; replacing both of its halves shifted every field one column and left the line saying no more than before.

**These ASCII arrows are drawn**: `->`, `<->`, `|->`, `<-`, `<-|`, `=>`, `<=>` and `-/>` (above). `-->` and `<--` are not, and neither are `<=` - which in Rocq is less-than-or-equal, not an arrow - `>=` and `:=`. `-/-` is the near miss worth naming: it shares its first two characters with `-/>`, but it is a slash bar rather than an arrow and the two differ in the third character, so each has its own row. `fun` is drawn here as it is in OCaml, see [ocaml](ocaml.md), and `:=` is the interesting absence - it is explained at the end of this section.

**Where two rules overlap, the longer one wins**, which matters twice in the table as it now stands: `||-` is one forces sign rather than a bar followed by a right tack, and `_\/_` is one exclusive-or rather than an underscore, a disjunction and another underscore. That falls out of the scan running left to right - it reaches the first character of the longer rule, matches the longest thing available there and consumes all of it - but `|-` (which needs whitespace before it) and `\/` (a lookbehind) each also refuse the character that precedes them in the longer form, so the outcome depends on neither the order of the table nor on anything a later rule might do.

That distinction is worth keeping in mind before adding anything, because the scan only settles overlaps where the longer rule starts an **earlier column**. Where two rules would start at the **same** column, Vim takes the one *defined last* instead, which would make the result depend on where the next row happens to be inserted. Any rule that can be a prefix of another needs an explicit guard rather than a position in the list.

The turnstiles carry guards for a reason of their own - **half a substitution reads worse than none**. `|-` needs whitespace on both sides, which leaves `|->` to the maps-to arrow rather than drawing a right tack and a stray `>`; `||-` refuses a following `>` itself, so `||->` stays entirely ASCII. Carets are not drawn at all: `^^` was the circled plus until 2026-12-09.

Ordinary uses of the same characters are untouched, because every rule needs its characters **adjacent**: `| Z` in a `match` branch, `x || y`, `a <= b`, `a >= b`, `a -> b` and the `-` `+` `*` bullets that open a proof step are all left as written.

The four cardinals are written with a backslash, `\Alef` to `\Dalet`, like the Greek letters; the bare words stay as written. They use U+2135 to U+2138, the **Hebrew letterlike symbols** from the Letterlike Symbols block, and not the Hebrew letters themselves at U+05D0 onwards. The two sets look nearly identical and are not interchangeable here. The letterlike symbols are bidi class `L`; the Hebrew letters are class `R`, and a right-to-left character dropped into a line of left-to-right code makes the surrounding text reorder itself on screen. The symbol fonts carry all four letterlike symbols and not the Hebrew letters, so the Hebrew spellings would fall out of the symbol routing and land in whatever Hebrew-capable font fontconfig reached for. That block holds exactly four - alef, bet, gimel, dalet - so there is no fifth to add: U+2139 is the information source sign, not samekh.

**`:=` cannot be done, and the reason is structural rather than a matter of effort.** It was added and removed on the same day. The `:=` that opens a definition body is not an ordinary token: it is the *start match of a region*, and Coqtail reaches that region through `nextgroup` rather than by letting it compete. A `nextgroup` target is forced, so a rule of ours is never offered the column at all - the same mechanism the number sets above exploit deliberately, here working against us. Coqtail has many such regions, opening the bodies of `Definition`, `Instance`, `Fixpoint`, `Ltac`, `Notation`, `Module`, `Obligation`, `Coercion` and `Inductive`. A `:=` in ordinary term position *did* conceal, which is the worst of both outcomes: the common occurrence would have stayed ASCII while the rare one became a symbol. Getting it properly would mean redefining all those regions in `lua/jwa/rocq_conceal/coqtail.lua`, which is forking Coqtail's syntax file in all but name.

### Fonts

A substitution is only as good as the font behind it. Where the terminal font lacks a codepoint the terminal silently falls back to some other installed font, and the glyph arrives at the wrong weight and size - the usual symptom is a symbol that looks shrunken next to the letters around it.

`fc-list ":charset=<hex>" family` answers whether a font has one, so a candidate can be checked before it goes in the table rather than after it looks wrong on screen. Nerd Font *Symbols* never helps here - it covers the icon Private Use Area, not the mathematical blocks.

Measuring the installed fonts against this table is what set two of its entries. The **n-ary** operators U+22C0 and U+22C1 were the first choice for `/\` and `\/`, and almost nothing carries them - of every monospaced family on this machine, only Iosevka and FreeMono did. The **binary** connectives U+2227 and U+2228 are what Rocq's operators actually mean, and they are additionally present in DejaVu Sans Mono, JetBrains Mono, Fira Code and Noto Sans Mono, so the swap cost nothing and widened the field considerably.

The terminal's own default font need not carry any of them, because the routing happens outside it, in two places that hold the same list and have to be changed together: kitty's `symbol_map` in `~/.config/kitty/modules/fonts.conf`, and `~/.config/fontconfig/conf.d/75-math-symbol-fallback.conf` for Ptyxis and Alacritty, which have no `symbol_map` of their own.

Kitty sends the whole list, symbols and super- and subscripts alike, to **JuliaMono**, v0.63.2 or later, at its own size: each glyph sits inside its cell with room on both sides, so a symbol never touches its neighbour - a script L before a bracket, `\List[A]`, keeps a visible gap. A local copy drawn 1.25x larger was tried, and put the symbols at the height of the text at the cost of that gap. Of every monospaced family installed it is the only one that carries all of them - Iosevka and Adwaita Mono lack the script L and U, Noto Sans Mono seventeen of them, DejaVu Sans Mono thirty-five - and being monospaced, every glyph sits inside its own cell, so each symbol takes exactly the one cell its conceal gives it. The scripts line covers every super- and subscript Unicode has, not only the zero, one, two, plus, minus and p drawn here, so a script typed in the source matches a concealed one.

The **arrows** are the exception: whole arrow blocks go to **Iosevka Nerd Font Mono**, whose horizontal arrows are long and clear where JuliaMono's maps-to and long arrows are a thin line with a small head. Iosevka draws a horizontal arrow two columns wide, so kitty holds the arrows to **two cells** with `narrow_symbols`, and the syntax file gives each concealed arrow its second cell (see the conditionals above).

**STIX Two Math** is the alternative, for its typeset look, and the fontconfig file still uses it for the symbols. It is proportional: its arrows and n-ary operators are wider than a cell, so kitty either shrinks them into one or draws them across the following spaces and into the next operand, and readable arrows then take `narrow_symbols` entries and a two-cell piece in the syntax file. It also lacks most of the script letters.

Size is a separate question from coverage, and worth measuring rather than eyeballing: at the same point size, different families draw the same symbol at noticeably different heights relative to their own capitals. Rendering each candidate's glyph and comparing its ink height against the terminal font's `A` is enough to rank them.

The two constants are drawn under **one spelling each**, `Verum` and `Falsum`, plus their backslash names `\top`, `\Verum`, `\bot` and `\Falsum` (in the table of LaTeX's miscellaneous symbols above). The standard library's `True` and `False` are *not* drawn, so a development that uses them shows the words.

Both are matched **case-sensitively**: `verum`, `VERUM`, `falsum` and `FALSUM` are not drawn, and neither is an identifier that merely contains one of the words - `Verum_intro`, `Falsums` and `Verums` are each one word to Vim and are left alone.

They are also left alone inside a **qualified name**: `a.Verum.b` and `Nat.Falsum` stay as written, because a component of a dotted path is a reference to something in a module rather than the constant itself. A sentence-ending dot is a different thing and still works - `Lemma l : Verum.` is drawn with the symbol. The two cases are told apart by what follows the dot, since Rocq itself does the same: a `.` before whitespace or end of line ends a sentence, a `.` before an identifier character separates a qualifier. The type and number-set names are the one **exception** and are drawn even with a qualifier after them, for the reason given [below](#number-sets).

A **module or section name** is drawn like any other occurrence: `Module Nat.` and its closing `End Nat.` both show the symbol, as do `Section Integer.`, `Import List.`, `Export Nat.` and `Require Import Real.`, reading as the type's own module. The one exception is the command word in `Module Type T.`, where `Type` belongs to the command rather than naming the sort, and it is refused after `Module`.

Reaching the name took a correction to Coqtail rather than a rule. Coqtail wraps a module or section in a single region and puts `Module <name>` and the matching `End <name>.` in its `matchgroup`, which no rule an `after/syntax` file defines can reach - the same wall that keeps `:=` off the table. Worse, that only held while the parser knew the region was open: Coqtail sets `syn sync minlines=50`, so in a module longer than fifty lines the state is lost whenever the screen is reached by a **jump** rather than by scrolling down, and the `End` line drew the symbol or not depending on how the cursor had arrived. The three regions are redefined in `lua/jwa/rocq_conceal/coqtail.lua` with the name moved out of the match - still required, still captured for `End` to check against - so it is ordinary text in every parse state and draws the same either way. Names without a symbol keep their command colour through a match of their own.

### Number sets

Type and number-set names are drawn as a letter of their own, with superscripts and subscripts where the name carries them, and the algebraic structures as bracketed ones ([below](#algebraic-structures)). `List` is listed in the main table above; the number sets are:

| Written | Drawn | | Written | Drawn |
|---------|-------|-|---------|-------|
| `Nat` | double-struck N | | `Rational` | double-struck Q |
| `NatWithZero` | N with subscript zero | | `PosRational` | Q with superscript plus |
| `Nat0` | N with subscript zero, as `NatWithZero` | | `NegRational` | Q with superscript minus |
| `Integer` | double-struck Z | | `Real` | double-struck R |
| `PosInteger` | Z with superscript plus | | `PosReal` | R with superscript plus |
| `NegInteger` | Z with superscript minus | | `NegReal` | R with superscript minus |
| `NonNegInteger` | Z, superscript plus, subscript zero | | `Complex` | double-struck C |

`List` is a **type constructor** rather than a type, and only the constructor is drawn: `List Nat` reads as the script L followed by `Nat`'s own symbol, with the argument left standing beside it as written. Drawing the parameter inside brackets was tried on 2026-09-17 and dropped - a literal `A` there is not the real argument, and following the real one is not reachable, since the closing bracket would need a source character *after* the argument to hang on and the word offers only its own four.

These names, and the structures below, are the **one group drawn with a qualifier after them**: `Nat.add` and `NatWithZero.add` are drawn, where `\alpha.b` and `Verum.b` are not. The reason is that Rocq's convention puts the operations on a type in a module of the same name - `Module Nat.` holds `Nat.add` - so the word before the dot *is* the type, and hiding it there would hide the type in exactly the position where a proof mentions it most. `alpha.b` has the same shape and not the same meaning: there `alpha` names a module that merely happens to be spelled like a letter.

A leading dot is still refused for all of them, so the right-hand side of a path is left alone - `M.Nat` and `Core.Deduction.Verum` stay as written.

### Algebraic structures

Some names are drawn as the structure they stand for - carrier, operation and unit in **round brackets**, with a space after each comma - rather than as a single symbol. Those that name a property go on to state it, after a models sign with a space on either side.

In the table **B** and **N** stand for the double-struck letters, **N0** for N with a subscript zero, **T** and **F** for top and bottom, **(+)** for the circled plus, **.** for the dot operator, **\|=** for the models sign, **<=** for the less-than-or-equal sign, and **prec** and **preceq** for the precedes and precedes-or-equal signs. The real glyphs are not written here because this page is kept to ASCII.

| Written | Drawn |
|---------|-------|
| `Bool_and_monoid` | `(B, &&, T)` |
| `Bool_or_monoid` | `(B, \|\|, F)` |
| `Bool_xor_monoid` | `(B, (+), F)` |
| `NatWithZero_add_monoid` | `(N0, +, 0)` |
| `Nat_add_semigroup` | `(N, +)` |
| `Nat_mul_monoid` | `(N, ., 1)` |
| `Nat_max_monoid` | `(N, max, 1)` |
| `Nat_min_semigroup` | `(N, min)` |
| `Nat_lt_strict_partial_order` | `(N, <) \|= prec` |
| `Nat_lt_strict_total_order` | `(N, <) \|= <` |
| `Nat_le_total_order` | `(N, <=) \|= preceq` |
| `Nat_add_cancellative` | `(N, +) \|= Canc` |
| `Nat_mul_cancellative` | `(N, .) \|= Canc` |
| `Nat_add_commutative` | `(N, +) \|= Comm` |
| `Nat_mul_commutative` | `(N, .) \|= Comm` |
| `Nat_min_commutative` | `(N, min) \|= Comm` |
| `Nat_max_commutative` | `(N, max) \|= Comm` |

These are the same chunking as the number sets, pushed as far as it goes: every glyph is a piece of its own and needs a source character to hang on, so the one hard limit is that a drawing can never be longer than its identifier. A semigroup carries no unit, so it is a pair rather than a triple.

**Every character of the drawing is a replacement character of its own, spaces included.** A replacement character is one character, but it may be *any* character, not only a symbol. A plain space survives as the value of `cchar=` at the very end of the command, which was checked rather than assumed, since whitespace ends every other argument on that line.

Brackets, commas, spaces, `&&`, `||`, `+`, the digits and the letters of `Canc` and `Comm` are ASCII and so come from the terminal font like any other text; the double-struck letters, the two constants, the circled plus, the models sign and the dot operator are routed to the symbol font. Multiplication is the **dot operator** U+22C5 rather than the cross U+00D7, and unlike `+` the terminal font does not carry it, so it is routed. The **order** rows name their property with a symbol rather than an abbreviation, and the symbol says which kind of order it is: precedes for a strict partial order, `<` itself for a strict total one, precedes-or-equal for a total one on the less-than-or-equal sign. The terminal font lacks both precedes signs; it does carry less-than-or-equal, which is routed all the same so that one row is not drawn in two fonts. `min` and `max` stay as the **words**, one letter per piece, rather than becoming the lattice meet and join; a square cap and cup were tried for part of 2026-09-19 and put back. The words make the commutative rows the longest in the table, still within the length of their identifiers. Nothing here can collide with the plain `Nat` or `NatWithZero` rows, because each of those carries a trailing guard that refuses the `_` following it here. **`Bool` itself is not drawn** - the bare type is left as written - so the `Bool` structures are the one place its double-struck B still appears.

The structures were drawn in **angle brackets**, without spaces after the commas, until 2026-09-19. `\bra` and `\ket` are now the only rows that draw angle brackets.

### Codepoints outside the basic plane

Some substitutions have codepoints in the **supplementary plane**: `Type`, `Prop`, `Empty` and `Unit`, and the B inside the `Bool` structures.

For the double-struck B and the script U it is Unicode's history showing through. A scattering of mathematical letters went into the Letterlike Symbols block long before the full alphabets arrived at U+1D400, so each alphabet now has **holes** where its earlier spelling already lived - and whether a given letter sits in the block or in the hole depends on nothing but which side of that split it fell on. Double-struck skips C, H, N, P, Q, R and Z, which is why every number set above is under U+FFFF while the B is not. Script skips B, E, F, H, I, L, M and R, which is why `List` is U+2112 down in Letterlike while the U of `Type` and `Prop` is U+1D4B0 up in the block - two script capitals, forty-seven thousand codepoints apart, for no reason visible in the glyphs.

`Empty` and `Unit` have no such history. The double-struck **digits** at U+1D7D8 are a complete run of ten with no earlier spellings and so no holes, and the type is drawn as its own cardinality: nothing inhabits `Empty`, one thing inhabits `Unit`. They are these rather than a plain ASCII `0` and `1` because those would read as numerals - particularly next to the ASCII `0` that the monoid rows already draw as a unit element.

Vim takes any of them: `cchar` means one character, not one byte.

### Sorts

`Type` is drawn as a script **U**, the universe, and `Prop` as the same U with a subscript **p**. `Set` is deliberately **absent**, though it was drawn with a subscript zero for part of 2026-09-18. `Set` is also the vernacular *command* - `Set Implicit Arguments.` - which Coqtail parses with a region that starts on the word, and a rule here wins that column by definition order and breaks the command. A guard refusing a following capitalised word kept the command whole, but the word is common enough in both roles that it was not worth carrying.

The subscript p is **U+209A**. It is drawn from JuliaMono with every other super- and subscript ([Fonts](#fonts)), so it matches the subscript zero of the number sets.

Several number sets need **more than one glyph**, and `cchar` accepts exactly one. The way round it is to stop thinking of a rule as covering a word: the word is cut into as many adjacent pieces as there are glyphs, and each piece gets its own one-character rule. Vim draws one replacement per concealed region and keeps neighbouring regions from different groups separate, so the pieces arrive side by side. Where the cut falls is arbitrary, because the glyphs appear in the order the *pieces* do rather than in any order the word implies.

The pieces are chained with `contained` and `nextgroup`, which is worth knowing if you ever extend the table, because the two obvious alternatives both fail. `\zs` does nothing here at all: it moves where a match is reported, not where the engine starts trying it, so a second rule still has to begin matching at a column the first rule already consumed, and only the leading glyph ever appears. A look-behind is correct but expensive - any `\@<=` drops Vim onto its backtracking engine and is then attempted at every column whether it can match or not, which measured 13 microseconds a call against 1 for a plain word rule and **doubled the whole buffer's syntax cost**. Bounding the look-behind with `\@N<=` changed nothing, so the cost is the engine choice rather than the scan distance. Chaining with `nextgroup` has neither problem and brought the total back to within seven percent of where it started.

Substring collisions need no special handling, which is worth stating because it looks like they should: `Integer` inside `PosInteger` is not matched, since there is no word boundary after the `s`, and `Nat` inside `NatWithZero` or `Nat0` is not matched, since the trailing guard rejects the `W` and the `0` alike. Both fall out of guards that are there for other reasons.

### Primed names

A name followed only by apostrophes **is** drawn, as the symbol plus the apostrophes: `\beta'` becomes the small letter with a prime after it, `\alpha''` with two, and `Verum'` likewise. The convention that `x'` is "another `x`" survives the substitution, which is the point.

The apostrophes have to end the identifier. `beta'x` is left as written, because a name like that is its own thing rather than a derived `beta`, and reading it as a primed beta would be wrong. Everything else that merely *contains* a name is left alone for the same reason: `beta_conv`, `beta1`, `betax` and `alphabet` are all untouched.

This is why the guard is a lookahead rather than a plain word boundary. `'iskeyword'` in a Rocq buffer is `@,48-57,192-255,_,'` - the apostrophe is a word character - so `beta'` is a *single word* to Vim, and `\>` refused to match after `beta`. The lookahead says "apostrophes are allowed here, anything else that could continue an identifier is not", which a word boundary cannot express.

| Written | Drawn |
|---------|-------|
| `beta` | the letter |
| `beta'`, `beta''` | the letter, then the apostrophes |
| `beta'x` | as written |
| `beta_conv`, `beta1`, `betax` | as written |
| `M.beta`, `M.beta'` | as written |

### Greek letters

All twenty-four letter names are drawn as the letter, in both cases, when written with a **backslash** - `\alpha` becomes the small letter, `\Alpha` the capital, and so on through `\omega` and `\Omega`. The bare words are left as written, so `alpha` stays free as an ordinary identifier. The names, each after a backslash:

```
alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu
nu xi omicron pi rho sigma tau upsilon phi chi psi omega
```

The backslash is their leading guard, and their trailing one is the same as for `Verum` and `Falsum`: `\alpha_conv` and `\alpha.b` stay as written, and the same **primed-name** rule described below applies, so `\alpha'` is the letter with a prime.

The product projections `\pi_1`, `\pi_2` and the sum injections `\iota_1`, `\iota_2` are drawn as their Greek letter with a subscript, and they are listed in the main table rather than here because a second glyph makes them chunked rules rather than generated ones. The `\pi` and `\iota` rows cannot fire inside them: the underscore that follows is an identifier character and the trailing guard refuses it, which is the same way `Nat` steps aside for `Nat_add_semigroup`. That guard is also what leaves `\pi_3`, `\pi_10`, `\pi_1_snd` and `\iota_1x` entirely alone - only the exact names are drawn.

Both carry a **backslash**, like every Greek name. The backslash is part of the name and is concealed with the letters, so `\pi_1` still draws as two glyphs; the bare `pi_1` and `iota_1` are not drawn at all. It is also why those four rows are marked in the table that generates the chunked rules: every other row there must begin at the start of a word, and a word cannot start on a backslash.

The forty-eight rules are **generated** from the name list in `lua/jwa/rocq_conceal/greek.lua` rather than written out, so a codepoint can only be got wrong in one place instead of forty-eight. Both Greek blocks run in the order above, which makes the codepoint the index - with one irregularity worth knowing before editing the list: U+03A2 is unassigned and U+03C2 is *final* sigma, the word-ending form, which is not what a mathematical sigma means. Both blocks therefore shift by one from sigma onward, and because they shift at the same index a single correction covers both.

This is much the largest group here, and it is worth knowing it costs almost nothing. Measured with `:syntime` over sixty full redraws of a proof file a few hundred lines long, every syntax rule in the buffer together came to 15ms per redraw of the *whole file*, with the slowest of the new rules averaging a microsecond per call. A real redraw only covers the visible window. Adding the primed-name lookahead to all the guarded rules moved that total by about eight percent, which is the scale to expect from anything added here.

**Nothing is rewritten.** `conceallevel` is a window option, so the file on disk still says `forall`, and so do the buffer, `grep`, the git diff, and what Rocq reads. Open the same file in two splits with different settings and the text is identical in both - only the drawing differs.

| Command | Effect |
|---------|--------|
| `:RocqUnconceal` | Show the file as written, in this window |
| `:RocqConceal` | Back to symbols |

**The Goal and Info panels draw the same symbols.** Coqtail gives them syntaxes of their own (`coq-goals`, `coq-infos`), so `after/syntax/coq-goals.lua` and `coq-infos.lua` apply the same rules, and `lua/jwa/rocq_panels.lua` sets the window options. Those options are applied when a panel buffer **enters its window**, not when its filetype is set, and the reason is how Coqtail builds a panel: it edits the panel buffer inside the *main* window, sets the filetype there, and only then shows it in a split. Setting window options at filetype time lands them on the main window and leaves the panel at `conceallevel` 0 - which is what the panels showed before this. Both commands above act on the current window only, so toggling in the source window leaves the panels as they are.

You rarely need either, because the line you are working on un-conceals itself. `concealcursor` is set to `n`, which means the cursor line joins the concealing **only in normal mode**: start typing or select a region and that line snaps back to `forall` while everything around it stays symbolic. That matters more than it sounds - a concealed word occupies one cell instead of six, so while it is drawn as a symbol the cursor's real column stops matching where it appears.

The rules live in `lua/jwa/rocq_conceal/`, one module per table of data - `words.lua`, `operators.lua`, `latex.lua`, `greek.lua`, `sets.lua`, `arrows.lua`, `nat_fast.lua` - with `pattern.lua` building the Vim patterns, `emit.lua` turning rows into syntax items and `coqtail.lua` holding the corrections below. `after/syntax/coq.lua` and the two panel files only call `apply()`. The rules are still Vim syntax items, because Neovim has no Lua interface for defining them; the modules write the patterns in Lua long strings, so a backslash is written once. There are **two** kinds of item, and which one a new substitution belongs in is not a style choice - it decides whether the rule works at all:

- **Word-shaped** substitutions (`forall`, `exists`) are declared with `:syn keyword`. They have to be, because Coqtail declares `forall` as a keyword too, and in Vim a keyword outranks a match no matter which was defined last. Only another keyword can override it.
- **Everything else** is declared with `:syn match`. That covers the operators, which are not words at all, and also `Verum` and `Falsum`, which are words but need a **guard** a keyword cannot carry: unlike the reserved quantifiers they are ordinary identifiers, so they appear inside qualified names, and a bare keyword would draw `a.Verum.b` with the symbol in the middle. Match-against-match is settled by definition order, and an `after/syntax` file is sourced after the syntax file it augments, so ours wins.

Every rule in both tables carries `containedin=ALL`, and that is load-bearing rather than decorative. Coqtail wraps almost every interesting position in a region with an explicit `contains=` list, and a region only ever matches the items that list names; without `containedin=ALL` the rules are created, appear in `:syntax list`, and never fire. That is exactly what the first version of this file did between 2026-09-12 and 2026-09-13: it concealed nothing.

"All" has two exceptions. Strings are one, for the reason given above. The other is **the conceal rules themselves**: every rule joins the syntax cluster `@rocqConceals`, and that cluster is excluded too, so no rule can begin inside another. Without it a backslash word whose tail is itself a drawn word drew two glyphs - `\forall` became two universal quantifiers, because the `forall` keyword was allowed to start at the `f` inside the `\forall` match and left that match only the backslash to draw; `\Prop`, `\Verum`, `\Falsum` and `\forsome` did the same. A cluster rather than a name pattern such as `rocqConcealed.*`, because Vim expands a pattern in a group list when the command runs, and so misses every group defined after it; a cluster is looked up when matching.

The same nesting works in the other direction, so the `-/>` correction (below) is kept out of the conceal rules, and they out of it. With a plain `containedin=ALL` it began inside the struck-out arrow's first piece at the same column, ran on over `/>`, and the arrow vanished; and the arrow, allowed inside the correction, would draw `-/>` inside a notation string.

One hard limit before extending either table - Vim's `cchar` accepts exactly **one** character, so any substitution needing two or more is not expressible at all.

### Colour

A replacement character is **always** painted with the `Conceal` highlight group. The syntax item's own group is ignored, so `hi link rocqConcealed1 ...` does nothing - verified by linking one of them to `Todo` and watching the drawn cell keep reporting `Conceal`.

That would normally mean every symbol turning up in whatever grey `Conceal` happens to be. It is avoided by giving `Conceal` a colour **for one window** and no other. In a source window that is one entry of the active [Rocq theme](#the-rocq-themes); in the Goal and Info panels it is `winhighlight`, set by `lua/jwa/rocq_panels.lua`, where `Conceal:coqKwd` makes the glyphs render in the keyword colour. Either way the colour is the ink the ASCII it replaces had, and nothing changes in any other filetype.

The catch is inherent rather than a shortcut: `Conceal` is one group per window, so they all necessarily share a colour. Giving them different ones is not expressible through syntax concealment at all.

### Corrections to Coqtail

`lua/jwa/rocq_conceal/coqtail.lua` holds the only changes to Coqtail's own parsing rather than additions on top of it. The first two repair the same shape of defect: **one token drawn in more than one colour**, because Coqtail predates the spelling. The third makes module and section names reachable at all, and is described under [Fonts](#fonts), beside the other rules about where a name is and is not drawn. The fourth is below.

Rocq lets a class field be written `field :: T`, which declares it an **instance** as well as a projection. Coqtail predates that form: its `coqRecField` region ends on a single colon, so in `reflexive :: Reflexive.R` the first colon closes the region as `coqVernacPunctuation` and the second falls through to the term inside as `coqTermPunctuation`. One token, drawn in two different colours - yellow then blue.

The fix is Coqtail's own two region definitions, copied from `syntax/coq.vim:385-386` with three changes. The end pattern is widened from `:` to `::\|:`, ordered longest-first so a single-colon field parses exactly as it did and a record mixing both forms gets each field right.

The other two changes open those columns to anything this file defines, and they are worth reading together because each one repairs what the other breaks:

- `matchgroup=NONE` on the end. A region's end match takes no contained items while a matchgroup is set on it - the same wall that keeps `:=` and `Module <name>` out of reach - so with the matchgroup in place no rule here is ever offered the colon's column. `::` was drawn as a proportion sign until 2026-09-20, and this is what made that possible there.
- `keepend`. Without the matchgroup a match *does* reach the colons, and a concealing one then swallows them: the region's own end pattern no longer matches, the field region runs on to the end of the line, and the field's type comes out coloured as another field name. `keepend` stops a contained match extending past the end.

Dropping the matchgroup costs the single colon its `coqVernacPunctuation` colour, since it now takes the region's own. That is why `coqRecField` is linked to `coqVernacPunctuation` on the line after - the colour is kept by naming it rather than by the matchgroup.

The second correction is `-/>`. Coqtail matches its operators with one long alternation of single and double characters (`syntax/coq.vim:75`), and `-/>` is in none of its branches - so the three characters came out as **three runs**: `-` and `>` each matched their own branch as `coqKwd`, and the slash between them matched nothing and fell through to whatever region enclosed it. One operator, split down the middle in two colours.

A single match over the whole spelling replaces all three, and it wins the column for the ordinary reason: match against match is settled by definition order, and an `after/syntax` file is sourced last. It is linked to **`Type`**, because `a -/> b` is the proposition that `a` does not imply `b` and so reads as a constructor of propositions rather than as punctuation. The link is a `default` one, so naming the group elsewhere overrides it without editing this file. Since `-/>` is itself drawn as the struck-out arrow, this match is defined **before** the conceal rules, so the arrow wins the column; the colour shows only where the arrow's guards refuse the spelling, as in `--/>`.

The fourth correction is a dot that belongs to a **notation** rather than to the end of a sentence. `Notation "'fun' x '.' y"` is legal Rocq - a file using it compiles - and it puts a spaced dot in the middle of a term. Every Coqtail region ends on `\.\_s`, a dot followed by whitespace, so the region closed right there: the rest of the term fell out to the top level, where anything unrecognised is `coqError`, and the remainder of the definition was drawn on a red background with the arrow's colour gone.

What keeps the region open is one match, `"\s\.\s"`, and it works by deliberately doing the thing `keepend` exists to prevent: **a contained item that starts before the region's end match swallows it**, and the region carries on. The space in front of the dot is the whole trick - a dot-only pattern, however it is guarded with look-arounds, starts at the same column as the end match and loses to it. Two costs, both rare enough to accept: a sentence whose closing dot is written with a space in front of it is no longer seen as ending, and prose in a comment reading `word . word` is drawn as punctuation there. The alternative was redefining every Coqtail region that ends on a dot, which is a long list of them.

**A `keepend` region needs a second half**, and the exception shows how the first one works: `keepend` is precisely the declaration that a contained item may *not* extend past the region's end, so the match above cannot reach one. Many of Coqtail's regions carry it together with a dot end, and the ones that hold a term - `Definition`, `Inductive`, `Record`, `Class`, `Instance`, `Fixpoint` and the rest - all closed on the notation's dot.

Those get the guard where the match could not go: in the **end pattern**, `\_s\@<!` in front of the dot, which refuses a dot with whitespace before it and still ends on an ordinary sentence. It is applied by **rewriting Coqtail's own lines** rather than by copying them - every definition in that file is a single line, so each is read, patched and re-executed as it stands. A copy would be that text frozen at today's version, rotting silently the next time Coqtail changes. Each group is cleared before it is re-added and *all* of its definitions are re-added, since several groups are defined more than once and clearing takes every one with it.

Measured afterwards: a file that uses the notation highlights with **zero** error-coloured columns where it had hundreds, and the syntax cost of a long file did not move (0.018 s). The `\_s` rather than `\s` matters in both halves - a binder's dot often sits at the end of a line, and `\s` does not match a newline.

### The lexical syntax file

All the corrections above exist to work around the same thing: Coqtail's syntax file models **sentence structure** in regions that open on a vernacular and close on the sentence dot. `syntax/coq.vim` in this config is the other approach - the same code drawn from **tokens**, in keyword lists and a handful of matches. Nothing in it spans a sentence, so nothing can cascade: the worst failure is one word in the wrong colour rather than a screen of red. It loads in place of Coqtail's because this config comes before the plugins in `'runtimepath'`, and either one can be chosen at any time:

```vim
:let g:rocq_lexical_syntax = 0   " Coqtail's file
:let g:rocq_lexical_syntax = 1   " this one (the default)
:edit                            " reload the buffer either way
```

**Tactic names are not confined to that region.** They were `contained` in it at first, which is right for where tactics are usually written and wrong for where they are *declared*: a notation body is tactic language too, and none of it was coloured there - except the odd word after a leading bar, which the constructor rule happened to catch, so such a file looked randomly painted rather than uniformly plain. The keywords and the multi-word matches are global instead; only the positional names stay inside the region, for the reason given below.

**One region survives**, `Proof` to its terminator, because it carries the single distinction the other 221 were paying for: an operator inside a proof reads as a tactic, the same operator in a term reads as a type. It ends on a **word**, never on a dot, so the notation that broke the structural approach cannot reach it. Syncing is exact rather than a guess - `syn sync match ... grouphere` on the `Proof` line and `groupthere NONE` on the terminator, where Coqtail's `minlines=50` is a distance a long proof outruns and the symptom is a screen of uncoloured tactics until the cursor moves through it.

A region draws **only what its `contains=` names**, and that is what keeps a proof body in **one ink**: the groups on the list are the proof's own, which both themes draw in the text colour, and a **comment** is the only thing in a proof meant to stand out from it. **Vernacular keywords are deliberately off the list.** Their words are also names a proof uses - `End` is a constructor in `| End | Zero d` - and a keyword cannot be guarded, so listing them coloured every such name. A command written inside a proof, `Local Open Scope ...`, is drawn plain along with them. **Numbers** are off the list for the same one ink. A keyword ever added to the list must not match the region's end text: it would take that column from the region, and the region would never close.

This file gives its groups **no colours** of its own - no `hi def link` at all. The active [Rocq theme](#the-rocq-themes) names every one of them directly, so a link here could never be reached in a source window, and in a proof panel it would pre-empt the theme for any group the theme forgot. Coqtail's file keeps its own links, which the theme overrides the same way. The conceal rules are unaffected either way - they are `containedin=ALL` - and the corrections above are skipped under this file, since they name groups only Coqtail defines.

**The operators are one alternation, written once and used twice** - at the top level and again contained in the proof region, which is how the same character takes the term colour in a statement and the tactic colour in a proof. Longest spelling first, because Vim takes the first branch that matches at a column rather than the longest: `(||` has to be tried before the `(` in the collection at the end, `||)` before `||`, `--` before `-`. Past Rocq's own `->`, `:=`, `::` and the rest, the list carries **the user's own notations**: `(||`, `||)` for a length, `/.` and `%.` for division and remainder, `++` for append and successor, `[]` for the empty collection. The ones after the length brackets were the ones that showed: a bare `/` or `%` is in no branch and in no collection, so `/.` came out as an unmarked slash beside a sentence dot. The others already drew character by character; a branch of their own makes each **one token**, which is what stops a later rule from claiming half of it. Inside a string nothing changes - `Notation "m /. n"` keeps the spelling the parser accepts.

**The tactic vocabulary is declared, and nothing else is a tactic.** Rocq's own hundreds of tactic names are deliberately absent, because they are not in use: `apply`, `destruct`, `exact`, `reflexivity`, `auto` and the rest draw as plain text. Listing a name that is never written is precisely what turns an ordinary identifier red, and that was the source of nearly every colouring bug this file has had. The list grows one entry at a time, as the vocabulary does.

**Single words.** `intro`, `intros` and `simpl` keep Rocq's spelling and are re-declared with it, which is why they are here and their neighbours are not. `dni`, `dne`, `refl`, `symm`, `trans`, `congru`, `conjoin`, `disjoin`, `sejoin`, `abjoin`, `hs` and `barbara` are declared as **term** notations, which makes the head word a parser keyword: none of them can be a name, so a keyword claims nothing that was not already claimed. `disjoin` is in that set although it has no tactic form - the side written `_` is known only from an expected type, so it is always written inside another tactic's argument - because it is the same declared vocabulary as its neighbours and reads as one of them. Two letters would otherwise be a plausible hypothesis name. The other moods of the categorical syllogism are **not** listed - only a declared word is a tactic.

**Several words**, matched rather than listed, since a keyword is one word by definition:

| Spelling | How it is matched |
|:---|:---|
| `de morgan`, `de morgan in <H>` | the two words together; a longer identifier beginning `de_` is untouched, since an underscore is an identifier character |
| `hypothetical syllogism` | the two words together |
| `modus [ponendo\|tollendo] ponens\|tollens\|aequans` | one rule with an optional middle word and the endings spelled out |
| `ex <H> quodlibet` | the one **circumfix** form: `quodlibet` carries the pair by itself, and `ex` is drawn only when `quodlibet` follows it on the same line |
| `let proof <p> = <e>` | only the `proof`, behind a look-behind, because `let` is a term keyword and a keyword outranks a match at the same column |
| `divide et impera` | the three words together; none of them is reserved, and `divide` on its own is an ordinary function name that appears scores of times |
| `quod idem est` | the three words together, for the same reason |
| `mutatis mutandis` | the two words together; neither is drawn on its own, so both stay free as names |
| `match <H> with ... end`, `... end \|- <E>`, `... end per <I> for <P>` | `match`, `with` and `end` are told from Rocq's own term `match` by `=>`, see below. `per` is anchored on the `end` in front of it, since a development is free to use the word as a name and `end per` is not something anything else spells; the look-behind crosses a **line break**, the clause being long enough to wrap. `by`, on a recursive argument, and `for`, on a motive, are plain clause words |
| `rm -f <H>`, `rm -r <H>` | the flag is guarded by the `rm` in front of it: a single letter is far too plausible a name to be a keyword, and a bare `-` is a bullet |

**Some words are term language even inside a proof.** `fix`, `cofix`, `if`, `then`, `else`, `return` and `struct` are spelled by no declared tactic, so a proof carries them only when it builds a term - `let f := fun (x : T) . if p x then a else b`, or a `fix` named the same way. They take the **term** colour there and need no guard, having only the one reading. `let` and `as` stay tactic language, being part of the declared vocabulary; `in` stays tactic language too, and so keeps the tactic colour in a term's `let x := e in b` as well.

**A bar that opens a line means two different things**, and the proof region is what tells them apart. Outside a proof it introduces a **constructor** - an `Inductive` declaring one, a term's `match` naming one again - and the word after it takes the constructor colour with no guard, which is also the only way a declaration that puts its `:` on the next line keeps it. Inside a proof the same shape is a branch of the `match` **tactic**, whose words are names being bound rather than constructors: `| k1 e1` names the arguments of the one constructor there is. What separates them there is `=>`, which a term's arm carries and a tactic's branch never does. The cost is a tactic branch that does open with its constructor's name, `| One | Successor n'`, which the grammar allows and which comes out plain, being spelled exactly like the branch that names arguments.

**`match`, `with` and `end` are the one genuinely ambiguous trio.** They are both a declared tactic - `match <H> [per <E>] with | <names> end`, which takes a goal apart - and Rocq's own **term** construct, which a proof carries whenever it names a function: `let f := fun (x : T) . match x with | C y => y | D => a end`. What tells them apart is **`=>`**: a term's branches carry it, and the tactic's branches, being bare names, never do. All three are therefore matched rather than listed - a keyword cannot be guarded - and the guard is whether `=>` stands on the same line, ahead of `match` and `with` and behind `end`. The term reading keeps the **term** colour inside the proof; the tactic reading takes the tactic colour like any other. The cost is a term match **spread over lines**, whose `match` line carries no `=>` and comes out in the tactic colour; every one written so far fits on one line.

The **`&`** that marks a name as belonging to the context rather than to the global scope - `&x`, `ipso (f &a)`, `simpl &d in h` - is drawn as tactic language on its own, with the name after it keeping its own colour. It is guarded against the second half of `&&`, which is boolean or and keeps the operator colour.

The `modus` rule over-generates on purpose: `modus tollendo aequans` is a form nobody writes, and drawing a spelling that never appears costs nothing, where a second rule to exclude it would have to be kept in step with the first. `ex` written across two lines draws only its second word.

`dni`, `dne` and `de morgan` are each a *term* when bare, `ipso (dni a)`, and a *tactic* only with `as <p>` or `|- <p>` after it. Both take the tactic colour here, being declared vocabulary either way; telling them apart would mean a lookahead for a clause that can sit several tokens further on.

**`as` and `in` count as tactic language**, not term language. Rocq has both in either role - `destruct e as [a b]` against `match n as m return P`, `unfold d in h` against `let x := e in b` - and the term form is vanishingly rare beside the tactic one. Calling them term keywords only painted them green in the middle of a red tactic. The cost, should a `let ... in` ever be written, is that its `in` takes the tactic colour. The `*` of an occurrence clause - `in *`, `in |- *`, `in h |- *` - is matched the same way, by what stands before it, so it reads as part of the tactic while a multiplication keeps the punctuation colour. The turnstile beside it cannot follow: a concealed character is drawn with the group of the rule that concealed it, and those rules are generated without a highlight of their own, so `|-` takes whatever encloses it rather than a colour of its own.

**`by`, `for` and `at` are clause words too.** `by` names the hypothesis on a recursive argument, `for` the motive, `at` an occurrence. `by` and `for` are ordinary English and turn up constantly in prose, which costs nothing: a comment is a region containing only itself and a TODO, so no tactic rule reaches inside one. **`at` is the exception and needs a guard**, because Rocq spells a notation's level `(at level 99, right associativity)` - that is code, not prose, and a bare keyword reddened the declaration of every notation in a development. The tactic's `at` is followed by a number and the notation's by `level`.

**These names are told apart by position**: `ipso`, `leibniz`, `mv`, `rm`, `lemma`, `exists`, `extro` and `extros`. Each is declared as an **Ltac2 notation**, which reserves nothing at term level, so the word stays free as an identifier - `ipso ipso.` with a hypothesis of that name is a legal line, `mv` is as plausible an Ltac2 variable as it is a tactic, and `lemma` differs from Rocq's own `Lemma` only by case. **`exists`** is the witness introduction, and is out of the term keywords entirely: the quantifier it introduces is spelled `forsome` here, which is the word that gets the symbol, leaving `exists` free to be a tactic at the start of a statement and a name anywhere else. A tactic opens a statement, at the start of a line, after a bullet, after `;`, `[`, `|`, `{`, or after the dot that ended the previous one; a name never does, since it stands inside an application or a binder. All of them are out of the keyword list on purpose: a keyword outranks a match, so listing one there would make its rule unreachable. That is the line drawn between these and `dni`, `dne`, `congru`, `de morgan` and `hs`, which are term notations and reserve their words outright.

The positional rule is **`contained`**, so its anchors are consulted only inside the proof region. They are not evidence anywhere else. A `forall` notation whose binder ends with ` . ` makes the sentence-dot anchor fire in the middle of a **type**, and a statement wrapped onto a fresh line does the same for the line-start anchor: `. rm (rm l) = l` and a wrapped `mv (mv x) = x` came out in the tactic colour while naming ordinary functions. Inside a proof the same anchors are exactly right, and a proof is the only place the word can be a tactic at all. The cost is one of these names written in an `Ltac2` notation body, which is not inside the region and comes out plain; such a body rarely opens a line with one of these names, and the bracket and dot anchors still reach the other shapes.

Position alone gets one case wrong, and these names carry a second guard for it: a **declaration** whose name happens to be a tactic's. A class body writes `{ lemma : P -> Q` and `; mv : A -> B`, and a brace or a semicolon is exactly what opens a tactic; a binder on a line of its own, `{rm : list A -> list A}`, reads the same way. What tells them apart is what **follows** the name - a colon means it is being declared rather than invoked - and that one lookahead covers the class field, the binder and the `:=` of a record instance alike. The lookahead crosses a **line break**, because a field wide enough to wrap puts its name and its colon on separate lines: `{ lemma` then `: forall (x : A) . P x }`. The cost is one of these written as the **argument** of another tactic, `try ipso`, which comes out plain.

A **qualified name** is shielded from the tactic list by a rule of its own. `M.symmetry` and `M.transitivity` name a lemma in a module, not the tactic spelled the same way, and a keyword cannot be guarded - `symmetry` would be coloured wherever it stood. The rule wins by **position** instead: it matches the whole dotted path, so the engine has already consumed the word by the time it would have been read as a keyword. It draws nothing itself. It is deliberately not `containedin=ALL`, which the conceal rules are: with both carrying it the two nested inside each other and `Nat.add` came out hidden with no symbol at all.

What it costs, measured rather than guessed: the **secondary word of a multi-word command**. `Set`, `Open`, `Hint`, `Declare` and the locality words are matches rather than keywords - a keyword outranks every match, so while `Set` was a keyword nothing beginning on it could fire - and each phrase is anchored to the start of a sentence, which is what keeps `Definition opened := Open.` from drawing `Open` as a command. A second command on the same line as the first is not coloured, which is rare enough to accept.

## The Rocq themes

There are **two renderings** in this editor. A window showing a Rocq source file is drawn by a **Rocq theme**, and every other window is drawn by whatever colourscheme is active. Neither reaches the other: the colourscheme can be changed, reloaded or replaced without one cell of a Rocq window moving, and the Rocq themes touch nothing another window draws with.

There are two of them:

| Theme | Look |
|:---|:---|
| `rocq-dark` | the default - a Rocq window as the customised dracula draws it, on the terminal's deep violet |
| `rocq-light` | blue ink on cream paper |

`:RocqTheme dark` and `:RocqTheme light` switch every Rocq window at once, and the choice lasts until Neovim exits; a new session starts in `rocq-dark`. Any other argument, or none, is refused with a message naming the two there are.

The themes are `lua/jwa/rocq_theme/`, one job per file:

| File | What it holds |
|:---|:---|
| `dark.lua`, `light.lua` | each theme's colours, named for the role they play, and the attributes - bold, underline - of the roles that carry any; the two have the same shape, entry for entry, and no colour is written anywhere else |
| `groups.lua` | which highlight group plays which role, one function per layer of the window, shared by both themes |
| `init.lua` | which theme is active, where the colours are kept, which windows are drawn with them, and `:RocqTheme` |

`rocq-dark`'s values were **read from the editor** - dracula-soft with this config's overrides, each Rocq group resolved through the link the syntax files give it - and written down, so it no longer follows dracula either. Its page is the background `lua/jwa/colors.lua` paints, which is kitty's own; a later change to that one is not followed. One thing departs from what dracula drew: the **ink** is `#f8f8f2`, the classic Dracula foreground, and the roles that are ink in `rocq-light` are ink here too, so a line like `intro h` reads in one colour and colour is left for the same few roles - the opening command, the declared name, numbers, comments, `Proof`.

`rocq-light`'s look is these colours, from the `page` and `syntax` tables of `light.lua`:

| Name | Colour | What it paints |
|:---|:---|:---|
| `paper` | `#ebe6d5` | the window's background |
| `ink` | `#5882a6` | plain text; and `term_keyword`, `tactic`, `constructor`, `string` and `conceal` are the same ink - keywords, tactics, constructors, strings, punctuation and the concealed symbols |
| `comment` | `#9c9c9c` | comments |
| `number` | `#ba8a5f` | numbers |
| `vernacular` | `#959e18` | the words that open a sentence - `Definition`, `Lemma`, `Module` |
| `declared_name` | `#12b5e3` | the name a sentence declares |
| `proof_delimiter` | `#0c1112` | `Proof` and its terminator, underlined |
| `todo` | `#baa0e8` | the `TODO` inside a comment, in bold |
| `not_implies` | `#a7dfef` | the `-/>` operator |

**Each theme is complete on purpose.** It also names everything else a Rocq window is drawn with - the line numbers and indent guides, the cursor line, the selection, the search highlight, the matching bracket, Coqtail's checked and sent regions, the git signs - each with a role of its own. Those used to be borrowed from the active colourscheme; written down in the theme, they no longer follow it. The standard syntax groups (`Type`, `Keyword` and the rest) are named as well, so that a Rocq group which one day links to one still finds a colour that belongs to the theme.

**How it reaches only Rocq windows.** A colourscheme is editor-wide, so choosing one for Rocq would repaint the statusline, the tab bar and every other window with it. The themes use a highlight **namespace** instead: a private table of groups that a single window is told to look in first. A window is given it when it shows a buffer whose filetype is `coq` - or `rocq`, the name the language goes by now, should the editor's filetype follow - and loses it when it shows anything else.

> [!NOTE]
> Each group is stored twice: editor-wide under a private name, such as `RocqThemeNormal`, which holds the active theme's colours, and in the namespace under its real name as a **link** to that one. The namespace could hold the colours directly, and it does not survive: Neovim rebuilds its internal table of colours from time to time, and a namespace entry holding colours then comes back as some unrelated group's. A link is resolved by name each time and cannot go stale - and switching themes only has to rewrite the private groups.

The **Goal and Info panels** are not Rocq source windows and keep the editor's page. The Rocq syntax colours they share with the source by name are set editor-wide from the active theme, so the code shown in them reads in the same inks.

The **tab bar** follows the window: see [the buffer bar](../navigation.md#the-buffer-bar).

## Why not an LSP

Every other language here is driven by a language server, and `coq-lsp` exists - it is even installed in the opam switch. It was not chosen, for two reasons.

Continuous checking re-verifies the file on every edit, and a single `Qed` can take seconds. Step-through only checks as far as you have gone, which is why most Coq work is still done this way; it is a real property of proof checking, not nostalgia.

And the uniformity an LSP would have bought is thinner than it looks: coq-lsp's own capability table still answers "No" to references, code actions, semantic tokens and inlay hints. The familiar `K` / `gd` / `<leader>ca` keys would mostly have been familiar keys that did nothing.

One consequence: **no language server attaches to `.v` buffers**, so the common LSP keys are simply absent there and Coqtail's `<leader>c*` namespace has the buffer to itself. `<leader>ca` means "About" here, not "code action".

## What it needs

Both already installed on this machine.

**Python 3 with `pynvim`** - Coqtail's engine is Python and talks to Neovim through the python3 provider. `:checkhealth provider` confirms it.

**`coqidetop` on `PATH`** - and this is the non-obvious one. Rocq's IDE protocol is *not* part of the `rocq` binary; `rocq` has no `ide` subcommand at all. It lives in a separate XML protocol server, packaged in opam as `coqide-server`:

```
opam install coqide-server
```

Coqtail launches `coqidetop` by name, so without that package it fails at startup with nothing visibly wrong in the config. The whole Rocq toolchain here comes from the opam switch (`rocq-core`, `rocq-stdlib`, `coqide-server`), and `~/.local/bin/freshup` keeps it current through its `opam upgrade` step.
