import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0837: ECTS of the second cycle: 60 or 120 ECTS, 300 together with the first cycle (Okvirni zakon o visokom obrazovanju čl. 5 st. 1) vs 'najmanje 60, odnosno najmanje 120', 'najmanje 300' in sum (Kanton Sarajevo Zakon o visokom obrazovanju čl. 89 st. 2)

Formalized in MH-816, on the reading of the certified BIH-0328 (RS, the same 'najmanje').

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 5 st. 1: '- prvi ciklus
… koji se vrednuje sa najmanje 180 odnosno 240 ECTS bodova, - drugi ciklus vodi do akademskog zvanja magistra ili
ekvivalenta, stečenog nakon završenog dodiplomskog studija, traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120
ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova'. st. 2: 'Jedan semestar studija nosi 30 ECTS
bodova u svakom ciklusu.' st. 3: 'Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu
koji se vrednuje do 360 ECTS bodova.'

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; 28/25 did not touch these articles):
* čl. 88 st. 1: the cycles; tač. b the second cycle, tač. c the integrated study, a separate form with its own values in
  čl. 89 st. 3.
* čl. 89 st. 2: 'Drugi ciklus iz člana 88. tačka b) ovog zakona traje jednu ili dvije studijske godine, a vrednuje se sa
  najmanje 60, odnosno najmanje 120 ECTS bodova i to tako da u zbiru s prvim ciklusom studija nosi najmanje 300 ECTS bodova.'
* čl. 92 st. 1: 'Jedan semestar studija nosi najmanje 30 ECTS bodova, odnosno najmanje 60 ECTS bodova na nivou studijske
  godine.'

Modelling choices.
* Situation: a second-cycle programme (čl. 88 st. 1 tač. b, not an integrated study) an institution in the canton adopts
  after a first cycle of `firstCycleEcts` ECTS, whether that first cycle is a medical study, and whether the institution
  is theological (outside the framework, čl. 65; the KS law has no such clause).
* Conduct: the programme's design, its length in years and its ECTS.
* The framework is a duty: 'odnosno' pairs one year with 60 and two years with 120 ECTS, and the sum is 300, a value and
  not a floor: the first indent of the same paragraph writes 'najmanje' and this one does not.
* Framework st. 3 is an `Exception` for every second cycle after a medical first cycle, wider than its words; it only
  narrows the framework norm.
* The KS norm is read as a permission of every design at or above its floors; the act names no ceiling. As a duty its
  floors would not clash with the exact values (`exact_meets_both`). Čl. 92 st. 1 repeats 'najmanje' for the semester, so
  it sets no ceiling either. Čl. 92 st. 3 (extra ECTS of a single student) concerns the student's record and is left out.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide. Two legal orders, no clause by which either norm yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0837

/-- A second-cycle study programme in Kanton Sarajevo. -/
structure Programme where
  /-- ECTS of the first cycle it follows. -/
  firstCycleEcts : Nat
  /-- That first cycle is a study of the medical group of sciences (framework čl. 5 st. 3). -/
  medicalFirstCycle : Bool
  /-- The institution is a theological faculty, school or academy (framework čl. 65). -/
  theological : Bool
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

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 5 st. 3, written for every second cycle after a medical first cycle. -/
def medicalExemption : Exception Programme :=
  { source := frameworkSource "čl. 5 st. 3", holds := fun p => p.medicalFirstCycle = true }

/-- Framework čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Programme :=
  { source := frameworkSource "čl. 65", holds := fun p => p.theological = true }

/-- What framework čl. 5 st. 1 asks: one year and 60 ECTS or two years and 120 ECTS, 300 ECTS with the first cycle. -/
def exactValues (p : Programme) (d : Design) : Prop :=
  ((d.years = 1 ∧ d.ects = 60) ∨ (d.years = 2 ∧ d.ects = 120)) ∧ p.firstCycleEcts + d.ects = 300

