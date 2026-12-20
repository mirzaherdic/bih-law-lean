import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0637: charge per litre in a milk establishment receiving exactly 10.000 litres of raw milk in a day: 0,004 KM 'do 10.000 litara' vs 0,0015 KM 'od 10.000 do 50.000 litara' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede, čl. 11 st. 1 tač. 1–2)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i
kontrolu na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21;
in force on the day after publication, čl. 34). The amending rulebooks do not touch čl. 5–19, so čl. 11 is read as
51/11 printed it. Formalized in MH-719.

Čl. 11 st. 1: 'Za veterinarsko-zdravstveni pregled i kontrolu u objektima za obradu i preradu mlijeka plaća se
naknada po litri zaprimljenog sirovog mlijeka u toku dana i to: 1. do 10.000 litara 0,004 KM 2. od 10.000 do
50.000 litara 0,0015 KM 3. Preko 50.000 litara 0,0009 KM'

Modelling choices.
* Situation: one day in an establishment for handling and processing milk, with the examination and control
  carried out, and the litres of raw milk received that day (a whole count of litres, as the article counts them).
  St. 2 (establishments of small capacity: 10,00 KM for the first quantity in the week, then st. 1's charge) refers
  back to st. 1 and is not modelled; the witness receives 10.000 litres a day, ten times what čl. 2 allows a craft
  establishment ('se zaprimi sirovog mlijeka do 1000 litara dnevno'), so st. 2 does not reach it. No article
  carves cases out of čl. 11; čl. 4 applies to every point alike and is left out.
* Conduct: the charge per litre the day's milk is charged at, in units of 0,0001 KM (so 0,004 KM is 40 and 0,0015
  KM is 15, both exact). Each point fixes one rate for its band; the day is charged at one rate, so two different
  rates for one day clash.
* Reading of the ends (the reading the finding rests on): 'do 10.000 litara' includes 10.000 litres and 'od
  10.000 do 50.000 litara' includes 10.000 and 50.000, so where a band ends 'do N' and the next begins 'od N', N is
  in both. The rulebook supports it: where its drafter wanted bands that do not touch, the next band starts one
  unit up (čl. 10 tač. 1: 'do 1.000 kg', 'od 1.001 kg'; čl. 5 st. 1 tač. 5: 'do 2000 komada', 'od 2001'), and tač.
  3 here begins 'Preko 50.000', strictly above. Against it: čl. 5 writes 'do uključujući' where it stresses
  inclusion, and a reader may take 'do 10.000' followed by 'od 10.000' to stop just below 10.000 litres (a
  continuous ladder, the likely intent); read so, the overlap disappears. The text does not say which.
* Scale: read as bands of the day's quantity (the whole day at one rate), a day of 10.000 litres is in both
  tač. 1 and 2. Read as a progressive scale counted in litres, the 10.000th litre is 'do 10.000 litara' and 'od
  10.000 do 50.000 litara' alike, so it collides too.
* Priority: two points of one list in one paragraph of one act; no clause of the rulebook says which prevails;
  neither band contains the other (5.000 litres are in tač. 1 only, 20.000 in tač. 2 only).
-/

namespace BihLaw.Findings.Bih0637

/-- One day in an establishment under čl. 11 st. 1. -/
structure Day where
  /-- An 'objekat za obradu i preradu mlijeka'. -/
  milkEstablishment : Bool
  /-- The 'veterinarsko-zdravstveni pregled i kontrola' was carried out that day. -/
  examined : Bool
  /-- The litres of raw milk received that day ('zaprimljenog sirovog mlijeka u toku dana'). -/
  litres : Nat
  deriving Repr

/-- Conduct: the charge per litre, in units of 0,0001 KM. -/
abbrev TenThousandthsKmPerLitre := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The paragraph's own conditions, shared by every point. -/
def charged (d : Day) : Prop := d.milkEstablishment = true ∧ d.examined = true

