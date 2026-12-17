import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0329, cross-check (MH-546)

Second formalization, written without reading `BihLaw.Findings.Bih0329` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

The claim joins three pairs of provisions; each is proved on its own. `conflict` is the semester pair, the
broadest (every cycle); `conflict_third_cycle` and `conflict_medicine` are the other two.
BIH-0329 is certified for the first two only; MH-556 moved the medicine pair to its own candidate, BIH-0540,
and `conflict_medicine` is kept here as the one proof of that pair so far (on the reading below).

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):

* čl. 5 st. 2: "Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu."
* čl. 5 st. 1, third indent: "treći ciklus vodi do akademskog zvanja doktora ili ekvivalenta, traje tri
  godine i vrednuje se sa 180 ECTS bodova."
* čl. 5 st. 3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu
  koji se vrednuje do 360 ECTS bodova." A ceiling ("do") on the medical first cycle; it exempts that study
  from st. 1 only, not from st. 2.
* čl. 63 st. 1: RS laws on higher education "uskladit će se s odredbama ovog zakona"; st. 2 leaves to them
  only what this law does not regulate. No "najmanje" in čl. 5 st. 2, in the third indent, or in st. 3,
  while the first indent of st. 1 says "najmanje 180 odnosno 240": the figures are read as exact (st. 2,
  third cycle) and as a ceiling (st. 3).

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 16 st. 1: "Jedan semestar studija vrednuje se sa najmanje 30 ECTS bodova u svakom ciklusu."
* čl. 16 st. 7: "Studije trećeg ciklusa izvode se nakon akademskog studija drugog ciklusa, odnosno
  integrisanog studija, traju tri godine i vrednuju se sa najmanje 180 ECTS bodova."
* čl. 16 st. 6: "… integrisani studiji medicine i stomatologije koji se vrednuju sa najmanje 360 ECTS
  bodova."
* čl. 15 st. 3: "Zbir od 60 ECTS bodova odgovara prosječnom ukupnom angažovanju studenta … tokom jedne
  akademske godine": the unit, the same as in the state law.

Each RS floor is read as a permission: RS law allows any figure that meets it. As duties, a floor and the
state's exact figure (or its ceiling of 360) can both be met at the figure itself, so the conflict lies in
what the RS law allows above it.

**Reading for the medicine pair.** The state law knows no integrated studies; it places medicine in the
first cycle ("studij medicinske grupe nauka u prvom ciklusu"), the study entered after secondary school. An
RS integrated study of medicine or dentistry (one programme from secondary school to the second-cycle
degree) is read as that study; dentistry belongs to the medical group of sciences. If the integrated study
were read instead as a first plus a second cycle, st. 1 would cap it at 300 in all, a stricter figure.
-/

namespace BihLaw.Findings.Bih0329CrossCheck

open BihLaw

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

/-- The ECTS credits something is valued at. -/
structure Ects where
  ects : Nat
  deriving Repr, DecidableEq

/-! ## Semester -/

namespace Semester

/-- One semester of a study programme. -/
structure Situation where
  /-- a higher education study programme in BiH (Okvirni zakon čl. 4 st. 1, čl. 63 st. 1) -/
  inBiH : Bool
  /-- a programme of an RS higher education institution (RS čl. 1) -/
  rsProgramme : Bool
  /-- the cycle, 1 to 3 ("u svakom ciklusu" in both) -/
  cycle : Nat
  deriving Repr, DecidableEq

/-- Okvirni zakon čl. 5 st. 2: a semester carries 30 ECTS in every cycle. -/
def state : Norm Situation Ects :=
  { source := ozvo "čl. 5 st. 2",
    scope := fun s => s.inBiH = true ∧ 1 ≤ s.cycle ∧ s.cycle ≤ 3,
    deontic := .duty fun _ c => c.ects = 30 }

/-- RS čl. 16 st. 1: a semester may be valued at least 30 ECTS in every cycle. -/
def rs : Norm Situation Ects :=
  { source := zvo "čl. 16 st. 1",
    scope := fun s => s.rsProgramme = true ∧ 1 ≤ s.cycle ∧ s.cycle ≤ 3,
    deontic := .permission fun _ c => 30 ≤ c.ects }

/-- A semester of a first-cycle programme of an RS university. -/
def witness : Situation := { inBiH := true, rsProgramme := true, cycle := 1 }

