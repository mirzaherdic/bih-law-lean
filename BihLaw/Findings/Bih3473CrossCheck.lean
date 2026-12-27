import BihLaw.Defeasible

/-!
# BIH-3473, blind cross-check (MH-2570)

Second formalization, from the claim and the corpus text only. The term of the municipal councillors is four years by the Constitution of the
Federation (čl. VI.3 st. 2) and by the election law (čl. 1.3a st. 2, 13.11), neither with an exception for war or an emergency. The Constitution of Tuzlanski
kanton prolongs it for as long as such a state lasts and at most six months more (čl. 75 st. 3). When the state lasts beyond the end of the four years,
no day can be the last of the term under both.

Time is counted in months from the day the results are published, when the term begins (čl. 1.3a st. 2). A conduct is the month in which the term
is treated as ended.
-/

namespace BihLaw.Findings.Bih3473CrossCheck

/-- The states čl. 75 st. 3 names; 'i' joins them as a list of cases, not as conditions that must all hold. -/
inductive Emergency where
  | war
  | immediateDangerOfWar
  | extraordinaryCircumstances
  deriving DecidableEq, Repr

/-- A member's term and the state the canton is in. -/
structure Situation where
  /-- the member sits in a council in the canton: the municipal or the city council -/
  inBody : Bool
  /-- it is a municipal council; a city council's term is left to its statute (Constitution of the Federation čl. VI.A st. 4) -/
  municipal : Bool
  /-- elected at the last elections, and these were regular ones (after early elections the term is shorter, čl. 14.3 st. 4) -/
  lastRegularElections : Bool
  /-- a ground of čl. 1.10 ended the member's term early (resignation, death, a prison sentence …) -/
  endedEarly : Bool
  emergency : Option Emergency
  /-- the months in which that state begins and ends -/
  starts : Nat
  ends : Nat
  deriving DecidableEq, Repr

/-- The month in which the term ends. -/
abbrev Conduct := Nat

/-- Four years. -/
def fourYears : Nat := 48

/-- The election law of BiH, at the article given. -/
def izborni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

