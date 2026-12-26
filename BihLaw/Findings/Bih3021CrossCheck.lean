import BihLaw.Defeasible

/-!
# BIH-3021, cross-check (MH-2384)

Written from the claim and the articles' text, before the first formalization was opened.

A party's list has won some seats in the Assembly of Srednjobosanski kanton. The conduct is the choice of the
candidates who get them.
-/

namespace BihLaw.Findings.Bih3021CrossCheck

/-- Who put the list forward (Izborni zakon čl. 13.4). -/
inductive Proposer where
  | registeredParty
  | coalition
  | independentCandidates
  deriving Repr, DecidableEq

/-- A candidate list after the count. Candidates are numbered from 0 in the order of the list. A name struck off after
the count (refused mandate, lost legal capacity: Izborni zakon čl. 4.20) is no longer on it. -/
structure ListResult where
  proposer : Proposer
  /-- The election is for the Assembly of Srednjobosanski kanton. -/
  sbkAssembly : Bool
  /-- The election is for a cantonal assembly (not a municipal council: čl. 13.5 st. 5). -/
  cantonalAssembly : Bool
  candidates : Nat
  /-- Seats the list has won. -/
  seats : Nat
  /-- Valid votes for the list. -/
  listVotes : Nat
  /-- Valid votes for each candidate. -/
  votes : Nat → Nat

/-- Which candidates get a seat. -/
abbrev Elected := Nat → Bool

/-- As many candidates get a seat as the list has won. -/
def FillsSeats (s : ListResult) (e : Elected) : Prop :=
  ((List.range s.candidates).filter e).length = s.seats

/-- 'najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila'. -/
def Reaches20 (s : ListResult) (i : Nat) : Prop := s.listVotes ≤ 5 * s.votes i

/-- Canton čl. 29 st. 1: 'Prije svakih izbora, svaka registrovana stranka objavljuje izbornu listu kandidata.' St. 2:
'Zastupnici u Skupštini Kantona bit će birani s vrha liste te stranke prema broju dobivenih glasova. Zamjene za
zastupnike vrše se od osoba koje slijede na ostatku liste.' The votes the party won give the number of seats; the
persons are taken from the top of the list it published before the election (čl. 28 st. 2: the voter votes for a
party). So nobody is elected past a candidate standing higher on the list. -/
def fromTheTop : Norm ListResult Elected where
  source :=
    { jurisdiction := .canton "Srednjobosanski"
      rank := .constitution
      act := "Ustav Srednjobosanskog kantona"
      gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
      article := "čl. 29 st. 2" }
  scope := fun s => s.sbkAssembly = true ∧ s.proposer = .registeredParty ∧ s.seats ≤ s.candidates
  deontic := .duty fun s e =>
    FillsSeats s e ∧ ∀ i j, i < j → j < s.candidates → e j = true → e i = true

/-- Izborni zakon čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije
među kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih
glasova koje je ta lista dobila, i to dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja glasova. Ako je
pri tome ostalo još mandata …, raspodjela mandata među preostalim kandidatima sa liste vrši se prema njihovom
redoslijedu na listi.' Čl. 13.6 st. 1 uses the same order for a seat that falls vacant. Written as: whoever is elected
while `i` is not, comes before `i` in that order. -/
def twentyPercentFirst : Norm ListResult Elected where
  source :=
    { jurisdiction := .state
      rank := .law
      act := "Izborni zakon Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
      article := "čl. 13.5 st. 4" }
  scope := fun s => (s.cantonalAssembly = true ∨ s.sbkAssembly = true) ∧ s.seats ≤ s.candidates
  deontic := .duty fun s e =>
    FillsSeats s e ∧
      ∀ i j, i < s.candidates → j < s.candidates → e i = false → e j = true →
        (Reaches20 s i → Reaches20 s j ∧ s.votes i ≤ s.votes j) ∧
        (¬ Reaches20 s i → Reaches20 s j ∨ j < i)

/-- A party's list of three candidates wins one seat with 1000 votes; the first candidate has 100 (10 %), the second
500 (50 %), the third 50 (5 %). -/
def witness : ListResult :=
  { proposer := .registeredParty, sbkAssembly := true, cantonalAssembly := true, candidates := 3, seats := 1,
    listVotes := 1000, votes := fun i => if i = 0 then 100 else if i = 1 then 500 else 50 }

/-- **The conflict.** A registered party wins one seat in the Assembly of Srednjobosanski kanton. The first on its
list has 10 % of the list's votes, the second 50 %. By čl. 29 st. 2 of the canton's Constitution the seat goes to the
top of the list, the first; by čl. 13.5 st. 4 of the election law to the second, the only one with 20 %. The norms
belong to two legal orders, and neither gives way in its text. -/
theorem conflict : GenuineConflict fromTheTop twentyPercentFirst := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, ⟨⟨Or.inl rfl, by decide⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro e h
    obtain ⟨⟨hf, htop⟩, _, hord⟩ := h
    have h01 : e 1 = true → e 0 = true := htop 0 1 (by decide) (by decide)
    have h02 : e 2 = true → e 0 = true := htop 0 2 (by decide) (by decide)
    have hs : (([0, 1, 2] : List Nat).filter e).length = 1 := hf
    have h10 : e 1 = false → e 0 = true → False := fun h1 h0 =>
      absurd ((hord 1 0 (by decide) (by decide) h1 h0).1 (by unfold Reaches20 witness; decide)).1
        (by unfold Reaches20 witness; decide)
    cases h0 : e 0 <;> cases h1 : e 1 <;> cases h2 : e 2 <;> simp_all
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: where nobody on the list reaches 20 %, the election law too takes the candidates in the order of the
list: any choice from the top keeps the order of čl. 13.5 st. 4. -/
theorem same_order_if_nobody_reaches_20 (s : ListResult) (e : Elected)
    (hno : ∀ i, i < s.candidates → ¬ Reaches20 s i)
    (htop : ∀ i j, i < j → j < s.candidates → e j = true → e i = true) :
    ∀ i j, i < s.candidates → j < s.candidates → e i = false → e j = true →
      (Reaches20 s i → Reaches20 s j ∧ s.votes i ≤ s.votes j) ∧ (¬ Reaches20 s i → Reaches20 s j ∨ j < i) := by
  intro i j hi hj hei hej
  refine ⟨fun h => absurd h (hno i hi), fun _ => Or.inr ?_⟩
  rcases Nat.lt_trichotomy j i with h | h | h
  · exact h
  · subst h; rw [hei] at hej; cases hej
  · have := htop i j h hj hej
    rw [hei] at this; cases this

end BihLaw.Findings.Bih3021CrossCheck