/-- Valued at 35 ECTS: allowed by the RS law, not 30. -/
theorem clash : Deontic.Clash rs.deontic state.deontic witness :=
  ⟨⟨35⟩, by decide, by decide⟩

theorem conflict : GenuineConflict rs state :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end Semester

/-! ## Third cycle -/

namespace ThirdCycle

/-- A third-cycle (doctoral) programme. -/
structure Situation where
  inBiH : Bool
  rsProgramme : Bool
  thirdCycle : Bool
  /-- duration in years ("traje tri godine" in both) -/
  years : Nat
  deriving Repr, DecidableEq

/-- Okvirni zakon čl. 5 st. 1, third indent: the third cycle lasts three years and carries 180 ECTS. -/
def state : Norm Situation Ects :=
  { source := ozvo "čl. 5 st. 1",
    scope := fun s => s.inBiH = true ∧ s.thirdCycle = true ∧ s.years = 3,
    deontic := .duty fun _ c => c.ects = 180 }

/-- RS čl. 16 st. 7: the third cycle lasts three years and may be valued at least 180 ECTS. -/
def rs : Norm Situation Ects :=
  { source := zvo "čl. 16 st. 7",
    scope := fun s => s.rsProgramme = true ∧ s.thirdCycle = true ∧ s.years = 3,
    deontic := .permission fun _ c => 180 ≤ c.ects }

/-- A three-year doctoral programme of an RS university. -/
def witness : Situation := { inBiH := true, rsProgramme := true, thirdCycle := true, years := 3 }

/-- Valued at 210 ECTS (35 a semester, within RS čl. 16 st. 1): allowed by the RS law, not 180. -/
theorem clash : Deontic.Clash rs.deontic state.deontic witness :=
  ⟨⟨210⟩, by decide, by decide⟩

theorem conflict : GenuineConflict rs state :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end ThirdCycle

/-! ## Medicine -/

namespace Medicine

/-- A study of medicine or dentistry entered after secondary school. -/
structure Situation where
  inBiH : Bool
  rsProgramme : Bool
  /-- under the Okvirni zakon: a first-cycle study of the medical group of sciences (čl. 5 st. 3) -/
  medicalGroupFirstCycle : Bool
  /-- under the RS law: an integrated study of medicine or dentistry (čl. 16 st. 6) -/
  integratedMedicineOrDentistry : Bool
  deriving Repr, DecidableEq

/-- Okvirni zakon čl. 5 st. 3: the first-cycle study of the medical group carries up to 360 ECTS. -/
def state : Norm Situation Ects :=
  { source := ozvo "čl. 5 st. 3",
    scope := fun s => s.inBiH = true ∧ s.medicalGroupFirstCycle = true,
    deontic := .duty fun _ c => c.ects ≤ 360 }

/-- RS čl. 16 st. 6: integrated studies of medicine and dentistry may be valued at least 360 ECTS. -/
def rs : Norm Situation Ects :=
  { source := zvo "čl. 16 st. 6",
    scope := fun s => s.rsProgramme = true ∧ s.integratedMedicineOrDentistry = true,
    deontic := .permission fun _ c => 360 ≤ c.ects }

/-- An integrated study of dentistry of an RS university, which the Okvirni zakon counts as a first-cycle
study of the medical group (see the reading above). -/
def witness : Situation :=
  { inBiH := true, rsProgramme := true, medicalGroupFirstCycle := true,
    integratedMedicineOrDentistry := true }

/-- Valued at 390 ECTS (thirteen semesters of 30): allowed by the RS law, above the state's 360. -/
theorem clash : Deontic.Clash rs.deontic state.deontic witness :=
  ⟨⟨390⟩, by decide, by decide⟩

theorem conflict : GenuineConflict rs state :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end Medicine

/-- A semester of an RS first-cycle programme: the RS law allows it 35 ECTS, the Okvirni zakon fixes 30.
Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict Semester.rs Semester.state := Semester.conflict

/-- A three-year RS doctoral programme: the RS law allows 210 ECTS, the Okvirni zakon fixes 180. -/
theorem conflict_third_cycle : GenuineConflict ThirdCycle.rs ThirdCycle.state := ThirdCycle.conflict

/-- An RS integrated study of medicine or dentistry: the RS law allows 390 ECTS, the Okvirni zakon caps the
medical first cycle at 360. -/
theorem conflict_medicine : GenuineConflict Medicine.rs Medicine.state := Medicine.conflict

end BihLaw.Findings.Bih0329CrossCheck
