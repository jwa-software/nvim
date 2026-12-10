" Lexical syntax for Rocq, in place of Coqtail's.
"
" Coqtail's syntax file models SENTENCE STRUCTURE: regions, most of them
" opening on a vernacular and closing on the sentence dot. That is where its
" failures come from - one dot judged wrongly and the region collapses, the
" rest of the screen falls out to the top level, and everything unrecognised
" there is drawn as an error. A notation that puts a dot inside a term, as
" `Notation "'fun' x '.' y"` does, triggers exactly that.
"
" This file draws the same code from TOKENS instead: keyword lists, a handful
" of matches, comments, strings and numbers. Nothing here spans a sentence, so
" nothing here can cascade: the worst failure is one word in the wrong colour.
"
" What is deliberately kept from the structural approach is a single region,
" `Proof` to `Qed`, because it carries the one distinction the other 221 were
" paying for: an operator inside a proof reads as a tactic, and the same
" operator in a term reads as a type. That region ends on a WORD rather than
" on a dot, so a dotted notation cannot break it.
"
" It loads instead of Coqtail's because ~/.config/nvim comes before the plugin
" directories in 'runtimepath' and this file claims the filetype at the end.
" To go back to Coqtail's, for a buffer or for good:
"
"     :let g:rocq_lexical_syntax = 0
"     :edit
"
" The conceal rules in lua/jwa/rocq_conceal/ work with either, since they are
" containedin=ALL. What they skip under this file are the corrections written
" against Coqtail's own group names - see the guards there.

if exists('b:current_syntax')
  finish
endif

" The escape hatch above. Returning WITHOUT claiming the filetype is what
" lets Coqtail's file, later in 'runtimepath', load in place of this one.
if !get(g:, 'rocq_lexical_syntax', 1)
  finish
endif

" Rocq's identifiers carry apostrophes (`beta'`) and never start with a
" digit. Same setting Coqtail makes, and the conceal rules depend on it.
setlocal iskeyword=@,48-57,192-255,_,'
syn iskeyword clear
syn case match

" --- Vernacular commands ----------------------------------------------------
" Only words that OPEN a sentence, and only ones no development would use as
" an identifier. The secondary words of a multi-word command - the `Printing`
" of `Set Printing All`, the `Scope` of `Open Scope`, the `Instance` of
" `Existing Instance` - are deliberately left out: colouring them by keyword
" would colour every occurrence, and `Identity x x` drawn as a command is
" worse than `Open Scope jwa_list_scope` half drawn. This is the one place
" where dropping the regions costs something real, and it costs a word.
syn keyword coqVernacCmd Definition Theorem Lemma Fact Remark Corollary
syn keyword coqVernacCmd Proposition Example Fixpoint CoFixpoint Function
syn keyword coqVernacCmd Inductive CoInductive Variant Record Structure Class
syn keyword coqVernacCmd Instance Existing Canonical Coercion
syn keyword coqVernacCmd Notation Reserved Infix Abbreviation
syn keyword coqVernacCmd Axiom Axioms Conjecture Conjectures Parameter
syn keyword coqVernacCmd Parameters Variable Variables Hypothesis Hypotheses
syn keyword coqVernacCmd Require Import Export Include
syn keyword coqVernacCmd From Module Section End Local Global Polymorphic
syn keyword coqVernacCmd Monomorphic Arguments Implicit Delimit Bind
syn keyword coqVernacCmd Ltac Ltac2 Print Check Search Locate
syn keyword coqVernacCmd Compute Eval Generalizable Extraction Scheme
syn keyword coqVernacCmd Derive Equations Obligation Obligations
syn keyword coqVernacCmd Program Fail Succeed Register

