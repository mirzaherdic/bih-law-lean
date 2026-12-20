import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0636, cross-check (MH-723)

Second formalization, written without reading `BihLaw.Findings.Bih0636` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 51/11 with the amending rulebooks 55/12, 5/16 and 62/21 applied; no official
consolidated text; none of the amendments touches čl. 1, 3, 4 or 10). In force the day after publication,
11. 8. 2011 (čl. 34).

**The act.** A rulebook of the Federal Minister of Agriculture, Water Management and Forestry:

* čl. 1: it sets "visine naknada za obavezne veterinarsko-zdravstvene preglede i kontrolu na teritoriji
  Federacije Bosne i Hercegovine …"; čl. 3: charges are paid for the examinations and controls prescribed by
  the acts it names. čl. 2 defines no term of čl. 10 tač. 5 ("namirnice", "mjesto proizvodnje", "sirovo
  mlijeko" are not defined).
* čl. 10: "Za veterinarsko-zdravstveni pregled i kontrolu namirnica životinjskog porijekla na mjestu
  proizvodnje plaća se dnevno naknada za: … 3. Proizvodi od mlijeka (sladoled) po toni: a) do 3 t 10,00 KM
  b) preko 3 t 6,00 KM … 5. Sirovo mlijeko a) od 10 do 25 t 12,00 KM b) od 5 do 10 t 10,00 KM c) od 2,5 do
  5 t 7,00 KM d) do 2,5 t 5,00 KM".
* čl. 4 st. 1 (+30 % outside working hours), čl. 4 st. 2 (transport costs added) and čl. 21 st. 2 (−90 % in
  an establishment registered for export with HACCP or ISO standards applied; it names čl. 10) change the
  charge whichever point fixes it, alike for both points (`adjusted_amounts_differ`). No provision carves a
  case out of čl. 10 tač. 5 or orders its points (read: čl. 1 to 34; čl. 11 governs establishments working and
  processing milk, a different place from the place of production).

**The collision.** Raw milk examined and controlled at the place of production, on a day when the quantity
is exactly 10 tonnes. Point a) ("od 10 do 25 t") fixes the daily charge at 12,00 KM, point b) ("od 5 do 10
t") at 10,00 KM; both classes take 10 tonnes, and one charge cannot be both (`conflict`). Points b) and c)
share 5 tonnes (10,00 against 7,00 KM, `collide_b_c_at_5t`), points c) and d) 2,5 tonnes (7,00 against 5,00
KM, `collide_c_d_at_2500kg`).

**Priority.** One act and point, so *posterior* does not apply; the classes cross (20 t only under a), 7 t only
under b)), so *specialis* does not; no clause orders the points. Genuine (`genuine_of_one_act`).

**Readings.**

* "do x" and "od x" are read inclusive, as the act's own lists show: čl. 5 st. 1 tač. 5 "do 2000 komada" /
  "od 2001", čl. 10 tač. 1 "do 1.000 kg" / "od 1.001 kg", čl. 10 tač. 3 "do 3 t" / "preko 3 t" (the same
  article: where the next class was to start after x, the drafter wrote "preko x"), čl. 11 st. 1 "do 50.000
  litara" / "Preko 50.000". The list runs from the largest class down, so "od 10 do 25 t" and "od 5 do 10 t"
  name the same end, 10 t, twice.
* Point 5 fixes a lump sum per day for each class ("plaća se dnevno naknada"); unlike point 3 it does not say
  "po toni". Lump sums in classes are classes of the day's quantity (a graduated reading would add the sums of
  the lower classes, 5 + 7 + 10 + 12 KM, for a quantity above 10 t, which the text does not suggest). Read as
  rates per tonne, the class amounts would still differ at 10 t.
* The measure is the day's quantity of raw milk at the place of production, in kilograms; the conduct is the
  daily charge, in fening.
-/

namespace BihLaw.Findings.Bih0636CrossCheck

open BihLaw BihLaw.Patterns

/-- Raw milk at its place of production, on one day. -/
structure Situation where
  /-- on the territory of the Federation (čl. 1) -/
  inFederation : Bool
  /-- the examination and control is one prescribed by the acts named in čl. 3 -/
  prescribed : Bool
  /-- a veterinary-health examination and control of food of animal origin at the place of production (čl. 10) -/
  atPlaceOfProduction : Bool
  /-- the food examined is raw milk (čl. 10 tač. 5) -/
  rawMilk : Bool
  /-- the day's quantity of raw milk, in kilograms -/
  dayKg : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The conditions of čl. 10 tač. 5 other than the class, with čl. 1 and čl. 3: a prescribed examination and