/-- Čl. 11 st. 1 tač. 1: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima za obradu i preradu mlijeka
plaća se naknada po litri zaprimljenog sirovog mlijeka u toku dana i to: 1. do 10.000 litara 0,004 KM"

Conditions encoded: a milk establishment, the examination carried out, at most 10.000 litres received that day
('do 10.000 litara', inclusive). Compliant: 0,004 KM per litre. -/
def point1 : Norm Day TenThousandthsKmPerLitre :=
  { source := src "čl. 11 st. 1 tač. 1"
    scope := fun d => charged d ∧ d.litres ≤ 10000
    deontic := .duty fun _ r => r = 40 }

/-- Čl. 11 st. 1 tač. 2: "2. od 10.000 do 50.000 litara 0,0015 KM"

Conditions encoded: as tač. 1, and from 10.000 to 50.000 litres, both included ('od … do'). Compliant: 0,0015 KM
per litre. -/
def point2 : Norm Day TenThousandthsKmPerLitre :=
  { source := src "čl. 11 st. 1 tač. 2"
    scope := fun d => charged d ∧ 10000 ≤ d.litres ∧ d.litres ≤ 50000
    deontic := .duty fun _ r => r = 15 }

/-- Witness: a milk establishment, examined, receiving exactly 10.000 litres of raw milk in the day. -/
def witness : Day := { milkEstablishment := true, examined := true, litres := 10000 }

theorem collide : Collide point1 point2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show charged witness ∧ 10000 ≤ 10000 from ⟨⟨rfl, rfl⟩, by decide⟩),
    Norm.applies_of_no_exceptions rfl
      (show charged witness ∧ 10000 ≤ 10000 ∧ 10000 ≤ 50000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩),
    fun r ⟨(h1 : r = 40), (h2 : r = 15)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 5.000 litres are in tač. 1 only, 20.000 in tač. 2 only: neither band is narrower. -/
theorem incomparable : ¬ MoreSpecific point1 point2 ∧ ¬ MoreSpecific point2 point1 :=
  ⟨not_moreSpecific_of (t := { milkEstablishment := true, examined := true, litres := 5000 })
      (show charged _ ∧ 5000 ≤ 10000 from ⟨⟨rfl, rfl⟩, by decide⟩)
      (show ¬ (charged _ ∧ 10000 ≤ 5000 ∧ 5000 ≤ 50000) from fun h => absurd h.2.1 (by decide)),
    not_moreSpecific_of (t := { milkEstablishment := true, examined := true, litres := 20000 })
      (show charged _ ∧ 10000 ≤ 20000 ∧ 20000 ≤ 50000 from ⟨⟨rfl, rfl⟩, by decide, by decide⟩)
      (show ¬ (charged _ ∧ 20000 ≤ 10000) from fun h => absurd h.2 (by decide))⟩

/-- The witness in words: an establishment in the Federation that handles and processes milk receives exactly
10.000 litres of raw milk on a day its examination and control is carried out. The day's milk is 'do 10.000
litara', so tač. 1 charges it at 0,004 KM per litre (40,00 KM); it is 'od 10.000 do 50.000 litara', so tač. 2
charges it at 0,0015 KM per litre (15,00 KM). The day is charged at one rate, and no rate is both. One paragraph of
one act, neither band narrower than the other, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap is that one quantity: below 10.000 litres only tač. 1 governs, above it only tač. 2. -/
theorem overlap_only_at_10000 (d : Day) (h1 : point1.scope d) (h2 : point2.scope d) : d.litres = 10000 := by
  simp only [point1, point2] at h1 h2
  omega

/-- Control: tač. 3 begins 'Preko 50.000 litara', so a day in its range is not in tač. 2: the bands meet at 50.000
litres without sharing it. -/
theorem point2_ends_at_50000 (d : Day) (h3 : 50000 < d.litres) : ¬ point2.scope d := by
  simp only [point2]
  omega

end BihLaw.Findings.Bih0637
