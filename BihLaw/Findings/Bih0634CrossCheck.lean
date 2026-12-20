import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0634, cross-check (MH-723)

Second formalization, written without reading `BihLaw.Findings.Bih0634` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 51/11 with the amending rulebooks 55/12, 5/16 and 62/21 applied; no official
consolidated text; none of the amendments touches čl. 1, 2, 3, 4 or 8). In force the day after publication,
11. 8. 2011 (čl. 34).

**The act.** A rulebook of the Federal Minister of Agriculture, Water Management and Forestry:

* čl. 1: it sets "visine naknada za obavezne veterinarsko-zdravstvene preglede i kontrolu na teritoriji
  Federacije Bosne i Hercegovine, način njihovog obračunavanja …".
* čl. 2: "veterinarsko-zdravstveni pregled i kontrola prerade mesa i mlijeka: podrazumijeva pregled prispijeća
  sirovina životinjskog porijekla u odobreni objekat, … nadzor higijenskih uslova tehnološkog procesa, …".
* čl. 3: charges are paid for the examinations and controls prescribed by the Zakon o veterinarstvu u BiH, the
  state Pravilnik o organizaciji službenih kontrola … and the Zakon o veterinarstvu (FBiH).
* čl. 8: "Za veterinarsko-zdravstveni pregled i kontrolu prerade mesa u objektima, gdje se meso obrađuje,
  prerađuje i dorađuje plaća se dnevno naknada po toni proizvoda u visini: 1. do 3 tone 10,00 KM 2. od 3 do 10
  tona 8,00 KM 3. od 10 do 15 tona 6,00 KM 4. za svaku započetu tonu iznad 15 tona 4,00 KM".
* čl. 4 st. 1 (+30 % outside working hours), čl. 4 st. 2 (transport costs added) and čl. 21 st. 2 (−90 % in
  an establishment registered for export with HACCP or ISO standards applied; it names čl. 8) change the
  charge whichever point fixes it: they apply alike to both points and cannot make two different rates equal
  (`adjusted_rates_differ`). No provision carves a case out of čl. 8 or orders its points (read: čl. 1 to 34;
  čl. 9 governs craft establishments, `obrtnički-zanatski objekti`, and would displace čl. 8 there for both
  points alike, so it is not modelled: the witness is any establishment čl. 8 covers).

**The collision (class reading).** A meat-processing establishment whose product on one day is exactly 3
tonnes. Point 1 ("do 3 tone") fixes the charge at 10,00 KM per tonne, point 2 ("od 3 do 10 tona") at 8,00 KM
per tonne; both classes take 3 tonnes, and one rate cannot be both (`conflict`). Points 2 and 3 share 10
tonnes the same way (`collide_at_10t`). Point 4 ("iznad 15 tona") is exclusive and meets no other point.

**Priority.** One act and article, so *posterior* does not apply; the classes cross (2 t only under point 1,
5 t only under point 2), so *specialis* does not; no clause orders the points. Genuine (`genuine_of_one_act`).

**Readings.**

* "do x" is read inclusive and "od x" inclusive. The act's own lists show it: čl. 5 st. 1 tač. 5 "do 2000
  komada" / "od 2001", čl. 10 tač. 1 "do 1.000 kg" / "od 1.001 kg", čl. 10 tač. 3 "do 3 t" / "preko 3 t",
  čl. 11 st. 1 "do 50.000 litara" / "Preko 50.000", čl. 18 "Od 25 do 50 t" / "Preko 50 t": where the drafter
  meant the next class to start after x, it wrote "od x+1" or "preko x", so "do x" includes x.
* **Class against graduated reading.** On the *class* reading the day's whole product falls into one class,
  which fixes the rate for every tonne of it; this module proves the conflict on that reading (`conflict`).
  The text also bears a *graduated* reading: the first 3 tonnes of a day at 10,00 KM, the tonnes between 3
  and 10 at 8,00 KM, and so on, as point 4 words its own class ("za svaku započetu tonu iznad 15 tona"). Over
  a continuous quantity the graduated points charge disjoint parts of the day's product and nothing collides
  (`graduated_parts_split`, `graduated_part2_at_3t`). Written blind, this module left that reading open.
  *Added after the comparison (MH-723):* the act does not charge fractions of a tonne. It counts started
  tonnes ("za svaku započetu tonu", čl. 7 st. 1, 3 and 4, čl. 8 tač. 4), so a graduated reading charges the
  day's started tonnes one by one. With both ends inclusive, the third tonne is "do 3 tone" and "od 3 do 10
  tona" alike, and it collides there too (`graduated_started_tonne_collide`), as the first module says. Only
  the exclusive reading of "do" removes the collision, and the act's own lists exclude it (above).
