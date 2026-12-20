import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0635: monthly charge for meat processing in a craft establishment with exactly 5 tonnes in the month: 125,00 KM 'do 5 tona' vs 175,00 KM 'od 5 do 10 tona' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede, čl. 9 tač. 1–2)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i
kontrolu na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21;
in force on the day after publication, čl. 34). The amending rulebooks do not touch čl. 5–19, so čl. 9 is read as
51/11 printed it. Formalized in MH-719.

Čl. 9: 'Za veterinarsko-zdravstveni pregled i kontrolu prerade mesa u objektima manjeg kapaciteta
(obrtnički-zanatski objekti) gdje se meso obrađuje, prerađuje ili dorađuje plaća se mjesečno naknada u visini: 1.
do 5 tona 125,00 KM 2. od 5 do 10 tona 175,00 KM 3. za svaku započetu tonu iznad 10 tona 15,00 KM'

Modelling choices.
* Situation: one month in an establishment of small capacity (an 'obrtnička - zanatski objekat', čl. 2) where meat
  is handled, processed or finished, with the examination and control of meat processing carried out, and the
  month's quantity in kilograms (5 tonnes is exactly 5.000 kg). Whatever decides that an establishment is a craft
  one (čl. 2 defines it by animals slaughtered or milk received), both points require it alike, so it is one
  `Bool` shared by both norms. No article carves cases out of čl. 9; čl. 4 applies to every point alike and is left
  out.
* Conduct: the month's charge in fening ('plaća se mjesečno naknada u visini'). Tač. 1 and 2 each fix one monthly
  amount for their band; the month is charged once, so two different amounts for one month clash.
* Reading of the ends (the reading the finding rests on): 'do 5 tona' includes 5 tonnes and 'od 5 do 10 tona'
  includes 5 and 10, so where a band ends 'do N' and the next begins 'od N', N is in both. The rulebook supports
  it: where its drafter wanted bands that do not touch, the next band starts one unit up (čl. 10 tač. 1: 'do
  1.000 kg', 'od 1.001 kg'; čl. 5 st. 1 tač. 5: 'do 2000 komada', 'od 2001'), and tač. 3 here begins 'iznad 10
  tona', strictly above. Against it: čl. 5 writes 'do uključujući' where it stresses inclusion, and a reader may
  take 'do 5 tona' followed by 'od 5' to stop just below 5 tonnes (a continuous ladder, the likely intent); read
  so, the overlap disappears. The text does not say which.
* Priority: two points of one list in one article of one act; no clause of the rulebook says which prevails;
  neither band contains the other (3.000 kg is in tač. 1 only, 7.000 kg in tač. 2 only).
-/

namespace BihLaw.Findings.Bih0635

/-- One month in an establishment under čl. 9. -/
structure Month where
  /-- An 'objekat manjeg kapaciteta (obrtnički-zanatski objekat)' (čl. 2). -/
  craft : Bool
  /-- An establishment 'gdje se meso obrađuje, prerađuje ili dorađuje'. -/
  meatProcessing : Bool
  /-- The 'veterinarsko-zdravstveni pregled i kontrola prerade mesa' was carried out in the month. -/
  examined : Bool
  /-- The month's quantity of meat processed, in kilograms. -/
  kg : Nat
  deriving Repr

/-- Conduct: the month's charge, in fening (1/100 KM). -/
abbrev Fening := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The article's own conditions, shared by every point. -/
def charged (m : Month) : Prop := m.craft = true ∧ m.meatProcessing = true ∧ m.examined = true

/-- Čl. 9 tač. 1: "Za veterinarsko-zdravstveni pregled i kontrolu prerade mesa u objektima manjeg kapaciteta
(obrtnički-zanatski objekti) gdje se meso obrađuje, prerađuje ili dorađuje plaća se mjesečno naknada u visini: 1.
do 5 tona 125,00 KM"

Conditions encoded: a craft meat-processing establishment, the examination carried out, at most 5.000 kg in the
month ('do 5 tona', inclusive). Compliant: 125,00 KM. -/
def point1 : Norm Month Fening :=
  { source := src "čl. 9 tač. 1"
    scope := fun m => charged m ∧ m.kg ≤ 5000
    deontic := .duty fun _ a => a = 12500 }

/-- Čl. 9 tač. 2: "2. od 5 do 10 tona 175,00 KM"

Conditions encoded: as tač. 1, and from 5.000 to 10.000 kg, both included ('od … do'). Compliant: 175,00 KM. -/
def point2 : Norm Month Fening :=
  { source := src "čl. 9 tač. 2"
    scope := fun m => charged m ∧ 5000 ≤ m.kg ∧ m.kg ≤ 10000
    deontic := .duty fun _ a => a = 17500 }

/-- Witness: a craft meat-processing establishment, examined, with exactly 5 tonnes in the month. -/
def witness : Month := { craft := true, meatProcessing := true, examined := true, kg := 5000 }

theorem collide : Collide point1 point2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show charged witness ∧ 5000 ≤ 5000 from ⟨⟨rfl, rfl, rfl⟩, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show charged witness ∧ 5000 ≤ 5000 ∧ 5000 ≤ 10000 from ⟨⟨rfl, rfl, rfl⟩, by decide, by decide⟩),
    fun a ⟨(h1 : a = 12500), (h2 : a = 17500)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 3.000 kg is in tač. 1 only, 7.000 kg in tač. 2 only: neither band is narrower. -/
