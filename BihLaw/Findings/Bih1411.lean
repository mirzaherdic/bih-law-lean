import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1411: basic salary of a Kanton Sarajevo police officer as base times coefficient (KS 25/06 čl. 86 tač. a, no floor) vs the federal floor of 70 % of the average net salary (FBiH čl. 31 st. 1, 6 st. 3–4): no conflict, the cantonal law is only silent

Rejected in MH-1027.

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 25/06, 4/08; "25/06"), čl. 86: 'Platne stavke i
način obračuna su: a) osnovna plaća: određuje se tako što se osnovica plaće određena u skladu sa članom 85. stav 1. ovog zakona pomnoži
sa koeficijentom čina iz stava 2. i 4. člana 85. ovog zakona.' Kept applied by 38/18 čl. 133 st. 2.

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; "38/18"):
* čl. 92: 'Policijski službenici pravo na plaću, naknade i druga primanja na radu i po osnovu rada ostvaruju na način i pod uslovima
  utvrđenim Zakonom o plaćama i naknadama policijskih službenika Kantona Sarajevo, kao i drugim propisima kojima je regulisana
  navedena oblast.'
* čl. 93: 'Zakon o radu Federacije Bosne i Hercegovine, ostali zakoni, podzakonski akti i kolektivni ugovori kojima se uređuju prava i
  obaveze iz radnih odnosa primjenjuju se na policijske službenike, ukoliko nije drugačije određeno ovim zakonom.'

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: the cantonal rule is to be 'usklađen sa … čl. 6., 7. i 9. ovog zakona'.
* čl. 6 st. 1: 'Osnovnu plaću policijskog službenika određuje osnovica iz člana 8. ovog zakona pomnožena sa koeficijentom platnog
  razreda iz člana 9. ovog zakona i iznos povećanja ostvaren po osnovu radnog staža …'.
* čl. 6 st. 3: 'Osnovna plaća ne može biti manja od 70 % od prosječne netoplaće isplaćene u Federaciji Bosne i Hercegovine …'.
* čl. 6 st. 4: 'U slučaju da množenjem utvrđene osnovice i pripadajućeg koeficijenta osnovna plaća iznosi manje od 70 % od prosječne
  plaće, policijskom službeniku će se isplatiti plaća u navedenom postotku.'

**Why čl. 86 tač. a is read as silent on a floor.**
* It states the 'način obračuna'. The federal čl. 6 st. 1 determines the basic salary by the same multiplication, and st. 3–4 put a floor
  beside it: the multiplication and the floor answer two questions, what the product is and what is paid when it is too low.
* No provision of the kept chapter (čl. 84–96) says that nothing else may be paid, or limits the basic salary from above.
* 38/18 čl. 92 and 93 let other rules on police pay in beside the cantonal law.

Modelling choices.
* Conduct: the amount calculated and the amount paid, the two things čl. 6 st. 4 tells apart.
* The cantonal norm asks for the product as the calculated amount **and** that no less is paid. It is not weakened to the calculation.
* The federal floor is taken as binding for the canton in full, the reading of 'usklađen' most favourable to a conflict.
* Situation: a full-time officer without a full year of service, where st. 3 (with the increase) and st. 4 (the product) count alike.
* `collide_if_exhaustive` shows what the rejection rests on: were čl. 86 to fix the amount paid, the two would collide.
-/

namespace BihLaw.Findings.Bih1411

open BihLaw BihLaw.Patterns

/-- One month's pay data of a full-time officer without a full year of service (amounts in fening). -/
structure Month where
  /-- 'prosječna netoplaća isplaćena u Federaciji', the latest published figure -/
  average : Nat
  /-- the base the Government sets (25/06 čl. 85 st. 1) -/
  base : Nat
  /-- the coefficient of the rank, in hundredths (25/06 čl. 85 st. 2, 4) -/
  coefficient : Nat
  deriving Repr

