(* A preview of every conceal rule for Rocq, one topic at a time.

   Open it in Neovim and compare: each topic has a line that is drawn and,
   where it matters, a line named `..._no` that must read exactly as it is
   written. :RocqUnconceal shows the file as written and :RocqConceal puts
   the symbols back; nothing is ever rewritten on disk.

   The rules live in lua/jwa/rocq_conceal/, the table of what draws as what
   in rocq.md beside this file. Font samples that need the characters
   themselves are in rocq-conceal-fonts.v. Nothing here is meant to compile. *)


(* ================================================================== *)
(* 1. Logic: quantifiers, connectives, constants, gates                *)
(* ================================================================== *)

(* quantifiers and lambda; `exists` is an ordinary word and is not drawn *)
Theorem quantifiers : forall x, x = x.
Theorem quantifiers_some : forsome y, y = y.
Theorem quantifiers_backslash : forall x, \forall y, forsome z, \forsome w, x = y.
Definition lambda := fun x => fun y => x.
Definition quantifiers_no := \forsomes \forsome_of.
Definition quantifiers_exists_no := exists existsx exists_of Exists.
Definition lambda_no := funext fun_of my_fun Fun funs function.

(* the connectives *)
Theorem connectives : forall a b, a /\ b -> a \/ b.
Theorem connectives_xor : forall a b, a _\/_ b -> a \/ b.
Theorem connectives_neq : forall a b, a <> b \/ a = b.

(* conjunction and disjunction by name: lower case as /\ and \/, capitals
   as the n-ary signs *)
Theorem junctions : forall a b, a \conj b -> a \disj b /\ a \/ b.
Definition junctions_big := \Conjunction x (\Disjunction y) \Conjunction \Disjunction.
Definition junctions_no := a \conjs b \disj_all c \Conjunctions \conjunction.
Definition junctions_words_no := Disjunction Conjunction Biimplication Implication Sejunction Abjunction.

(* exclusive or under three names, beside _\/_ *)
Definition xor := (a \Sejunction b) (a \sej b) (a \veebar b) (a _\/_ b).
Definition xor_no := \sejunction \sejs \veebars \Sejunctions.

(* negation by name, beside ~ *)
Definition negation := (\Negation p) (\neg p) (~ p).
Definition negation_no := \Negations \negation \Negation_of \negated.

(* the constants: only Verum and Falsum, and their backslash names *)
Theorem constants : forall a, ~ a -> a -> Falsum.
Theorem constants_and : Verum /\ ~ Falsum.
Definition constants_backslash := (Verum) (\top) (\Verum) (Falsum) (\bot) (\Falsum).
Definition constants_verum_no := Verum True VERUM Truth.
Definition constants_falsum_no := Falsum False FALSUM Falsehood.
Definition constants_no := True False TRUE FALSE VERUM FALSUM Falsums VERUMS verum falsum.
Definition constants_backslash_no := \topology \bottom \verum \falsum \Verums \bot_of.
Definition constants_bool_no := if true then false else true.

(* conditional and biconditional by name, two cells wide *)
Theorem conditionals : forall a b, (a \cond b) \iff (a -> b) <-> b.
Definition conditionals_long := (a \Conditional b) (a \cond b) (a \Abjunction b) (a -/> b).
Theorem biconditional : forall p q, (p \Biconditional q) \iff (p <-> q).
Definition conditionals_no := a \conds b \iffy c \cond_of \iff_intro.
Definition conditionals_long_no := \Conditionals \conditional \Abjunctions \abjunction.
Definition biconditional_no := \Biconditionals \biconditional \Biconditional_of.

(* the boolean gates; \notin in the second line stays the not-element sign *)
Definition gates := (\not a) (a \and b) (a \or b) (a \xor b) (a \xnor b) (a \nand b) (a \nor b) (a \implies b) (a \nimplies b).
Definition gates_no := \nots \android \order \xors \nandx \normal \implies_of \notin.

