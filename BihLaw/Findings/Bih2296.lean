import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2296: pay of a former municipal mayor with exactly five (or 15) years of service: three months of full pay for 'do pet godina' vs six for 'od pet do 15 godina' (FBiH law 19/08 čl. 12)

Formalized in MH-1740, on the endpoint reading of BIH-1308 and BIH-0804. The collisions were found by the schedule `fbih-nacelnici-12`
(`BihLaw/Discovery/FbihNacelnici12.lean`): at five and at 15 years and nowhere else.

Readings the proof rests on.
* 'Do pet godina' and 'od pet do 15 godina' both include five years. The article supports it for 'do': its last line is 'preko 25 godina', so exactly
  25 years have a line only if 'od 15 do 25 godina' includes 25. Read 'do pet' as below five and the collision disappears
  (`apart_if_exclusive`): the finding's doubt.
* Each line fixes the pay of all twelve months: so many at the full pay, the 'sljedećih' at 50 % of it. The lines are compared month by month.

What does not decide it. Two lines of one list; they cross (four years: the first only; six: the second only). The act has no clause on
priority and none for the more favourable line.

Modelling choices. Service in whole months. Conduct: the pay of the month, in per cent of the mayor's pay in office. The end of the right
(other pay, or the conditions for a pension) is a condition of every line. The lines are printed without labels and are cited by their only
paragraph; the number in `source.article` counts them.
-/

namespace BihLaw.Findings.Bih2296

open BihLaw BihLaw.Patterns

/-- A former mayor and a month after the end of office. -/
structure Former where
  /-- the office of mayor has ended ('nakon prestanka dužnosti načelnika') -/
  officeEnded : Bool
  /-- the person already has pay on another basis ('plaće po drugom osnovu') -/
  otherPay : Bool
  /-- the person already meets the conditions for a pension -/
  pension : Bool
  /-- years of service ('radni staž'), in months -/
  service : Qty .month
  /-- the month after the end of office for which pay is due: 1 is the first -/
  month : Nat
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (line : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/08", article := "čl. 12 st. 1, line " ++ line }

/-- A line of čl. 12: "Nakon prestanka dužnosti načelnika, a do početka ostvarivanja plaće po drugom osnovu ili do ispunjavanja uvjeta za penziju,
načelnici imaju pravo na: …".

Conditions encoded: the office has ended, no other pay and no conditions for a pension yet, the years of service of the line, a month of the twelve.
Compliant: full pay in the first `full` months, 50 % in the rest of the twelve. In force on 17. 4. 2008 (čl. 13). -/
def line (item : String) (band : Band .month) (full : Nat) : Norm Former Nat :=
  { source := src item
    enacted := 20080417
    scope := fun s => (s.officeEnded = true ∧ s.otherPay = false ∧ s.pension = false ∧ 1 ≤ s.month ∧ s.month ≤ 12) ∧ band.Contains s.service
    deontic := .duty fun s pay => pay = if s.month ≤ full then 100 else 50 }

/-- "sa radnim stažom do pet godina, tri mjeseca na naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a sljedećih devet mjeseci 50% od te
plaće", five included. -/
def upToFive : Norm Former Nat := line "1" { lower := .none, upper := .atMost (years 5) } 3

/-- "sa radnim stažom od pet do 15 godina, šest mjeseci naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a sljedećih šest mjeseci 50% od
te plaće", both ends included. -/
def fiveToFifteen : Norm Former Nat := line "2" { lower := .atLeast (years 5), upper := .atMost (years 15) } 6

/-- "sa radnim stažom od 15 do 25 godina, devet mjeseci naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a sljedeća tri mjeseca 50% od te
plaće", both ends included. -/
def fifteenToTwentyFive : Norm Former Nat := line "3" { lower := .atLeast (years 15), upper := .atMost (years 25) } 9

/-- A former mayor without other pay or a pension, by years of service and the month. -/
def former (n month : Nat) : Former :=
  { officeEnded := true, otherPay := false, pension := false, service := years n, month }

/-- The witness in words: a mayor with exactly five years of service leaves office and has no other pay. For the fourth month the first line gives
50 % of the pay and the second the full pay. One pay is due for a month. -/
theorem conflict : GenuineConflict upToFive fiveToFifteen :=
  genuine_of_one_act (s := former 5 4)
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, trivial, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, by decide⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩
    rfl (t₁ := former 4 4) (t₂ := former 6 4)
    ⟨by decide, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨by decide, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at exactly 15 years, in the seventh month: 50 % against the full pay. -/
theorem conflict_at_fifteen : GenuineConflict fiveToFifteen fifteenToTwentyFive :=
  genuine_of_one_act (s := former 15 7)
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, by decide⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩
    rfl (t₁ := former 6 7) (t₂ := former 16 7)
    ⟨by decide, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨by decide, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: in the first three months the first two lines give the same pay. -/
theorem no_collision_first_months {s : Former} (h : s.month ≤ 3) : ¬ Collide upToFive fiveToFifteen s := by
  intro hc
  refine hc.2.2 100 ⟨?_, ?_⟩
  · show 100 = if s.month ≤ 3 then 100 else 50
    rw [if_pos h]
  · show 100 = if s.month ≤ 6 then 100 else 50
    rw [if_pos (by omega)]

/-- Control, the other reading: with 'do pet godina' read as below five years the first two lines never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.none, .below (years 5)⟩ : Band .month) ⟨.atLeast (years 5), .atMost (years 15)⟩ :=
  Band.halfOpen_disjoint _ _ _

end BihLaw.Findings.Bih2296