" The multi-word commands, as phrases. Their first words - Set, Local, Open,
" Hint and the rest - are deliberately NOT in the list above, and that is the
" whole trick: a keyword outranks every match, so while `Set` was a keyword no
" match beginning on it could ever fire, and `Set Printing All` came out with
" one word coloured. As matches they cover the phrase and nothing else, so no
" occurrence of `Scope` or `Instance` elsewhere is touched.
"
" `Set` and `Unset` take everything up to the sentence dot rather than a list
" of option names, because the set of options is open and every one of them
" belongs to the command. It is a match, not a region: it stops at the dot or
" at the end of the line and cannot run away.
" Anchored at the start of a line, optionally behind a locality word. A
" command always opens a sentence, and anchoring is what keeps `Open` from
" being coloured where it is somebody's identifier - `Definition opened :=
" Open.` is a term, not a command. The cost is a second command written on
" the same line as the first, which is rare enough to accept.
syn match coqVernacCmd "\%(^\s*\%(\%(Local\|Global\|Polymorphic\|Monomorphic\)\s\+\)*\)\@40<=\%(Set\|Unset\)\>[^.]*"
syn match coqVernacCmd "\<\%(Local\|Global\)\>\%(\s\+\%(Open\|Close\|Declare\|Set\|Unset\|Notation\|Definition\|Instance\|Hint\|Coercion\|Parameter\|Axiom\)\>\)\?"
" The second word is OPTIONAL in each of these, so the command is coloured
" whether or not it is followed by a word this file knows. The alternative -
" swallowing everything up to the dot, the way Set does - would take the
" scope name and the hint database with it, and those are arguments rather
" than part of the command.
syn match coqVernacCmd "\%(^\s*\%(\%(Local\|Global\)\s\+\)*\)\@40<=\%(Open\|Close\)\>\%(\s\+Scope\>\)\?"
syn match coqVernacCmd "\%(^\s*\%(\%(Local\|Global\)\s\+\)*\)\@40<=Declare\>\%(\s\+\%(ML\s\+Module\|Custom\s\+Entry\|Scope\|Instance\|Module\|Reduction\|Left\|Right\)\>\)\?"
" `Module` is a keyword, so a phrase beginning on it could never win the
" column; the second word is matched on its own instead. The conceal rules
" leave this `Type` alone - their row refuses a preceding `Module` - so it
" reads as part of the command rather than as the sort.
syn match coqVernacCmd "\%(\<Module\s\+\)\@<=\%(Type\|Import\|Export\)\>"
syn match coqVernacCmd "\<Existing\s\+\%(Instance\|Class\)\>"
syn match coqVernacCmd "\<\%(Next\|Final\)\s\+Obligation\>"
syn match coqVernacCmd "\<Solve\s\+\%(All\s\+\)\?Obligations\>"
syn match coqVernacCmd "\<\%(Tactic\|Reserved\|Number\|String\)\s\+Notation\>"
syn match coqVernacCmd "\%(^\s*\%(\%(Local\|Global\)\s\+\)*\)\@40<=Hint\>\%(\s\+\%(Resolve\|Immediate\|Constructors\|Unfold\|Transparent\|Opaque\|Extern\|Rewrite\|Mode\|Cut\|View\|Variables\|Constants\|Projections\)\>\)\?"

" The name a command introduces. One match rather than a region: the word
" after the command is the definition's name wherever it appears.
"
" A look-behind rather than the cheaper `\zs`, because a match is offered a
" column only if nothing else claimed it, and with `\zs` this one would START
" on the command word - where the keyword above sits, and a keyword outranks
" every match. Beginning on the name itself is what makes it reachable.
syn match coqIdent "\%(\<\%(Definition\|Theorem\|Lemma\|Fact\|Remark\|Corollary\|Proposition\|Example\|Fixpoint\|CoFixpoint\|Function\|Inductive\|CoInductive\|Variant\|Record\|Structure\|Class\|Instance\|Axiom\|Conjecture\|Parameter\|Variable\|Hypothesis\|Context\|Symbol\|Ltac2\|Ltac\|Module\|Section\|End\)\_s\+\)\@120<=\%(\%(Type\|Import\|Export\)\>\)\@![[:digit:]']\@!\k\+"


" --- Term keywords and punctuation ------------------------------------------
syn keyword coqKwd forall fun fix cofix match with end let
syn keyword coqKwd if then else return struct where

