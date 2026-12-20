import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0634: daily charge per tonne for meat processing on a day of exactly 3 tonnes: 10,00 KM 'do 3 tone' vs 8,00 KM 'od 3 do 10 tona' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede, čl. 8 tač. 1–2)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i
kontrolu na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21;
a rulebook of the Federal Minister of Agriculture, Water Management and Forestry, in force on the day after
publication, čl. 34). The amending rulebooks 55/12, 5/16 and 62/21 do not touch čl. 5–19, so čl. 8 is read as
51/11 printed it (the corpus text, hand-consolidated in MH-707). Formalized in MH-719.

Čl. 8: 'Za veterinarsko-zdravstveni pregled i kontrolu prerade mesa u objektima, gdje se meso obrađuje, prerađuje
i dorađuje plaća se dnevno naknada po toni proizvoda u visini: 1. do 3 tone 10,00 KM 2. od 3 do 10 tona 8,00 KM
3. od 10 do 15 tona 6,00 KM 4. za svaku započetu tonu iznad 15 tona 4,00 KM'

Modelling choices.
* Situation: one day in an establishment where meat is handled, processed and finished, with the examination and
  control of meat processing carried out that day, and the day's quantity of product in kilograms (so 3 tonnes is
  exactly 3.000 kg). The article has no other condition, and no article of the rulebook carves cases out of it
  (čl. 7 st. 5, the retail exception, covers čl. 7 only). Čl. 4 st. 1 (30 % more outside working hours) and st. 2
  (travel costs) apply to every point alike and are left out of both norms.
* Conduct: the charge per tonne of product, in fening, that the day's charge is computed at ('plaća se dnevno
  naknada po toni proizvoda u visini'). Each point fixes one rate for its band; the charge is computed on one
  form (Obrazac 1 or 2, čl. 2) at one rate, so two different rates for one day clash.
