import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0638: monthly charge in a fish-product establishment with exactly 1 tonne in the month: 30,00 KM 'do 1 tone' vs 40,00 KM 'od 1 do 2 tone' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede, čl. 13 tač. 1–2)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i
kontrolu na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21;
in force on the day after publication, čl. 34). The amending rulebooks do not touch čl. 5–19, so čl. 13 is read as
51/11 printed it. Formalized in MH-719.

Čl. 13: 'Za veterinarsko-zdravstveni pregled i kontrolu u objektima za obradu, preradu ili doradu ribljih proizvoda
plaća se mjesečna naknada u visini: 1. do 1 tone 30,00 KM 2. od 1 do 2 tone 40,00 KM 3. od 2 do 5 tona 80,00 KM 4.
za svaku započetu tonu iznad 5 tona 8,00 KM'

Modelling choices.
* Situation: one month in an establishment for handling, processing or finishing fish products, with the
  examination and control carried out, and the month's quantity of fish products in kilograms (1 tonne is exactly
  1.000 kg). The article names no measure other than tonnes; the quantity is the establishment's in the month, as
  the monthly charge and the bands imply. No article carves cases out of čl. 13; čl. 4 applies to every point
  alike and is left out.
* Conduct: the month's charge in fening ('plaća se mjesečna naknada u visini'). Tač. 1 and 2 each fix one monthly
  amount for their band; the month is charged once, so two different amounts for one month clash.
* Reading of the ends (the reading the finding rests on): 'do 1 tone' includes 1 tonne and 'od 1 do 2 tone'
  includes 1 and 2 tonnes, so where a band ends 'do N' and the next begins 'od N', N is in both. The rulebook
  supports it: where its drafter wanted bands that do not touch, the next band starts one unit up (čl. 10 tač. 1:
  'do 1.000 kg', 'od 1.001 kg'; čl. 5 st. 1 tač. 5: 'do 2000 komada', 'od 2001'), and tač. 4 here begins 'iznad 5
  tona', strictly above. Against it: čl. 5 writes 'do uključujući' where it stresses inclusion, and a reader may
  take 'do 1 tone' followed by 'od 1' to stop just below 1 tonne (a continuous ladder, the likely intent); read so,
  the overlap disappears. The text does not say which.
* Priority: two points of one list in one article of one act; no clause of the rulebook says which prevails;
  neither band contains the other (500 kg is in tač. 1 only, 1.500 kg in tač. 2 only).
-/

namespace BihLaw.Findings.Bih0638

/-- One month in an establishment under čl. 13. -/
structure Month where
  /-- An 'objekat za obradu, preradu ili doradu ribljih proizvoda'. -/
  fishEstablishment : Bool
  /-- The 'veterinarsko-zdravstveni pregled i kontrola' was carried out in the month. -/
  examined : Bool
  /-- The month's quantity of fish products, in kilograms. -/
  kg : Nat
  deriving Repr

/-- Conduct: the month's charge, in fening (1/100 KM). -/
abbrev Fening := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The article's own conditions, shared by every point. -/
def charged (m : Month) : Prop := m.fishEstablishment = true ∧ m.examined = true

/-- Čl. 13 tač. 1: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima za obradu, preradu ili doradu
ribljih proizvoda plaća se mjesečna naknada u visini: 1. do 1 tone 30,00 KM"

Conditions encoded: a fish-product establishment, the examination carried out, at most 1.000 kg in the month ('do
1 tone', inclusive). Compliant: 30,00 KM. -/
def point1 : Norm Month Fening :=
  { source := src "čl. 13 tač. 1"
    scope := fun m => charged m ∧ m.kg ≤ 1000
    deontic := .duty fun _ a => a = 3000 }

/-- Čl. 13 tač. 2: "2. od 1 do 2 tone 40,00 KM"

Conditions encoded: as tač. 1, and from 1.000 to 2.000 kg, both included ('od … do'). Compliant: 40,00 KM. -/
def point2 : Norm Month Fening :=
  { source := src "čl. 13 tač. 2"
    scope := fun m => charged m ∧ 1000 ≤ m.kg ∧ m.kg ≤ 2000
    deontic := .duty fun _ a => a = 4000 }

/-- Čl. 13 tač. 3: "3. od 2 do 5 tona 80,00 KM". Used only in the controls. -/
def point3 : Norm Month Fening :=
  { source := src "čl. 13 tač. 3"
    scope := fun m => charged m ∧ 2000 ≤ m.kg ∧ m.kg ≤ 5000
    deontic := .duty fun _ a => a = 8000 }

/-- Witness: a fish-product establishment, examined, with exactly 1 tonne in the month. -/
def witness : Month := { fishEstablishment := true, examined := true, kg := 1000 }

theorem collide : Collide point1 point2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show charged witness ∧ 1000 ≤ 1000 from ⟨⟨rfl, rfl⟩, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show charged witness ∧ 1000 ≤ 1000 ∧ 1000 ≤ 2000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    fun a ⟨(h1 : a = 3000), (h2 : a = 4000)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 500 kg is in tač. 1 only, 1.500 kg in tač. 2 only: neither band is narrower. -/
theorem incomparable : ¬ MoreSpecific point1 point2 ∧ ¬ MoreSpecific point2 point1 :=
  ⟨not_moreSpecific_of (t := { fishEstablishment := true, examined := true, kg := 500 })
      (show charged _ ∧ 500 ≤ 1000 from ⟨⟨rfl, rfl⟩, by decide⟩)
      (show ¬ (charged _ ∧ 1000 ≤ 500 ∧ 500 ≤ 2000) from fun h => absurd h.2.1 (by decide)),
    not_moreSpecific_of (t := { fishEstablishment := true, examined := true, kg := 1500 })
      (show charged _ ∧ 1000 ≤ 1500 ∧ 1500 ≤ 2000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩)
      (show ¬ (charged _ ∧ 1500 ≤ 1000) from fun h => absurd h.2 (by decide))⟩

/-- The witness in words: an establishment in the Federation that processes fish products has its examination and
control carried out in a month in which it handles exactly 1 tonne. The month has 'do 1 tone', so tač. 1 fixes the
month's charge at 30,00 KM; it has 'od 1 do 2 tone', so tač. 2 fixes it at 40,00 KM. The month is charged once,
and no amount is both. One article of one act, neither band narrower than the other, no clause on priority: the
collision is genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap of tač. 1 and 2 is that one quantity. -/
theorem overlap_only_at_1000 (m : Month) (h1 : point1.scope m) (h2 : point2.scope m) : m.kg = 1000 := by
  simp only [point1, point2] at h1 h2
  omega

/-- The same shape at 2 tonnes (tač. 2 40,00 KM against tač. 3 80,00 KM); the finding does not record it apart. -/
theorem also_at_2000 : Collide point2 point3 { fishEstablishment := true, examined := true, kg := 2000 } :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show charged _ ∧ 1000 ≤ 2000 ∧ 2000 ≤ 2000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show charged _ ∧ 2000 ≤ 2000 ∧ 2000 ≤ 5000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    fun a ⟨(h1 : a = 4000), (h2 : a = 8000)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- Control: tač. 4 begins 'iznad 5 tona', so a month in its range is not in tač. 3. -/
theorem point3_ends_at_5000 (m : Month) (h4 : 5000 < m.kg) : ¬ point3.scope m := by
  simp only [point3]
  omega

end BihLaw.Findings.Bih0638