" The operators, as one alternation, in a variable because the SAME list is
" needed twice: once here at the top level and once contained in the proof
" region further down, which is what gives a character the term colour in a
" statement and the tactic colour in a proof. Two copies of a pattern this
" long drift.
"
" Longest spelling first, because Vim takes the first branch that matches at
" a column rather than the longest one: `(||` has to be tried before the `(`
" in the collection at the end, `||)` before `||`, `--` before the `-`.
"
" The multi-character spellings past `::` are the user's own notations rather
" than Rocq's:
" `(|| l ||)` for a length, `/.` and `%.` for division and remainder, `++`
" for append and successor, `[]` for the empty collection. All but the first
" carry characters the collection does not - a bare `/` or `%` is nothing on
" its own - so without a branch each they came out half drawn, `/.` as an
" unmarked slash beside a sentence dot. The rest already drew, character by
" character; a branch makes each ONE token, which is what stops a later rule
" from claiming half of it.
"
" `\\/` is an escaped backslash then a slash - Rocq's disjunction - and `/\\`
" the same the other way round. The quotes below are pattern DELIMITERS, not
" a string, so every backslash reaches the regex engine as written; the
" variable is single-quoted for the same reason.
let s:operators = '(||\|||)\|->\|<->\|<-\|=>\|:=\|::\|++\|--\|\[\]\|/\.\|%\.\|/\\\|\\/\|||\|&&\|[-|@?!~,;:=+*<>{}()[\].]'
execute 'syn match coqTermPunctuation "' . s:operators . '"'

" A constructor: the word after a bar that opens a line, which is where an
" Inductive puts them and where a term's `match` names them again. After the
" punctuation match and behind a look-behind for the same reason coqIdent is:
" the bar is punctuation's column, and with `\zs` this rule would be judged to
" start there and lose it.
"
" Two rules, because a bar that opens a line means something else INSIDE A
" PROOF: the branches of the `match` tactic, whose words are names being
" bound rather than constructors - `| k1 e1` names the arguments of the one
" constructor there is. What tells the two apart in a proof is `=>`: a term's
" arm carries it and a tactic's branch never does. Outside a proof no guard
" is wanted, and none is possible either, since a constructor declaration is
" free to put its `:` on the next line.
"
" The cost is a tactic branch that does open with its constructor's name,
" `| One | Successor n'`, which the grammar allows: it comes out plain,
" being spelled exactly like the branch that names arguments.
syn match coqConstructor "\%(^\s*|\s*\)\@<=[[:digit:]']\@!\k\+"
syn match coqProofConstructor contained
      \ "\%(^\s*|\s*\)\@<=[[:digit:]']\@!\k\+\%(.*=>\)\@="

" --- Proofs -----------------------------------------------------------------
" The one region, and the one the user reads most: everything between Proof
" and its terminator is tactic language, so its keywords and its punctuation
" take the tactic colour instead of the term colour. It ends on a WORD, never
" on a dot, which is what makes it immune to the notation that broke the
" structural approach.
" Deliberately NOT keywords: `Proof` and its terminators are the region's own
" start and end text, drawn through matchgroup. As keywords they would take
" the column from the region - a keyword outranks a region start - and the
" region would never open, leaving every tactic inside it uncoloured.
" Tactic language inside a proof. `let` and `as` are here because the
" declared vocabulary uses them; `forall` and `fun` because they are
" concealed as symbols and take the Conceal colour rather than this one.
"
" `exists` and `exists2` are NOT here, and are out of the term keywords
" above for the same reason: the quantifier is spelled `forsome` in this
" vocabulary, and `exists` is the tactic that introduces a witness for it.
" It is matched by position with the other Ltac2 notations below, so that a
" definition may still carry the name.
syn keyword coqProofKwd contained forall fun let as

" TERM language, drawn as a term even inside a proof. No declared tactic
" spells any of these, so a proof carries them only when it builds a term -
" `let f := fun (x : T) . if p x then a else b`, or a `fix` named the same
" way. They need no guard for that reason, unlike the three below.
syn keyword coqProofTermKwd contained fix cofix if then else return struct

" `match`, `with` and `end` are the one place where the same three words are
" both a declared TACTIC - `match <H> [per <E>] with | <names> end`, which
" takes a goal apart - and Rocq's own TERM construct, which a proof carries
" whenever it names a function: `let f := fun (x : T) . match x with | C y
" => y | D => a end`.
"
" What tells them apart is `=>`. A term's branches carry it and the tactic's
" never do, the tactic's branches being bare names. So all three are matched
" rather than listed - a keyword cannot be guarded - and the guard is simply
" whether `=>` stands on the same line: ahead of `match` and `with`, behind
" `end`.
"
" The cost is a term match SPREAD OVER LINES, whose `match` line carries no
" `=>` and comes out in the tactic colour. Every term match written so far
" fits on one line, so the cost is currently nil; the day one does not, this
" guard is what needs widening.
syn match coqProofKwd contained "\<\%(match\|with\)\>\%(.*=>\)\@!"
syn match coqProofKwd contained "\%(=>.*\)\@<!\<end\>"
syn match coqProofTermKwd contained "\<\%(match\|with\)\>\%(.*=>\)\@="
syn match coqProofTermKwd contained "\%(=>.*\)\@<=\<end\>"
" The same list as the term operators above, contained. The single characters
" include the sentence dot and the bullets `-`, `+`, `*`, which a proof is
" full of; `-` leads the collection so it is a literal rather than a range.
" A doubled bullet, `--` or `++`, is one token here for the same reason it is
" one above, and lands in the same colour either way.
execute 'syn match coqProofPunctuation contained "' . s:operators . '"'
unlet s:operators