* Reading of the ends (the reading the finding rests on): 'do 3 tone' includes 3 tonnes, and 'od 3 do 10 tona'
  includes both 3 and 10 tonnes, so where a band ends 'do N' and the next begins 'od N', N is in both. The same
  rulebook supports it: where its drafter wanted bands that do not touch, the next band starts one unit up
  (čl. 10 tač. 1, eggs: 'do 1.000 kg', 'od 1.001 kg do 1.500 kg', 'od 1.501 kg'; čl. 5 st. 1 tač. 5, poultry: 'do
  2000 komada', 'od 2001'), which shows 'do' and 'od' each take their own number. Against it: čl. 5 writes 'do
  uključujući' where it stresses inclusion, and a reader may take a plain 'do N' followed by 'od N' to stop just
  below N (a continuous ladder, the likely intent); read so, the overlap disappears. The text does not say which.
* Scale: read as bands of the day's quantity, a day of 3.000 kg is in both tač. 1 and tač. 2. Read as a
  progressive scale counted in started tonnes (as tač. 4 counts them), the third tonne is 'do 3 tone' and 'od 3
  do 10 tona' alike, so it collides too; only a scale over a continuous quantity, where the shared point has no
  width, removes the collision.
* Priority: two points of one list in one article of one act, so *lex posterior* does not order them; no clause
  of the rulebook says which prevails; neither band contains the other (2.000 kg is in tač. 1 only, 5.000 kg in
  tač. 2 only).
-/

namespace BihLaw.Findings.Bih0634

/-- One day in an establishment under čl. 8. -/
structure Day where
  /-- An establishment 'gdje se meso obrađuje, prerađuje i dorađuje'. -/
  meatProcessing : Bool
  /-- The 'veterinarsko-zdravstveni pregled i kontrola prerade mesa' was carried out that day. -/
  examined : Bool
  /-- The day's quantity of product, in kilograms ('po toni proizvoda'). -/
  kg : Nat
  deriving Repr

/-- Conduct: the charge per tonne of product the day's charge is computed at, in fening (1/100 KM). -/
abbrev FeningPerTonne := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The article's own conditions, shared by every point. -/
def charged (d : Day) : Prop := d.meatProcessing = true ∧ d.examined = true

/-- Čl. 8 tač. 1: "Za veterinarsko-zdravstveni pregled i kontrolu prerade mesa u objektima, gdje se meso obrađuje,
prerađuje i dorađuje plaća se dnevno naknada po toni proizvoda u visini: 1. do 3 tone 10,00 KM"

Conditions encoded: a meat-processing establishment, the examination carried out, at most 3.000 kg that day ('do
3 tone', inclusive). Compliant: 10,00 KM per tonne. -/
def point1 : Norm Day FeningPerTonne :=
  { source := src "čl. 8 tač. 1"
    scope := fun d => charged d ∧ d.kg ≤ 3000
    deontic := .duty fun _ r => r = 1000 }

/-- Čl. 8 tač. 2: "2. od 3 do 10 tona 8,00 KM"

Conditions encoded: as tač. 1, and from 3.000 to 10.000 kg, both included ('od … do'). Compliant: 8,00 KM per
tonne. -/
def point2 : Norm Day FeningPerTonne :=
  { source := src "čl. 8 tač. 2"
    scope := fun d => charged d ∧ 3000 ≤ d.kg ∧ d.kg ≤ 10000
    deontic := .duty fun _ r => r = 800 }

/-- Čl. 8 tač. 3: "3. od 10 do 15 tona 6,00 KM". Used only in the controls. -/
def point3 : Norm Day FeningPerTonne :=
  { source := src "čl. 8 tač. 3"
    scope := fun d => charged d ∧ 10000 ≤ d.kg ∧ d.kg ≤ 15000
    deontic := .duty fun _ r => r = 600 }

/-- Witness: a meat-processing establishment, examined, with exactly 3 tonnes of product that day. -/
def witness : Day := { meatProcessing := true, examined := true, kg := 3000 }

theorem collide : Collide point1 point2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show charged witness ∧ 3000 ≤ 3000 from ⟨⟨rfl, rfl⟩, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show charged witness ∧ 3000 ≤ 3000 ∧ 3000 ≤ 10000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    fun r ⟨(h1 : r = 1000), (h2 : r = 800)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 2.000 kg is in tač. 1 only, 5.000 kg in tač. 2 only: neither band is narrower. -/
theorem incomparable : ¬ MoreSpecific point1 point2 ∧ ¬ MoreSpecific point2 point1 :=
  ⟨not_moreSpecific_of (t := { meatProcessing := true, examined := true, kg := 2000 })
      (show charged _ ∧ 2000 ≤ 3000 from ⟨⟨rfl, rfl⟩, by decide⟩)
      (show ¬ (charged _ ∧ 3000 ≤ 2000 ∧ 2000 ≤ 10000) from fun h => absurd h.2.1 (by decide)),
    not_moreSpecific_of (t := { meatProcessing := true, examined := true, kg := 5000 })
      (show charged _ ∧ 3000 ≤ 5000 ∧ 5000 ≤ 10000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩)
      (show ¬ (charged _ ∧ 5000 ≤ 3000) from fun h => absurd h.2 (by decide))⟩

/-- The witness in words: an establishment in the Federation where meat is processed has its meat processing
examined on a day with exactly 3 tonnes of product. The day has 'do 3 tone', so tač. 1 fixes the charge at
10,00 KM per tonne; it has 'od 3 do 10 tona', so tač. 2 fixes it at 8,00 KM per tonne. The day's charge is
computed at one rate, and no rate is both. One article of one act, neither band narrower than the other, no
clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap of tač. 1 and 2 is that one quantity: below 3.000 kg only tač. 1 governs, above it only tač. 2. -/
theorem overlap_only_at_3000 (d : Day) (h1 : point1.scope d) (h2 : point2.scope d) : d.kg = 3000 := by
  simp only [point1, point2] at h1 h2
  omega

/-- The same shape at 10 tonnes (tač. 2 8,00 KM against tač. 3 6,00 KM); the finding does not record it apart. -/
theorem also_at_10000 : Collide point2 point3 { meatProcessing := true, examined := true, kg := 10000 } :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show charged _ ∧ 3000 ≤ 10000 ∧ 10000 ≤ 10000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show charged _ ∧ 10000 ≤ 10000 ∧ 10000 ≤ 15000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    fun r ⟨(h1 : r = 800), (h2 : r = 600)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- Control: without the examination (or outside a meat-processing establishment) neither point applies. -/
theorem not_charged_without_examination (d : Day) (h : d.examined = false) :
    ¬ point1.scope d ∧ ¬ point2.scope d := by
  simp [point1, point2, charged, h]

end BihLaw.Findings.Bih0634