(* because and therefore are drawn only by their backslash names *)
Theorem because : forall p q, \because p -> \therefore q.
Definition because_no := Because Therefore BECAUSE therefores because_of M.therefore.
Definition because_words_no := because therefore \Because \therefores \because_of.


(* ================================================================== *)
(* 2. Arrows: two cells wide when horizontal, one when vertical       *)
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

(* not drawn: <= is less-than-or-equal; longer and doubled spellings stay
   whole; a notation string keeps -/> as written *)
Definition arrows_ascii_no := (a <= b) (a --> b) (a ->> b) (a <--> b) (a ||-> b).
Notation "a -/> b" := (arrows_ascii_no a b).
Definition arrows_ascii_long_no := (a <-- b) (a <<- b) (a ==> b) (a =>> b) (a <==> b).

(* the struck-out arrow beside the slash bar, which shares its first two
   characters; the second line keeps the not-implies colour *)
Theorem struck : forall a b, (a -/- b) /\ (a -/> b) /\ (a-/>b) /\ \Abjunction.
Definition struck_no := (a --/> b) (a -/>> b).

(* maps-to by name *)
Definition mapsto := fun x \mapsto f x.
Definition mapsto_no := \mapstos \mapsto_of.

(* LaTeX's arrows: two cells each in the first three lines, one cell in the
   fourth *)
Definition latex_arrows := a \leftarrow b \Leftarrow c \rightarrow d \Rightarrow e \leftrightarrow f \Leftrightarrow g \hookleftarrow h \hookrightarrow i.
Definition latex_arrows_harpoons := a \leftharpoonup b \leftharpoondown c \rightharpoonup d \rightharpoondown e \rightleftharpoons f \leftrightharpoons g \leadsto h \rightsquigarrow i \leftrightsquigarrow j \nearrow k \searrow l \swarrow m \nwarrow n.
Definition latex_arrows_more := a \dashrightarrow b \dashleftarrow c \leftrightarrows d \rightleftarrows e \leftleftarrows f \rightrightarrows g \upuparrows h \downdownarrows i \leftarrowtail j \rightarrowtail k \twoheadleftarrow l \twoheadrightarrow m \Lleftarrow n \Rrightarrow o \looparrowleft p \looparrowright q \curvearrowleft r \curvearrowright s \nleftarrow t \nrightarrow u \nLeftarrow v \nRightarrow w \nleftrightarrow x \nLeftrightarrow y.
Definition latex_arrows_narrow := a \circlearrowleft b \circlearrowright c \Lsh d \Rsh e \upharpoonleft f \upharpoonright g \downharpoonleft h \downharpoonright i.
Definition latex_arrows_no := \leftarrows \rightarrowof \longrightarrow \Lshx \nearrows.

(* the vertical arrows, one cell each *)
Definition vertical := \uparrow \Uparrow \downarrow \Downarrow \updownarrow \Updownarrow.
Definition vertical_no := \uparrows \Up \downarrow_of \Updownarrows \UPARROW.


(* ================================================================== *)
(* 3. Relations                                                       *)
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
Definition equiv_no := (a === b) (c ==> d) (e <== f) (g <==> h).
Definition equiv_plain_no := (a = b) (c <= d) (e >= f).