/-- What KS čl. 89 st. 2 allows: one year and at least 60 ECTS or two years and at least 120 ECTS, at least 300 ECTS with
the first cycle. -/
def atLeastFloors (p : Programme) (d : Design) : Prop :=
  ((d.years = 1 ∧ 60 ≤ d.ects) ∨ (d.years = 2 ∧ 120 ≤ d.ects)) ∧ 300 ≤ p.firstCycleEcts + d.ects

/-- Framework čl. 5 st. 1, second indent: 'traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120 ECTS bodova, i to
tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova'.

Conditions encoded: a second cycle (the situation type). Exceptions: st. 3, čl. 65. Compliant: the exact values. -/
def frameworkSecondCycle : Norm Programme Design :=
  { source := frameworkSource "čl. 5 st. 1"
    scope := fun _ => True
    exceptions := [medicalExemption, frameworkTheological]
    deontic := .duty exactValues }

/-- KS čl. 89 st. 2: 'traje jednu ili dvije studijske godine, a vrednuje se sa najmanje 60, odnosno najmanje 120 ECTS bodova
i to tako da u zbiru s prvim ciklusom studija nosi najmanje 300 ECTS bodova'.

Conditions encoded: a second cycle of čl. 88 st. 1 tač. b (the situation type). Allowed: every design at the floors or
above. -/
def ksSecondCycle : Norm Programme Design :=
  { source := ksSource "čl. 89 st. 2"
    scope := fun _ => True
    deontic := .permission atLeastFloors }

/-- Witness: a faculty in Kanton Sarajevo with a three-year first cycle of 180 ECTS, not medical, adopts a master's
programme for its graduates. -/
def witness : Programme := { firstCycleEcts := 180, medicalFirstCycle := false, theological := false }

/-- The design the KS law allows and the framework forbids: two years, 130 ECTS (310 with the first cycle). -/
def design130 : Design := { years := 2, ects := 130 }

theorem framework_applies {p : Programme} (hm : p.medicalFirstCycle = false) (ht : p.theological = false) :
    frameworkSecondCycle.applies p := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkSecondCycle, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [medicalExemption, hm]
  · simp [frameworkTheological, ht]

/-- In the witness both norms govern. The KS law allows two years with 130 ECTS (at least 120, and 310 is at least 300);
the framework values a two-year second cycle at 120 ECTS and the two cycles at 300, so 130 and 310 break both figures.
Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkSecondCycle ksSecondCycle :=
  ⟨witness, ⟨framework_applies rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨design130, ⟨Or.inr ⟨rfl, by decide⟩, by decide⟩, fun ⟨_, h⟩ => absurd h (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The witness class of BIH-0328: after a first cycle of 240 ECTS the KS law allows two years and 120 ECTS (360 in sum),
which the framework's sum of 300 excludes. -/
theorem conflict_fourPlusTwo :
    GenuineConflictAt frameworkSecondCycle ksSecondCycle { witness with firstCycleEcts := 240 } :=
  ⟨⟨framework_applies rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨{ years := 2, ects := 120 }, ⟨Or.inr ⟨rfl, by decide⟩, by decide⟩, fun ⟨_, h⟩ => absurd h (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: every design with the framework's exact values is allowed by the KS law, so both can be honoured; the
collision is with what the KS law allows beyond them. -/
theorem exact_meets_both (p : Programme) (d : Design) (h : exactValues p d) : atLeastFloors p d := by
  obtain ⟨hv, hs⟩ := h
  refine ⟨?_, by omega⟩
  rcases hv with ⟨hy, he⟩ | ⟨hy, he⟩
  · exact Or.inl ⟨hy, by omega⟩
  · exact Or.inr ⟨hy, by omega⟩

/-- Control: a second cycle after a medical first cycle is outside the framework norm. -/
theorem no_collision_medical :
    ¬ Collide frameworkSecondCycle ksSecondCycle { witness with medicalFirstCycle := true } :=
  not_collide_of_defeated_left ⟨medicalExemption, List.mem_cons_self _ _, rfl⟩

end BihLaw.Findings.Bih0837
