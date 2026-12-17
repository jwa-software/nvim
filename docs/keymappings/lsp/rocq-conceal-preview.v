(* A preview of every conceal rule for Rocq.

   Part A holds the lines that are drawn, one topic at a time. Part B holds
   the lines that must read exactly as they are written: if anything in
   Part B turns into a symbol, that is a bug. :RocqUnconceal shows the file
   as written and :RocqConceal puts the symbols back; nothing is ever
   rewritten on disk.

   The rules live in lua/jwa/rocq_conceal/, the table of what draws as what
   in rocq.md beside this file. Font samples that need the characters
   themselves are in rocq-conceal-fonts.v. Nothing here is meant to compile. *)


(* ****************************************************************** *)
(* PART A - DRAWN                                                     *)
(* ****************************************************************** *)


(* ================================================================== *)
(* A1. Logic: quantifiers, connectives, constants, gates               *)
(* ================================================================== *)

(* quantifiers and lambda *)
Theorem quantifiers : forall x, x = x.
Theorem quantifiers_some : forsome y, y = y.
Theorem quantifiers_backslash : forall x, \forall y, forsome z, \forsome w, x = y.
Definition lambda := \fun x => fun y => x.

(* the connectives *)
Theorem connectives : forall a b, a /\ b -> a \/ b.
Theorem connectives_xor : forall a b, a _\/_ b -> a \/ b.
Theorem connectives_neq : forall a b, a <> b \/ a = b.

(* conjunction and disjunction by name: lower case as /\ and \/, capitals
   as the n-ary signs *)
Theorem junctions : forall a b, a \conj b -> a \disj b /\ a \/ b.
Definition junctions_big := \Conjunction x (\Disjunction y) \Conjunction \Disjunction.

(* exclusive or under three names, beside _\/_ *)
Definition xor := (a \Sejunction b) (a \sej b) (a \veebar b) (a _\/_ b).

(* negation by name, beside ~ *)
Definition negation := (\Negation p) (\neg p) (~ p).

(* compare the bare constants with their backslash spellings *)
Theorem constants : forall a, ~ a -> a -> Falsum.
Theorem constants_and : Verum /\ ~ Falsum.
Definition constants_backslash := (Verum) (\top) (\Verum) (\verum) (Falsum) (\bot) (\Falsum).

(* conditional and biconditional by name, two cells wide *)
Theorem conditionals : forall a b, (a \cond b) \iff (a -> b) <-> b.
Definition conditionals_long := (a \Conditional b) (a \cond b) (a \Abjunction b) (a -/> b).
Theorem biconditional : forall p q, (p \Biconditional q) \iff (p <-> q).

(* the boolean gates *)
Definition gates := (\not a) (a \and b) (a \or b) (a \xor b) (a \xnor b) (a \nand b) (a \nor b) (a \implies b) (a \nimplies b).
Definition gates_notin := \notin.

(* because and therefore, by their backslash names *)
Theorem because : forall p q, \because p -> \therefore q.


(* ================================================================== *)
(* A2. Arrows: two cells wide when horizontal, one when vertical      *)
(* ================================================================== *)

(* the ASCII arrows, spaced and unspaced *)
Definition arrows_ascii := (a -> b) (a <-> b) (fun x |-> f x).
Definition arrows_ascii_tight := (A->B) (A<->B) (x|->y).
Lemma arrows_left : True. Proof. rewrite <- H. rewrite<-H. exact (y <-| x). Qed.
Definition arrows_double := match n with | O => a | S m => b end.
Definition arrows_double_fun := fun x => x. Definition arrows_double_iff := (p <=> q) (p<=>q).

(* arrows written against a word: the arrow is drawn, the word stays *)
Definition arrows_against := elim a -> elim b ->elim <-elim <-elims =>elim -elim.
Definition arrows_against_iff := trans a <-> trans b <->trans <->transx ->trans <=>trans.
Definition arrows_against_symm := symm a <-> symm b <->symm <->symmx ->symm <=>symm.
Definition arrows_against_angle := (e <- f).