* The measure is the day's product of the establishment in kilograms ("dnevno … po toni proizvoda"); the
  conduct is the rate charged per tonne, in fening (10,00 KM is 1 000).
* "obrađuje, prerađuje i dorađuje" is encoded as worded (all three); čl. 9 says "ili". The witness does all
  three, so it falls under either wording, and both points share the condition.
-/

namespace BihLaw.Findings.Bih0634CrossCheck

open BihLaw BihLaw.Patterns

/-- An establishment and one day of its work. -/
structure Situation where
  /-- on the territory of the Federation (čl. 1) -/
  inFederation : Bool
  /-- the examination and control is one prescribed by the acts named in čl. 3 -/
  prescribed : Bool
  /-- a veterinary-health examination and control of meat processing (čl. 2, čl. 8) is carried out -/
  meatProcessingControl : Bool
  /-- meat is worked ("obrađuje") in the establishment -/
  meatWorked : Bool
  /-- meat is processed ("prerađuje") -/
  meatProcessed : Bool
  /-- meat is finished ("dorađuje") -/
  meatFinished : Bool
  /-- the establishment's product on the day, in kilograms -/
  productKg : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The conditions of čl. 8 other than the class, with čl. 1 and čl. 3: an examination and control of meat
processing, prescribed by the acts of čl. 3, in the Federation, in an establishment where meat is worked,
processed and finished. -/
def covered (s : Situation) : Bool :=
  s.inFederation && s.prescribed && s.meatProcessingControl && s.meatWorked && s.meatProcessed && s.meatFinished

def productOf (s : Situation) : Qty .count := ⟨s.productKg⟩

/-- čl. 8 tač. 1: "plaća se dnevno naknada po toni proizvoda u visini: 1. do 3 tone 10,00 KM". Condition:
`covered`, and the day's product up to 3 000 kg (inclusive). Outcome: 10,00 KM per tonne. -/
def point1 : ClassRule Situation .count .fening :=
  { source := src "čl. 8 tač. 1", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := productOf,
    band := { upper := .atMost ⟨3000⟩ },
    outcome := km 10 }

/-- čl. 8 tač. 2: "2. od 3 do 10 tona 8,00 KM". Condition: `covered`, and the day's product from 3 000 to
10 000 kg (both inclusive). Outcome: 8,00 KM per tonne. -/
def point2 : ClassRule Situation .count .fening :=
  { source := src "čl. 8 tač. 2", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := productOf,
    band := { lower := .atLeast ⟨3000⟩, upper := .atMost ⟨10000⟩ },
    outcome := km 8 }

/-- čl. 8 tač. 3: "3. od 10 do 15 tona 6,00 KM". -/
def point3 : ClassRule Situation .count .fening :=
  { source := src "čl. 8 tač. 3", enacted := 20110811,
    conditions := fun s => covered s = true,
    measure := productOf,
    band := { lower := .atLeast ⟨10000⟩, upper := .atMost ⟨15000⟩ },
    outcome := km 6 }

/-- A meat-processing establishment in the Federation, all conditions met, on a day of `kg` kilograms. -/
def day (kg : Nat) : Situation :=
  { inFederation := true, prescribed := true, meatProcessingControl := true, meatWorked := true,
    meatProcessed := true, meatFinished := true, productKg := kg }

/-- The witness: a day of exactly 3 tonnes. -/
def witness : Situation := day 3000

theorem collide : Collide point1.toNorm point2.toNorm witness :=
  ClassRule.collide
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (by decide)

