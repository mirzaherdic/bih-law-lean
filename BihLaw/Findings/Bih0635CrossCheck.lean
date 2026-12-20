import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0635, cross-check (MH-723)

Second formalization, written without reading `BihLaw.Findings.Bih0635` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 51/11 with the amending rulebooks 55/12, 5/16 and 62/21 applied; no official
consolidated text; none of the amendments touches čl. 1, 2, 3, 4 or 9). In force the day after publication,
11. 8. 2011 (čl. 34).

**The act.** A rulebook of the Federal Minister of Agriculture, Water Management and Forestry:

* čl. 1: it sets "visine naknada za obavezne veterinarsko-zdravstvene preglede i kontrolu na teritoriji
  Federacije Bosne i Hercegovine …"; čl. 3: charges are paid for the examinations and controls prescribed by
  the acts it names.
* čl. 2: "veterinarsko-zdravstveni pregled i kontrola prerade mesa i mlijeka: podrazumijeva pregled prispijeća
  sirovina životinjskog porijekla u odobreni objekat, …"; "obrtnička - zanatski objekat: objekat u kojem se
  zakolje do 10 životinja dnevno odnosno do 1000 komada peradi na sat ili se zaprimi sirovog mlijeka do 1000
  litara dnevno."
* čl. 9: "Za veterinarsko-zdravstveni pregled i kontrolu prerade mesa u objektima manjeg kapaciteta
  (obrtnički-zanatski objekti) gdje se meso obrađuje, prerađuje ili dorađuje plaća se mjesečno naknada u
  visini: 1. do 5 tona 125,00 KM 2. od 5 do 10 tona 175,00 KM 3. za svaku započetu tonu iznad 10 tona 15,00
  KM".
* čl. 4 st. 1 (+30 % outside working hours), čl. 4 st. 2 (transport costs added) and čl. 21 st. 2 (−90 % in
  an establishment registered for export with HACCP or ISO standards applied; it names čl. 9) change the
  charge whichever point fixes it, alike for both points (`adjusted_amounts_differ`). No provision carves a
  case out of čl. 9 or orders its points (read: čl. 1 to 34).

**The collision.** A craft meat-processing establishment whose quantity in one month is exactly 5 tonnes.
Point 1 ("do 5 tona") fixes the monthly charge at 125,00 KM, point 2 ("od 5 do 10 tona") at 175,00 KM; both
classes take 5 tonnes, and one charge cannot be both (`conflict`). Point 3 ("iznad 10 tona") is exclusive
and meets no other point (`no_collide_2_3`).

**Priority.** One act and article, so *posterior* does not apply; the classes cross (3 t only under point 1,
8 t only under point 2), so *specialis* does not; no clause orders the points. Genuine (`genuine_of_one_act`).

**Readings.**

* "do x" and "od x" are read inclusive, as the act's own lists show: čl. 5 st. 1 tač. 5 "do 2000 komada" /
  "od 2001", čl. 10 tač. 1 "do 1.000 kg" / "od 1.001 kg", čl. 10 tač. 3 "do 3 t" / "preko 3 t", čl. 11 st. 1
  "do 50.000 litara" / "Preko 50.000": where the next class was to start after x, the drafter wrote "od x+1"
  or "preko x".
* The points are classes of the month's quantity, each fixing one lump sum ("plaća se mjesečno naknada u
  visini: … 125,00 KM"). A graduated reading (125,00 KM for the first 5 tonnes plus 175,00 KM for any quantity
  between 5 and 10) would charge 300,00 KM for 5,001 tonnes and treat a lump sum as a band rate; lump sums in
  classes are read as classes, and point 3, a rate per started tonne above 10 tonnes, adds to point 2's sum
  (175,00 KM plus 15,00 KM a started tonne), which the class reading of points 1 and 2 fits. This differs from
  the per-tonne rates of čl. 8 (BIH-0634), where the graduated reading is open.
* The measure is the month's quantity of meat worked, processed or finished, in kilograms ("mjesečno …
  do 5 tona"); the conduct is the monthly charge, in fening.
* "objekti manjeg kapaciteta (obrtnički-zanatski objekti)" is a condition of both points (`craft`); čl. 2
  defines the craft establishment by slaughter or milk intake, which a pure processing plant does not do, so
  whether a given plant is one is a question of fact this module leaves to the field; the witness is a craft
  establishment (for instance one attached to a craft slaughterhouse slaughtering up to 10 animals a day).
* "obrađuje, prerađuje ili dorađuje" is a disjunction, as worded.
-/

namespace BihLaw.Findings.Bih0635CrossCheck

open BihLaw BihLaw.Patterns