(* the struck-out arrow beside the slash bar, which shares its first two
   characters *)
Theorem struck : forall a b, (a -/- b) /\ (a -/> b) /\ (a-/>b) /\ \Abjunction.

(* maps-to by name *)
Definition mapsto := fun x \mapsto f x.
Definition mapsto_alone := \mapsto.

(* LaTeX's arrows: two cells each in the first three lines, one cell in the
   fourth *)
Definition latex_arrows := a \leftarrow b \Leftarrow c \rightarrow d \Rightarrow e \leftrightarrow f \Leftrightarrow g \hookleftarrow h \hookrightarrow i.
Definition latex_arrows_harpoons := a \leftharpoonup b \leftharpoondown c \rightharpoonup d \rightharpoondown e \rightleftharpoons f \leftrightharpoons g \leadsto h \rightsquigarrow i \leftrightsquigarrow j \nearrow k \searrow l \swarrow m \nwarrow n.
Definition isomorphic := A \Isomorphic B.
Definition swap_example := fold.left (\swap f) z (fold.left (\swap (::)) [] l).
Definition into_pair := A \into B \Into C.
Definition latex_arrows_more := a \dashrightarrow b \dashleftarrow c \leftrightarrows d \rightleftarrows e \leftleftarrows f \rightrightarrows g \upuparrows h \downdownarrows i \leftarrowtail j \rightarrowtail k \twoheadleftarrow l \twoheadrightarrow m \Lleftarrow n \Rrightarrow o \looparrowleft p \looparrowright q \curvearrowleft r \curvearrowright s \nleftarrow t \nrightarrow u \nLeftarrow v \nRightarrow w \nleftrightarrow x \nLeftrightarrow y.
Definition latex_arrows_narrow := a \circlearrowleft b \circlearrowright c \Lsh d \Rsh e \upharpoonleft f \upharpoonright g \downharpoonleft h \downharpoonright i.

(* the vertical arrows, one cell each *)
Definition vertical := \uparrow \Uparrow \downarrow \Downarrow \updownarrow \Updownarrow.


(* ================================================================== *)
(* A3. Relations                                                      *)
(* ================================================================== *)

(* the three equivalences and the negation they nest inside: each is a
   prefix of a longer one, so the lines matter together *)
Definition equiv_neg := ~ a.
Definition equiv_approx := a ~= b.
Definition equiv_congruent := a ~== b.
Definition equiv_identical := a == b.
Definition equiv_mixed := ~ (a ~= b) /\ (c ~== d) \/ (e == f).
(* a tilde outside an equivalence is still the negation *)
Definition equiv_tildes := (a ~~ b) (c =~ d) (e ~=~ f).