/-- A meat-processing establishment in the Federation whose product on one day is exactly 3 tonnes: point 1
("do 3 tone") fixes 10,00 KM per tonne, point 2 ("od 3 do 10 tona") 8,00 KM. Same act, classes that cross,
no clause ordering them: genuine, on the class reading. -/
theorem conflict : GenuineConflict point1.toNorm point2.toNorm :=
  genuine_of_one_act collide rfl
    (t₁ := day 2000) (t₂ := day 5000)
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Points 2 and 3 share 10 tonnes: 8,00 KM against 6,00 KM per tonne. -/
theorem collide_at_10t : Collide point2.toNorm point3.toNorm (day 10000) :=
  ClassRule.collide
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (ClassRule.applies_of rfl (by decide) (fun e he => by cases he))
    (by decide)

/-- Control: below 3 tonnes only point 1 applies. -/
theorem no_collide_below (s : Situation) (h3 : s.productKg < 3000) :
    ¬ Collide point1.toNorm point2.toNorm s := by
  intro h
  have hb : 3000 ≤ s.productKg := h.2.1.1.2.1
  omega

/-- čl. 4 st. 1 and čl. 21 st. 2 multiply the charge by the same factor (13/10, 1/10) whichever point fixes
it: scaled alike, the two rates stay different. -/
theorem adjusted_rates_differ (p : Nat) (hp : 0 < p) : (km 10).val * p ≠ (km 8).val * p := by
  show (10 * 100 + 0) * p ≠ (8 * 100 + 0) * p
  omega

/-! ### The graduated reading (control)

Read as graduated bands over a continuous quantity, point 1 charges the part of the day's product up to
3 000 kg and point 2 the part between 3 000 and 10 000 kg. The act does not charge that way: it counts started
tonnes (below). -/

/-- The part of a day's product point 1 charges on the graduated reading. -/
def gradPart1 (kg : Nat) : Nat := min kg 3000

/-- The part point 2 charges on the graduated reading. -/
def gradPart2 (kg : Nat) : Nat := min kg 10000 - min kg 3000

/-- On the graduated reading the two parts split the product up to 10 tonnes: every kilogram is charged
once. -/
theorem graduated_parts_split (kg : Nat) : gradPart1 kg + gradPart2 kg = min kg 10000 := by
  unfold gradPart1 gradPart2
  omega

/-- … and on a day of exactly 3 tonnes point 2 charges nothing: no collision on that reading. -/
theorem graduated_part2_at_3t : gradPart2 3000 = 0 := by decide

/-! ### The graduated reading counted in started tonnes (added after the comparison, MH-723) -/

/-- One started tonne of a day's product: the `index`-th, counted from 1, of the day's started tonnes. -/
structure StartedTonne where
  day : Situation
  index : Nat
  deriving Repr, DecidableEq

/-- The tonne is one of the day's started tonnes: it starts below the day's product. -/
def StartedTonne.exists (t : StartedTonne) : Prop := 1 ≤ t.index ∧ (t.index - 1) * 1000 < t.day.productKg

/-- čl. 8 tač. 1, graduated: the started tonnes up to the third are charged 10,00 KM each. -/
def gradPoint1 : Norm StartedTonne (Qty .fening) :=
  { source := src "čl. 8 tač. 1", enacted := 20110811,
    scope := fun t => covered t.day = true ∧ t.exists ∧ t.index ≤ 3,
    deontic := .duty fun _ c => c = km 10 }

/-- čl. 8 tač. 2, graduated: the started tonnes from the third to the tenth are charged 8,00 KM each. -/
def gradPoint2 : Norm StartedTonne (Qty .fening) :=
  { source := src "čl. 8 tač. 2", enacted := 20110811,
    scope := fun t => covered t.day = true ∧ t.exists ∧ 3 ≤ t.index ∧ t.index ≤ 10,
    deontic := .duty fun _ c => c = km 8 }

/-- On a day of exactly 3 tonnes, the third started tonne is charged 10,00 KM under point 1 and 8,00 KM under
point 2: the graduated reading counted in started tonnes collides too. -/
theorem graduated_started_tonne_collide : Collide gradPoint1 gradPoint2 ⟨day 3000, 3⟩ :=
  ⟨⟨⟨rfl, ⟨by decide, by decide⟩, by decide⟩, fun e he => by cases he⟩,
   ⟨⟨rfl, ⟨by decide, by decide⟩, by decide, by decide⟩, fun e he => by cases he⟩,
   fun c h => absurd (h.1.symm.trans h.2) (by decide)⟩

end BihLaw.Findings.Bih0634CrossCheck
