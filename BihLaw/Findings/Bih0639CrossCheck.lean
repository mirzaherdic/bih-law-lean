import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0639, cross-check (MH-726)

Second formalization, written without reading `BihLaw.Findings.Bih0639` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 51/11 with the amending rulebooks 55/12, 5/16 and 62/21 applied; none of them
touches čl. 1 to 4 or čl. 14; no official consolidated text).

**The act.** A rulebook of the Federal Minister of Agriculture, Water Management and Forestry:

* čl. 1: it fixes "visine naknada za obavezne veterinarsko-zdravstvene preglede i kontrolu na teritoriji
  Federacije Bosne i Hercegovine, način njihovog obračunavanja".
* čl. 3: "Naknade se plaćaju za izvršene veterinarsko-zdravstvene preglede i kontrole propisane" by the state
  and Federation veterinary laws and the state rulebook on official controls.
* čl. 4 st. 1: "Za veterinarsko-zdravstvene preglede utvrđene ovim pravilnikom, koji se obavljaju izvan radnog
  vremena plaća se naknada povećana za 30%." (st. 2: transport costs are charged "pored naknada", apart from
  the charge.)
* čl. 14: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima koji se bave poslovima prepakiranja i
  ambalažiranja proizvoda animalnog porijekla plaća se mjesečna naknada u visini:
  1. do 1 tone 30,00 KM
  2. od 1 do 3 tone 40,00 KM
  3. od 3 do 5 tona 80,00 KM
  4. za svaku započetu tonu iznad 5 tona 10,00 KM".
* čl. 21 st. 2 reduces by 90 % only the charges "iz čl. 5., 6., 7., 8., 9.,10., 11. i 13." (in an
  establishment registered for export with HACCP or ISO): čl. 14 is not listed, so no reduction reaches it.
  čl. 25: all charges are without VAT. čl. 29 st. 1: the owner or user of the registered establishment pays the
  invoices. No other article of the act carves a case out of čl. 14 or orders its points (read: čl. 1 to 34;
  čl. 2 defines no "do", "od" or "tona" and has no definition for repacking establishments).

**The collision.** An establishment in the Federation engaged in repacking and packaging products of animal
origin, whose prescribed examination and control were carried out in the month, in regular working time, with
exactly 1 tonne (1 000 kg) in the month. Point 1 ("do 1 tone") fixes a monthly charge of 30,00 KM, point 2
("od 1 do 3 tone") 40,00 KM. One monthly charge cannot be both (`conflict`). The same holds out of working
time, where čl. 4 st. 1 raises both by 30 % (39,00 against 52,00 KM, `collide_outsideHours`). Points 2 and 3
share 3 tonnes the same way (40,00 against 80,00 KM, `conflict_2_3`).

**Priority.** One act and one article, so *posterior* does not apply (the same `source.act`); the classes
cross (500 kg only under point 1, 2 000 kg only under point 2), so *specialis* does not; no clause orders the
points. Genuine (`Patterns.genuine_of_one_act`).

**Readings.**

* "do 1 tone" is read inclusive (1 t is "up to 1 t"), as Bosnian legal usage reads "do x", and as čl. 14
  itself requires: point 4 begins "iznad 5 tona", so point 3's "do 5 tona" must include 5 t, or a month of
  exactly 5 t would fall in no point; read the same way, "do 1 tone" includes 1 t. "od 1" is inclusive
  ("from 1 t"). The doubt: elsewhere the act writes "do uključujući" where it means inclusive (čl. 5), so a
  reader could take a bare "do" as exclusive; then there would be no overlap at 1 t or 3 t but a hole at 5 t.
  Under either reading čl. 14 is defective; this module proves the overlap of the inclusive reading.
* "u visini" fixes the charge (one exact value), not a minimum or a maximum: the points are alternative classes
  of one monthly charge. Amounts in fening (30,00 KM is 3 000).