control of raw milk at the place of production, in the Federation. -/
def covered (s : Situation) : Bool :=
  s.inFederation && s.prescribed && s.atPlaceOfProduction && s.rawMilk

def quantityOf (s : Situation) : Qty .count := ⟨s.dayKg⟩

/-- čl. 10 tač. 5 a: "a) od 10 do 25 t 12,00 KM". Condition: `covered`, the day's quantity from 10 000 to
25 000 kg (both inclusive). Outcome: 12,00 KM. -/
def pointA : ClassRule Situation .count .fening :=
  { source := src "čl. 10 tač. 5 a", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { lower := .atLeast ⟨10000⟩, upper := .atMost ⟨25000⟩ },
    outcome := km 12 }

/-- čl. 10 tač. 5 b: "b) od 5 do 10 t 10,00 KM". Condition: `covered`, the day's quantity from 5 000 to
10 000 kg (both inclusive). Outcome: 10,00 KM. -/
def pointB : ClassRule Situation .count .fening :=
  { source := src "čl. 10 tač. 5 b", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { lower := .atLeast ⟨5000⟩, upper := .atMost ⟨10000⟩ },
    outcome := km 10 }

/-- čl. 10 tač. 5 c: "c) od 2,5 do 5 t 7,00 KM". -/
def pointC : ClassRule Situation .count .fening :=
  { source := src "čl. 10 tač. 5 c", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { lower := .atLeast ⟨2500⟩, upper := .atMost ⟨5000⟩ },
    outcome := km 7 }

/-- čl. 10 tač. 5 d: "d) do 2,5 t 5,00 KM". -/
def pointD : ClassRule Situation .count .fening :=
  { source := src "čl. 10 tač. 5 d", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { upper := .atMost ⟨2500⟩ },
    outcome := km 5 }

/-- Raw milk at its place of production in the Federation, all conditions met, `kg` kilograms on the day. -/
def day (kg : Nat) : Situation :=
  { inFederation := true, prescribed := true, atPlaceOfProduction := true, rawMilk := true, dayKg := kg }

/-- The witness: a day of exactly 10 tonnes of raw milk. -/
def witness : Situation := day 10000

theorem collide : Collide pointA.toNorm pointB.toNorm witness :=
  ClassRule.collide
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (by decide)

/-- Raw milk examined at its place of production in the Federation on a day of exactly 10 tonnes: point a)
("od 10 do 25 t") fixes the daily charge at 12,00 KM, point b) ("od 5 do 10 t") at 10,00 KM. Same act,
classes that cross, no clause ordering them: genuine. -/
theorem conflict : GenuineConflict pointA.toNorm pointB.toNorm :=
  genuine_of_one_act collide rfl
    (t₁ := day 20000) (t₂ := day 7000)
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Points b) and c) share 5 tonnes: 10,00 against 7,00 KM. -/
theorem collide_b_c_at_5t : Collide pointB.toNorm pointC.toNorm (day 5000) :=
  ClassRule.collide
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (by decide)

/-- Points c) and d) share 2,5 tonnes: 7,00 against 5,00 KM. -/
theorem collide_c_d_at_2500kg : Collide pointC.toNorm pointD.toNorm (day 2500) :=
  ClassRule.collide
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (by decide)

/-- Control: strictly between 5 and 10 tonnes only point b) applies (a) needs 10 t or more). -/
theorem no_collide_between (s : Situation) (h : s.dayKg < 10000) :
    ¬ Collide pointA.toNorm pointB.toNorm s := by
  intro hc
  have ha : 10000 ≤ s.dayKg := hc.1.1.2.1
  omega

/-- čl. 4 st. 1 and čl. 21 st. 2 multiply the charge by the same factor whichever point fixes it: scaled
alike, the two amounts stay different. -/
theorem adjusted_amounts_differ (p : Nat) (hp : 0 < p) : (km 12).val * p ≠ (km 10).val * p := by
  show (12 * 100 + 0) * p ≠ (10 * 100 + 0) * p
  omega

end BihLaw.Findings.Bih0636CrossCheck
