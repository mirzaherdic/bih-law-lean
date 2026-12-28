import BihLaw.Defeasible

/-!
# BIH-3771: Vice-Presidents of Republika Srpska only from the constituent peoples (Ustav Republike Srpske čl. 83 st. 4) vs no public authority may discriminate (Protocol 12 to the European Convention čl. 1 st. 2; Ustav BiH čl. II st. 4)

Formalized in MH-2647. The result rests on one open term, 'diskriminirati'.

**Ustav Republike Srpske**, čl. 83 st. 4: 'Predsjednik Republike i potpredsjednici Republike direktno se biraju sa liste kandidata za predsjednika Republike Srpske, tako što je za predsjednika izabran kandidat koji ostvari najveći broj glasova, a za
potpredsjednike su izabrani kandidati iz druga dva konstitutivna naroda koji imaju najveći broj glasova iza izabranog predsjednika Republike.' Čl. 80 st. 5: 'Predsjednik ima dva potpredsjednika iz različitih konstitutivnih naroda.' The constituent
peoples are 'Srbi, Bošnjaci i Hrvati' (čl. 1 st. 4, which names the Others beside them). Two seats, one for each of the two other peoples: none is left for the Others. No exception. Izborni zakon BiH čl. 12.3 has the same rule and asks for a
constituent people for the President too, which čl. 83 st. 4 does not say.

**Protocol 12**, čl. 1 st. 2: 'Nikog nijedan organ vlasti ne smije diskriminirati ni po kojem osnovu, kao što je navedeno u stavu 1.'; st. 1 names 'nacionalno ili socijalno porijeklo'. It applies directly and has 'prioritet nad svim ostalim zakonima'
(Ustav BiH čl. II st. 2); bodies in the entities are bound (čl. II st. 6). **Ustav BiH** čl. II st. 4 secures the same 'svim licima … bez diskriminacije'. The right: Izborni zakon čl. 1.4 st. 1 (every citizen of eighteen may be elected).

**Open term.** Whether passing the person over is discrimination depends on an objective and reasonable justification. The Constitutional Court of BiH has answered for these very provisions (U 14/12, 26 March 2015, ustavnisud.ba, read in MH-2647, not in
the corpus): čl. 80 (st. 2 tač. 4 in its numbering) and čl. 83 st. 4 of the Constitution of RS and čl. 12.3 of the election law are contrary to čl. II st. 4 and to Protocol 12 čl. 1 (§§ 62 to 72, 77). It did not annul them (§ 74). Four of nine judges dissented. The judgment
supports the hypothesis and does not replace it.

**A clause that could settle the pair.** Ustav RS čl. 49 st. 3: 'U slučaju različitosti u odredbama o pravima i slobodama između Ustava Republike Srpske i Ustava Bosne i Hercegovine, primjenjuju se one odredbe koje su za pojedinca povoljnije.' It stands
in the part on rights and compares 'odredbe o pravima i slobodama'; čl. 83 stands in the part on the organisation of the Republic and gives a rule on who is elected. So it is not read as reaching čl. 83. An inference: `settled_if_rights_clause_reaches`
proves the other reading.
-/

namespace BihLaw.Findings.Bih3771

/-- An election of the President and Vice-Presidents, once the votes are counted. The elected President is a member of a constituent people. The three candidates after the President who matter: the best placed of each of the two other constituent peoples, and
a third candidate, the `rival`. -/
structure Election where
  /-- votes of the best placed candidate of the first of the two other constituent peoples -/
  votesFirst : Nat
  /-- votes of the best placed candidate of the second one -/
  votesSecond : Nat
  /-- votes of the rival -/
  votesRival : Nat
  /-- the rival is one of the Others: a member of a national minority, or a person who declares as none of the three peoples -/
  rivalIsOther : Bool
  /-- the rival is a citizen of eighteen on the voters' register (Izborni zakon čl. 1.4), validly on the list, under none of the law's bans -/
  rivalEligible : Bool
  deriving Repr, DecidableEq

/-- Whom the election commission declares elected as Vice-President. -/
structure Declared where
  first : Bool
  second : Bool
  rival : Bool
  deriving Repr, DecidableEq

/-- The rival is passed over: not declared, while a candidate with fewer votes is. -/
def PassedOver (s : Election) (c : Declared) : Prop :=
  c.rival = false ∧ ((c.first = true ∧ s.votesFirst < s.votesRival) ∨ (c.second = true ∧ s.votesSecond < s.votesRival))

def rsSource : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05", article := "čl. 83 st. 4, čl. 80 st. 5" }

def electionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24", article := "čl. 12.3" }

def protocolSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Protokol broj 12 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 8/03", article := "čl. 1 st. 2" }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09", article := "čl. II st. 4" }

/-- `Holds`: passing the rival over in this election because they belong to no constituent people is discrimination. -/
def discrimination : OpenTerm Election :=
  { term := "diskriminirati", source := protocolSource
    decidedBy := "the court: the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text names grounds and does not say when a difference has an objective and reasonable justification" }

/-- Ustav RS čl. 83 st. 4 with čl. 80 st. 5 (quoted above). Every election after the first, whose single Vice-President (st. 1) is past. Compliant: the best placed candidates of the two other constituent peoples are declared, and nobody else, since there are two
Vice-Presidents. -/
def fromConstituentPeoples : Norm Election Declared :=
  { source := rsSource
    scope := fun _ => True
    deontic := .duty fun _ c => c.first = true ∧ c.second = true ∧ c.rival = false }

/-- Izborni zakon čl. 12.3: among the best placed candidates of each constituent people, the second and third become Vice-Presidents. The same result here, the President being of a constituent people. -/
def lawFromConstituentPeoples : Norm Election Declared := { fromConstituentPeoples with source := electionSource }