/-- A craft establishment and one month of its work. -/
structure Situation where
  /-- on the territory of the Federation (čl. 1) -/
  inFederation : Bool
  /-- the examination and control is one prescribed by the acts named in čl. 3 -/
  prescribed : Bool
  /-- a veterinary-health examination and control of meat processing (čl. 2, čl. 9) is carried out -/
  meatProcessingControl : Bool
  /-- the establishment is one of smaller capacity, a craft establishment (čl. 9, čl. 2) -/
  craft : Bool
  /-- meat is worked ("obrađuje") in the establishment -/
  meatWorked : Bool
  /-- meat is processed ("prerađuje") -/
  meatProcessed : Bool
  /-- meat is finished ("dorađuje") -/
  meatFinished : Bool
  /-- the quantity in the month, in kilograms -/
  monthKg : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The conditions of čl. 9 other than the class, with čl. 1 and čl. 3: an examination and control of meat
processing, prescribed by the acts of čl. 3, in the Federation, in a craft establishment where meat is
worked, processed or finished. -/
def covered (s : Situation) : Bool :=
  s.inFederation && s.prescribed && s.meatProcessingControl && s.craft &&
    (s.meatWorked || s.meatProcessed || s.meatFinished)

def quantityOf (s : Situation) : Qty .count := ⟨s.monthKg⟩

/-- čl. 9 tač. 1: "plaća se mjesečno naknada u visini: 1. do 5 tona 125,00 KM". Condition: `covered`, and
the month's quantity up to 5 000 kg (inclusive). Outcome: 125,00 KM. -/
def point1 : ClassRule Situation .count .fening :=
  { source := src "čl. 9 tač. 1", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { upper := .atMost ⟨5000⟩ },
    outcome := km 125 }

/-- čl. 9 tač. 2: "2. od 5 do 10 tona 175,00 KM". Condition: `covered`, and the month's quantity from 5 000
to 10 000 kg (both inclusive). Outcome: 175,00 KM. -/
def point2 : ClassRule Situation .count .fening :=
  { source := src "čl. 9 tač. 2", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := quantityOf,
    band := { lower := .atLeast ⟨5000⟩, upper := .atMost ⟨10000⟩ },
    outcome := km 175 }

/-- A craft meat-processing establishment in the Federation, all conditions met, in a month of `kg`
kilograms (it processes meat; whether it also works or finishes it does not matter under 'ili'). -/
def month (kg : Nat) : Situation :=
  { inFederation := true, prescribed := true, meatProcessingControl := true, craft := true,
    meatWorked := false, meatProcessed := true, meatFinished := false, monthKg := kg }

/-- The witness: a month of exactly 5 tonnes. -/
def witness : Situation := month 5000

theorem collide : Collide point1.toNorm point2.toNorm witness :=
  ClassRule.collide
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (by decide)

/-- A craft meat-processing establishment in the Federation with exactly 5 tonnes in a month: point 1
("do 5 tona") fixes the monthly charge at 125,00 KM, point 2 ("od 5 do 10 tona") at 175,00 KM. Same act,
classes that cross, no clause ordering them: genuine. -/
theorem conflict : GenuineConflict point1.toNorm point2.toNorm :=
  genuine_of_one_act collide rfl
    (t₁ := month 3000) (t₂ := month 8000)
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: point 3 ("za svaku započetu tonu iznad 10 tona") begins above 10 tonnes, so the class of point 2
("do 10 tona", inclusive) never shares a month with it. -/
theorem no_collide_2_3 (s : Situation) (h2 : point2.toNorm.applies s) : ¬ 10000 < s.monthKg := by
  have hb : s.monthKg ≤ 10000 := h2.1.2.2
  omega

/-- Control: below 5 tonnes only point 1 applies. -/
theorem no_collide_below (s : Situation) (h5 : s.monthKg < 5000) :
    ¬ Collide point1.toNorm point2.toNorm s := by
  intro h
  have hb : 5000 ≤ s.monthKg := h.2.1.1.2.1
  omega

/-- Control: a month in the Federation that is not of a craft establishment falls under neither point. -/
theorem not_craft_outside (s : Situation) (hc : s.craft = false) : ¬ point1.toNorm.applies s := by
  intro h
  have h1 : covered s = true := h.1.1
  simp [covered, hc] at h1

/-- čl. 4 st. 1 and čl. 21 st. 2 multiply the charge by the same factor whichever point fixes it: scaled
alike, the two amounts stay different. -/
theorem adjusted_amounts_differ (p : Nat) (hp : 0 < p) : (km 125).val * p ≠ (km 175).val * p := by
  show (125 * 100 + 0) * p ≠ (175 * 100 + 0) * p
  omega

end BihLaw.Findings.Bih0635CrossCheck
