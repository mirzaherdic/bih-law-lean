import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0639: monthly charge in a repacking and packaging establishment with exactly 1 tonne in the month: 30,00 KM 'do 1 tone' vs 40,00 KM 'od 1 do 3 tone' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede, čl. 14 tač. 1–2)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i
kontrolu na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21;
in force on the day after publication, čl. 34). The amending rulebooks change čl. 3, 21, 22, 23, 24, 25, 27 and 28
only, so čl. 14 is read as 51/11 printed it. Formalized in MH-724.

Čl. 14: 'Za veterinarsko-zdravstveni pregled i kontrolu u objektima koji se bave poslovima prepakiranja i
ambalažiranja proizvoda animalnog porijekla plaća se mjesečna naknada u visini: 1. do 1 tone 30,00 KM 2. od 1 do 3
tone 40,00 KM 3. od 3 do 5 tona 80,00 KM 4. za svaku započetu tonu iznad 5 tona 10,00 KM'

Modelling choices.
* Situation: one month in an establishment engaged in repacking and packaging products of animal origin, with the
  examination and control carried out, and the month's quantity of products in kilograms (1 tonne is exactly
  1.000 kg). The article names no measure other than tonnes; the quantity is the establishment's in the month, as
  the monthly charge and the bands imply. No article carves cases out of čl. 14; čl. 4 (30% more outside working
  hours, transport costs) applies to every point alike and is left out.
* Conduct: the month's charge in fening ('plaća se mjesečna naknada u visini'). Tač. 1 and 2 each fix one monthly
  amount for their band; the month is charged once, so two different amounts for one month clash.
* Reading of the ends (the reading the finding rests on): 'do 1 tone' includes 1 tonne and 'od 1 do 3 tone'
  includes 1 and 3 tonnes, so where a band ends 'do N' and the next begins 'od N', N is in both. The rulebook
  supports it: where its drafter wanted bands that do not touch, the next band starts one unit up (čl. 10 tač. 1:
  'a) do 1.000 kg', 'b) od 1.001 kg do 1.500 kg'; čl. 5 st. 1 tač. 5: 'do 2000 komada', 'od 2001'), and tač. 4
  here begins 'iznad 5 tona', strictly above. Against it: čl. 5 writes 'do uključujući' where it stresses
  inclusion, and a reader may take 'do 1 tone' followed by 'od 1' to stop just below 1 tonne (a continuous ladder,
  the likely intent); read so, the overlap disappears. The text does not say which.
* Priority: two points of one list in one article of one act; no clause of the rulebook says which prevails;
  neither band contains the other (500 kg is in tač. 1 only, 2.000 kg in tač. 2 only).
-/

namespace BihLaw.Findings.Bih0639

/-- One month in an establishment under čl. 14. -/
structure Month where
  /-- An 'objekat koji se bavi poslovima prepakiranja i ambalažiranja proizvoda animalnog porijekla'. -/
  repackingEstablishment : Bool
  /-- The 'veterinarsko-zdravstveni pregled i kontrola' was carried out in the month. -/
  examined : Bool
  /-- The month's quantity of products of animal origin repacked and packaged, in kilograms. -/
  kg : Nat
  deriving Repr

/-- Conduct: the month's charge, in fening (1/100 KM). -/
abbrev Fening := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The article's own conditions, shared by every point. -/
def charged (m : Month) : Prop := m.repackingEstablishment = true ∧ m.examined = true

/-- Čl. 14 tač. 1: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima koji se bave poslovima
prepakiranja i ambalažiranja proizvoda animalnog porijekla plaća se mjesečna naknada u visini: 1. do 1 tone
30,00 KM"

Conditions encoded: a repacking and packaging establishment, the examination carried out, at most 1.000 kg in the
month ('do 1 tone', inclusive). Compliant: 30,00 KM. -/
def point1 : Norm Month Fening :=
  { source := src "čl. 14 tač. 1"
    scope := fun m => charged m ∧ m.kg ≤ 1000
    deontic := .duty fun _ a => a = 3000 }

/-- Čl. 14 tač. 2: "2. od 1 do 3 tone 40,00 KM"

Conditions encoded: as tač. 1, and from 1.000 to 3.000 kg, both included ('od … do'). Compliant: 40,00 KM. -/
def point2 : Norm Month Fening :=
  { source := src "čl. 14 tač. 2"
    scope := fun m => charged m ∧ 1000 ≤ m.kg ∧ m.kg ≤ 3000
    deontic := .duty fun _ a => a = 4000 }