* The measure is not named by the article ("do 1 tone" of what): it is read as the quantity of products of
  animal origin repacked or packaged in the establishment in the month, since the charge is monthly and the
  establishment's business is that repacking. It is kept in kilograms, so 1 tonne is 1 000 kg; with inclusive
  ends no value between the points is left out whatever the unit.
* "prepakiranja i ambalažiranja" is encoded as both activities; the witness has both, so the conflict holds
  also if 'i' is read as 'ili'. Both norms carry the same conditions, so the choice does not affect *specialis*.
* The surcharge of čl. 4 st. 1 is modelled as part of the charge due (base × 130 %), for all examinations of
  the month outside working time; whether a month with only some examinations outside working time raises the
  charge in part is left open: the witness is in regular working time.
-/

namespace BihLaw.Findings.Bih0639CrossCheck

open BihLaw BihLaw.Patterns

/-- One establishment in one month, as čl. 14 charges it. -/
structure Situation where
  /-- on the territory of the Federation of Bosnia and Herzegovina (čl. 1) -/
  inFederation : Bool
  /-- the establishment is engaged in repacking ("poslovima prepakiranja") products of animal origin (čl. 14) -/
  repacking : Bool
  /-- … and in packaging ("ambalažiranja proizvoda animalnog porijekla") (čl. 14) -/
  packaging : Bool
  /-- the prescribed veterinary-health examination and control were carried out in the month
  ("izvršene … preglede i kontrole propisane", čl. 3) -/
  examinationCarriedOut : Bool
  /-- the examinations were carried out outside working time ("izvan radnog vremena", čl. 4 st. 1) -/
  outsideWorkingHours : Bool
  /-- the quantity in the month, in kilograms (čl. 14 "do 1 tone" …: 1 tonne is 1 000 kg) -/
  kgInMonth : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The conditions of čl. 14 common to all its points, with čl. 1 and čl. 3. -/
def Conditions (s : Situation) : Prop :=
  s.inFederation = true ∧ s.repacking = true ∧ s.packaging = true ∧ s.examinationCarriedOut = true

/-- The charge due for a point's amount: raised by 30 % outside working time (čl. 4 st. 1: "naknada povećana
za 30%"). -/
def charge (base : Qty .fening) (s : Situation) : Qty .fening :=
  if s.outsideWorkingHours then ⟨base.val * 130 / 100⟩ else base

/-- čl. 14 tač. 1: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima koji se bave poslovima
prepakiranja i ambalažiranja proizvoda animalnog porijekla plaća se mjesečna naknada u visini: 1. do 1 tone
30,00 KM". Conditions: `Conditions`, and at most 1 000 kg in the month ("do" read inclusive). Due: 30,00 KM
(with čl. 4 st. 1). -/
def tac1 : Norm Situation (Qty .fening) :=
  { source := src "čl. 14 tač. 1",
    scope := fun s => Conditions s ∧ s.kgInMonth ≤ 1000,
    deontic := exactly (charge (km 30)) }

/-- čl. 14 tač. 2: "… plaća se mjesečna naknada u visini: … 2. od 1 do 3 tone 40,00 KM". Conditions:
`Conditions`, and 1 000 to 3 000 kg in the month (both ends inclusive). Due: 40,00 KM (with čl. 4 st. 1). -/
def tac2 : Norm Situation (Qty .fening) :=
  { source := src "čl. 14 tač. 2",
    scope := fun s => Conditions s ∧ 1000 ≤ s.kgInMonth ∧ s.kgInMonth ≤ 3000,
    deontic := exactly (charge (km 40)) }

/-- čl. 14 tač. 3: "… 3. od 3 do 5 tona 80,00 KM". Conditions: `Conditions`, and 3 000 to 5 000 kg in the
month (both ends inclusive). Due: 80,00 KM (with čl. 4 st. 1). -/
def tac3 : Norm Situation (Qty .fening) :=
  { source := src "čl. 14 tač. 3",
    scope := fun s => Conditions s ∧ 3000 ≤ s.kgInMonth ∧ s.kgInMonth ≤ 5000,
    deontic := exactly (charge (km 80)) }

