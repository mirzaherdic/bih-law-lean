import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0838, cross-check (MH-1149)

Second formalization, written without reading `BihLaw.Findings.Bih0838` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1149 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/` (Službene novine Kantona Sarajevo 36/22, 28/25).

**The texts.**

* Framework law čl. 5 st. 1: "treći ciklus vodi do akademskog zvanja doktora ili ekvivalenta, traje tri godine i vrednuje se
  sa 180 ECTS bodova"; st. 2: "Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu."
* Cantonal law čl. 89 st. 4: "Treći ciklus iz člana 88. tačka d) ovog zakona traje tri studijske godine, a vrednuje se sa
  najmanje 180 ECTS bodova."; čl. 92 st. 1: "Jedan semestar studija nosi najmanje 30 ECTS bodova, odnosno najmanje 60 ECTS
  bodova na nivou studijske godine."
* Framework law čl. 63 st. 1: "… kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona
  …"; st. 2 leaves to the cantons only "pitanja … koja nisu regulirana ovim zakonom". So the framework law binds the
  canton's, and as the two are laws of different legal orders with no clause yielding, nothing reconciles them.
* Framework law čl. 65: it does not apply to "teološke fakultete, visoke teološke škole i akademije" (an exception to
  each of its norms below). The cantonal law has no such clause (čl. 170 only keeps the faculties' legal personality).

**Readings.**

* 'Vrednuje se sa 180' and 'nosi 30' are exact: in the same st. 1 the framework law writes 'najmanje 180 odnosno 240' for
  the first cycle where it means a minimum, and three years of two semesters of 30 make 180.
* 'Najmanje' leaves the institution free to value the study, or the semester, higher: a permission above the minimum.
  Read only as duties the two could be met together (180 is at least 180, `both_met_at_minimum`), so the conflict is one of
  permission against duty.
* Čl. 92 st. 3 of the cantonal law recognises extra points one student earns; it is about a student's record, not about
  the value of the semester, and is not used here.
* Čl. 5 st. 3 exempts the medical first cycle "iz odredbi stava 1." only: it touches neither the third cycle nor st. 2.
* The integrated study is no cycle of the framework law's three; the semester norm is applied to those three only.

**The witnesses.** A three-year doctoral study valued 200 ECTS; a semester of a second-cycle study carrying 33.
-/

namespace BihLaw.Findings.Bih0838CrossCheck

open BihLaw

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- The forms of study of cantonal čl. 88; the framework law knows the first three (čl. 5 st. 1). -/
inductive Cycle where
  | first
  | second
  | third
  | integrated
  deriving DecidableEq, Repr

/-- What is being valued in ECTS. -/
inductive Valued where
  /-- the whole study of the cycle -/
  | study
  /-- one semester of it -/
  | semester
  deriving DecidableEq, Repr

structure Situation where
  cycle : Cycle
  valued : Valued
  /-- the institution is one the canton's law governs (čl. 1) -/
  inCanton : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

/-- How the institution's study programme sets the study. -/
structure Conduct where
  /-- years the whole study lasts -/
  years : Nat
  /-- ECTS points given to what is valued -/
  ects : Nat
  deriving DecidableEq, Repr

def theologicalOut : Exception Situation :=
  { source := stateSrc "čl. 65", holds := fun s => s.theological = true }

/-- Framework law čl. 5 st. 1 al. 3: the third cycle "traje tri godine i vrednuje se sa 180 ECTS bodova". -/
def stateThirdCycle : Norm Situation Conduct where
  source := stateSrc "čl. 5 st. 1"
  enacted := 20070815
  scope s := s.cycle = .third ∧ s.valued = .study
  exceptions := [theologicalOut]
  deontic := .duty fun _ c => c.years = 3 ∧ c.ects = 180

/-- Cantonal law čl. 89 st. 4: the third cycle "traje tri studijske godine, a vrednuje se sa najmanje 180 ECTS bodova". -/
def cantonThirdCycle : Norm Situation Conduct where
  source := cantonSrc "čl. 89 st. 4"
  enacted := 20220916
  scope s := s.inCanton = true ∧ s.cycle = .third ∧ s.valued = .study
  deontic := .permission fun _ c => c.years = 3 ∧ 180 ≤ c.ects

/-- Framework law čl. 5 st. 2: "Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu." -/
def stateSemester : Norm Situation Conduct where
  source := stateSrc "čl. 5 st. 2"
  enacted := 20070815
  scope s := (s.cycle = .first ∨ s.cycle = .second ∨ s.cycle = .third) ∧ s.valued = .semester
  exceptions := [theologicalOut]
  deontic := .duty fun _ c => c.ects = 30

/-- Cantonal law čl. 92 st. 1: "Jedan semestar studija nosi najmanje 30 ECTS bodova". -/
def cantonSemester : Norm Situation Conduct where
  source := cantonSrc "čl. 92 st. 1"
  enacted := 20220916
  scope s := s.inCanton = true ∧ s.valued = .semester
  deontic := .permission fun _ c => 30 ≤ c.ects

/-- A doctoral study at a non-theological institution of the canton. -/
def doctoral : Situation := { cycle := .third, valued := .study, inCanton := true, theological := false }

/-- One semester of a second-cycle study there. -/
def semester : Situation := { cycle := .second, valued := .semester, inCanton := true, theological := false }

/-- A three-year doctoral study valued 200 ECTS: the canton's minimum allows it, the framework law's 180 does not. Both
norms govern every third-cycle study of a non-theological institution in the canton. -/
theorem conflict : GenuineConflict cantonThirdCycle stateThirdCycle := by
  refine ⟨doctoral, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨3, 200⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [cantonThirdCycle, stateThirdCycle, stateSrc, cantonSrc]) (fun h => h) (fun h => h)⟩
  · simp [stateThirdCycle, theologicalOut, doctoral]
  · exact ⟨rfl, by decide⟩
  · intro h
    exact absurd h.2 (by decide)

/-- A semester of 33 ECTS in a second-cycle study: allowed by the canton's 'najmanje 30', against the framework's 30. -/
theorem conflict_semester : GenuineConflict cantonSemester stateSemester := by
  refine ⟨semester, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨Or.inr (Or.inl rfl), rfl⟩, ?_⟩, ⟨2, 33⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [cantonSemester, stateSemester, stateSrc, cantonSrc]) (fun h => h) (fun h => h)⟩
  · simp [stateSemester, theologicalOut, semester]
  · show 30 ≤ 33
    decide
  · intro h
    exact absurd (show (33 : Nat) = 30 from h) (by decide)

/-- An institution that stays at the minimum honours both laws: the clash is only in what the canton allows above it. -/
theorem both_met_at_minimum : ∃ c : Conduct, (c.years = 3 ∧ c.ects = 180) ∧ (c.years = 3 ∧ 180 ≤ c.ects) :=
  ⟨⟨3, 180⟩, ⟨rfl, rfl⟩, rfl, by decide⟩

end BihLaw.Findings.Bih0838CrossCheck
