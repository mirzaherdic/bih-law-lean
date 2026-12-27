import BihLaw.Defeasible

/-!
# BIH-3740, cross-check (MH-2557)

Which candidates of a party's list get its seats in the House of Representatives of the Federation. Formalized from
the articles only, before the first module was opened.

* Ustav Federacije BiH čl. IV.A.3 st. 2: 'Prije svakih izbora, svaka registrirana stranka objavljuje izbornu listu
  kandidata. Izabrani poslanici u Predstavničkom domu iz svake stranke osobe su sa vrha liste te stranke, prema broju
  dobijenih glasova. Zamjene za poslanike vrše se od osoba koje slijede na ostatku liste.'
* Izborni zakon BiH čl. 10.7 st. 2: 'Mandati koje lista dobije raspodjeljuju se među kandidatima sa liste na način
  utvrđen u članu 9.8 stav (2) ovog zakona.'
* Izborni zakon BiH čl. 9.8 st. 2: 'Mandati koje lista dobije raspodjeljuju se najprije među kandidatima sa liste, od
  kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je dobila ta lista i to
  dodjelom mandata redoslijedom od najvećeg do najmanjeg broja glasova. Ako ima još mandata koje treba dodijeliti
  listi, a preostali kandidati su dobili manje od dvadeset procenata (20%) …, raspodjela mandata među preostalim
  kandidatima te liste vrši se prema njihovom redoslijedu na listi.'

Reading. In the Constitution the votes are the party's: the paragraph before says that every voter 'ima pravo glasati
za bilo koju registriranu stranku', so 'prema broju dobijenih glasova' says how many persons are taken from the top,
and the substitutes are those who 'slijede na ostatku liste'. The other reading (each candidate's own votes) is
`conflict_if_own_votes`: the norms collide on it too.
-/

namespace BihLaw.Findings.Bih3740CrossCheck

open BihLaw

/-- Who submitted the list (čl. 10.3 st. 1 Izborni zakon: parties and coalitions; an independent candidate has only a
substitute, st. 2). -/
inductive Submitter where
  | party
  | coalition
  deriving DecidableEq

/-- A candidate list that won seats in the election of the House of Representatives of the Federation. Every candidate
on it may take a seat and wants to. Position 0 is the top of the list. -/
structure ListCount where
  submitter : Submitter
  /-- Published before the election (čl. IV.A.3 st. 2). -/
  published : Bool
  /-- The list for compensatory seats (čl. 4.24, 10.6), filled from its top, not under čl. 10.7 st. 2. -/
  compensatory : Bool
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

/-- The order of čl. 9.8 st. 2: first those with 20 %, by votes from most to fewest; then the rest by place. Equal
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
  article := "čl. IV.A.3 st. 2"

def electionLawSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Izborni zakon Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
  article := "čl. 10.7 st. 2 with čl. 9.8 st. 2"

/-- Čl. IV.A.3 st. 2. Conditions: a list of a registered party ('svaka registrirana stranka', so no coalition),
published before the election. The deputies are the persons at its top, as many as the seats its votes brought. -/
def constitution : Norm ListCount Allocation where
  source := constitutionSource
  scope s := s.submitter = .party ∧ s.published = true
  deontic := .duty (FilledBy higherOnList)

/-- Čl. 10.7 st. 2 with čl. 9.8 st. 2. Conditions: seats a list won in a constituency (compensatory seats have their own
rule, čl. 10.6), and enough candidates to fill them (otherwise čl. 10.7 st. 3 moves the seats to another list). -/
def electionLaw : Norm ListCount Allocation where
  source := electionLawSource
  scope s := s.compensatory = false ∧ s.seats ≤ s.candidates
  deontic := .duty (FilledBy electionLawOrder)

/-- A party's list of three won 1,000 votes and one seat; the candidate at the top has 100 votes of their own (10 %),
the second 400 (40 %), the third 50. A voter may mark up to three candidates or none (čl. 5.14 st. 2). The party stands
in this one constituency only, so its list there is the only list of its candidates. -/
def witness : ListCount where
  submitter := .party
  published := true
  compensatory := false
  candidates := 3
  votes i := if i = 0 then 100 else if i = 1 then 400 else 50
  listVotes := 1000
  seats := 1

theorem collide_witness : Collide constitution electionLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩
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

/-- The other reading of 'prema broju dobijenih glasova': the candidates' own votes decide. -/
def moreOwnVotes (s : ListCount) (j i : Nat) : Prop := s.votes i < s.votes j

def constitutionOwnVotes : Norm ListCount Allocation :=
  { constitution with deontic := .duty (FilledBy moreOwnVotes) }

/-- One seat, 1,000 votes for the list, two candidates with 50 and 150 votes: nobody has 20 %. -/
def witnessBelowFifth : ListCount :=
  { witness with candidates := 2, votes := fun i => if i = 0 then 50 else 150 }

/-- The norms collide on that reading too: where nobody has 20 %, the election law goes by place, not by votes. -/
theorem conflict_if_own_votes : GenuineConflict constitutionOwnVotes electionLaw := by
  refine ⟨witnessBelowFifth, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩,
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

/-- Compensatory seats are outside the election law's rule: there nothing collides. -/
theorem no_collision_compensatory (s : ListCount) (h : s.compensatory = true) :
    ¬ Collide constitution electionLaw s := by
  intro hc
  have := hc.2.1.1.1
  rw [h] at this
  cases this

/-- If the Constitution left the matter to the election law, the pair would be settled. It has no such words: čl. IX.4
st. 1 sends later elections to 'izbornim zakonima koje donese Parlament Federacije', not to a law of the state, and
does not say that they may depart from čl. IV.A.3. -/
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

end BihLaw.Findings.Bih3740CrossCheck
