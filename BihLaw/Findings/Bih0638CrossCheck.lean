import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0638, cross-check (MH-723)

Second formalization, written without reading `BihLaw.Findings.Bih0638` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 51/11 with the amending rulebooks 55/12, 5/16 and 62/21 applied; no official
consolidated text; none of the amendments touches čl. 1, 2, 3, 4 or 13). In force the day after publication,
11. 8. 2011 (čl. 34).

**The act.** A rulebook of the Federal Minister of Agriculture, Water Management and Forestry:

* čl. 1: it sets "visine naknada za obavezne veterinarsko-zdravstvene preglede i kontrolu na teritoriji
  Federacije Bosne i Hercegovine …"; čl. 3: charges are paid for the examinations and controls prescribed by
  the acts it names.
* čl. 2: "veterinarsko-zdravstveni pregled i kontrola ribe, rakova, školjkaša, … : podrazumijeva pregled
  nakon ulova, … skladištenja, u vrijeme čišćenja ili proizvodnje proizvoda, …".
* čl. 13: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima za obradu, preradu ili doradu ribljih
  proizvoda plaća se mjesečna naknada u visini: 1. do 1 tone 30,00 KM 2. od 1 do 2 tone 40,00 KM 3. od 2 do 5
  tona 80,00 KM 4. za svaku započetu tonu iznad 5 tona 8,00 KM".
* čl. 4 st. 1 (+30 % outside working hours), čl. 4 st. 2 (transport costs added) and čl. 21 st. 2 (−90 % in
  an establishment registered for export with HACCP or ISO standards applied; it names čl. 13) change the
  charge whichever point fixes it, alike for both points (`adjusted_amounts_differ`). No provision carves a
  case out of čl. 13 or orders its points (read: čl. 1 to 34; čl. 15 charges aquaculture products by the kg,
  not establishments for fish products by the month).

