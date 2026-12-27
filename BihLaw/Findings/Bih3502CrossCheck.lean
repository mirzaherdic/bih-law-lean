import BihLaw.Defeasible

/-!
# BIH-3502, second formalization (MH-2507)

Written from the claim and the articles alone. A party's list has won seats in the Assembly of Zeničko-dobojski kanton. The
canton's constitution (čl. 29 st. 2, the words of the FBiH Constitution, čl. V.5 st. 4) fills them from the top of the list; the
election law of BiH (čl. 13.5 st. 4) first with the candidates who have at least 20 % of the list's votes, by their votes, and
only then in the order of the list. The same difference decides who replaces a deputy (čl. 29 st. 3; čl. 13.6 st. 1).

Candidates are numbered by their place on the list, from 0.
-/

namespace BihLaw.Findings.Bih3502CrossCheck

/-- Whose list it is (Izborni zakon čl. 13.4). An independent candidate has no list. -/
inductive ListOf where
  | party
  | coalition
  | independents
  deriving Repr, DecidableEq

inductive Body where
  | assemblyOfCanton
  | municipalCouncil
  deriving Repr, DecidableEq

/-- A list after the count. -/
structure Situation where
  body : Body
  listOf : ListOf
  /-- Valid votes of each candidate, in the order of the list. A voter may mark several candidates, or none. -/
  votes : List Nat
  /-- "ukupn[i] broj važećih glasova koje je ta lista dobila". -/
  listVotes : Nat
  /-- Seats the list has won (čl. 13.5 st. 1, 9.5); no more than it has candidates (st. 2). -/
  seats : Nat
  deriving Repr, DecidableEq

/-- Who is given a seat, by place on the list. -/
abbrev Seated := Nat → Bool

def constitution (paragraph : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .constitution, act := "Ustav Zeničko-dobojskog kantona"
    gazette := "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04"
    article := "čl. 29 " ++ paragraph }

def electionLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, \
32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article := article }

def votesOf (s : Situation) (i : Nat) : Nat := s.votes.getD i 0

/-- "najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila". -/
def qualified (s : Situation) (i : Nat) : Prop := s.listVotes ≤ 5 * votesOf s i

/-- `j` comes before `i` under čl. 13.5 st. 4: a candidate with 20 % before one without; among those with 20 % the one with more
votes; among the others the one higher on the list. The paragraph does not order two candidates with 20 % and equal votes. -/
def ahead (s : Situation) (j i : Nat) : Prop :=
  (qualified s j ∧ ¬ qualified s i) ∨ (qualified s j ∧ qualified s i ∧ votesOf s i < votesOf s j) ∨
    (¬ qualified s j ∧ ¬ qualified s i ∧ j < i)

/-- As many candidates are seated as the list has seats. -/
def fills (s : Situation) (c : Seated) : Prop :=
  ((List.range s.votes.length).filter c).length = s.seats

/-- Ustav čl. 29 st. 2: "Poslanici u Skupštini biće birani sa vrha liste te stranke prema broju dobivenih glasova." The list is
the one each "registrirana stranka objavljuje" (st. 1). The votes are the party's: they say how many are taken from the top.
Čl. 28 has the voters elect the deputies "u skladu sa Ustavom Federacije i Zakonom"; it speaks of the ballot, and čl. 29 has no
such words, so no `yields` is set (see `settled_if_it_yields`). -/
def fromTheTop : Norm Situation Seated :=
  { source := constitution "st. 2"
    scope := fun s => s.body = .assemblyOfCanton ∧ s.listOf = .party
    deontic := .duty fun s c => ∀ i, i < s.votes.length → (c i = true ↔ i < s.seats) }

/-- Izborni zakon čl. 13.5 st. 4: "Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije među kandidatima
sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) …, i to dodjelom mandata prema redoslijedu od najvećeg do
najmanjeg broja glasova. Ako je pri tome ostalo još mandata …, raspodjela mandata među preostalim kandidatima sa liste vrši se
prema njihovom redoslijedu na listi." -/
def byVotes : Norm Situation Seated :=
  { source := electionLaw "čl. 13.5 st. 4"
    scope := fun s => s.body = .assemblyOfCanton
    deontic := .duty fun s c => fills s c ∧
      ∀ i j, i < s.votes.length → j < s.votes.length → c i = true → ahead s j i → c j = true }

/-- A party's list has 1000 votes and one seat. Its first candidate has 100 of them (10 %), the second 300 (30 %). -/
def witness : Situation :=
  { body := .assemblyOfCanton, listOf := .party, votes := [100, 300, 50], listVotes := 1000, seats := 1 }

theorem unsettled : ¬ Settled fromTheTop byVotes ∧ ¬ Settled byVotes fromTheTop :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3502.** The one seat belongs to the first on the list under the canton's constitution, and to the second under the
election law. -/
theorem conflict : GenuineConflict fromTheTop byVotes := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled⟩
  intro c ⟨hc, _, hs⟩
  have h0 : c 0 = true := (hc 0 (by decide)).2 (by decide)
  have h1 : c 1 = true := hs 0 1 (by decide) (by decide) h0
    (Or.inl (by simp [qualified, votesOf, witness]))
  exact absurd ((hc 1 (by decide)).1 h1) (by decide)