" The tactic vocabulary is DECLARED, word by word, and nothing else is a
" tactic. Rocq's own hundreds of tactic names are deliberately absent: they
" are not in use, and listing a name that is never written is what turns an
" ordinary identifier red. The list grows one entry at a time, as the
" vocabulary does.
"
" `intro`, `intros` and `simpl` keep Rocq's spelling and are re-declared with
" it, which is why they are here and `apply`, `destruct`, `exact` and the
" rest are not.
syn keyword coqTactic intro intros simpl
" The clause words the declared tactics take: `as <p>`, `in <hypotheses>`,
" `by <IH>` on a recursive argument, `for <P>` on a motive. They count as
" tactic language rather than term language. Rocq has `as` and `in` in either
" role - `e as [a b]` against `match n as m return P`, `d in h` against
" `let x := e in b` - and the term form is vanishingly rare beside the tactic
" one. Naming them term keywords only painted them green in the middle of a
" red tactic. They keep the tactic colour inside a proof either way, where
" coqProofKwd claims them too.
"
" `by` and `for` are ordinary English and turn up constantly in prose, which
" costs nothing here: a comment is a region that contains only itself and a
" TODO, so no tactic rule reaches inside one.
syn keyword coqLtac as in by for

" `at <n>` needs a guard the others do not. Rocq spells a notation's level
" `(at level 99, right associativity)`, which is CODE rather than prose, so a
" bare keyword reddens the declaration of every notation in a development.
" The tactic's `at` is followed by a number and the notation's by `level`.
syn match coqLtac "\<at\>\%(\s\+level\>\)\@!"

" The `*` of an occurrence clause - `in *`, `in |- *`, `in h |- *` - which
" names the goal or every hypothesis and belongs to the tactic rather than to
" the term. Recognised by what stands before it, so a multiplication keeps
" the punctuation colour. The turnstile is matched as the two characters it
" is in the file; the conceal that draws it as one glyph changes the display
" and not the text a pattern sees.
syn match coqLtac "\%(\%(\<in\|[|]-\)\s*\)\@<=\*"

" The `per <I>` of `match <H> with ... end per <I>`, which names the
" eliminator and turns the case analysis into an induction. Anchored on the
" `end` in front of it rather than listed: `per` is an ordinary English word,
" and while a comment cannot reach these rules, a development is free to use
" it as a name where `end per` is not something anything else spells.
"
" The look-behind crosses a LINE BREAK, `\_s` rather than `\s`, because the
" clause is long enough to wrap: `end` closes the branches on one line and
" `per <I>` opens the next.
syn match coqLtac "\%(\<end\_s\+\)\@<=per\>"

" The `-f` and `-r` flags of `rm`, borrowed from the shell. Guarded by the
" `rm` in front of them: a single letter is far too plausible a name to be a
" keyword, and a bare `-` is a bullet.
syn match coqLtac "\%(\<rm\s\+\)\@<=-\s*[fr]\>"

" The `&` that marks a name as belonging to the context rather than to the
" global scope - `&x`, `ipso (f &a)`, `simpl &d in h`. Guarded against the
" second half of `&&`, which is boolean or and keeps the operator colour;
" the ampersand is drawn alone and the name after it keeps its own colour.
syn match coqLtac "\%(&\)\@<!&\%(\s*[[:digit:]']\@!\k\)\@="