(* eleven spellings drawn only with whitespace on both sides *)
Definition spaced := a [[ b ]] c =] e (= f =) g |- h |= i <| j |> k == l [= m.

(* turnstiles: the longest wins, so ||- is one forces sign *)
Definition turnstile := G |- A.
Definition turnstile_models := G |= A.
Definition turnstile_forces := G ||- A.
Definition turnstile_mixed := a |- b |= c ||- d.

(* triangles *)
Definition triangles := a <| b |> c.
Definition triangles_nested := x <| (y |> z) <| w |> v.

(* inclusions by name, beside the bracket spellings that draw the same *)
Theorem inclusions : forall s t, s \subset t -> t \supset s.
Theorem inclusions_eq : forall s t, s \subseteq t -> t \supseteq s -> s (= t.
Theorem inclusion_aliases : forall s t, s \included_in t -> t \includes s.
Theorem inclusions_square : forall s t, s \sqsubset t -> t \sqsupset s -> s [[ t.
Theorem inclusions_square_eq : forall s t, s \sqsubseteq t -> t \sqsupseteq s -> s [= t.

(* order relations by name *)
Theorem order : forall a b, a \precedes b \/ b \succeeds a.
Theorem order_eq : forall a b,
  a \precedes_or_equal_to b <-> b \succeeds_or_equal_to a.
Definition comparisons := (a \less_than b) (a \less_than_or_equal_to b) (a \greater_than b) (a \greater_than_or_equal_to b).
Definition much := (a \ll b) (b \gg a).

(* more relations *)
Definition relations := (l \parallel m) (R \bowtie S) (R \Join S) (N \ltimes H) (H \rtimes N) (a \smile b) (a \frown b).
Definition semidirect_aliases := (N \left H) (H \right N).
Definition subgroup := (N \lhd G) (G \rhd N) (N \unlhd G) (G \unrhd N) (a <| b |> c).

(* set operations *)
Definition setops := (a \cup b) (a \cap b) (a \sqcup b) (a \sqcap b) (a \union b).


(* ================================================================== *)
(* A4. Arithmetic and algebra                                         *)
(* ================================================================== *)

(* the operations by name, beside an ASCII minus *)
Definition arith := (a \add b) (a \sub b) (a - b) (a \mul b) (a \div b) (a \modulo b).
Definition arith_more := (a \pow b) (\negate a) (\increment n) (\decrement n).

(* min, max and cardinality *)
Definition minmax := (\min x y z) (\max x y) (\cardinality c).
Definition assignment := (x \assign y) (\Assignment x y).

(* functor, applicative, monad *)
Definition functor := (f \map x) (fs \ap xs) (m \bind f) (\map f x) (\pure x).

(* the wreath product *)
Definition wreath := G \wr H.

(* binary operators *)
Definition binops := a \ast b \star c \cdot d \circ e \bullet f \bigcirc g \diamond h.
Definition binops_more := a \times b \div c \pm d \mp e.
Definition composition := f \compose g \compose.strong h.

(* product and coproduct by name; capitals draw the big signs *)
Theorem products : forall a b, a \product b -> a \coproduct b.
Definition products_big := \Product x (\Coproduct y).

(* the big operators *)
Definition bigops := \sum \prod \coprod \int \oint \iint \biguplus \bigcap \bigcup \bigoplus \bigotimes \bigodot \bigvee \bigwedge \bigsqcup.

(* radicals: the argument stays beside the sign *)
Theorem radicals : forall x, \sqrt (\cbrt x) = \cbrt (\sqrt x).


(* ================================================================== *)
(* A5. LaTeX's miscellaneous symbols                                  *)
(* ================================================================== *)

Definition misc := \infty \nabla \partial \eth \clubsuit \diamondsuit \heartsuit \spadesuit.
Definition infinities := (\inf, \pinf, \ninf).
Definition misc_dots := \cdots \vdots \ldots \ddots \Im \Re \forall \exists \nexists.
Definition misc_letters := \emptyset \varnothing \imath \jmath \ell \iiint \iint \sharp \flat \natural.
Definition empty_notation := \empty \epsilon \emptyset.
Definition misc_more := \Bbbk \bigstar \diagdown \diagup \Diamond \Finv \Game \hbar \hslash.
Definition misc_shapes := \lozenge \mho \prime \square \surd \wp \angle \measuredangle \sphericalangle.
Definition misc_triangles := \complement \triangledown \triangle \vartriangle \blacklozenge \blacksquare.
Definition misc_black := \blacktriangle \blacktriangledown \backprime \circledS.

(* \Box and \square are the same white square *)
Definition box := (\Box) (\square).

(* the Dirac brackets by name *)
Theorem dirac : forall v w, \bra v \ket = \bra w \ket.


(* ================================================================== *)
(* A6. Types, sorts, number sets                                      *)
(* ================================================================== *)

(* the sorts, bare and by name *)
Definition sorts (A : Type) (P : Prop) := Type -> Prop.
Definition sorts_backslash := (Type) (\Universe) (Prop) (\Proposition) (\Prop) (\SProp).

(* the empty and unit types *)
Definition void_unit := \Void \Unit (prod \Unit \Unit).
Definition bool_type := \Bool.

(* lists: the parameter stays beside the script L; a qualifier after keeps
   the L and its own text *)
Definition lists := List List Nat.
Definition lists_plus := List.Plus Nat (List.Plus.cons a l).
Definition lists_plus_qualified := List.Pluses List.Plusx List.cons.
Definition lists_backslash := (\List[A]) (\List[\Nat]) (\List A) (List A) (\List[ \List[ A ] ]).
Definition lists_backslash_plus := (\List.Plus[A]) (List.Plus A) (\List.Plus.cons a l).
Definition lists_fixed := \List.Fixed[n, A] \List.Fixed[n12,A] \List.Fixed[1002, A].
Definition lists_fixed_nested := \List.Fixed[N2, \List.Fixed[03, B]].
Definition heterogeneous := \List.Heterogeneous[A, B, C] \List.Heterogeneous[A] \List.Heterogeneous[].
Definition heterogeneous_nested := \List.Heterogeneous[F[A, B], \List.Heterogeneous[C,D]].
Definition lists_backslash_qualified := \List.Pluses \List.Plusx \List.cons.

(* decidable setoids *)
Definition setoids := (\Setoid.Decidable R) (\Setoid.Decidable.T).

(* the number sets; two or three glyphs each where a script is needed *)
Definition naturals := \Nat.
Definition naturals_zero := \Nat0.
Definition integers := \Integer.
Definition integers_pos := \PInteger.
Definition integers_neg := \NInteger.
Definition integers_nonneg := \NonNegInteger.
Definition rationals := \Rational.
Definition rationals_pos := \PRational.
Definition rationals_neg := \NRational.
Definition complexes := \Complex.
Definition reals := \Real.
Definition reals_pos := \PReal.
Definition reals_neg := \NReal.
(* drawn with a qualifier after them: the module of a type is the type *)
Definition sets_qualified := \Bool.and \Nat.add \Nat0.Fast.add \PInteger.of_nat.
Definition sets_fast := \Nat.Fast \Nat0.Fast \Rational.Fast.

(* projections and injections *)
Definition projections := \pi_1 \pi_2 (\pi_1 (\pi_2 p)).
Definition injections := \iota_1 \iota_2 (\pi_1 (\iota_2 x)).


(* ================================================================== *)
(* A7. Names: Greek, Hebrew, primes, modules                          *)
(* ================================================================== *)

(* the Greek letters by backslash name, lower case then upper case *)
Definition greek_1 := \alpha \beta \gamma \delta \epsilon \zeta.
Definition greek_2 := \eta \theta \iota \kappa \lambda \mu.
Definition greek_3 := \nu \xi \omicron \pi \rho \sigma.
Definition greek_4 := \tau \upsilon \phi \chi \psi \omega.
Definition indexed_tau := \tau_{0,9} \tau_{12, 003}.
Definition greek_caps_1 := \Alpha \Beta \Gamma \Delta \Epsilon \Zeta.
Definition greek_caps_2 := \Eta \Theta \Iota \Kappa \Lambda \Mu.
Definition greek_caps_3 := \Nu \Xi \Omicron \Pi \Rho \Sigma.
Definition greek_caps_4 := \Tau \Upsilon \Phi \Chi \Psi \Omega.

(* the Hebrew cardinals by backslash name *)
Definition hebrew_alef := \Alef.
Definition hebrew_bet := \Bet.
Definition hebrew_gimel := \Gimel.
Definition hebrew_dalet := \Dalet.

(* primes stay after the symbol *)
Definition primes := \alpha' \beta'' \Gamma'.
Definition primes_more := Verum' Falsum' \PInteger'.

(* module and section names, after Module, Section and End alike; the last
   two close nothing and must draw the same *)
Module Type Nat.
End Nat.
Section PInteger.
End PInteger.
End Real.


(* ================================================================== *)
(* A8. Binary literals in the fast-nat scope                          *)
(* ================================================================== *)

Definition binary := 1%nat_fast 10%nat_fast 1010%nat_fast (f 11%nat_fast).


(* ================================================================== *)
(* A9. Comments and proofs                                            *)
(* ================================================================== *)

(* comments are drawn like anything else *)
(* here in a comment: forall forsome Verum Falsum \alpha \Omega \Nat \Real *)
(* drawn by name: \because \therefore *)

(* inside a proof the rules apply as in a statement *)
Theorem in_proof : P.
Proof.
  exact (Comparable.min_specification a b).
  exact (fun x => \alpha x).
  elim h.
Qed.


(* ****************************************************************** *)
(* PART B - READ AS WRITTEN                                           *)
(* Every line below must look exactly as it is typed.                 *)
(* ****************************************************************** *)


(* ================================================================== *)
(* B1. Logic                                                          *)
(* ================================================================== *)

(* longer names, the plain word exists, and the bool constructors *)
Definition quantifiers_no := \forsomes \forsome_of.
Definition quantifiers_exists_no := exists existsx exists_of Exists.
Definition lambda_no := fun funext fun_of my_fun Fun funs function \functor \fun_of.
Definition bare_names_no := forall forsome fun Verum Falsum List List.Plus Type Prop.
Definition junctions_no := a \conjs b \disj_all c \Conjunctions \conjunction.
Definition junctions_words_no := Disjunction Conjunction Biimplication Implication Sejunction Abjunction.
Definition xor_no := \sejunction \sejs \veebars \Sejunctions.
Definition negation_no := \Negations \negation \Negation_of \negated.

(* only the two capitalised Latin names are the constants; other spellings
   stay words *)
Definition constants_verum_no := True VERUM Truth.
Definition constants_falsum_no := False FALSUM Falsehood.
Definition constants_no := True False TRUE FALSE VERUM FALSUM Falsums VERUMS verum falsum.
Definition constants_backslash_no := \topology \bottom \verums \falsum \Verums \bot_of.
Definition constants_bool_no := if true then false else true.

Definition conditionals_no := a \conds b \iffy c \cond_of \iff_intro.
Definition conditionals_long_no := \Conditionals \conditional \Abjunctions \abjunction.
Definition biconditional_no := \Biconditionals \biconditional \Biconditional_of.
Definition gates_no := \nots \android \order \xors \nandx \normal \implies_of.

(* the plain words because and therefore are not drawn *)
Definition because_no := Because Therefore BECAUSE therefores because_of M.therefore.
Definition because_words_no := because therefore \Because \therefores \because_of.


(* ================================================================== *)
(* B2. Arrows                                                         *)
(* ================================================================== *)

(* less-than-or-equal, and the longer and doubled spellings *)
Definition arrows_ascii_no := (a <= b) (a --> b) (a ->> b) (a <--> b) (a ||-> b).
Definition arrows_ascii_long_no := (a <-- b) (a <<- b) (a ==> b) (a =>> b) (a <==> b).
(* a notation string is the spelling the parser accepts *)
Notation "a -/> b" := (arrows_ascii_no a b).
(* these keep the not-implies colour *)
Definition struck_no := (a --/> b) (a -/>> b).
Definition mapsto_no := \mapstos \mapsto_of.
Definition latex_arrows_no := \leftarrows \rightarrowof \longrightarrow \Lshx \nearrows.
Definition isomorphic_no := Isomorphic \isomorphic \Isomorphic_to.
Definition into_no := into Into \INTO \into_map \IntoMap.
Definition vertical_no := \uparrows \Up \downarrow_of \Updownarrows \UPARROW.


(* ================================================================== *)
(* B3. Relations                                                      *)
(* ================================================================== *)

(* the spellings the equivalence rules step aside for *)
Definition equiv_no := (a === b) (c ==> d) (e <== f) (g <==> h).
Definition equiv_plain_no := (a = b) (c <= d) (e >= f).

(* the eleven spaced spellings written without spaces, and brackets *)
Definition spaced_tight_no := a[[b]]c [=d=] e(=f=)g G|-A G|=A a<|b|>c a==b.
Definition spaced_brackets_no := (destruct h as [[x y] z]) (f [g [x]]) (intros [= H1 H2]) (=) [=] (<=) [==].

(* bars, angles and doubled triangles that are not triangles *)
Definition triangles_no := (a <|| b) (c ||> d) (e <||> f).
Definition bars_no := (x || y) (a | b) (c |+ d) (e -| f).
Definition angles_no := (a < b) (c > d) (g || h) (i >| j) (k |< m).

(* colons, the field marker and the definition sign *)
Definition colons_no := a :: b :: nil.
Definition colons_runs_no := (a : T) (b ::: c) (d :::: e) (f :- g).
Class Reachable (A : T) : P :=
  { one   :: Reflexive.R A
  ; two    : Transitive.R A }.
Definition assign_no := (y := z) Assignment assign \assignment \Assign \assign_of.

Definition inclusions_no := \subsets \subset_of \supseteqs \sqsubseteq_rel.
Definition comparisons_no := \less_thanx \less_than_or_equal \greater_than_or_equal_tos \less.
Definition much_no := \lll \ggg \llcorner \ll_of.
Definition relations_no := \parallels \bowties \Joins \join \ltimes_of \smiles \frowned.
Definition semidirect_aliases_no := left right \leftmost \right_of.
Definition subgroup_no := \lhds \rhd_of \unlhdx.
Definition setops_no := \capital \cups \sqcaps \cup_of.

(* membership written as plain words *)
Definition membership_no := (belongs_to x s) (contains_member s x).
Definition membership_not_no := (does_not_belong_to x s) (does_not_contain_member s x).
Definition membership_words_no := not_belongs_to belongs_to_set Belongs_to belongs_tox.
Definition membership_contains_words_no := contains not_contains_member Contains_member contains_members.
Definition membership_not_words_no := does_not_contain does_not_belong Does_not_contain_member.
Definition membership_not_more_no := does_not_contain_members no_contain_member not_contain_member.


(* ================================================================== *)
(* B4. Arithmetic and algebra                                         *)
(* ================================================================== *)

Definition arith_no := \subs \substitution \addition \multiply \modulo_of \divide.
Definition arith_more_no := \power \pows \negated \increments \decrement_of \po.
Definition minmax_no := \minimum \maximal \mins \cardinality_of \mid.
Definition functor_no := \maps \apply \approx_of \binding \bind_of pure \purely.
Definition wreath_no := \wrap \wrt \wr_of.
Definition binops_no := \stars \times_of \pmatrix \circs \cdotp \divide.
Definition composition_no := compose compose.strong \composes \compose_strong.
Definition products_no := a \products b (a \coproducts b) \product_of \prods \coprod_of.
Definition bigops_no := \sums \integral \intersection_of \bigcaps \bigoplus_of.
Definition radicals_no := sqrt (cbrt x) Z.sqrt \sqrts \cbrt_of.
Definition radicals_words_no := sqrt_of sqrtx Sqrt M.cbrt cbrt_nat sqrts.

(* carets and other neighbours that are not in the table *)
Definition carets_no := (2 ^ n) (a ^^ b) (a ^^^ b) (a ^^^^ b).
Definition neighbours_no := (a <= b) (a >= b) (a ++ b) (a -- b).


(* ================================================================== *)
(* B5. LaTeX's miscellaneous symbols                                  *)
(* ================================================================== *)

Definition misc_no := \infinity \triangles \primes \squared \iiiint \ellipsis.
Definition infinities_no := inf pinf ninf \info \pinf_bound \ninfinite.
Definition box_no := \box \Boxes \Box_of \boxtimes.
Definition dirac_no := bracket brackets braces brain Bra ketone M.ket ket_of.
Definition dirac_words_no := bra v ket \bracket \kets \Bra \ket_of.


(* ================================================================== *)
(* B6. Types, sorts, number sets and structures                       *)
(* ================================================================== *)

(* the command Proposition keeps its word *)
Proposition sorts_command : True.
Definition sorts_no := \Universes \Propositions \Props \Prop_of SProp \SProp_of.
Definition sorts_qualified_no := Pair Pairs Pair_of M.Type M.Prop Typeclasses Proper Props.

(* Set is also a command *)
Definition void_unit_no := \Empty \Voids \Void_of Empty_set EmptyList unit Units Unit_of M.Unit Emptied.
Definition empty_notation_no := empty \empty_of \emptys.
Definition set_no := Set.
Set Implicit Arguments.
Unset Printing All.
Set Printing All.

Definition lists_backslash_no := \Lists \List_of \list[A].
Definition lists_fixed_no := List.Fixed[n, A] \List.Fixed[, A] \List.Fixed[nX2, A] \List.Fixed[n+1, A] \List.Fixed^{7}[A].
Definition heterogeneous_no := List.Heterogeneous[A, B] "\List.Heterogeneous[A, B]".
Definition lists_no := Lists List_map ListOf list Listed.
Definition setoids_no := Setoid A Setoid.T Setoids Setoid.Decidables M.Setoid.Decidable Types.Typeclass.Setoid.
Definition sets_no := NatX Integer_1 RealNumber PRealX bool Boolean Bools.
Definition old_set_names_no := PosInteger NegInteger PosRational NegRational PosReal NegReal.
Definition bools_no := Bool \Boolean.
Definition bare_types_no := Setoid.Decidable Void Unit Nat Nat0 Integer PInteger NInteger NonNegInteger.
Definition bare_sets_no := Rational PRational NRational Real PReal NReal Complex Nat.Fast Nat0.Fast Rational.Fast.
Definition nat_with_zero_no := NatWithZero \NatWithZero.
Definition slashed_names_no := \Nat0X \PIntegerMap \Setoid.Decidables.
Definition projections_no := \pi_3 \pi_10 \pi_1x \Pi_1 \pi_1_snd M.pi_2 \pi__1.
Definition injections_no := \iota_3 \iota_10 \iota_1x \Iota_1 \iota_1_inl M.iota_2 \iota__1.

Definition bool_structures_no := Bool_and_monoid Bool_or_monoid Bool_xor_monoid.
Definition nat_structures_no := NatWithZero_add_monoid Nat_add_semigroup Nat_mul_monoid Nat_max_monoid Nat_min_semigroup.
Definition cancellation_no := Nat_add_cancellative Nat_mul_cancellative.
Definition commutativity_no := Nat_add_commutative Nat_mul_commutative Nat_min_commutative Nat_max_commutative.
Definition orders_no := Nat_lt_strict_partial_order Nat_lt_strict_total_order Nat_le_total_order.


(* ================================================================== *)
(* B7. Names                                                          *)
(* ================================================================== *)

(* bare names in any case, and longer identifiers *)
Definition names_bare_no := alpha Omega pi Alef Dalet iota_1 pi_1.
Definition hebrew_no := alef bet gimel dalet Alefs Bet_0.
Definition names_longer_no := alpha_conv beta1 betax alphabet.

(* a prime in the middle of a name does not count *)
Definition primes_no := \beta'x \alpha'foo.

(* a qualifier before, or a dotted name after *)
Definition qualified_no := M.alpha M.Verum M.PInteger Core.Deduction.Verum.
Definition qualified_after_no := \alpha.b Verum.b \Alef.b \Omega.b.

(* modules under names that are not drawn *)
Module Bool.
End Bool.
End True.


(* ================================================================== *)
(* B8. Binary literals                                                *)
(* ================================================================== *)

(* not a literal, a decimal digit, and a different scope *)
Definition binary_no := (a + b)%nat_fast 12%nat_fast 10%nat_fast_decimal.


(* ================================================================== *)
(* B9. Strings, records, bullets, prose                               *)
(* ================================================================== *)

(* a notation string is the spelling the parser accepts *)
Notation "~ A" := (Negation A) : jwa_scope.
Reserved Notation "x /\ y".

(* a record literal *)
Definition records_no := {| f := a ; g := b |}.
Definition records_brackets_no := [| xs |] (| ys |) [| (| z |) |].

(* bullets at the start of a proof step *)
Definition bullets := 0.
(*  - reflexivity.
    + exact I.
    * split. *)

(* plain prose: because therefore *)
