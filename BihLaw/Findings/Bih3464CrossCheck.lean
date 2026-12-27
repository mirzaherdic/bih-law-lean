import BihLaw.Defeasible

/-!
# BIH-3464, cross-check (MH-2510)

Which candidates of a party's list get the seats the list won in the Assembly of Unsko-sanski kanton. Written from the
articles and the claim alone, before the first module was opened. After the comparison the condition that
the list has candidates enough was written into both norms.
-/

namespace BihLaw.Findings.Bih3464CrossCheck

inductive ListKind where
  | party
  | coalition
  | independents
  deriving DecidableEq

inductive Body where
  | assemblyOfUsk
  | otherCantonalAssembly
  | other
  deriving DecidableEq

structure Case where
  body : Body
  list : ListKind
  /-- The number of candidates on the list; the places are 0, 1, …, from the top. -/
  candidates : Nat
  /-- Valid votes of the candidate in each place. -/
  votes : Nat → Nat
  /-- All valid votes of the list (also those given to the list alone). -/
  listVotes : Nat
  /-- Seats the list won, already counted by its votes (Izborni zakon čl. 9.5, 13.5 st. 1), and still to be filled. -/
  seats : Nat
  /-- Candidates who already have a seat of the list or have left it (empty at the first distribution). -/
  used : List Nat

/-- The candidates who get the seats. -/
abbrev Award := List Nat

/-- An award fills the seats with candidates of the list, each once, by the order `before`: whoever gets one, all
free candidates ranked before them get one too. -/
def ByOrder (before : Nat → Nat → Prop) (s : Case) (c : Award) : Prop :=
  c.Nodup ∧ c.length = s.seats ∧ (∀ i ∈ c, i < s.candidates ∧ i ∉ s.used) ∧
    ∀ i ∈ c, ∀ j, j < s.candidates → j ∉ s.used → before j i → j ∈ c

/-- At least 20 % of all valid votes of the list. -/
def Qualified (s : Case) (i : Nat) : Prop := s.listVotes ≤ 5 * s.votes i

/-- The list has free candidates enough for its seats (otherwise Izborni zakon čl. 13.5 st. 2 applies). -/
def EnoughCandidates (s : Case) : Prop := s.seats + s.used.length ≤ s.candidates

instance (s : Case) : Decidable (EnoughCandidates s) := inferInstanceAs (Decidable (_ ≤ _))

/-- Čl. 13.5 st. 4: first those with 20 %, from the most to the fewest votes, then the rest by their place. -/
def lawOrder (s : Case) (j i : Nat) : Prop :=
  (Qualified s j ∧ ¬ Qualified s i) ∨ (Qualified s j ∧ Qualified s i ∧ s.votes i < s.votes j) ∨
    (¬ Qualified s j ∧ ¬ Qualified s i ∧ j < i)

/-- Constitution of the canton čl. V.A.4 st. 2: "Prije svakih izbora svaka registrirana stranka objavljuje izbornu listu
kandidata. Poslanici će biti birani s vrha liste stranke prema broju dobivenih glasova; zamjene za poslanike obavljaju se
od osoba koje slijede na ostatku liste." Conditions: the canton's Assembly; the list of a party. The number of votes
won is the party's and says how many are elected from the top; that the substitutes are those who 'slijede na ostatku
liste' shows that the places of the list are the order. (FBiH Constitution čl. V.5 st. 4 has the same words.) -/
def topOfList : Norm Case Award where
  source := ⟨.canton "Unsko-sanski", .constitution, "Ustav Unsko-sanskog kantona",
    "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst), 11/04", "čl. V.A.4 st. 2"⟩
  scope s := s.body = .assemblyOfUsk ∧ s.list = .party ∧ EnoughCandidates s
  deontic := .duty (ByOrder fun j i => j < i)

/-- Izborni zakon BiH čl. 13.5 st. 4: "Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije
među kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova
koje je ta lista dobila, i to dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja glasova. Ako je pri tome
ostalo još mandata …, raspodjela mandata među preostalim kandidatima sa liste vrši se prema njihovom redoslijedu na
listi." Čl. 13.6 st. 1: a seat that falls free goes to the next candidate by the same rule. Condition: any list for a
cantonal assembly. -/
def votesFirst : Norm Case Award where
  source := ⟨.state, .law, "Izborni zakon Bosne i Hercegovine",
    "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    "čl. 13.5 st. 4; čl. 13.6 st. 1"⟩
  scope s := (s.body = .assemblyOfUsk ∨ s.body = .otherCantonalAssembly) ∧ EnoughCandidates s
  deontic := .duty fun s c => ByOrder (lawOrder s) s c

theorem unsettled : ¬ Settled topOfList votesFirst ∧ ¬ Settled votesFirst topOfList :=
  unsettled_of_order_ne (by simp [topOfList, votesFirst]) id id

/-- One seat; the first two candidates have 100 and 300 of the list's 1000 votes. -/
def witness : Case where
  body := .assemblyOfUsk
  list := .party
  candidates := 2
  votes i := if i = 0 then 100 else 300
  listVotes := 1000
  seats := 1
  used := []

/-- Two candidates cannot both take one seat. -/
theorem one_seat {c : Award} {i j : Nat} (h : c.length = 1) (hi : i ∈ c) (hj : j ∈ c) : i = j := by
  match c, h with
  | [x], _ => rw [List.mem_singleton.1 hi, List.mem_singleton.1 hj]

