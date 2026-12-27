import BihLaw.Defeasible

/-!
# BIH-3741, cross-check (MH-2557)

Which candidates of a party's list get its seats in a cantonal assembly. Formalized from
the articles only, before the first module was opened.

* Ustav Federacije BiH čl. V.5 st. 4: 'Prije svakih izbora, svaka registrirana stranka objavljuje izbornu listu
  kandidata. Kantonalni poslanici bit će birani sa vrha liste te stranke prema broju dobivenih glasova. Zamjene za
  poslanike vrše se od osoba koje slijede na ostatku liste.'
* Izborni zakon BiH čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije
  među kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih
  glasova koje je ta lista dobila, i to dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja glasova. Ako
  je pri tome ostalo još mandata …, raspodjela mandata među preostalim kandidatima sa liste vrši se prema njihovom
  redoslijedu na listi.'
* Izborni zakon BiH čl. 13.6 st. 1: 'Ako mandat kandidata sa liste … prestane u skladu sa članom 1.10 ovog zakona,
  mandat se dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona.'

Reading. In the Constitution the votes are the party's: the paragraph before says that every voter 'ima pravo glasati
za bilo koju od registriranih stranki', so 'prema broju dobivenih glasova' says how many persons are taken from the top,
and the substitutes are those who 'slijede na ostatku liste'. The other reading (each candidate's own votes) is
`conflict_if_own_votes`: the norms collide on it too.
-/

namespace BihLaw.Findings.Bih3741CrossCheck

open BihLaw

/-- Who submitted the list (čl. 13.5 st. 2 Izborni zakon). -/
inductive Submitter where
  | party
  | coalition
  | independents
  deriving DecidableEq

/-- A candidate list that won seats in the election of a cantonal assembly. Every candidate
on it may take a seat and wants to. Position 0 is the top of the list. -/
structure ListCount where
  submitter : Submitter
  /-- Published before the election (čl. V.5 st. 4). -/
  published : Bool
  candidates : Nat
  /-- Valid votes of the candidate at each position. -/
  votes : Nat → Nat
  /-- Valid votes of the list. -/
  listVotes : Nat
  /-- Seats the list won. -/
  seats : Nat

/-- An allocation: whether the candidate at a position gets a seat. -/
abbrev Allocation := Nat → Bool

/-- All the list's seats go to its candidates, and nobody is passed over for someone who comes after them in the
order `before`. -/
def FilledBy (before : ListCount → Nat → Nat → Prop) (s : ListCount) (c : Allocation) : Prop :=
  ((List.range s.candidates).filter c).length = s.seats ∧
    ∀ i, i < s.candidates → ∀ j, j < s.candidates → c i = true → c j = false → ¬ before s j i

/-- 'Sa vrha liste': the higher place comes first. -/
def higherOnList (_ : ListCount) (j i : Nat) : Prop := j < i

/-- 'Najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je dobila ta lista.' -/
def ReachesFifth (s : ListCount) (i : Nat) : Prop := s.listVotes ≤ 5 * s.votes i

/-- The order of čl. 13.5 st. 4: first those with 20 %, by votes from most to fewest; then the rest by place. Equal
votes above the threshold are not ordered, as the article does not order them. -/
def electionLawOrder (s : ListCount) (j i : Nat) : Prop :=
  (ReachesFifth s j ∧ ¬ ReachesFifth s i) ∨
    (ReachesFifth s j ∧ ReachesFifth s i ∧ s.votes i < s.votes j) ∨
    (¬ ReachesFifth s j ∧ ¬ ReachesFifth s i ∧ j < i)

def constitutionSource : Source where
  jurisdiction := .fbih
  rank := .constitution
  act := "Ustav Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
  article := "čl. V.5 st. 4"

def electionLawSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Izborni zakon Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
  article := "čl. 13.5 st. 4, čl. 13.6 st. 1"

/-- Čl. V.5 st. 4. Conditions: a list of a registered party ('svaka registrirana stranka', so no coalition),
published before the election. The deputies are the persons at its top, as many as the seats its votes brought. -/
def constitution : Norm ListCount Allocation where
  source := constitutionSource
  scope s := s.submitter = .party ∧ s.published = true
  deontic := .duty (FilledBy higherOnList)

/-- Čl. 13.5 st. 4. Conditions: seats a list (of anyone) won in a cantonal assembly, never more than its candidates
(st. 2: further quotients are disregarded). A canton is one constituency (čl. 1.1a t. 3 b), without compensatory
seats. -/
def electionLaw : Norm ListCount Allocation where
  source := electionLawSource
  scope s := s.seats ≤ s.candidates
  deontic := .duty (FilledBy electionLawOrder)

/-- A party's list of three won 1,000 votes and one seat; the candidate at the top has 100 votes of their own (10 %),
the second 400 (40 %), the third 50. A voter may mark up to three candidates or none (čl. 5.14 st. 2). -/
def witness : ListCount where
  submitter := .party
  published := true
  candidates := 3
  votes i := if i = 0 then 100 else if i = 1 then 400 else 50
  listVotes := 1000
  seats := 1

theorem collide_witness : Collide constitution electionLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show (1 : Nat) ≤ 3 by decide), ?_⟩
  intro c ⟨⟨hn, hc⟩, ⟨_, he⟩⟩
  have hlen : ((List.range 3).filter c).length = 1 := hn
  have h01 := hc 1 (by decide) 0 (by decide)
  have h02 := hc 2 (by decide) 0 (by decide)
  have e01 := he 0 (by decide) 1 (by decide)
  have l10 : electionLawOrder witness 1 0 := by
    left; simp [ReachesFifth, witness]
  cases h0 : c 0 <;> cases h1 : c 1 <;> cases h2 : c 2 <;>
    simp_all [List.range, List.range.loop, higherOnList]

