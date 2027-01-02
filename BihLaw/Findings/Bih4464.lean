import BihLaw.Defeasible

/-!
# BIH-4464: a civilian wounded by a mine left from the war who files five months later, West Herzegovina Canton

FZ: FBiH, Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).
KZ: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26), chapter III.

* FZ čl. 12 st. 2: 'Zahtjev za ostvarivanje prava po ovom zakonu može podnijeti državljanin Bosne i Hercegovine, koji najmanje šest mjeseci ima mjesto prebivališta na području Federacije.' Čl. 20 st. 1:
  'Krajnji rok za podnošenje zahtjeva za ostvarivanje statusa civilne žrtve rata po osnovu oštećenja organizma je šest mjeseci od dana stupanja na snagu ovog zakona.' St. 2: 'Rok iz stava (1) ovog člana
  ne odnosi se na osobe kod kojih je oštećenje organizma nastalo kao posljedica zaostalog ratnog materijala nakon završetka rata.' Čl. 5: the rules on administrative procedure apply, except where FZ
  itself regulates the procedure.
* KZ čl. 149: 'Osobe koje su tjelesno oštećenje zadobile pod okolnostima iz članka 128. stavak 1. i 2. …, dužne su uz zahtjev za priznavanje prava priložiti medicinsku dokumentaciju …, a osobe iz članka
  128. stavak 1. točka 3. i 4. u roku od 3 (tri) mjeseca od dana nastanka povrede.' Čl. 128 st. 1 item 3: 'od eksplozije zaostalog ratnog materijala nakon završetka rata', from 40 % of damage.

**Further readings taken.**

* KZ čl. 149: the records go 'uz zahtjev', so the three months are the time of the request with them. If it only asked for diligence and a later request were as good, nothing would collide
  (`no_collision_if_only_diligence`). KZ names no consequence of delay.
* FZ čl. 20 st. 2: for victims of leftover material the request is open at any time. Čl. 20 is headed 'Rokovi za podnošenje zahtjeva' and st. 1 is the only time limit FZ has; its čl. 5 leaves the procedure to
  FZ and the rules on administrative procedure, not to the cantons. St. 2 does not say 'nije ograničeno rokom', as čl. 29 does for another category. If it only lifted the limit of st. 1 and left room for
  one of the canton, nothing would collide (`no_collision_if_room_for_cantonal_limit`).

**The reading** (the same in BIH-4451 to 4454 and 4464; grounds for and against in `BihLaw/Findings/Bih4452.lean`): the rights of KZ chapter III are the rights of FZ as the canton
regulates them, not separate rights of the canton beside them. Otherwise nothing collides (`no_collision_if_separate_right`). No clause decides.

**Priority.** Two legal orders, and neither law gives way to the other. FZ čl. 56 told the cantons to align their rules by 17. 2. 2024: that names the norm to apply, and does not settle the pair.
-/

namespace BihLaw.Findings.Bih4464

open BihLaw

/-- A day, as `(12 * year + month) * 100 + day`: three months later is `+ 300`, and days compare as numbers. -/
def day (y m d : Nat) : Nat := (12 * y + m) * 100 + d

/-- A civilian hurt by leftover war material after the war. -/
structure Victim where
  /-- citizen of BiH with residence in the canton for at least six months (FZ čl. 12 st. 1, 2; KZ čl. 132 st. 1) -/
  residentCitizen : Bool
  /-- a civilian hurt by an explosion of leftover war material after the war -/
  hurtByLeftoverMaterial : Bool
  /-- established damage of the body, percent -/
  damage : Nat
  /-- day of the injury -/
  injured : Nat

/-- The day on which the request, with the medical records, is filed for the right of FZ, and for a right of the canton's own if there is one. -/
structure Filing where
  federalRight : Nat
  ownCantonalRight : Nat

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article }

/-- FZ čl. 20 st. 2 with čl. 10 st. 1 a) and čl. 12 st. 2 (quoted above): the request may be filed on any day after the injury. -/
def openRequest : Norm Victim Filing :=
  { source := federal "čl. 12 st. 2, čl. 20 st. 2"
    enacted := 20230817
    scope := fun s => s.residentCitizen = true ∧ s.hurtByLeftoverMaterial = true ∧ 20 ≤ s.damage
    deontic := .permission fun s f => s.injured ≤ f.federalRight }

/-- KZ čl. 149 with čl. 128 st. 1 item 3 (quoted above), for the request `filed`: within three months of the injury. -/
def threeMonths (filed : Filing → Nat) : Norm Victim Filing :=
  { source := cantonal "čl. 149"
    enacted := 20020105
    scope := fun s => s.residentCitizen = true ∧ s.hurtByLeftoverMaterial = true ∧ 40 ≤ s.damage
    deontic := .duty fun s f => filed f ≤ s.injured + 300 }

/-- The reading taken: the request of KZ is the one for the rights of FZ. -/
def cantonalLimit : Norm Victim Filing := threeMonths Filing.federalRight

/-- A civilian resident in Grude, hurt by a mine on 10 March 2026, 60 % damage, in hospital until July. -/
def witness : Victim := { residentCitizen := true, hurtByLeftoverMaterial := true, damage := 60, injured := day 2026 3 10 }

/-- The request of 12 August 2026 is in time for the federal law and two months late for the cantonal one. -/
theorem conflict : GenuineConflict openRequest cantonalLimit :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      ⟨day 2026 8 12, 0⟩, (by decide : day 2026 3 10 ≤ day 2026 8 12), (by decide : ¬ day 2026 8 12 ≤ day 2026 3 10 + 300)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If KZ set a limit only for a right of the canton's own, a request for the federal right on any day would keep both laws. -/
theorem no_collision_if_separate_right (s : Victim) (d : Nat) :
    ∃ f : Filing, f.federalRight = d ∧ f.ownCantonalRight ≤ s.injured + 300 :=
  ⟨⟨d, s.injured⟩, rfl, Nat.le_add_right _ _⟩

/-- KZ čl. 149 read as a call for diligence: a later request is as good. -/
def diligenceOnly : Norm Victim Filing := { cantonalLimit with deontic := .duty fun _ _ => True }

theorem no_collision_if_only_diligence (s : Victim) : ¬ Collide openRequest diligenceOnly s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

/-- FZ čl. 20 st. 2 read as leaving room for a limit of the canton. -/
def openWithinCantonalLimit : Norm Victim Filing :=
  { openRequest with deontic := .permission fun s f => s.injured ≤ f.federalRight ∧ f.federalRight ≤ s.injured + 300 }

theorem no_collision_if_room_for_cantonal_limit (s : Victim) : ¬ Collide openWithinCantonalLimit cantonalLimit s :=
  fun ⟨_, _, _, h, hn⟩ => hn h.2

end BihLaw.Findings.Bih4464
