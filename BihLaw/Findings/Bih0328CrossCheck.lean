import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0328, cross-check (MH-546)

Second formalization, written without reading `BihLaw.Findings.Bih0328` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):

* čl. 5 st. 1, second indent: "drugi ciklus vodi do akademskog zvanja magistra ili ekvivalenta, stečenog
  nakon završenog dodiplomskog studija, traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120 ECTS
  bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova". Read: one year carries 60, two years
  120 ("odnosno" pairs them), and first and second cycle together carry exactly 300; no "najmanje" here,
  while the first indent of the same paragraph does say "najmanje 180 odnosno 240".
* čl. 5 st. 3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu
  koji se vrednuje do 360 ECTS bodova." An exception, taken broadly here: any study of the medical group.
* čl. 4 st. 1 ("visoko obrazovanje"); čl. 63 st. 1: "Zakoni Republike Srpske … iz oblasti visokog
  obrazovanja uskladit će se s odredbama ovog zakona …". čl. 63 st. 2 leaves to RS law only "pitanja … koja
  nisu regulirana ovim zakonom"; the ECTS of the second cycle is regulated, so the state norm does not
  yield.

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 16 st. 5: "Studije drugog ciklusa izvode se nakon studija prvog ciklusa, traju jednu ili dvije godine
  i vrednuju se sa najmanje 60 ECTS bodova, odnosno najmanje 120 ECTS bodova i to tako da u zbiru sa prvim
  ciklusom studija iznose najmanje 300 ECTS bodova." Read as a permission: under RS law a second cycle may
  be valued at any figure meeting these floors (as a duty, a floor never clashes with the exact state
  figure; the conflict lies in what RS law allows above it).
* čl. 16 st. 6: "Izuzetak od st. 2. i 5. ovog člana su integrisane studije …": an exception.
* čl. 16 st. 2: the first cycle lasts three or four years and carries "najmanje 180 … odnosno najmanje 240";
  st. 1: at least 30 a semester (met by the witness, 35 a semester).

**The conduct.** The ECTS credits the second-cycle programme is valued at.
-/

namespace BihLaw.Findings.Bih0328CrossCheck

open BihLaw

/-- A second-cycle study programme. -/
structure Situation where
  /-- a higher education study programme in BiH (Okvirni zakon čl. 4 st. 1, čl. 63 st. 1) -/
  inBiH : Bool
  /-- a programme of an RS higher education institution under the RS Zakon o visokom obrazovanju (čl. 1) -/
  rsProgramme : Bool
  /-- a second-cycle programme, after the first cycle -/
  secondCycle : Bool
  /-- duration in years -/
  years : Nat
  /-- ECTS credits of the first cycle it follows -/
  firstCycleEcts : Nat
  /-- an integrated study (RS čl. 16 st. 6) -/
  integrated : Bool
  /-- a study of the medical group of sciences (Okvirni zakon čl. 5 st. 3) -/
  medicalGroup : Bool
  deriving Repr, DecidableEq

structure Conduct where
  ects : Nat
  deriving Repr, DecidableEq

/-- The figure for the duration: 60 for one year, 120 for two. -/
def figure (s : Situation) : Nat := if s.years = 1 then 60 else 120

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def medical : Exception Situation :=
  { source := ozvo "čl. 5 st. 3", holds := fun s => s.medicalGroup = true }

/-- Okvirni zakon čl. 5 st. 1, second indent: a second cycle of one or two years carries 60 or 120 ECTS,
together with the first cycle 300. Exception: st. 3. -/
def stateSecondCycle : Norm Situation Conduct :=
  { source := ozvo "čl. 5 st. 1",
    scope := fun s => s.inBiH = true ∧ s.secondCycle = true ∧ (s.years = 1 ∨ s.years = 2),
    exceptions := [medical],
    deontic := .duty fun s c => c.ects = figure s ∧ s.firstCycleEcts + c.ects = 300 }

def integratedStudy : Exception Situation :=
  { source := zvo "čl. 16 st. 6", holds := fun s => s.integrated = true }

/-- RS čl. 16 st. 5: a second cycle of one or two years may carry at least 60 or 120 ECTS, together with
the first cycle at least 300. Exception: st. 6. -/
def rsSecondCycle : Norm Situation Conduct :=
  { source := zvo "čl. 16 st. 5",
    scope := fun s => s.rsProgramme = true ∧ s.secondCycle = true ∧ (s.years = 1 ∨ s.years = 2),
    exceptions := [integratedStudy],
    deontic := .permission fun s c => figure s ≤ c.ects ∧ 300 ≤ s.firstCycleEcts + c.ects }

/-- The witness: a one-year master's programme of an RS university, not integrated and not in the medical
group, following a four-year first cycle of 240 ECTS. -/
def witness : Situation :=
  { inBiH := true, rsProgramme := true, secondCycle := true, years := 1, firstCycleEcts := 240,
    integrated := false, medicalGroup := false }

theorem state_applies : stateSecondCycle.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [stateSecondCycle, List.mem_singleton] at he
  subst he
  simp [medical, witness]

theorem rs_applies : rsSecondCycle.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [rsSecondCycle, List.mem_singleton] at he
  subst he
  simp [integratedStudy, witness]

/-- Valued at 70 ECTS (310 with the first cycle): allowed by the RS law, not 60 and not 300. -/
theorem clash : Deontic.Clash rsSecondCycle.deontic stateSecondCycle.deontic witness := by
  refine ⟨⟨70⟩, by decide, ?_⟩
  intro h
  simp [figure, witness] at h

/-- A one-year RS master's programme after a 240-ECTS first cycle: the RS law allows it 70 ECTS, the
Okvirni zakon fixes 60 (300 in all). Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict rsSecondCycle stateSecondCycle :=
  ⟨witness, ⟨rs_applies, state_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0328CrossCheck
