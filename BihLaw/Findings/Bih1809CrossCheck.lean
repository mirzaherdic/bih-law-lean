import BihLaw.Defeasible

/-!
# BIH-1809, cross-check: the term of the deputies of the HNK Assembly

Second formalization, made from the articles' text without the first (MH-1695). Ustav HNK čl. 24 gives the
deputies of the canton's Assembly two years; Ustav FBiH čl. V.5 st. 2 and the state election law (čl. 1.3a
st. 2, čl. 13.11) give the same deputies four.
-/

namespace BihLaw.Findings.Bih1809CrossCheck

/-- How the deputies came to office. -/
inductive Election where
  | regular
  | early
  deriving Repr, DecidableEq

/-- Deputies of a canton's legislature after an election. -/
structure Situation where
  /-- The body is the Assembly of Hercegovačko-neretvanski kanton ('Skupština', Ustav HNK čl. 21), hence a
  canton's legislature in the sense of Ustav FBiH čl. V.5 and a 'kantonalna skupština' of the election law. -/
  assemblyOfHNK : Bool
  /-- Regular ('redovni izbori') or early elections ('prijevremeni izbori'). -/
  election : Election
  /-- The Assembly was dissolved during the term (Ustav HNK čl. 38 st. 4 and 5; Izborni zakon čl. 14.3 st. 1). -/
  dissolved : Bool
  /-- The deputy's own mandate ended for a reason of Izborni zakon čl. 1.10 (resignation, death, …). -/
  endedEarly : Bool
  deriving Repr, DecidableEq

/-- The conduct: the length, in months, of the term for which the deputies hold office. -/
abbrev Months := Nat

/-- The canton's legal order. -/
def hnk : Jurisdiction := .canton "Hercegovačko-neretvanski"

/-- A provision of the canton's Constitution. -/
def ustavHNK (article : String) : Source :=
  { jurisdiction := hnk, rank := .constitution, act := "Ustav Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
    article := article }

/-- A provision of the Constitution of the Federation of BiH. -/
def ustavFBiH (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Ustav FBiH čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim ustavom." The Constitution of the
Federation has priority over a canton's constitution. -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = hnk ∧ src.rank = .constitution

/-- A provision of the election law of BiH. -/
def izborniZakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article := article }

/-- Ustav HNK čl. 38 st. 4 and 5: the governor may or must dissolve the Assembly; its deputies' term ends. -/
def dissolutionHNK : Exception Situation :=
  { source := ustavHNK "čl. 38 st. 4 i 5", holds := fun s => s.dissolved = true }

/-- Izborni zakon čl. 14.3 st. 1: "Ako je neki izabrani organ raspušten, odnosno ako mu prestane mandat u
skladu s ustavom i zakonom, …". -/
def dissolution : Exception Situation :=
  { source := izborniZakon "čl. 14.3 st. 1", holds := fun s => s.dissolved = true }

/-- Izborni zakon čl. 1.10 st. 1: "Izabranom članu organa vlasti na svim nivoima prestaje mandat prije
isteka vremena na koje je izabran: …". -/
def earlyEnd : Exception Situation :=
  { source := izborniZakon "čl. 1.10 st. 1", holds := fun s => s.endedEarly = true }

/-- Izborni zakon čl. 14.3 st. 4: "Mandat članova organa izabranih na prijevremenim izborima traje do isteka
tekućeg mandata organa izabranih na redovnim izborima." -/
def earlyElection : Exception Situation :=
  { source := izborniZakon "čl. 14.3 st. 4", holds := fun s => s.election = .early }

/-- Ustav HNK čl. 24: "Poslanici u Skupštini imaju dvogodišnji mandat." -/
def twoYears : Norm Situation Months :=
  { source := ustavHNK "čl. 24"
    scope := fun s => s.assemblyOfHNK = true
    exceptions := [dissolutionHNK, earlyEnd, earlyElection]
    deontic := .duty fun _ m => m = 24 }

/-- Ustav FBiH čl. V.5 st. 2: "Poslanici u zakonodavnom tijelu kantona imaju mandat četiri godine." -/
def fourYears : Norm Situation Months :=
  { source := ustavFBiH "čl. V.5 st. 2"
    scope := fun s => s.assemblyOfHNK = true
    exceptions := [dissolution, earlyEnd, earlyElection]
    outranks := overCantonConstitution
    deontic := .duty fun _ m => m = 48 }

