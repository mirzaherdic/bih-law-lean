import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0328: ECTS of the first two cycles together: the second cycle carries 60 or 120 ECTS so that with the first cycle it carries 300 (Okvirni zakon o visokom obrazovanju čl. 5 st. 1) vs at least 60 or 120 ECTS so that with the first cycle it carries at least 300 (RS Zakon o visokom obrazovanju čl. 16 st. 5)

Formalized in MH-536.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; 59/09 changed only
čl. 6 and čl. 61), čl. 5 st. 1, second indent: 'drugi ciklus vodi do akademskog zvanja magistra ili ekvivalenta,
stečenog nakon završenog dodiplomskog studija, traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120 ECTS bodova,
i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova'. st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij
medicinske grupe nauka u prvom ciklusu koji se vrednuje do 360 ECTS bodova.' čl. 63 st. 1: 'Zakoni Republike Srpske i
kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona …'; st. 2: 'Sva pitanja iz
oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se zakonima na nivou Republike Srpske i
kantona.'

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 did not change čl. 16), čl. 16
st. 5: 'Studije drugog ciklusa izvode se nakon studija prvog ciklusa, traju jednu ili dvije godine i vrednuju se sa
najmanje 60 ECTS bodova, odnosno najmanje 120 ECTS bodova i to tako da u zbiru sa prvim ciklusom studija iznose
najmanje 300 ECTS bodova.' st. 6: 'Izuzetak od st. 2. i 5. ovog člana su integrisane studije …'.

Modelling choices.
* Situation: a second-cycle study programme that a higher education institution in Republika Srpska adopts, after a
  first cycle of `firstCycleEcts` ECTS; whether that first cycle is a study of the medical group of sciences
  (framework st. 3) and whether the programme is an integrated study (RS st. 6).
* Conduct: the programme's design, its length in years and its ECTS (`Design`).
* The framework is a duty. 'odnosno' pairs the years with the credits in order: one year 60 ECTS, two years 120 ECTS;
  'i to tako da u zbiru s prvim ciklusom nosi 300' fixes the sum (a value, not a floor). Read in order, the two lists
  '180 odnosno 240' and '60 odnosno 120' give 240 and 360, and only crossed pairs give 300: that drafting slip is not
  claimed; the reading taken is that the sum rule governs ('i to tako da').
* Framework st. 3 is an `Exception` holding for **every** second cycle after a medical first cycle (wider than the
  text, which exempts the medical first-cycle study itself): it only narrows the framework norm.
* The RS norm: 'najmanje' turns each value into a floor; read as a permission of every design at or above the floors
  (the RS act names no ceiling). St. 6 (integrated studies) is an `Exception`.
* Binding force: framework čl. 63 st. 1 (harmonisation). Whether the State could bind RS in higher education is a
  constitutional question this module does not decide; no clause of either act orders the norms, so no reconciling
  priority rule applies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0328

/-- A second-cycle study programme in Republika Srpska. -/
structure Programme where
  /-- Years of the first cycle the programme follows (three or four). -/
  firstCycleYears : Nat
  /-- ECTS of that first cycle. -/
  firstCycleEcts : Nat
  /-- The first cycle is a study of the medical group of sciences (framework čl. 5 st. 3). -/
  medicalFirstCycle : Bool
  /-- The programme is an integrated study of the first and second cycle (RS čl. 16 st. 6). -/
  integrated : Bool
  deriving Repr

/-- The design of the second cycle: its length in years and its ECTS. -/
structure Design where
  years : Nat
  ects : Nat
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- Framework čl. 5 st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu
koji se vrednuje do 360 ECTS bodova.' Written for every second cycle after a medical first cycle. -/
def medicalExemption : Exception Programme :=
  { source := frameworkSource "čl. 5 st. 3"
    holds := fun p => p.medicalFirstCycle = true }

/-- Framework čl. 5 st. 1, second indent: 'drugi ciklus … traje jednu ili dvije godine, a vrednuje se sa 60 odnosno
120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova'.

