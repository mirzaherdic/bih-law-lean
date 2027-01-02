import BihLaw.Patterns.Numeric

/-!
# BIH-3189: average grade of exactly 7,5 of a candidate for legal associate: 2 points ('od 6,5 do 7,5') vs 3 points ('od 7,5 do 8,5') (Poslovnik VSTV čl. 72a st. 1 tač. b, c)

Formalized in MH-2198.

Čl. 72 st. 3: 'Komisija boduje uspjeh kandidata po svakom od kriterija iz stava (1) ovog člana bodovima od 1 do 5. Bodovi za kriterije iz stava (1) tač. c), d) i e) dodjeljuju se u skladu s pravilima iz člana 72a. Poslovnika.'
Čl. 72a st. 1: 'a) 1 bod za prosjek ocjena od 6 do 6,5, odnosno prosjek ocjena od 2 do 2,5; b) 2 boda za prosjek ocjena od 6,5 do 7,5, odnosno prosjek ocjena od 2,5 do 3; c) 3 boda za prosjek ocjena od 7,5 do 8,5, odnosno prosjek ocjena
od 3 do 3,5; d) 4 boda za prosjek ocjena od 8,5 do 9,5, odnosno prosjek ocjena od 3,5 do 4; e) 5 bodova za prosjek ocjena preko 9,5, odnosno prosjek ocjena od 4 do 5.'

**Ends.** 'Od' and 'do' include the number they name. Tač. e supports this for 'do' on the scale to 10: it begins 'preko 9,5', so an average of exactly 9,5 gets points only if 'od 8,5 do 9,5' includes it. The reading not taken, 'do 7,5' as
less than 7,5, leaves no collision (`apart_if_exclusive`).

**'Odnosno'** separates two scales of grades, 6 to 10 and 2 to 5: the average is compared with the limits of the scale it was earned on.

**One number of points.** Each criterion gets 'bodovima od 1 do 5', and the final grade is their average (čl. 72 st. 4): one number for the average of studies.

**Priority.** One paragraph of one act. The bands cross (7: the first only; 8: the second only), and no clause orders them.

**Measure.** An average is a sum of grades over their number, so it is compared exactly, without rounding: the average is at least `h/2` when `h * number ≤ 2 * sum`.
-/

namespace BihLaw.Findings.Bih3189

open BihLaw BihLaw.Patterns

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

inductive Scale where
  /-- grades 6 to 10 -/
  | toTen
  /-- grades 2 to 5 -/
  | toFive
  deriving DecidableEq, Repr

/-- The grades of a candidate for legal associate. -/
structure Studies where
  scale : Scale
  /-- how many grades -/
  number : Nat
  /-- their sum -/
  sum : Nat
  deriving DecidableEq, Repr

/-- The average is at least `h` halves. -/
def Studies.From (s : Studies) (h : Nat) : Prop := h * s.number ≤ 2 * s.sum
/-- The average is at most `h` halves. -/
def Studies.UpTo (s : Studies) (h : Nat) : Prop := 2 * s.sum ≤ h * s.number
/-- The average is less than `h` halves. -/
def Studies.Below (s : Studies) (h : Nat) : Prop := 2 * s.sum < h * s.number

instance (s : Studies) (h : Nat) : Decidable (s.From h) := inferInstanceAs (Decidable (_ ≤ _))
instance (s : Studies) (h : Nat) : Decidable (s.UpTo h) := inferInstanceAs (Decidable (_ ≤ _))

/-- An item of čl. 72a st. 1: a band on each scale, its limits in halves and included, and the points given. -/
def band (item : String) (lo10 hi10 lo5 hi5 points : Nat) : Norm Studies Nat :=
  { source := rules ("čl. 72a st. 1 tač. " ++ item)
    scope := fun s => 0 < s.number ∧
      ((s.scale = .toTen ∧ s.From lo10 ∧ s.UpTo hi10) ∨ (s.scale = .toFive ∧ s.From lo5 ∧ s.UpTo hi5))
    deontic := .duty fun _ c => c = points }