/-- What the canton does with an officer's basic salary. -/
structure Pay where
  /-- the result of the calculation -/
  calculated : Nat
  /-- the amount paid as basic salary -/
  paid : Nat
  deriving Repr

/-- Base times coefficient, rounded up to a whole fening. -/
def product (m : Month) : Nat := (m.base * m.coefficient + 99) / 100

/-- 70 % of the average net salary: the least whole fening not below it. -/
def seventyPercent (m : Month) : Nat := (70 * m.average + 99) / 100

/-- 25/06 čl. 86 tač. a (quoted above): the basic salary is calculated as the product, and the officer has a right to it.

Conditions: a police officer of the canton (the situation type). -/
def cantonalCalculation : Norm Month Pay :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law,
                act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)",
                gazette := "Službene novine Kantona Sarajevo 25/06, 4/08", article := "čl. 86 st. 1 tač. a" }
    enacted := 20180921
    scope := fun _ => True
    deontic := .duty fun m c => c.calculated = product m ∧ product m ≤ c.paid }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 6 st. 3 with čl. 31 st. 1 (quoted above): the basic salary is not below 70 % of the average. -/
def federalFloor : Norm Month Pay :=
  { source := fbihSource "čl. 6 st. 3"
    enacted := 20100730
    scope := fun _ => True
    deontic := .duty fun m c => seventyPercent m ≤ c.paid }

/-- FBiH čl. 6 st. 4 with čl. 31 st. 1 (quoted above): the 70 % is paid.

Condition encoded: the product of base and coefficient is below 70 % of the average. -/
def federalFloorPaid : Norm Month Pay :=
  { source := fbihSource "čl. 6 st. 4"
    enacted := 20100730
    scope := fun m => product m < seventyPercent m
    deontic := .duty fun m c => c.paid = seventyPercent m }

/-- In every month the canton can honour čl. 86 tač. a and the floor: it calculates the product and pays the greater of the two. -/
theorem compatible (m : Month) : ¬ Collide cantonalCalculation federalFloor m := fun h =>
  h.2.2 ⟨product m, max (product m) (seventyPercent m)⟩ ⟨⟨rfl, Nat.le_max_left _ _⟩, Nat.le_max_right _ _⟩

/-- The same under st. 4: where the product is too low, it is calculated and the 70 % is paid. -/
theorem compatible_paid (m : Month) : ¬ Collide cantonalCalculation federalFloorPaid m := fun h =>
  h.2.2 ⟨product m, seventyPercent m⟩ ⟨⟨rfl, Nat.le_of_lt h.2.1.1⟩, rfl⟩

/-- So the cantonal calculation is in no genuine conflict with the federal floor. -/
theorem not_genuine : ¬ GenuineConflict cantonalCalculation federalFloor :=
  not_genuine_of_no_collide compatible

/-- Nor with the order to pay it. -/
theorem not_genuine_paid : ¬ GenuineConflict cantonalCalculation federalFloorPaid :=
  not_genuine_of_no_collide compatible_paid

/-- The reading not taken: čl. 86 tač. a as fixing the amount paid too, with nothing beside it. -/
def cantonalExhaustive : Norm Month Pay :=
  { cantonalCalculation with deontic := .duty fun m c => c.calculated = product m ∧ c.paid = product m }

/-- On that reading they would collide whenever the product is below the floor: the rejection rests on the silence of the text. -/
theorem collide_if_exhaustive (m : Month) (h : product m < seventyPercent m) :
    Collide cantonalExhaustive federalFloor m := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h₁, h₂⟩
  have e : c.paid = product m := h₁.2
  have f : seventyPercent m ≤ c.paid := h₂
  omega

/-- The case is not empty: average 1.000 KM, base 225 KM, coefficient 2,70: 607,50 KM against 700 KM. -/
theorem below_floor_example : product ⟨100000, 22500, 270⟩ < seventyPercent ⟨100000, 22500, 270⟩ := by decide

end BihLaw.Findings.Bih1411