/-- **The conflict.** Witness: `witness`. The Constitution gives the seat to the first on the list, the election law to
the second, who alone has 20 % of the list's votes. The norms belong to two legal orders, and neither yields to the
other, so nothing settles the pair. -/
theorem conflict : GenuineConflict constitution electionLaw :=
  ⟨witness, collide_witness, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## The vacant seat (the last sentence of čl. V.5 st. 4 against čl. 13.6 st. 1) -/

/-- A seat of the list that fell vacant (čl. 1.10), with those of its candidates who already sat. -/
structure Vacancy where
  list : ListCount
  /-- Has a seat, or had the one now vacant. -/
  served : Nat → Bool

/-- The candidate at position `i` is the next in the order `before` among those who have not served. -/
def NextBy (before : ListCount → Nat → Nat → Prop) (v : Vacancy) (i : Nat) : Prop :=
  i < v.list.candidates ∧ v.served i = false ∧
    ∀ j, j < v.list.candidates → v.served j = false → ¬ before v.list j i

/-- 'Zamjene za poslanike vrše se od osoba koje slijede na ostatku liste.' -/
def constitutionVacancy : Norm Vacancy Nat where
  source := constitutionSource
  scope v := constitution.scope v.list
  deontic := .duty (NextBy higherOnList)

/-- 'Mandat se dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4).' -/
def electionLawVacancy : Norm Vacancy Nat where
  source := electionLawSource
  scope v := electionLaw.scope v.list
  deontic := .duty (NextBy electionLawOrder)

/-- One seat; own votes 100, 250, 400 of the list's 1,000. The third had the seat (most votes) and resigned. -/
def vacancyWitness : Vacancy where
  list := { witness with votes := fun i => if i = 0 then 100 else if i = 1 then 250 else 400 }
  served i := i == 2