/-- A repacking and packaging establishment in the Federation, examined in regular working time, with `kg`
kilograms in the month. -/
def month (kg : Nat) (outside : Bool := false) : Situation :=
  { inFederation := true, repacking := true, packaging := true, examinationCarriedOut := true,
    outsideWorkingHours := outside, kgInMonth := kg }

/-- The witness: exactly 1 tonne in the month. -/
def witness : Situation := month 1000

theorem collide : Collide tac1 tac2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide⟩,
   Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩,
   clash_exactly (by decide)⟩

/-- A repacking and packaging establishment in the Federation, examined in regular working time, with exactly
1 tonne (1 000 kg) in the month: point 1 ("do 1 tone") fixes the monthly charge at 30,00 KM, point 2 ("od 1
do 3 tone") at 40,00 KM; no amount is both. Same act, classes that cross (500 kg only under point 1,
2 000 kg only under point 2), no clause ordering them: genuine. -/
theorem conflict : GenuineConflict tac1 tac2 :=
  genuine_of_one_act collide rfl
    (t₁ := month 500) (t₂ := month 2000)
    ⟨⟨rfl, rfl, rfl, rfl⟩, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Out of working time the collision stays: čl. 4 st. 1 raises both, to 39,00 and 52,00 KM. -/
theorem collide_outsideHours : Collide tac1 tac2 (month 1000 true) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide⟩,
   Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩,
   clash_exactly (by decide)⟩

theorem charges_outsideHours :
    charge (km 30) (month 1000 true) = km 39 ∧ charge (km 40) (month 1000 true) = km 52 := by decide

/-- The second overlap the claim names: exactly 3 tonnes, point 2 ("do 3 tone") 40,00 KM against point 3
("od 3 do 5 tona") 80,00 KM. Genuine as above (2 000 kg only under point 2, 4 000 kg only under point 3). -/
theorem conflict_2_3 : GenuineConflict tac2 tac3 :=
  genuine_of_one_act (s := month 3000)
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩,
     clash_exactly (by decide)⟩ rfl
    (t₁ := month 2000) (t₂ := month 4000)
    ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨⟨rfl, rfl, rfl, rfl⟩, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: below 1 tonne only point 1 applies. -/
theorem no_collide_below (s : Situation) (h : s.kgInMonth < 1000) : ¬ Collide tac1 tac2 s := by
  intro hc
  have : 1000 ≤ s.kgInMonth := hc.2.1.1.2.1
  omega

/-- Control: between 1 and 3 tonnes, exclusive, only point 2 applies. -/
theorem no_collide_between (s : Situation) (h₁ : 1000 < s.kgInMonth) (h₃ : s.kgInMonth < 3000) :
    ¬ Collide tac1 tac2 s ∧ ¬ Collide tac2 tac3 s := by
  refine ⟨fun hc => ?_, fun hc => ?_⟩
  · have : s.kgInMonth ≤ 1000 := hc.1.1.2
    omega
  · have : 3000 ≤ s.kgInMonth := hc.2.1.1.2.1
    omega

/-- Control: points 1 and 3 never collide. -/
theorem no_collide_1_3 (s : Situation) : ¬ Collide tac1 tac3 s := by
  intro hc
  have h1 : s.kgInMonth ≤ 1000 := hc.1.1.2
  have h3 : 3000 ≤ s.kgInMonth := hc.2.1.1.2.1
  omega

/-- Control: outside the conditions (an establishment not engaged in repacking) neither point applies. -/
theorem no_collide_not_repacking (s : Situation) (h : s.repacking = false) : ¬ Collide tac1 tac2 s := by
  intro hc
  have : s.repacking = true := hc.1.1.1.2.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih0639CrossCheck