theorem incomparable : ¬ MoreSpecific point1 point2 ∧ ¬ MoreSpecific point2 point1 :=
  ⟨not_moreSpecific_of (t := { craft := true, meatProcessing := true, examined := true, kg := 3000 })
      (show charged _ ∧ 3000 ≤ 5000 from ⟨⟨rfl, rfl, rfl⟩, by decide⟩)
      (show ¬ (charged _ ∧ 5000 ≤ 3000 ∧ 3000 ≤ 10000) from fun h => absurd h.2.1 (by decide)),
    not_moreSpecific_of (t := { craft := true, meatProcessing := true, examined := true, kg := 7000 })
      (show charged _ ∧ 5000 ≤ 7000 ∧ 7000 ≤ 10000 from ⟨⟨rfl, rfl, rfl⟩, by decide, by decide⟩)
      (show ¬ (charged _ ∧ 7000 ≤ 5000) from fun h => absurd h.2 (by decide))⟩

/-- The witness in words: a craft establishment in the Federation that processes meat has its processing examined
in a month in which it processes exactly 5 tonnes. The month has 'do 5 tona', so tač. 1 fixes the month's charge
at 125,00 KM; it has 'od 5 do 10 tona', so tač. 2 fixes it at 175,00 KM. The month is charged once, and no amount
is both. One article of one act, neither band narrower than the other, no clause on priority: the collision is
genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap is that one quantity: below 5.000 kg only tač. 1 governs, above it only tač. 2. -/
theorem overlap_only_at_5000 (m : Month) (h1 : point1.scope m) (h2 : point2.scope m) : m.kg = 5000 := by
  simp only [point1, point2] at h1 h2
  omega

/-- Control: tač. 3 begins 'iznad 10 tona', so a month in tač. 3's range ('za svaku započetu tonu iznad 10 tona')
is not in tač. 2: the bands meet at 10 tonnes without sharing it. -/
theorem point2_ends_at_10000 (m : Month) (h3 : 10000 < m.kg) : ¬ point2.scope m := by
  simp only [point2]
  omega

/-- Control: outside a craft establishment neither point applies. -/
theorem not_charged_unless_craft (m : Month) (h : m.craft = false) :
    ¬ point1.scope m ∧ ¬ point2.scope m := by
  simp [point1, point2, charged, h]

end BihLaw.Findings.Bih0635