**The collision.** An establishment working, processing or finishing fish products whose quantity in one
month is exactly 1 tonne. Point 1 ("do 1 tone") fixes the monthly charge at 30,00 KM, point 2 ("od 1 do 2
tone") at 40,00 KM; both classes take 1 tonne, and one charge cannot be both (`conflict`). Points 2 and 3
share 2 tonnes (40,00 against 80,00 KM, `collide_2_3_at_2t`). Point 4 ("iznad 5 tona") is exclusive.

**Priority.** One act and article, so *posterior* does not apply; the classes cross (500 kg only under point
1, 1,5 t only under point 2), so *specialis* does not; no clause orders the points. Genuine
(`genuine_of_one_act`).

**Readings.**

* "do x" and "od x" are read inclusive, as the act's own lists show: čl. 5 st. 1 tač. 5 "do 2000 komada" /
  "od 2001", čl. 10 tač. 1 "do 1.000 kg" / "od 1.001 kg", čl. 10 tač. 3 "do 3 t" / "preko 3 t", čl. 11 st. 1
  "do 50.000 litara" / "Preko 50.000": where the next class was to start after x, the drafter wrote "od x+1"
  or "preko x".
* The points are classes of the month's quantity, each fixing one lump sum ("plaća se mjesečna naknada u
  visini: … 30,00 KM"); a graduated reading would charge 70,00 KM for 1,001 tonnes and treat a lump sum as a
  band rate. Point 4, a rate per started tonne above 5 tonnes, adds to point 3's sum, which the class reading
  of points 1 to 3 fits.
* The measure is the month's quantity of fish products of the establishment, in kilograms ("mjesečna …
  do 1 tone"); the act does not say whether received or dispatched, and the witness needs neither. The
  conduct is the monthly charge, in fening.
* "obradu, preradu ili doradu" is a disjunction, as worded.
-/

namespace BihLaw.Findings.Bih0638CrossCheck

open BihLaw BihLaw.Patterns

/-- An establishment for fish products and one month of its work. -/
structure Situation where
  /-- on the territory of the Federation (čl. 1) -/
  inFederation : Bool
  /-- the examination and control is one prescribed by the acts named in čl. 3 -/
  prescribed : Bool
  /-- an examination and control in the establishment is carried out (čl. 13) -/
  controlInEstablishment : Bool
  /-- fish products are worked ("obradu") in the establishment -/
  fishWorked : Bool
  /-- fish products are processed ("preradu") -/
  fishProcessed : Bool
  /-- fish products are finished ("doradu") -/
  fishFinished : Bool
  /-- the month's quantity of fish products, in kilograms -/
  monthKg : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The conditions of čl. 13 other than the class, with čl. 1 and čl. 3: a prescribed examination and control
in an establishment where fish products are worked, processed or finished, in the Federation. -/
def covered (s : Situation) : Bool :=
  s.inFederation && s.prescribed && s.controlInEstablishment &&
    (s.fishWorked || s.fishProcessed || s.fishFinished)

def quantityOf (s : Situation) : Qty .count := ⟨s.monthKg⟩

/-- čl. 13 tač. 1: "plaća se mjesečna naknada u visini: 1. do 1 tone 30,00 KM". Condition: `covered`, the
month's quantity up to 1 000 kg (inclusive). Outcome: 30,00 KM. -/
def point1 : ClassRule Situation .count .fening :=
  { source := src "čl. 13 tač. 1", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { upper := .atMost ⟨1000⟩ },
    outcome := km 30 }

/-- čl. 13 tač. 2: "2. od 1 do 2 tone 40,00 KM". Condition: `covered`, the month's quantity from 1 000 to
2 000 kg (both inclusive). Outcome: 40,00 KM. -/
def point2 : ClassRule Situation .count .fening :=
  { source := src "čl. 13 tač. 2", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { lower := .atLeast ⟨1000⟩, upper := .atMost ⟨2000⟩ },
    outcome := km 40 }

/-- čl. 13 tač. 3: "3. od 2 do 5 tona 80,00 KM". -/
def point3 : ClassRule Situation .count .fening :=
  { source := src "čl. 13 tač. 3", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { lower := .atLeast ⟨2000⟩, upper := .atMost ⟨5000⟩ },
    outcome := km 80 }

/-- An establishment processing fish products in the Federation, all conditions met, `kg` kilograms in the
month (it processes; whether it also works or finishes does not matter under 'ili'). -/
def month (kg : Nat) : Situation :=
  { inFederation := true, prescribed := true, controlInEstablishment := true, fishWorked := false,
    fishProcessed := true, fishFinished := false, monthKg := kg }

/-- The witness: a month of exactly 1 tonne. -/
def witness : Situation := month 1000

theorem collide : Collide point1.toNorm point2.toNorm witness :=
  ClassRule.collide
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (by decide)

/-- An establishment processing fish products in the Federation with exactly 1 tonne in a month: point 1
("do 1 tone") fixes the monthly charge at 30,00 KM, point 2 ("od 1 do 2 tone") at 40,00 KM. Same act,
classes that cross, no clause ordering them: genuine. -/
theorem conflict : GenuineConflict point1.toNorm point2.toNorm :=
  genuine_of_one_act collide rfl
    (t₁ := month 500) (t₂ := month 1500)
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Points 2 and 3 share 2 tonnes: 40,00 against 80,00 KM. -/
theorem collide_2_3_at_2t : Collide point2.toNorm point3.toNorm (month 2000) :=
  ClassRule.collide
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (by decide)

/-- Control: below 1 tonne only point 1 applies. -/
theorem no_collide_below (s : Situation) (h1 : s.monthKg < 1000) :
    ¬ Collide point1.toNorm point2.toNorm s := by
  intro h
  have hb : 1000 ≤ s.monthKg := h.2.1.1.2.1
  omega

/-- čl. 4 st. 1 and čl. 21 st. 2 multiply the charge by the same factor whichever point fixes it: scaled
alike, the two amounts stay different. -/
theorem adjusted_amounts_differ (p : Nat) (hp : 0 < p) : (km 30).val * p ≠ (km 40).val * p := by
  show (30 * 100 + 0) * p ≠ (40 * 100 + 0) * p
  omega

end BihLaw.Findings.Bih0638CrossCheck