/-- Čl. 72a st. 1 tač. b (quoted above). Conditions: an average from 6,5 to 7,5, or from 2,5 to 3 on the other scale. Compliant: 2 points. -/
def twoPoints := band "b" 13 15 5 6 2

/-- Čl. 72a st. 1 tač. c (quoted above). Conditions: an average from 7,5 to 8,5, or from 3 to 3,5 on the other scale. Compliant: 3 points. -/
def threePoints := band "c" 15 17 6 7 3

/-- Forty grades with the sum of 300: an average of exactly 7,5. -/
def sevenAndHalf : Studies := { scale := .toTen, number := 40, sum := 300 }

theorem collide : Collide twoPoints threePoints sevenAndHalf :=
  ⟨⟨⟨by decide, Or.inl ⟨rfl, by decide, by decide⟩⟩, fun _ h => nomatch h⟩,
   ⟨⟨by decide, Or.inl ⟨rfl, by decide, by decide⟩⟩, fun _ h => nomatch h⟩,
   fun _ ⟨h1, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- Witness: `sevenAndHalf`. Tač. b gives 2 points for an average 'od 6,5 do 7,5', tač. c 3 for one 'od 7,5 do 8,5'. The commission gives one number. -/
theorem conflict : GenuineConflict twoPoints threePoints :=
  genuine_of_one_act collide rfl (t₁ := ⟨.toTen, 1, 7⟩) (t₂ := ⟨.toTen, 1, 8⟩)
    ⟨by decide, Or.inl ⟨rfl, by decide, by decide⟩⟩
    (fun h => h.2.elim (fun h => absurd h.2.1 (by decide)) (fun h => nomatch h.1))
    ⟨by decide, Or.inl ⟨rfl, by decide, by decide⟩⟩
    (fun h => h.2.elim (fun h => absurd h.2.2 (by decide)) (fun h => nomatch h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same bands share 3 on the scale to 5. -/
theorem collide_at_three : Collide twoPoints threePoints ⟨.toFive, 40, 120⟩ :=
  ⟨⟨⟨by decide, Or.inr ⟨rfl, by decide, by decide⟩⟩, fun _ h => nomatch h⟩,
   ⟨⟨by decide, Or.inr ⟨rfl, by decide, by decide⟩⟩, fun _ h => nomatch h⟩,
   fun _ ⟨h1, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- On the scale to 10 the two bands meet at an average of exactly 7,5 only. -/
theorem overlap_only_at_limit (s : Studies) (ht : s.scale = .toTen) (ha : twoPoints.scope s) (hb : threePoints.scope s) :
    2 * s.sum = 15 * s.number := by
  rcases ha.2 with ⟨_, _, h1⟩ | ⟨h, _⟩
  · rcases hb.2 with ⟨_, h2, _⟩ | ⟨h, _⟩
    · exact Nat.le_antisymm h1 h2
    · rw [ht] at h; cases h
  · rw [ht] at h; cases h

/-- Tač. b on the reading not taken: 'do' leaves the number out. -/
def twoPointsExclusive : Norm Studies Nat :=
  { twoPoints with
    scope := fun s => 0 < s.number ∧ ((s.scale = .toTen ∧ s.From 13 ∧ s.Below 15) ∨ (s.scale = .toFive ∧ s.From 5 ∧ s.Below 6)) }

/-- Control: on that reading nothing collides, on either scale. -/
theorem apart_if_exclusive (s : Studies) : ¬ Collide twoPointsExclusive threePoints s := by
  intro ⟨ha, hb, _⟩
  rcases ha.1.2 with ⟨h, _, h1⟩ | ⟨h, _, h1⟩ <;> rcases hb.1.2 with ⟨h', h2, _⟩ | ⟨h', h2, _⟩
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h1 h2)
  · rw [h] at h'; cases h'
  · rw [h] at h'; cases h'
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h1 h2)

end BihLaw.Findings.Bih3189