Conditions encoded: a second cycle after a first cycle (the situation type). Exception: a medical first cycle.
Compliant: one year and 60 ECTS, or two years and 120 ECTS, with first cycle plus second cycle equal to 300 ECTS. -/
def frameworkSecondCycle : Norm Programme Design :=
  { source := frameworkSource "čl. 5 st. 1"
    scope := fun _ => True
    exceptions := [medicalExemption]
    deontic := .duty fun p d =>
      ((d.years = 1 ∧ d.ects = 60) ∨ (d.years = 2 ∧ d.ects = 120)) ∧ p.firstCycleEcts + d.ects = 300 }

/-- RS čl. 16 st. 6: 'Izuzetak od st. 2. i 5. ovog člana su integrisane studije koje se izvode kao jedinstveni
studijski program koji obuhvata prvi i drugi ciklus studija …'. -/
def integratedExemption : Exception Programme :=
  { source := rsSource "čl. 16 st. 6"
    holds := fun p => p.integrated = true }

/-- RS čl. 16 st. 5: 'Studije drugog ciklusa izvode se nakon studija prvog ciklusa, traju jednu ili dvije godine i
vrednuju se sa najmanje 60 ECTS bodova, odnosno najmanje 120 ECTS bodova i to tako da u zbiru sa prvim ciklusom studija
iznose najmanje 300 ECTS bodova.'

Conditions encoded: a second cycle after a first cycle (the situation type). Exception: an integrated study.
Allowed: one year and at least 60 ECTS, or two years and at least 120 ECTS, with at least 300 ECTS in the sum. -/
def rsSecondCycle : Norm Programme Design :=
  { source := rsSource "čl. 16 st. 5"
    scope := fun _ => True
    exceptions := [integratedExemption]
    deontic := .permission fun p d =>
      ((d.years = 1 ∧ 60 ≤ d.ects) ∨ (d.years = 2 ∧ 120 ≤ d.ects)) ∧ 300 ≤ p.firstCycleEcts + d.ects }

/-- Witness: a faculty of economics in Republika Srpska with a four-year first cycle of 240 ECTS adopts a two-year
master's programme of 120 ECTS for its graduates (360 ECTS in all). -/
def witness : Programme :=
  { firstCycleYears := 4, firstCycleEcts := 240, medicalFirstCycle := false, integrated := false }

/-- The design the RS law allows and the framework forbids: two years, 120 ECTS. -/
def fourPlusTwo : Design := { years := 2, ects := 120 }

theorem framework_applies : frameworkSecondCycle.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkSecondCycle, List.mem_singleton] at he
  subst he
  simp [medicalExemption, witness]

theorem rs_applies : rsSecondCycle.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [rsSecondCycle, List.mem_singleton] at he
  subst he
  simp [integratedExemption, witness]

/-- In the witness both norms govern. The RS law allows the 120-ECTS, two-year second cycle (at least 120, and
240 + 120 = 360 is at least 300). The framework requires the sum to be 300, so after 240 ECTS only a one-year, 60-ECTS
second cycle complies; 240 + 120 = 360 does not. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkSecondCycle rsSecondCycle :=
  ⟨witness, ⟨framework_applies, rs_applies,
    ⟨fourPlusTwo, ⟨Or.inr ⟨rfl, by decide⟩, by decide⟩, fun ⟨_, h⟩ => by simp [witness, fourPlusTwo] at h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the 4+1 design (one year, 60 ECTS) complies with the framework and is allowed by the RS law, so a faculty
can honour both; the collision is with what the RS law allows beyond it. -/
theorem fourPlusOne_meets_both :
    (match frameworkSecondCycle.deontic with
      | .duty f => f witness { years := 1, ects := 60 }
      | .permission _ => False) ∧
    (match rsSecondCycle.deontic with
      | .permission p => p witness { years := 1, ects := 60 }
      | .duty _ => False) := by
  refine ⟨⟨Or.inl ⟨rfl, rfl⟩, rfl⟩, ⟨Or.inl ⟨rfl, by decide⟩, by decide⟩⟩

/-- Control: a second cycle after a medical first cycle is outside the framework norm (its st. 3 exemption). -/
theorem no_collision_medical :
    ¬ Collide frameworkSecondCycle rsSecondCycle { witness with medicalFirstCycle := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall medicalExemption (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0328