(* eleven spellings drawn only with whitespace on both sides *)
Definition spaced := a [[ b ]] c =] e (= f =) g |- h |= i <| j |> k == l [= m.
Definition spaced_tight_no := a[[b]]c [=d=] e(=f=)g G|-A G|=A a<|b|>c a==b.
Definition spaced_brackets_no := (destruct h as [[x y] z]) (f [g [x]]) (intros [= H1 H2]) (=) [=] (<=) [==].

(* turnstiles: the longest wins, so ||- is one forces sign *)
Definition turnstile := G |- A.
Definition turnstile_models := G |= A.
Definition turnstile_forces := G ||- A.
Definition turnstile_mixed := a |- b |= c ||- d.

(* triangles, and the bars and angles that are not triangles *)
Definition triangles := a <| b |> c.
Definition triangles_nested := x <| (y |> z) <| w |> v.
Definition triangles_no := (a <|| b) (c ||> d) (e <||> f).
Definition bars_no := (x || y) (a | b) (c |+ d) (e -| f).
Definition angles_no := (a < b) (c > d) (e <- f) (g || h) (i >| j) (k |< m).

(* colons: none drawn; the field marker :: reads as one token *)
Definition colons_no := a :: b :: nil.
Definition colons_runs_no := (a : T) (b ::: c) (d :::: e) (f :- g).
Class Reachable (A : Type) : Prop :=
  { one   :: Reflexive.R A
  ; two    : Transitive.R A }.

(* := is never drawn *)
Definition assign_no := y := z.

(* inclusions by name, beside the bracket spellings that draw the same *)
Theorem inclusions : forall s t, s \subset t -> t \supset s.
Theorem inclusions_eq : forall s t, s \subseteq t -> t \supseteq s -> s (= t.
Theorem inclusions_square : forall s t, s \sqsubset t -> t \sqsupset s -> s [[ t.
Theorem inclusions_square_eq : forall s t, s \sqsubseteq t -> t \sqsupseteq s -> s [= t.
Definition inclusions_no := \subsets \subset_of \supseteqs \sqsubseteq_rel.

(* order relations by name *)
Theorem order : forall a b, a \precedes b \/ b \succeeds a.
Theorem order_eq : forall a b,
  a \precedes_or_equal_to b <-> b \succeeds_or_equal_to a.
Definition comparisons := (a \less_than b) (a \less_than_or_equal_to b) (a \greater_than b) (a \greater_than_or_equal_to b).
Definition comparisons_no := \less_thanx \less_than_or_equal \greater_than_or_equal_tos \less.
Definition much := (a \ll b) (b \gg a).
Definition much_no := \lll \ggg \llcorner \ll_of.

(* more relations *)
Definition relations := (l \parallel m) (R \bowtie S) (R \Join S) (N \ltimes H) (H \rtimes N) (a \smile b) (a \frown b).
Definition relations_no := \parallels \bowties \Joins \join \ltimes_of \smiles \frowned.
Definition subgroup := (N \lhd G) (G \rhd N) (N \unlhd G) (G \unrhd N) (a <| b |> c).
Definition subgroup_no := \lhds \rhd_of \unlhdx.

(* set operations *)
Definition setops := (a \cup b) (a \cap b) (a \sqcup b) (a \sqcap b) (a \union b).
Definition setops_no := \capital \cups \sqcaps \cup_of.

(* membership by plain words is not drawn *)
Theorem membership_no : forall x s, belongs_to x s \/ ~ belongs_to x s.
Theorem membership_contains_no : forall x s, belongs_to x s <-> contains_member s x.
Theorem membership_not_no : forall x s,
  does_not_belong_to x s <-> does_not_contain_member s x.
Definition membership_words_no := not_belongs_to belongs_to_set Belongs_to belongs_tox.
Definition membership_contains_words_no := contains not_contains_member Contains_member contains_members.
Definition membership_not_words_no := does_not_contain does_not_belong Does_not_contain_member.
Definition membership_not_more_no := does_not_contain_members no_contain_member not_contain_member.


(* ================================================================== *)
(* 4. Arithmetic and algebra                                          *)
(* ================================================================== *)

(* the operations by name, beside an ASCII minus *)
Definition arith := (a \add b) (a \sub b) (a - b) (a \mul b) (a \div b) (a \modulo b).
Definition arith_no := \subs \substitution \addition \multiply \modulo_of \divide.
Definition arith_more := (a \pow b) (\negate a) (\increment n) (\decrement n).
Definition arith_more_no := \power \pows \negated \increments \decrement_of \po.

(* min, max and cardinality *)
Definition minmax := (\min x y z) (\max x y) (\cardinality c).
Definition minmax_no := \minimum \maximal \mins \cardinality_of \mid.

(* functor, applicative, monad; \mapsto stays the long maps-to arrow *)
Definition functor := (f \map x) (fs \ap xs) (m \bind f) (\map f x).
Definition functor_no := \maps \apply \approx_of \binding \bind_of \mapsto.

(* the wreath product *)
Definition wreath := G \wr H.
Definition wreath_no := \wrap \wrt \wr_of.

(* binary operators *)
Definition binops := a \ast b \star c \cdot d \circ e \bullet f \bigcirc g \diamond h.
Definition binops_more := a \times b \div c \pm d \mp e.
Definition binops_no := \stars \times_of \pmatrix \circs \cdotp \divide.

(* product and coproduct by name; capitals draw the big signs *)
Theorem products : forall a b, a \product b -> a \coproduct b.
Definition products_big := \Product x (\Coproduct y).
Definition products_no := a \products b (a \coproducts b) \product_of \prods \coprod_of.

(* the big operators *)
Definition bigops := \sum \prod \coprod \int \oint \iint \biguplus \bigcap \bigcup \bigoplus \bigotimes \bigodot \bigvee \bigwedge \bigsqcup.
Definition bigops_no := \sums \integral \intersection_of \bigcaps \bigoplus_of.

(* radicals: the argument stays beside the sign *)
Theorem radicals : forall x, \sqrt (\cbrt x) = \cbrt (\sqrt x).
Definition radicals_no := sqrt (cbrt x) Nat.sqrt Z.sqrt \sqrts \cbrt_of.
Definition radicals_words_no := sqrt_of sqrtx Sqrt M.cbrt cbrt_nat sqrts.

(* carets and other neighbours that are not in the table *)
Definition carets_no := (2 ^ n) (a ^^ b) (a ^^^ b) (a ^^^^ b).
Definition neighbours_no := (a <= b) (a >= b) (a ++ b) (a -- b).


(* ================================================================== *)
(* 5. LaTeX's miscellaneous symbols                                   *)
(* ================================================================== *)

Definition misc := \infty \nabla \partial \eth \clubsuit \diamondsuit \heartsuit \spadesuit.
Definition misc_dots := \cdots \vdots \ldots \ddots \Im \Re \forall \exists \nexists.
Definition misc_letters := \emptyset \varnothing \imath \jmath \ell \iiint \iint \sharp \flat \natural.
Definition misc_more := \Bbbk \bigstar \diagdown \diagup \Diamond \Finv \Game \hbar \hslash.
Definition misc_shapes := \lozenge \mho \prime \square \surd \wp \angle \measuredangle \sphericalangle.
Definition misc_triangles := \complement \triangledown \triangle \vartriangle \blacklozenge \blacksquare.
Definition misc_black := \blacktriangle \blacktriangledown \backprime \circledS.
Definition misc_no := \infinity \triangles \primes \squared \iiiint \ellipsis.

(* \Box and \square are the same white square *)
Definition box := (\Box) (\square).
Definition box_no := \box \Boxes \Box_of \boxtimes.

(* the Dirac brackets by name *)
Theorem dirac : forall v w, \bra v \ket = \bra w \ket.
Definition dirac_no := bracket brackets braces brain Bra ketone M.ket ket_of.
Definition dirac_words_no := bra v ket \bracket \kets \Bra \ket_of.


(* ================================================================== *)
(* 6. Types, sorts, number sets and structures                        *)
(* ================================================================== *)

(* the sorts, bare and by name; the Proposition command keeps its word *)
Definition sorts (A : Type) (P : Prop) := Type -> Prop.
Definition sorts_backslash := (Type) (\Universe) (Prop) (\Proposition) (\Prop).
Definition sorts_no := \Universes \Propositions \Props \Prop_of.
Proposition sorts_command : True.
Definition sorts_qualified_no := Pair Pairs Pair_of M.Type M.Prop Typeclasses Proper Props.

(* the empty and unit types; Set is also a command and is not drawn *)
Definition empty_unit := Empty Unit (prod Unit Unit).
Definition empty_unit_no := Empty_set EmptyList unit Units Unit_of M.Unit Emptied.
Definition set_no := Set.
Set Implicit Arguments.
Unset Printing All.
Set Printing All.

(* lists: the parameter stays beside the script L *)
Definition lists := List List Nat.
Definition lists_plus := List.Plus Nat (List.Plus.cons a l).
Definition lists_plus_qualified := List.Pluses List.Plusx List.cons.
Definition lists_backslash := (\List[A]) (\List[Nat]) (\List A) (List A) (\List[ \List[ A ] ]).
Definition lists_backslash_plus := (\List.Plus[A]) (List.Plus A) (\List.Plus.cons a l).
Definition lists_backslash_qualified := \List.Pluses \List.Plusx \List.cons.
Definition lists_backslash_no := \Lists \List_of \list[A].
Definition lists_no := Lists List_map ListOf list Listed.

(* decidable setoids; Setoid alone is not drawn *)
Definition setoids := (Setoid.Decidable R) (Setoid.Decidable.T).
Definition setoids_no := Setoid A Setoid.T Setoids Setoid.Decidables M.Setoid.Decidable Types.Typeclass.Setoid.

(* the number sets; two or three glyphs each where a script is needed *)
Definition bools := Bool.
Definition naturals := Nat.
Definition naturals_zero := NatWithZero.
Definition integers := Integer.
Definition integers_pos := PosInteger.
Definition integers_neg := NegInteger.
Definition integers_nonneg := NonNegInteger.
Definition rationals := Rational.
Definition rationals_pos := PosRational.
Definition rationals_neg := NegRational.
Definition complexes := Complex.
Definition reals := Real.
Definition reals_pos := PosReal.
Definition reals_neg := NegReal.
(* drawn with a qualifier after them: the module of a type is the type *)
Definition sets_qualified := Bool.and Nat.add NatWithZero.add PosInteger.of_nat.
Definition sets_no := NatX Integer_1 RealNumber PosRealX bool Boolean Bools.

(* projections and injections *)
Definition projections := \pi_1 \pi_2 (\pi_1 (\pi_2 p)).
Definition injections := \iota_1 \iota_2 (\pi_1 (\iota_2 x)).
Definition projections_no := \pi_3 \pi_10 \pi_1x \Pi_1 \pi_1_snd M.pi_2 \pi__1.
Definition injections_no := \iota_3 \iota_10 \iota_1x \Iota_1 \iota_1_inl M.iota_2 \iota__1.

(* algebraic structures, drawn whole *)
Definition monoid_and := Bool_and_monoid.
Definition monoid_or := Bool_or_monoid.
Definition monoid_xor := Bool_xor_monoid.
Definition monoid_add := NatWithZero_add_monoid.
Definition semigroup_add := Nat_add_semigroup.
Definition structures_mixed := Bool_and_monoid /\ Nat_add_semigroup.
Definition structures_qualified := Bool_and_monoid.assoc.
(* a property of a structure: the structure, the models sign, the property *)
Definition property_cancel_add := Nat_add_cancellative.
Definition property_cancel_mul := Nat_mul_cancellative.
Definition monoid_mul := Nat_mul_monoid.
Definition property_comm_add := Nat_add_commutative.
Definition property_comm_mul := Nat_mul_commutative.
Definition property_comm_min := Nat_min_commutative.
Definition property_comm_max := Nat_max_commutative.
Definition monoid_max := Nat_max_monoid.
Definition semigroup_min := Nat_min_semigroup.
(* orders: the property's symbol says which kind of order *)
Definition order_strict_partial := Nat_lt_strict_partial_order.
Definition order_strict_total := Nat_lt_strict_total_order.
Definition order_total := Nat_le_total_order.
Definition structures_no := Bool_and Bool_monoid Bool_and_monoids bool_and_monoid.
Definition structures_add_no := Nat_add Nat_add_semigroups NatWithZero_add nat_add_semigroup.
Definition structures_cancel_no := Nat_add_cancel Nat_add_cancellatives Nat_mul_cancel Nat_div_cancellative.
Definition structures_mul_no := Nat_mul Nat_mul_monoids Nat_mul_semigroup nat_mul_monoid.
Definition structures_comm_no := Nat_add_comm Nat_add_commutatives Nat_div_commutative.
Definition structures_minmax_no := Nat_min Nat_max Nat_min_commutatives Nat_max_comm Nat_max_monoids Nat_min_semigroups.
Definition structures_order_no := Nat_lt Nat_le Nat_lt_strict Nat_le_total Nat_lt_strict_total_orders Nat_ge_total_order.


(* ================================================================== *)
(* 7. Names: Greek, Hebrew, primes, qualifiers, modules               *)
(* ================================================================== *)

(* the Greek letters by backslash name, lower case then upper case *)
Definition greek_1 := \alpha \beta \gamma \delta \epsilon \zeta.
Definition greek_2 := \eta \theta \iota \kappa \lambda \mu.
Definition greek_3 := \nu \xi \omicron \pi \rho \sigma.
Definition greek_4 := \tau \upsilon \phi \chi \psi \omega.
Definition greek_caps_1 := \Alpha \Beta \Gamma \Delta \Epsilon \Zeta.
Definition greek_caps_2 := \Eta \Theta \Iota \Kappa \Lambda \Mu.
Definition greek_caps_3 := \Nu \Xi \Omicron \Pi \Rho \Sigma.
Definition greek_caps_4 := \Tau \Upsilon \Phi \Chi \Psi \Omega.

(* the Hebrew cardinals by backslash name *)
Definition hebrew_alef := \Alef.
Definition hebrew_bet := \Bet.
Definition hebrew_gimel := \Gimel.
Definition hebrew_dalet := \Dalet.

(* the bare names, any case, are not drawn *)
Definition names_bare_no := alpha Omega pi Alef Dalet iota_1 pi_1.
Definition hebrew_no := alef bet gimel dalet Alefs Bet_0.
Definition names_longer_no := alpha_conv beta1 betax alphabet.

(* primes stay after the symbol; a prime in the middle does not count *)
Definition primes := \alpha' \beta'' \Gamma'.
Definition primes_more := Verum' Falsum' PosInteger'.
Definition primes_no := \beta'x \alpha'foo.

(* a qualifier before or a dotted name after keeps the word *)
Definition qualified_no := M.alpha M.Verum M.PosInteger Core.Deduction.Verum.
Definition qualified_after_no := \alpha.b Verum.b \Alef.b \Omega.b.

(* module and section names, after Module, Section and End alike; the last
   two close nothing and must draw the same *)
Module Bool.
End Bool.
Module Type Nat.
End Nat.
Section PosInteger.
End PosInteger.
End True.
End Real.


(* ================================================================== *)
(* 8. Binary literals in the fast-nat scope                           *)
(* ================================================================== *)

Definition binary := 1%nat_fast 10%nat_fast 1010%nat_fast (f 11%nat_fast).
Definition binary_no := (a + b)%nat_fast 12%nat_fast 10%nat_fast_decimal.


(* ================================================================== *)
(* 9. Strings, comments, records, proofs                              *)
(* ================================================================== *)

(* a notation string is the spelling the parser accepts, never drawn *)
Notation "~ A" := (Negation A) : jwa_scope.
Reserved Notation "x /\ y".

(* a record literal reads as written *)
Definition records_no := {| f := a ; g := b |}.
Definition records_brackets_no := [| xs |] (| ys |) [| (| z |) |].

(* bullets at the start of a proof step, not arrows *)
Definition bullets := 0.
(*  - reflexivity.
    + exact I.
    * split. *)

(* comments are drawn like anything else *)
(* here in a comment: forall forsome Verum Falsum \alpha \Omega Nat Real *)
(* plain prose: because therefore; drawn: \because \therefore *)

(* inside a proof the rules apply as in a statement *)
Theorem in_proof : P.
Proof.
  exact (Comparable.min_specification a b).
  elim h.
Qed.