/-- The vacant seat goes to the first on the list under the Constitution, to the second under the election law. -/
theorem conflict_vacancy : GenuineConflict constitutionVacancy electionLawVacancy := by
  refine ⟨vacancyWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show (1 : Nat) ≤ 3 by decide), ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro i ⟨⟨_, _, hc⟩, ⟨_, _, he⟩⟩
  have hi : i = 0 := Nat.eq_zero_of_not_pos (hc 0 (by decide) (by decide))
  subst hi
  refine he 1 (by decide) (by decide) ?_
  left; simp [ReachesFifth, vacancyWitness, witness]

/-! ## Controls -/

/-- Each norm can be obeyed in the witness: the first gets the seat, or the second does. -/
theorem each_can_be_met :
    FilledBy higherOnList witness (fun i => i == 0) ∧ FilledBy electionLawOrder witness (fun i => i == 1) := by
  refine ⟨⟨by decide, ?_⟩, ⟨by decide, ?_⟩⟩
  · intro i _ j _ hi _ hb
    have : i = 0 := by simpa using hi
    subst this
    exact Nat.not_lt_zero _ hb
  · intro i _ j hj hi hjn hb
    have : i = 1 := by simpa using hi
    subst this
    have hj3 : j < 3 := hj
    have hj' : j = 0 ∨ j = 1 ∨ j = 2 := by omega
    rcases hj' with rfl | rfl | rfl
    · simp [electionLawOrder, ReachesFifth, witness] at hb
    · simp at hjn
    · simp [electionLawOrder, ReachesFifth, witness] at hb

/-- The other reading of 'prema broju dobivenih glasova': the candidates' own votes decide. -/
def moreOwnVotes (s : ListCount) (j i : Nat) : Prop := s.votes i < s.votes j

def constitutionOwnVotes : Norm ListCount Allocation :=
  { constitution with deontic := .duty (FilledBy moreOwnVotes) }

/-- One seat, 1,000 votes for the list, two candidates with 50 and 150 votes: nobody has 20 %. -/
def witnessBelowFifth : ListCount :=
  { witness with candidates := 2, votes := fun i => if i = 0 then 50 else 150 }

/-- The norms collide on that reading too: where nobody has 20 %, the election law goes by place, not by votes. -/
theorem conflict_if_own_votes : GenuineConflict constitutionOwnVotes electionLaw := by
  refine ⟨witnessBelowFifth, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show (1 : Nat) ≤ 2 by decide), ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨hn, hc⟩, ⟨_, he⟩⟩
  have hlen : ((List.range 2).filter c).length = 1 := hn
  have h01 := hc 0 (by decide) 1 (by decide)
  have e10 := he 1 (by decide) 0 (by decide)
  have l01 : electionLawOrder witnessBelowFifth 0 1 := by
    right; right; simp [ReachesFifth, witnessBelowFifth, witness]
  have m10 : moreOwnVotes witnessBelowFifth 1 0 := by simp [moreOwnVotes, witnessBelowFifth, witness]
  cases h0 : c 0 <;> cases h1 : c 1 <;> simp_all [List.range, List.range.loop]

/-- No collision where nobody has 20 %: then both go by place on the list. -/
theorem same_order_below_fifth (s : ListCount) (h : ∀ i, ¬ ReachesFifth s i) (j i : Nat) :
    electionLawOrder s j i ↔ higherOnList s j i := by
  simp [electionLawOrder, higherOnList, h]

/-- If the Constitution left the matter to the election law, the pair would be settled. It has no such words: čl. IX.4
st. 1 sends later elections to 'izbornim zakonima koje donese Parlament Federacije', not to a law of the state, and
does not say that they may depart from čl. V.5. -/
theorem settled_if_left_to_election_law :
    Settled electionLaw { constitution with yields := fun src => src.act = electionLawSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by
      simp [SameOrder, constitution, electionLaw, constitutionSource, electionLawSource])
  | posterior => exact absurd hp.1 (by
      simp [SameOrder, constitution, electionLaw, constitutionSource, electionLawSource])
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih3741CrossCheck