" The `proof` of the declared tactic `let proof <p> = <e>`. Only the
" second word is matched, behind a look-behind: `let` is a term keyword in
" this file and in Coqtail's, and a keyword outranks a match at the same
" column, so a rule starting on the `let` would never fire. It does not need
" to - inside a proof `let` is already drawn as tactic language, and a term's
" `let x := e in b` cannot be followed by `proof`, which the declaration of
" the second form reserves.
syn match coqTactic "\%(\<let\s\+\)\@<=proof\>"

" `modus ponens` and its long spelling `modus ponendo ponens`, the user's own
" tactics rather than Rocq's. Several words again, so a match again;
" `modus` alone is nobody's tactic and stays plain. The middle word is
" optional and the endings are spelled out, so the other classical forms -
" `modus tollens`, `modus tollendo tollens` and the mixed `modus ponendo
" tollens` - are drawn whether or not they are declared yet, and so is
" `modus aequans`.
"
" The rule over-generates, deliberately: `modus tollendo aequans` is not a
" form anyone writes, and drawing a spelling that never appears costs
" nothing, while a second rule to exclude it would have to be kept in step
" with this one.
syn match coqTactic "\<modus\%(\s\+\%(ponendo\|tollendo\)\)\?\s\+\%(ponens\|tollens\|aequans\)\>"

" The words that carry a TERM notation as well as a tactic: the two negation
" reductions, the equation moves, and the introduction of each junction.
" Keywords rather than positional matches, which is the opposite of the
" choice `ipso` gets a few lines below, and for the opposite reason: a term
" notation makes its head a parser keyword, so none of these can be a name.
" There is nothing to protect and no ambiguity to resolve by position.
"
" `disjoin` is in the list although it has no tactic form - the side written
" `_` is known only from an expected type, so it is written inside another
" tactic's argument. It is the same declared vocabulary as its
" neighbours and reads as one of them.
"
" What that costs is a distinction the spellings do draw: each word is a TERM
" when bare, `ipso (dni a)`, and a TACTIC only with `as <p>`, `|- <p>` or an
" `in` clause after it. Both take the tactic colour here, being declared
" vocabulary either way, and telling the two apart would mean a lookahead for
" a clause that can sit several tokens further on.
syn keyword coqTactic dni dne refl symm trans congru
syn keyword coqTactic conjoin disjoin sejoin abjoin

" `de morgan`, shaped exactly like those two - a term when bare, a tactic
" with `as <p>` or `|- <p>` - and reserved the same way, so nothing can be
" named `de` or `morgan`. Two words, so a match. A longer identifier that
" merely begins `de_` needs no guard against it: an underscore is an
" identifier character, so no word boundary falls after that `de`.
syn match coqTactic "\<de\s\+morgan\>"

" `divide et impera` and `quod idem est`, three words each, and `mutatis
" mutandis`, two. Each is matched only as the whole phrase. The words of the
" first two are NOT reserved - both are Ltac2 notations, and `divide` in
" particular is an ordinary function name that appears scores of times on
" its own - and matching the phrase leaves the words of the third free as
" names whichever way it is declared. The words in that order are not
" something anything else spells, which is why these need no position rule
" and no trailing guard.
syn match coqTactic "\<divide\s\+et\s\+impera\>"
syn match coqTactic "\<quod\s\+idem\s\+est\>"
syn match coqTactic "\<mutatis\s\+mutandis\>"

" `ex <H> quodlibet`, the only CIRCUMFIX tactic here: its two words stand on
" either side of the argument, so there is no one token to match and no
" look-behind that reaches the second word.
"
" `quodlibet` carries the pair on its own - the word means nothing else and
" names nothing - and `ex` is matched only when that word follows it on the
" SAME LINE. `ex` is two letters and an Ltac2 notation reserves nothing at
" term level, so a hypothesis could carry that name; requiring `quodlibet`
" is what keeps such a name plain. The lookahead stops at the end of the
" line, so the pair written across two lines draws only its second word.
syn match coqTactic "\<ex\>\%(\s\+.\{-}\<quodlibet\>\)\@="
syn keyword coqTactic quodlibet

" `hypothetical syllogism` and its short name `hs`. Two letters are a
" plausible hypothesis name, and a keyword would claim every one of them -
" but each spelling is declared as a TERM notation, which makes the head word
" a parser keyword, so nothing can be named `hs`, `hypothetical`, `syllogism`
" or `barbara`. There is no name left to protect.
syn match coqTactic "\<hypothetical\s\+syllogism\>"
syn keyword coqTactic hs