theorem some_seat {c : Award} (h : c.length = 1) : ∃ i, i ∈ c := by
  match c, h with
  | [x], _ => exact ⟨x, List.mem_singleton.2 rfl⟩

/-- **BIH-3464, second formalization**: the first distribution. In `witness` the constitution gives the seat to the
first on the list, the state law to the second, who alone has 20 % of the list's votes (30 %). -/
theorem conflict : GenuineConflict topOfList votesFirst := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩, ?_⟩,
    unsettled⟩
  rintro c ⟨⟨_, hl, hin, htop⟩, ⟨_, _, _, hlaw⟩⟩
  have hl : c.length = 1 := hl
  obtain ⟨i, hi⟩ := some_seat hl
  have hlt : i < 2 := (hin i hi).1
  have h0 : 0 ∈ c := by
    by_cases h : i = 0
    · exact h ▸ hi
    · exact htop i hi 0 (by decide) (by simp [witness]) (Nat.pos_of_ne_zero h)
  have h1 : 1 ∈ c := hlaw 0 h0 1 (by decide) (by simp [witness])
    (Or.inl ⟨by simp [Qualified, witness], by simp [Qualified, witness]⟩)
  exact absurd (one_seat hl h0 h1) (by decide)

/-- A seat that fell free: the first of three candidates (500 of 1000 votes) had it under both rules; the second has 100
votes, the third 300. -/
def vacancy : Case where
  body := .assemblyOfUsk
  list := .party
  candidates := 3
  votes i := if i = 0 then 500 else if i = 1 then 100 else 300
  listVotes := 1000
  seats := 1
  used := [0]

/-- The same for the substitute: the constitution calls the second, who follows on the list; the state law the third. -/
theorem conflict_substitute : GenuineConflict topOfList votesFirst := by
  refine ⟨vacancy, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩, ?_⟩,
    unsettled⟩
  rintro c ⟨⟨_, hl, hin, htop⟩, ⟨_, _, _, hlaw⟩⟩
  have hl : c.length = 1 := hl
  obtain ⟨i, hi⟩ := some_seat hl
  have hne : i ≠ 0 := fun h => (hin i hi).2 (by simp [vacancy, h])
  have h1 : 1 ∈ c := by
    by_cases h : i = 1
    · exact h ▸ hi
    · exact htop i hi 1 (by decide) (by simp [vacancy]) (by omega)
  have h2 : 2 ∈ c := hlaw 1 h1 2 (by decide) (by simp [vacancy])
    (Or.inl ⟨by simp [Qualified, vacancy], by simp [Qualified, vacancy]⟩)
  exact absurd (one_seat hl h1 h2) (by decide)

/-- The other reading of 'prema broju dobivenih glasova': the votes are the candidate's, and the seats go by them. -/
def byCandidateVotes : Norm Case Award :=
  { topOfList with deontic := .duty fun s c => ByOrder (fun j i => s.votes i < s.votes j) s c }

/-- One seat; the candidates have 100 and 150 of 1000 votes, both below 20 %. -/
def belowThreshold : Case where
  body := .assemblyOfUsk
  list := .party
  candidates := 2
  votes i := if i = 0 then 100 else 150
  listVotes := 1000
  seats := 1
  used := []

/-- Control: on that reading the norms still collide, the other way round, where nobody has 20 %: the constitution would
seat the second, the state law seats the first. The conflict does not rest on whose votes are meant. -/
theorem conflict_if_candidate_votes : GenuineConflict byCandidateVotes votesFirst := by
  refine ⟨belowThreshold, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩, ?_⟩,
    unsettled_of_order_ne (by simp [byCandidateVotes, topOfList, votesFirst]) id id⟩
  rintro c ⟨⟨_, hl, hin, hvotes⟩, ⟨_, _, _, hlaw⟩⟩
  have hl : c.length = 1 := hl
  obtain ⟨i, hi⟩ := some_seat hl
  have hlt : i < 2 := (hin i hi).1
  have h1 : 1 ∈ c := by
    by_cases h : i = 1
    · exact h ▸ hi
    · have h0 : i = 0 := by omega
      subst h0
      exact hvotes 0 hi 1 (by decide) (by simp [belowThreshold]) (by simp [belowThreshold])
  have h0 : 0 ∈ c := hlaw 1 h1 0 (by decide) (by simp [belowThreshold])
    (Or.inr (Or.inr ⟨by simp [Qualified, belowThreshold], by simp [Qualified, belowThreshold], by decide⟩))
  exact absurd (one_seat hl h0 h1) (by decide)

/-- Each rule alone can be met in `witness`: the collision is between them. -/
theorem each_satisfiable : ByOrder (fun j i => j < i) witness [0] ∧ ByOrder (lawOrder witness) witness [1] := by
  refine ⟨⟨by simp, rfl, by simp [witness], ?_⟩, ⟨by simp, rfl, by simp [witness], ?_⟩⟩
  · intro i hi j _ _ h
    cases List.mem_singleton.1 hi
    exact absurd h (Nat.not_lt_zero j)
  · intro i hi j hj _ h
    cases List.mem_singleton.1 hi
    have hj : j < 2 := hj
    by_cases hj0 : j = 0
    · subst hj0
      simp [lawOrder, Qualified, witness] at h
    · have : j = 1 := by omega
      simp [this]

end BihLaw.Findings.Bih3464CrossCheck