/-- Each rule can be honoured alone in the witness situation. -/
theorem each_can_be_honoured :
    (∃ c : Seated, ∀ i, i < witness.votes.length → (c i = true ↔ i < witness.seats)) ∧
    (∃ c : Seated, fills witness c ∧
      ∀ i j, i < witness.votes.length → j < witness.votes.length → c i = true → ahead witness j i → c j = true) := by
  refine ⟨⟨fun i => decide (i < 1), fun i _ => by simp [witness]⟩, ⟨fun i => decide (i = 1), by unfold fills; decide, ?_⟩⟩
  intro i j _ hj hi ha
  have hi : i = 1 := by simpa using hi
  subst hi
  simp only [witness, List.length] at hj
  match j, hj with
  | 0, _ => simp [ahead, qualified, votesOf, witness] at ha
  | 1, _ => rfl
  | 2, _ => simp [ahead, qualified, votesOf, witness] at ha

/-! ## The other reading of 'prema broju dobivenih glasova' -/

/-- Čl. 29 st. 2 with the votes read as the candidates' own: whoever has more votes comes first. -/
def fromTheTopByOwnVotes : Norm Situation Seated :=
  { fromTheTop with
    deontic := .duty fun s c => fills s c ∧
      ∀ i j, i < s.votes.length → j < s.votes.length → c i = true → votesOf s i < votesOf s j → c j = true }

/-- The conflict does not rest on whose votes are meant. If the candidates' own votes decide, the rules part where nobody has
20 %: the constitution then seats the second candidate (150 votes), the election law the first (100). -/
theorem conflict_if_own_votes : GenuineConflict fromTheTopByOwnVotes byVotes := by
  refine ⟨{ witness with votes := [100, 150], seats := 1 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨hf, hc⟩, _, hs⟩
  have h01 : c 0 = true → c 1 = true := fun h => hc 0 1 (by decide) (by decide) h (by decide)
  have h10 : c 1 = true → c 0 = true := fun h => hs 1 0 (by decide) (by decide) h
    (Or.inr (Or.inr (by simp [qualified, votesOf, witness])))
  cases h0 : c 0 <;> cases h1 : c 1 <;> simp_all [fills, List.range, List.range.loop]

/-! ## Replacements -/

/-- A deputy elected from the list has lost the mandate for a reason of čl. 1.10 of the election law. -/
structure Vacancy where
  list : Situation
  /-- Places on the list that have had a seat, the vacated one included. -/
  hadSeat : List Nat
  deriving Repr, DecidableEq

def remaining (v : Vacancy) (i : Nat) : Prop := i < v.list.votes.length ∧ i ∉ v.hadSeat

/-- Ustav čl. 29 st. 3: "Zamjene za poslanike vrše se od osoba koje slijede na ostatku liste." The conduct is who gets the seat. -/
def nextOnList : Norm Vacancy Nat :=
  { source := constitution "st. 3"
    scope := fun v => v.list.body = .assemblyOfCanton ∧ v.list.listOf = .party
    deontic := .duty fun v i => remaining v i ∧ ∀ j, remaining v j → i ≤ j }

/-- Izborni zakon čl. 13.6 st. 1: "… mandat se dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona." -/
def nextByVotes : Norm Vacancy Nat :=
  { source := electionLaw "čl. 13.6 st. 1"
    scope := fun v => v.list.body = .assemblyOfCanton
    deontic := .duty fun v i => remaining v i ∧ ∀ j, remaining v j → ¬ ahead v.list j i }

/-- The first candidate (400 of 1000 votes) had the list's only seat under both rules and resigned. The second has 100 votes, the
third 300. The constitution gives the seat to the second, the election law to the third. -/
theorem conflict_replacement : GenuineConflict nextOnList nextByVotes := by
  refine ⟨{ list := { witness with votes := [400, 100, 300] }, hadSeat := [0] },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro i ⟨⟨⟨hi, hn⟩, hc⟩, _, hs⟩
  have h1 : i ≤ 1 := hc 1 ⟨by decide, by decide⟩
  have h0 : i ≠ 0 := fun h => hn (by simp [h])
  have : i = 1 := by omega
  subst this
  exact hs 2 ⟨by decide, by decide⟩ (Or.inl (by simp [qualified, votesOf, witness]))

/-! ## Controls -/

/-- Where nobody has 20 %, seating from the top honours both rules. -/
theorem no_clash_below_threshold (s : Situation) (h : ∀ i, ¬ qualified s i) (i j : Nat)
    (hi : i < s.seats) (ha : ahead s j i) : j < s.seats := by
  rcases ha with ⟨hq, _⟩ | ⟨hq, _⟩ | ⟨_, _, hlt⟩
  · exact absurd hq (h j)
  · exact absurd hq (h j)
  · exact Nat.lt_trans hlt hi

/-- The main objection: if čl. 28 ("u skladu sa … Zakonom") made čl. 29 give way to the election law, the pair would be settled. -/
theorem settled_if_it_yields :
    Settled byVotes { fromTheTop with yields := fun src => src.act = "Izborni zakon Bosne i Hercegovine" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, fromTheTop, byVotes, constitution, electionLaw])
  | posterior => exact absurd h.1 (by simp [SameOrder, fromTheTop, byVotes, constitution, electionLaw])
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3502CrossCheck