" `barbara`, the first mood of the categorical syllogism. Lower case is the
" tactic and `Barbara` is the theorem it stands on, which `syn case match` at
" the top keeps apart without a guard. The other moods are NOT
" listed: only a declared word is a tactic, and an undeclared one drawn as a
" tactic is exactly the mistake this list is trying not to make.
syn keyword coqTactic barbara

" Words with a double life, told apart by POSITION. Each is a tactic and can
" equally be the name of a theorem, a projection or a hypothesis, and both
" readings are plausible enough that neither answer can be given by default.
" A tactic opens a statement - at the start of a line, after a bullet, after
" `;`, `[`, `|`, `{`, or after the dot that ended the previous one - and a
" name never does, since it stands inside an application or a binder.
"
" `ipso`, `leibniz`, `mv`, `rm`, `lemma`, `exists`, `extro` and `extros` are
" here rather than in the keyword list although they are the user's own
" tactics, because each is declared as an LTAC2 notation, which reserves
" nothing at term level: the
" word stays free as an identifier, so `ipso ipso.` with a hypothesis of that
" name is a legal line, and `mv` is as plausible an Ltac2 variable as it is a
" tactic. `lemma` is the same case against Rocq's own `Lemma`, which `syn
" case match` at the top already keeps apart. `exists` is the witness
" introduction, which is why the quantifier it introduces is spelled
" `forsome` and concealed while this word is left as written. A keyword
" would colour both halves of such a line; position colours the tactic and
" leaves the argument alone. That is the line this file draws between these
" and `dni`, `dne`, `congru`, `de morgan` and `hs`, which are declared
" as TERM notations and so reserve their words outright.
"
" CONTAINED, so the anchors are only consulted INSIDE THE PROOF REGION. They
" are not evidence anywhere else. A `forall` notation whose binder ends with
" ` . ` makes the dot anchor fire in the middle of a TYPE, and a statement
" wrapped onto a fresh line does the same for the line-start anchor, so
" `. reverse (reverse l) = l` and a wrapped `transitivity (symmetry r) r`
" came out in the tactic colour while naming ordinary theorems. Inside a
" proof the same two anchors are exactly right, and that is the only place
" the word can be a tactic in the first place.
"
" The cost is one of these written in an `Ltac2` notation body, which is not
" inside the region: it comes out plain. Such a body rarely opens a line with
" one of these names, and the bracket and dot anchors still reach the other
" shapes.
"
" The trailing guard is for the one position the anchors get wrong on their
" own: a DECLARATION whose name happens to be a tactic's. A record body
" writes `{ mv :: T` and `; rm :: T`, and a brace or a semicolon is exactly
" what opens a tactic; so is the line start a binder sits on when it has a
" line to itself. What separates them is what FOLLOWS the name - a colon
" means it is being declared rather than invoked, and that one lookahead
" covers the field, the binder and the `:=` of a record instance alike. A
" tactic is never followed by a colon.
"
" The lookahead crosses a LINE BREAK, `\_s` rather than `\s`, because a field
" wide enough to wrap puts its name and its colon on separate lines: `{ mv`
" then `: forall (x : A) . R x x }`. With `\s` the guard saw only the end of
" the line and the brace anchor won.
"
" The cost is one of these written as the ARGUMENT of another tactic - drawn
" plain.
syn match coqTactic contained "\%(^\s*\%([-+*]\s*\)*\|[;[|{]\s*\|\.\s\+\)\@80<=\<\%(ipso\|leibniz\|mv\|rm\|lemma\|exists\|extro\|extros\)\>\%(\_s*:\)\@!"

" The dot that closes `Proof.` and `Qed.` is one token in two places: the
" first falls INSIDE the region and would take the tactic colour, the second
" falls outside it and would take the term colour, so the same dot came out
" in two colours a few lines apart. One rule for both, `containedin=ALL` to
" reach inside the region, defined after the punctuation matches so it wins
" the column from them.
syn match coqProofDot "\%(\<\%(Proof\|Qed\|Defined\|Admitted\|Abort\|Save\)\s*\)\@<=\." containedin=ALL