/-- The Constitution of the Federation, at the article given. -/
def ustavFBiH (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

/-- The Constitution of the canton, at the article given. -/
def ustavKantona (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .constitution, act := "Ustav Tuzlanskog kantona"
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 7/97, 3/99; Službene novine Tuzlanskog kantona 13/99, 10/00, 14/02, 6/04, 10/04"
    article }

/-- Čl. 1.10 st. 1: 'Izabranom članu organa vlasti na svim nivoima prestaje mandat prije isteka vremena na koje je izabran …'. It holds at every level,
so it is an exception of all three rules alike. -/
def earlyEnd : Exception Situation := { source := izborni "čl. 1.10 st. 1", holds := fun s => s.endedEarly = true }

/-- čl. 75 st. 3: 'U slučaju ratnog stanja, neposredne ratne opasnosti i vanrednih prilika, mandat članova općinskog i gradskog vijeća izabranih na posljednim
izborima se produžava za vrijeme trajanja tog stanja, a najduže šest mjeseci po prestanku tih okolnosti.'
Read for the case of the claim: the state exists when the four years run out and goes on after them. The term then ends not before the state
does and not later than six months after it. Whether a state that ended earlier prolongs the term too is left open and not used. -/
def prolonged : Norm Situation Conduct where
  source := ustavKantona "čl. 75 st. 3"
  scope s := s.inBody = true ∧ s.lastRegularElections = true ∧ s.emergency ≠ none ∧ s.starts ≤ fourYears ∧ fourYears < s.ends
  exceptions := [earlyEnd]
  deontic := .duty fun s c => s.ends ≤ c ∧ c ≤ s.ends + 6

/-- Constitution of the Federation čl. VI.3 st. 2: 'Mandat članova općinskog vijeća i općinskog načelnika je četiri godine.' No exception anywhere
in that Constitution; read as the length of the term, neither less nor more. Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom', so it
outranks the cantonal constitution; that makes the cantonal rule unlawful where they collide and reconciles nothing. -/
def fourYearsFederal : Norm Situation Conduct where
  source := ustavFBiH "čl. VI.3 st. 2"
  scope s := s.inBody = true ∧ s.municipal = true ∧ s.lastRegularElections = true
  exceptions := [earlyEnd]
  outranks := fun src => src.jurisdiction = .canton "Tuzlanski"
  deontic := .duty fun _ c => c = fourYears

/-- Election law čl. 1.3a st. 2: 'Mandat članova predstavničkih tijela izabranih na redovnim izborima traje četiri godine i teče od dana objavljivanja
rezultata izbora u Službenom glasniku BiH'; čl. 13.11: 'Mandat općinskog vijeća, … gradskog vijeća, … odnosno kantonalne skupštine traje četiri (4)
godine.' For elections that cannot be held the law has its own answer, postponement by at most thirty days (čl. 14.2), and not a longer term. -/
def fourYearsElectionLaw : Norm Situation Conduct where
  source := izborni "čl. 1.3a st. 2; čl. 13.11"
  scope s := s.inBody = true ∧ s.lastRegularElections = true
  exceptions := [earlyEnd]
  deontic := .duty fun _ c => c = fourYears

theorem unsettled : ¬ Settled prolonged fourYearsFederal ∧ ¬ Settled fourYearsFederal prolonged :=
  unsettled_of_order_ne (by simp [prolonged, fourYearsFederal, ustavKantona, ustavFBiH]) (fun h => h) (fun h => h)

theorem unsettled_election_law : ¬ Settled prolonged fourYearsElectionLaw ∧ ¬ Settled fourYearsElectionLaw prolonged :=
  unsettled_of_order_ne (by simp [prolonged, fourYearsElectionLaw, ustavKantona, izborni]) (fun h => h) (fun h => h)

/-- No month ends the term under both rules once the state outlasts the four years. -/
theorem no_common_end {s : Situation} (h : fourYears < s.ends) (c : Conduct) :
    ¬ ((s.ends ≤ c ∧ c ≤ s.ends + 6) ∧ c = fourYears) :=
  fun hc => absurd (Nat.lt_of_lt_of_le h hc.1.1) (by rw [hc.2]; exact Nat.lt_irrefl _)

/-- Every municipal councillor whose term čl. 75 st. 3 prolongs is a case of the conflict. -/
theorem collides_everywhere (s : Situation) (h : prolonged.applies s) (hm : s.municipal = true) :
    GenuineConflictAt prolonged fourYearsFederal s :=
  ⟨⟨h, ⟨⟨h.1.1, hm, h.1.2.1⟩, h.2⟩, no_common_end h.1.2.2.2.2⟩, unsettled⟩

/-- A municipal councillor elected at regular elections. A state of war is declared in the 40th month and lasts to the 60th. (A declared state of war is a fact; the
witness does not need a judgment on what 'vanredne prilike' are.) -/
def witness : Situation :=
  { inBody := true, municipal := true, lastRegularElections := true, endedEarly := false, emergency := some .war, starts := 40, ends := 60 }

theorem witness_prolonged : prolonged.applies witness := by
  refine ⟨by simp [prolonged, witness, fourYears], ?_⟩
  intro e he
  simp only [prolonged, List.mem_singleton] at he
  subst he
  simp [earlyEnd, witness]

/-- **BIH-3473.** By čl. 75 st. 3 the term of `witness` ends between the 60th and the 66th month; by čl. VI.3 st. 2 of the federal
Constitution it ended with the 48th. The Constitution of the Federation stands above that of the canton, which reconciles nothing. -/
theorem conflict : GenuineConflict prolonged fourYearsFederal :=
  ⟨witness, collides_everywhere witness witness_prolonged rfl⟩

/-- The same against the election law, a law of another legal order. -/
theorem conflict_election_law : GenuineConflict prolonged fourYearsElectionLaw :=
  ⟨witness, ⟨witness_prolonged, ⟨⟨rfl, rfl⟩, witness_prolonged.2⟩, no_common_end (by simp [witness, fourYears])⟩, unsettled_election_law⟩

/-- The four years read only as a guarantee: the term is not to be cut short. -/
def fourYearsAsMinimum : Norm Situation Conduct :=
  { fourYearsFederal with deontic := .duty fun _ c => fourYears ≤ c }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_minimum : ¬ GenuineConflict prolonged fourYearsAsMinimum := by
  intro ⟨s, ⟨hp, _, hc⟩, _⟩
  exact hc s.ends ⟨⟨Nat.le_refl _, Nat.le_add_right _ _⟩, Nat.le_of_lt hp.1.2.2.2.2⟩

/-- Control: without such a state the canton prolongs nothing. -/
theorem no_conflict_in_peace (s : Situation) (h : s.emergency = none) : ¬ GenuineConflictAt prolonged fourYearsFederal s :=
  fun hg => hg.1.1.1.2.2.1 h

end BihLaw.Findings.Bih3473CrossCheck
