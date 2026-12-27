import BihLaw.Defeasible

/-!
# BIH-3262, second formalization (MH-2409)

Made from the claim and the articles in `corpus/`, before the first module was opened.

Who gets the seats a party's list won in the Assembly of Kanton 10: the constitution of the canton takes
the persons at the top of the list, and for a vacancy those next on the rest of it; the state
election law first takes the candidates with at least 20 % of the list's valid votes, by their
own votes, and only then follows the order of the list.
-/

namespace BihLaw.Findings.Bih3262CrossCheck

/-- Who stood behind the list. The constitution speaks of registered parties only; the election law
also of coalitions and lists of independent candidates (čl. 13.5 st. 2, 13.6 st. 1). -/
inductive ListOf where
  | registeredParty
  | coalition
  | independents
  deriving DecidableEq

/-- Why seats are to be filled: the results of an election, or the end of a member's mandate,
under čl. 1.10 of the election law (`underArt1_10`) or otherwise. -/
inductive Occasion where
  | election
  | vacancy (underArt1_10 : Bool)
  deriving DecidableEq

/-- Seats that belong to one list and have to be given to its candidates. A candidate is named by
the place on the list, 0 being the top. That the list won the seats (čl. 9.5: quotients, more than
3 % of the ballots) is given. -/
structure Filling where
  /-- The body is the Assembly of Kanton 10. -/
  assemblyOfCanton : Bool
  listOf : ListOf
  occasion : Occasion
  /-- How many candidates the list has. -/
  candidates : Nat
  /-- All valid votes the list received. -/
  listVotes : Nat
  /-- The votes marked for the candidate at each place. -/
  votes : Nat → Nat
  /-- The candidate at this place already has, or had, a seat of this list. -/
  seated : Nat → Bool
  /-- Seats to be given now. -/
  seats : Nat

/-- The candidate at place `i` can still receive a seat. -/
def Filling.Available (s : Filling) (i : Nat) : Prop := i < s.candidates ∧ s.seated i = false

/-- At least twenty per cent of all valid votes of the list. -/
def Filling.Reached (s : Filling) (i : Nat) : Prop := s.listVotes * 20 ≤ s.votes i * 100

/-- The seats go to exactly `s.seats` available candidates, nobody being passed over by someone
who comes after them in the order `before`. The conduct is the list of the places seated. -/
def FilledBy (before : Filling → Nat → Nat → Prop) (s : Filling) (c : List Nat) : Prop :=
  c.length = s.seats ∧ c.Nodup ∧
    ∀ j ∈ c, s.Available j ∧ ∀ i, s.Available i → before s i j → i ∈ c

/-- The order of the list. -/
def listOrder (_ : Filling) (i j : Nat) : Prop := i < j

/-- The order of čl. 13.5 st. 4: those who reached 20 % come before those who did not; among the
former more votes come first (equal votes leave the order open); among the latter the order of the list. -/
def lawOrder (s : Filling) (i j : Nat) : Prop :=
  (s.Reached i ∧ ¬ s.Reached j) ∨ (s.Reached i ∧ s.Reached j ∧ s.votes j < s.votes i) ∨
    (¬ s.Reached i ∧ ¬ s.Reached j ∧ i < j)

def cantonSource : Source :=
  { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96, 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98",
    article := "čl. 21 st. 4" }

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := "čl. 13.5 st. 4; čl. 13.6 st. 1" }

def federationSource : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article := "čl. V.5 st. 4" }

/-- Ustav Hercegbosanske županije čl. 21 st. 4: 'Izabrani zastupnici Skupštine iz svake stranke su
osobe s vrha te stranke, prema broju dobijenih glasova. Zamjene za zastupnike vrši se od osoba koje
slijede na vrhu ostatka liste.' St. 3 has each party publish 'popis svojih kandidata'. The first
sentence is printed without 'liste' and is read with it (st. 3 and 'ostatka liste'); the second
needs no such reading, so the main witness is a vacancy. The rule names no cause of the vacancy. -/
def canton : Norm Filling (List Nat) :=
  { source := cantonSource
    scope := fun s => s.assemblyOfCanton = true ∧ s.listOf = .registeredParty
    deontic := .duty (FilledBy listOrder) }