" A region draws only what its contains= names, and that is what keeps a
" proof body in ONE INK: the groups listed are the proof's own, which the
" themes draw in the text colour, and a comment is the only thing in a proof
" meant to stand out from it.
"
" Vernacular keywords are left off on purpose. Their words are also names a
" proof uses - `End` is a constructor in `| End | Zero d` - and a keyword
" cannot be guarded, so listing them coloured every such name. A command
" written inside a proof, `Local Open Scope ...`, is drawn plain with them.
" Numbers are left off for the same one ink.
"
" A keyword added to this list must not match the end text: it would take
" that column from the region and the region would never close.
syn region coqProofBody keepend
      \ matchgroup=coqProofDelim start="\<Proof\>"
      \ end="\<\%(Qed\|Defined\|Admitted\|Abort\|Save\)\>"
      \ contains=coqComment,coqString,coqTactic,coqLtac,
      \          coqProofKwd,coqProofTermKwd,coqProofPunctuation,coqProofConstructor,
      \          coqQualified

" A QUALIFIED NAME is drawn as plain text, and this rule exists to keep the
" tactic list out of it. `M.symmetry` and `M.transitivity` name a lemma in a
" module, not the tactic that happens to be spelled the same, and a keyword
" cannot be guarded - `symmetry` would be coloured wherever it stood. The rule works by position instead: it starts on the
" first component, so the whole path is already matched by the time the
" engine reaches the word that would have been a keyword. Unlinked on
" purpose - it draws nothing, it only shields.
"
" The concealed names are unaffected: their rules are defined later and win
" the first component's column, which is what draws `Bool.and` as its symbol.
" NOT containedin=ALL, which is the obvious spelling and the wrong one: the
" conceal rules carry it too, so the two nested inside each other and
" `Bool.and` came out hidden with no symbol at all instead of drawn as one.
" Listed in the proof region's contains= instead, and ordinary top-level
" everywhere else.
syn match coqQualified "\<[[:digit:]']\@!\k\+\%(\.[[:digit:]']\@!\k\+\)\+"

" --- Syncing ----------------------------------------------------------------
" How Vim decides what state a screen starts in when it is reached by a JUMP
" rather than by scrolling down from the top. Left alone it backs up a few
" lines and starts there, so the Proof region above was not open and every
" tactic on screen was drawn as plain text - until the cursor moved through
" the lines and gave the parser its state back.
"
" The two patterns say it outright: a line beginning with `Proof` starts the
" proof region, and a line beginning with one of its terminators starts
" nothing. That is exact at any distance, where `minlines` - Coqtail's answer,
" with 50 - is a guess that a long proof outruns.
"
" `fromstart` would also be exact and needs no patterns, at the cost of
" reparsing the whole buffer on every change above the screen. With one
" region in the whole file that cost buys nothing.
syn sync clear
syn sync maxlines=500
syn sync match coqSyncProof grouphere coqProofBody "^\s*Proof\>"
syn sync match coqSyncProofEnd groupthere NONE "^\s*\%(Qed\|Defined\|Admitted\|Abort\|Save\)\>"

" --- Comments, strings, numbers ---------------------------------------------
" LAST on purpose, and it is not a matter of taste: when two items can begin
" at the same column the one defined later wins, and the punctuation match
" above begins on the `(` of `(*`. Defined before it, the comment region never
" opened - every comment was drawn as code, with its numbers, its strings and
" any word that happened to be a tactic name lit up inside it.
"
" Comments nest in Rocq, which `contains=coqComment` is what expresses. The
" group names carry the words "comment" and "string" on purpose: Coqtail's
" indent script asks for them by name (indent/coq.vim:64) to know where not
" to indent.
syn keyword coqTodo contained TODO FIXME XXX NOTE
syn region coqComment start="(\*" end="\*)" contains=coqComment,coqTodo
syn region coqString start=+"+ skip=+""+ end=+"+
syn match coqNumber "\<\d\+\>"

" --- Colours ----------------------------------------------------------------
" None here. Every group above is coloured by the active Rocq theme, which
" names each one directly (lua/jwa/rocq_theme/groups.lua) - in a source window
" through its highlight namespace, and editor-wide for the proof panels. A
" link from this file would never be reached in a source window, and in a
" panel it would pre-empt the theme's colour for any group the theme forgot.

" Told apart from Coqtail's file by lua/jwa/rocq_conceal/coqtail.lua, which
" skips the corrections written against group names only that file has.
let b:rocq_lexical_syntax = 1
let b:current_syntax = 'coq'