/-- Protocol 12 čl. 1 st. 2 (quoted above), for the body that declares the result. Conditions: the rival is one of the Others and eligible, and passing them over for that reason would be discrimination. Compliant: the rival is not passed over. What the body should
do instead is left open. `outranks` covers laws only, as 'prioritet nad svim ostalim zakonima' does (Ustav BiH čl. II st. 2). -/
def noDiscrimination : Norm Election Declared :=
  { source := protocolSource
    scope := fun s => s.rivalIsOther = true ∧ s.rivalEligible = true ∧ discrimination.Holds s
    outranks := fun src => src.rank = .law
    deontic := .duty fun s c => ¬ PassedOver s c }

/-- Ustav BiH čl. II st. 4 with st. 6 (quoted above), the same duty. -/
def constitutionalDuty : Norm Election Declared := { noDiscrimination with source := constitutionSource, outranks := fun _ => False }

/-- The rival, one of the Others, has 90,000 votes; the best placed candidates of the two other peoples have 60,000 and 20,000. Invented figures. -/
def witness : Election := { votesFirst := 60000, votesSecond := 20000, votesRival := 90000, rivalIsOther := true, rivalEligible := true }

theorem collides {n m : Norm Election Declared} (hn : n.applies witness) (hm : m.applies witness)
    (dn : n.deontic = fromConstituentPeoples.deontic) (dm : m.deontic = noDiscrimination.deontic) : Collide n m witness := by
  refine ⟨hn, hm, ?_⟩
  rw [dn, dm]
  exact fun c hc => hc.2 ⟨hc.1.2.2, Or.inl ⟨hc.1.1, by decide⟩⟩

/-- The witness in words: a candidate who declares as Roma comes second to the elected President, before every candidate of the two other constituent peoples. The Constitution of RS has those two declared Vice-Presidents and the runner-up left out for belonging
to neither people. If that is discrimination, Protocol 12 forbids the commission to do so. No declaration meets both. Two legal orders, neither norm yielding: nothing settles the pair. -/
theorem conflict (h : discrimination.Holds witness) : GenuineConflict fromConstituentPeoples noDiscrimination :=
  ⟨witness, collides (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩) rfl rfl,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against čl. II st. 4 of the Constitution of BiH. -/
theorem conflict_constitution (h : discrimination.Holds witness) : GenuineConflict fromConstituentPeoples constitutionalDuty :=
  ⟨witness, collides (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩) rfl rfl,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The election law's own rule against čl. II st. 4: a law below the Constitution of BiH. -/
theorem conflict_law (h : discrimination.Holds witness) : GenuineConflict lawFromConstituentPeoples constitutionalDuty :=
  ⟨witness, collides (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩) rfl rfl,
    unsettled_of_rank_ne (fun hr => Rank.noConfusion hr) (fun hy => hy) (fun hy => hy)⟩

/-- The Constitution of BiH is the norm to apply (čl. III st. 3 b). That does not cure the text of the Constitution of RS. -/
theorem constitution_superior : PrevailsBy .superior constitutionalDuty fromConstituentPeoples :=
  ⟨Or.inr (Or.inl ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩), fun h => h⟩

/-! ## Controls -/

/-- If the difference has a sufficient reason, so that it is no discrimination, nothing collides. -/
theorem no_collision_if_justified (s : Election) (h : ¬ discrimination.Holds s) :
    ¬ Collide fromConstituentPeoples noDiscrimination s :=
  fun hc => h hc.2.1.1.2.2

/-- Nothing collides when the rival has no more votes than either candidate the rule elects: the votes, not origin, leave them out. -/
theorem no_collision_if_fewer_votes (s : Election) (h1 : s.votesRival ≤ s.votesFirst) (h2 : s.votesRival ≤ s.votesSecond) :
    ¬ Collide fromConstituentPeoples noDiscrimination s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨true, true, false⟩ ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro ⟨_, hp⟩
  cases hp with
  | inl h => exact Nat.not_lt.2 h1 h.2
  | inr h => exact Nat.not_lt.2 h2 h.2

/-- The reading not taken: čl. 49 st. 3 of the Constitution of RS reaches čl. 83 st. 4 and gives way to the more favourable law of the state. -/
def withRightsClause : Norm Election Declared := { fromConstituentPeoples with yields := fun src => src.jurisdiction = .state }

/-- On that reading the Constitution of RS itself settles the pair, against the Constitution of BiH and against the Protocol. -/
theorem settled_if_rights_clause_reaches :
    Settled constitutionalDuty withRightsClause ∧ Settled noDiscrimination withRightsClause := by
  have key : ∀ m : Norm Election Declared, m.source.jurisdiction = .state → (∀ src, ¬ m.yields src) →
      Settled m withRightsClause := by
    intro m hj hy
    have hne : withRightsClause.source.jurisdiction ≠ m.source.jurisdiction := by
      rw [hj]; exact fun h => Jurisdiction.noConfusion h
    refine ⟨⟨.express, rfl, Or.inl hj⟩, ?_⟩
    intro β hp
    cases β with
    | specialis => exact hne hp.1
    | posterior => exact hne hp.1
    | superior =>
      rcases hp.1 with h | h | h
      · exact hne h.1
      · exact Jurisdiction.noConfusion h.1
      · exact h
    | express =>
      cases hp with
      | inl h => exact hy _ h
      | inr h => exact h.1
  exact ⟨key _ rfl (fun _ h => h), key _ rfl (fun _ h => h)⟩

end BihLaw.Findings.Bih3771