/-- Izborni zakon BiH čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista
raspodjeljuju se najprije među kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset
procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila, i to dodjelom mandata prema
redoslijedu od najvećeg do najmanjeg broja glasova. Ako je pri tome ostalo još mandata …, raspodjela
mandata među preostalim kandidatima sa liste vrši se prema njihovom redoslijedu na listi.' Čl. 13.6
st. 1: 'Ako mandat kandidata sa liste političke stranke, koalicije, ili nezavisnih kandidata
prestane u skladu sa članom 1.10 ovog zakona, mandat se dodjeljuje sljedećem kandidatu, u skladu sa
članom 13.5 stav (4) ovog zakona.' So for a vacancy the end of the mandate must be one of čl. 1.10. -/
def electionLaw : Norm Filling (List Nat) :=
  { source := lawSource
    scope := fun s => s.assemblyOfCanton = true ∧
      (s.occasion = .election ∨ s.occasion = .vacancy true)
    deontic := .duty (FilledBy lawOrder) }

/-- A list of 25 candidates of a registered party with 1000 votes. The two candidates at places 0
and 1 have 100 (10 %) and 400 (40 %) personal votes, the others none. One seat is to be given. -/
def afterElection : Filling :=
  { assemblyOfCanton := true, listOf := .registeredParty, occasion := .election, candidates := 25,
    listVotes := 1000, votes := fun i => if i = 0 then 100 else if i = 1 then 400 else 0,
    seated := fun _ => false, seats := 1 }

/-- The same list with a third candidate at the top (place 0), who had 500 votes, was elected and
resigned (čl. 1.10 st. 1 t. 1). Of the rest, place 1 has 100 votes and place 2 has 400. -/
def afterResignation : Filling :=
  { assemblyOfCanton := true, listOf := .registeredParty, occasion := .vacancy true, candidates := 25,
    listVotes := 1000,
    votes := fun i => if i = 0 then 500 else if i = 1 then 100 else if i = 2 then 400 else 0,
    seated := fun i => decide (i = 0), seats := 1 }

/-- One seat, two orders: if `i` comes before every other available place in one order and `k` in
the other, and they differ, no distribution honours both. -/
theorem clash {b₁ b₂ : Filling → Nat → Nat → Prop} {s : Filling} {i k : Nat}
    (hs : s.seats = 1) (hik : i ≠ k) (hi : s.Available i) (hk : s.Available k)
    (h₁ : ∀ j, s.Available j → j ≠ i → b₁ s i j) (h₂ : ∀ j, s.Available j → j ≠ k → b₂ s k j)
    (c : List Nat) : ¬ (FilledBy b₁ s c ∧ FilledBy b₂ s c) := by
  intro ⟨⟨hl, _, ha⟩, ⟨_, _, hb⟩⟩
  rw [hs] at hl
  match c, hl with
  | [j], _ =>
    have hj : j ∈ [j] := List.mem_singleton.2 rfl
    have e₁ : j = i := Classical.byContradiction fun hne =>
      hne (List.mem_singleton.1 ((ha j hj).2 i hi (h₁ j (ha j hj).1 hne))).symm
    have e₂ : j = k := Classical.byContradiction fun hne =>
      hne (List.mem_singleton.1 ((hb j hj).2 k hk (h₂ j (hb j hj).1 hne))).symm
    exact hik (e₁.symm.trans e₂)

theorem clash_afterElection (c : List Nat) :
    ¬ (FilledBy listOrder afterElection c ∧ FilledBy lawOrder afterElection c) := by
  refine clash (i := 0) (k := 1) rfl (by decide) ⟨by decide, rfl⟩ ⟨by decide, rfl⟩ ?_ ?_ c
  · intro j _ hj
    exact Nat.pos_of_ne_zero hj
  · intro j _ hj
    refine Or.inl ⟨by simp [Filling.Reached, afterElection], ?_⟩
    by_cases h0 : j = 0
    · simp [Filling.Reached, afterElection, h0]
    · simp [Filling.Reached, afterElection, h0, hj]

theorem clash_afterResignation (c : List Nat) :
    ¬ (FilledBy listOrder afterResignation c ∧ FilledBy lawOrder afterResignation c) := by
  refine clash (i := 1) (k := 2) rfl (by decide) ⟨by decide, rfl⟩ ⟨by decide, rfl⟩ ?_ ?_ c
  · intro j ha hj
    have h0 : j ≠ 0 := by
      intro h
      have := ha.2
      simp [afterResignation, h] at this
    show 1 < j
    omega
  · intro j ha hj
    have h0 : j ≠ 0 := by
      intro h
      have := ha.2
      simp [afterResignation, h] at this
    refine Or.inl ⟨by simp [Filling.Reached, afterResignation], ?_⟩
    by_cases h1 : j = 1
    · simp [Filling.Reached, afterResignation, h1]
    · simp [Filling.Reached, afterResignation, h0, h1, hj]