/-- Izborni zakon BiH čl. 1.3a st. 2: "Mandat članova predstavničkih tijela izabranih na redovnim izborima
traje četiri godine i teče od dana objavljivanja rezultata izbora u Službenom glasniku BiH." -/
def fourYearsRegular : Norm Situation Months :=
  { source := izborniZakon "čl. 1.3a st. 2"
    scope := fun s => s.assemblyOfHNK = true ∧ s.election = .regular
    exceptions := [dissolution, earlyEnd]
    deontic := .duty fun _ m => m = 48 }

/-- Izborni zakon BiH čl. 13.11: "Mandat općinskog vijeća, skupštine općine, gradskog vijeća, skupštine
grada, odnosno kantonalne skupštine traje četiri (4) godine." -/
def fourYearsAssembly : Norm Situation Months :=
  { source := izborniZakon "čl. 13.11"
    scope := fun s => s.assemblyOfHNK = true
    exceptions := [dissolution, earlyEnd, earlyElection]
    deontic := .duty fun _ m => m = 48 }

/-- Deputies of the HNK Assembly elected at regular elections, the Assembly not dissolved and no mandate
ended early. -/
def witness : Situation :=
  { assemblyOfHNK := true, election := .regular, dissolved := false, endedEarly := false }

theorem twoYears_applies : twoYears.applies witness := by
  simp [Norm.applies, twoYears, dissolutionHNK, earlyEnd, earlyElection, witness]

theorem fourYears_applies : fourYears.applies witness := by
  simp [Norm.applies, fourYears, dissolution, earlyEnd, earlyElection, witness]

theorem fourYearsRegular_applies : fourYearsRegular.applies witness := by
  simp [Norm.applies, fourYearsRegular, dissolution, earlyEnd, witness]

theorem fourYearsAssembly_applies : fourYearsAssembly.applies witness := by
  simp [Norm.applies, fourYearsAssembly, dissolution, earlyEnd, earlyElection, witness]

/-- A term cannot be both 24 and 48 months. -/
theorem no_common_term (m : Months) : ¬ (m = 24 ∧ m = 48) :=
  fun h => absurd (h.1.symm.trans h.2) (by decide)

/-- Deputies of the HNK Assembly elected at regular elections: the canton's Constitution gives them a term of
two years, the Federation's Constitution one of four. No term is both, and no rule that reconciles norms
reaches across the two legal orders. -/
theorem conflict : GenuineConflict twoYears fourYears :=
  ⟨witness, ⟨twoYears_applies, fourYears_applies, fun m => no_common_term m⟩,
    unsettled_of_order_ne (by simp [twoYears, fourYears, ustavHNK, ustavFBiH, hnk]) id id⟩

/-- The same collision with Izborni zakon BiH čl. 1.3a st. 2. -/
theorem conflict_election_law : GenuineConflict twoYears fourYearsRegular :=
  ⟨witness, ⟨twoYears_applies, fourYearsRegular_applies, fun m => no_common_term m⟩,
    unsettled_of_order_ne (by simp [twoYears, fourYearsRegular, ustavHNK, izborniZakon, hnk]) id id⟩

/-- The same collision with Izborni zakon BiH čl. 13.11. -/
theorem conflict_election_law_assembly : GenuineConflict twoYears fourYearsAssembly :=
  ⟨witness, ⟨twoYears_applies, fourYearsAssembly_applies, fun m => no_common_term m⟩,
    unsettled_of_order_ne (by simp [twoYears, fourYearsAssembly, ustavHNK, izborniZakon, hnk]) id id⟩

/-- The Federation's norm is the one to apply in the witness situation (*lex superior*, Ustav FBiH čl. V.4).
That does not settle the pair: the canton's provision is contrary to the higher constitution. -/
theorem federation_prevails : Prevails fourYears twoYears witness := by
  refine ⟨fourYears_applies, twoYears_applies, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, twoYears, fourYears, ustavHNK, ustavFBiH, hnk])
  | posterior => exact absurd h.1 (by simp [SameOrder, twoYears, fourYears, ustavHNK, ustavFBiH, hnk])
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, twoYears, fourYears, ustavHNK, ustavFBiH, hnk])
    · exact absurd h (by simp [twoYears, ustavHNK, hnk])
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1809CrossCheck