/-- Čl. 14 tač. 3: "3. od 3 do 5 tona 80,00 KM". Used only for the second overlap and the controls. -/
def point3 : Norm Month Fening :=
  { source := src "čl. 14 tač. 3"
    scope := fun m => charged m ∧ 3000 ≤ m.kg ∧ m.kg ≤ 5000
    deontic := .duty fun _ a => a = 8000 }

/-- Witness: a repacking and packaging establishment, examined, with exactly 1 tonne in the month. -/
def witness : Month := { repackingEstablishment := true, examined := true, kg := 1000 }

theorem collide : Collide point1 point2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show charged witness ∧ 1000 ≤ 1000 from ⟨⟨rfl, rfl⟩, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show charged witness ∧ 1000 ≤ 1000 ∧ 1000 ≤ 3000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    fun a ⟨(h1 : a = 3000), (h2 : a = 4000)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 500 kg is in tač. 1 only, 2.000 kg in tač. 2 only: neither band is narrower. -/
theorem incomparable : ¬ MoreSpecific point1 point2 ∧ ¬ MoreSpecific point2 point1 :=
  ⟨not_moreSpecific_of (t := { repackingEstablishment := true, examined := true, kg := 500 })
      (show charged _ ∧ 500 ≤ 1000 from ⟨⟨rfl, rfl⟩, by decide⟩)
      (show ¬ (charged _ ∧ 1000 ≤ 500 ∧ 500 ≤ 3000) from fun h => absurd h.2.1 (by decide)),
    not_moreSpecific_of (t := { repackingEstablishment := true, examined := true, kg := 2000 })
      (show charged _ ∧ 1000 ≤ 2000 ∧ 2000 ≤ 3000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩)
      (show ¬ (charged _ ∧ 2000 ≤ 1000) from fun h => absurd h.2 (by decide))⟩

/-- The witness in words: an establishment in the Federation that repacks and packages products of animal origin
has its examination and control carried out in a month in which it handles exactly 1 tonne. The month has 'do 1
tone', so tač. 1 fixes the month's charge at 30,00 KM; it has 'od 1 do 3 tone', so tač. 2 fixes it at 40,00 KM. The
month is charged once, and no amount is both. One article of one act, neither band narrower than the other, no
clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap of tač. 1 and 2 is that one quantity. -/
theorem overlap_only_at_1000 (m : Month) (h1 : point1.scope m) (h2 : point2.scope m) : m.kg = 1000 := by
  simp only [point1, point2] at h1 h2
  omega

/-- The same shape at 3 tonnes (tač. 2 40,00 KM against tač. 3 80,00 KM), which the finding's title names. -/
theorem also_at_3000 : Collide point2 point3 { repackingEstablishment := true, examined := true, kg := 3000 } :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show charged _ ∧ 1000 ≤ 3000 ∧ 3000 ≤ 3000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show charged _ ∧ 3000 ≤ 3000 ∧ 3000 ≤ 5000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    fun a ⟨(h1 : a = 4000), (h2 : a = 8000)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- The 3-tonne collision is genuine too: neither band is narrower (2.000 kg in tač. 2 only, 4.000 kg in tač. 3
only), one act, no clause on priority. -/
theorem conflict_at_3000 : GenuineConflict point2 point3 :=
  ⟨{ repackingEstablishment := true, examined := true, kg := 3000 }, also_at_3000,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { repackingEstablishment := true, examined := true, kg := 2000 })
        (show charged _ ∧ 1000 ≤ 2000 ∧ 2000 ≤ 3000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩)
        (show ¬ (charged _ ∧ 3000 ≤ 2000 ∧ 2000 ≤ 5000) from fun h => absurd h.2.1 (by decide)))
      (not_moreSpecific_of (t := { repackingEstablishment := true, examined := true, kg := 4000 })
        (show charged _ ∧ 3000 ≤ 4000 ∧ 4000 ≤ 5000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩)
        (show ¬ (charged _ ∧ 1000 ≤ 4000 ∧ 4000 ≤ 3000) from fun h => absurd h.2.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: tač. 4 begins 'iznad 5 tona', so a month in its range is not in tač. 3. -/
theorem point3_ends_at_5000 (m : Month) (h4 : 5000 < m.kg) : ¬ point3.scope m := by
  simp only [point3]
  omega

/-- Control: tač. 1 and tač. 3 never overlap (they are not adjacent). -/
theorem point1_point3_disjoint (m : Month) (h1 : point1.scope m) : ¬ point3.scope m := by
  simp only [point1, point3] at h1 ⊢
  omega

end BihLaw.Findings.Bih0639