/-- Neither text gives way to the other, and they belong to two legal orders. -/
theorem unsettled : ¬ Settled canton electionLaw ∧ ¬ Settled electionLaw canton :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The first seat after an election: the constitution gives it to the candidate at the top, the law
to the second on the list, the only one with 20 % of the list's votes. -/
theorem conflict_after_election : GenuineConflictAt canton electionLaw afterElection :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, clash_afterElection⟩, unsettled⟩

/-- A seat vacated by resignation: the constitution gives it to the person next on the list, the law
to the one after, who alone of the rest has 20 % of the list's votes. -/
theorem conflict_after_resignation : GenuineConflictAt canton electionLaw afterResignation :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, clash_afterResignation⟩, unsettled⟩

/-- The witness is the vacancy, where the constitution's words are complete: the member elected from
the top of the list resigned; next on the list is a candidate with 10 % of its votes, after them one with
40 %. The constitution seats the first, the election law the second. `conflict_after_election` proves
the same for the seats after an election. -/
theorem conflict : GenuineConflict canton electionLaw := ⟨_, conflict_after_resignation⟩

/-! ## Controls -/

/-- Ustav FBiH čl. V.5 st. 4 has the same rule for every canton: 'Kantonalni poslanici bit će birani
sa vrha liste te stranke prema broju dobivenih glasova. Zamjene za poslanike vrše se od osoba koje
slijede na ostatku liste.' The canton's text repeats it, so it is not unlawful within the
Federation, and the Federation's own rule meets the election law in the same way. -/
def federation : Norm Filling (List Nat) := { canton with source := federationSource }

theorem conflict_federation : GenuineConflict federation electionLaw :=
  ⟨afterElection, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, clash_afterElection⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- 'Prema broju dobi(je)nih glasova' is read as the votes of the party (čl. 21: a voter votes for a
party), which say how many come from its top. Read as the candidates' own votes it would order them
by those votes alone, without the 20 % of the law. -/
def votesOrder (s : Filling) (i j : Nat) : Prop := s.votes j < s.votes i

/-- Nobody has 20 %: place 0 has 100 votes, place 1 has 150, the others none. -/
def nobodyReached : Filling :=
  { afterElection with votes := fun i => if i = 0 then 100 else if i = 1 then 150 else 0 }

/-- The other reading of those words does not remove the collision after an election: with nobody at
20 % the law follows the list, that reading the votes. -/
theorem conflict_if_by_personal_votes :
    GenuineConflict { canton with deontic := .duty (FilledBy votesOrder) } electionLaw := by
  refine ⟨nobodyReached, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  refine clash (i := 1) (k := 0) rfl (by decide) ⟨by decide, rfl⟩ ⟨by decide, rfl⟩ ?_ ?_
  · intro j _ hj
    by_cases h0 : j = 0
    · simp [votesOrder, nobodyReached, h0]
    · simp [votesOrder, nobodyReached, h0, hj]
  · intro j _ hj
    refine Or.inr (Or.inr ⟨by simp [Filling.Reached, nobodyReached, afterElection], ?_,
      Nat.pos_of_ne_zero hj⟩)
    by_cases h1 : j = 1
    · simp [Filling.Reached, nobodyReached, afterElection, h1]
    · simp [Filling.Reached, nobodyReached, afterElection, h1, hj]

/-- Čl. 21 st. 1 has the voters elect 'sukladno Ustavu Federacije i zakonu'. That is about the vote,
and st. 4 then fix who is elected, so it is not encoded as a clause giving way. If it were one
for st. 4 too, the election law would be applied and nothing would be left. -/
theorem settled_if_st1_yields :
    Settled electionLaw { canton with yields := fun src => src.act = lawSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (show ¬ (cantonSource.jurisdiction = lawSource.jurisdiction) by decide)
  | posterior => exact absurd h.1 (show ¬ (cantonSource.jurisdiction = lawSource.jurisdiction) by decide)
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1
  | superior => exact h.2 rfl

/-- Where no candidate reached 20 %, the two orders agree. -/
theorem same_order_if_nobody_reached {s : Filling} (h : ∀ i, ¬ s.Reached i) (i j : Nat) :
    lawOrder s i j ↔ listOrder s i j := by
  simp [lawOrder, listOrder, h]

end BihLaw.Findings.Bih3262CrossCheck
