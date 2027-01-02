import BihLaw.Findings.Bih4305

/-!
# BIH-4324: maintenance help in Posavina Canton for a family with a child of exactly seven (or 15) years

Posavina Zakon o socijalnoj zaštiti (PZ):
* čl. 16 st. 2: 'Visina pomoći za uzdržavanje utvrđuje se u postotku od osnovice … i iznosi za: … 2. obitelj za: - odraslu osobu 80 % osnovice - dijete do
  7 godine 80 % osnovice - dijete od 7 do 15 godina 90 % osnovice - dijete od 15 do 18 godina, odnosno do navršenih 27 godina ako se redovito školuje, 100 %
  osnovice'.
* čl. 18 st. 1: the help is the difference between these sums and the family's average income. St. 3 (added by 18/25): 'Visina pomoći za uzdržavanje ne može biti
  manja od 100% iznosa osnovice'.

**The reading taken.** 'Do 7' and 'do 15' include the age they name, 'od 7' and 'od 15' too, and age is counted in completed years. Two bands then meet at seven
and at 15.

**Against it, and no words decide.** If 'do' stops short of its number, each age has one band (`apart_if_exclusive`), and the act gives no sign that its 'do'
includes the end: no age would be left without a share on that reading (`every_age_has_a_share`), and where the act wants the end in it writes 'do navršenih 27
godina', 'do navršene 15 godine' (čl. 25). So too if 'do 7 godine' runs until the seventh birthday. So the result rests on the ordinary inclusive use of 'do' alone.

**Priority.** One paragraph of one act; neither band is narrower and no clause orders them.
-/

namespace BihLaw.Findings.Bih4324

open BihLaw
open BihLaw.Findings.Bih4305 (cantonal)

/-- A family entitled to maintenance help, with one child under 18. Money is in hundredths of the base. -/
structure Family where
  /-- The child's age in completed years on the day that counts. -/
  age : Nat
  /-- The shares of the other members, with any increase of čl. 16 st. 3. -/
  others : Nat
  /-- The family's average monthly income (čl. 18 st. 1). -/
  income : Nat

/-- The help with the child's share `share`: the difference of čl. 18 st. 1, never below the whole base (st. 3). -/
def help (share : Nat) (f : Family) : Nat := max (f.others + share - f.income) 100

/-- A band of čl. 16 st. 2 item 2: the children it names and their share. Compliant: the help paid is the one worked out with that share. -/
def band (covers : Nat → Prop) (share : Nat) : Norm Family Nat :=
  { source := cantonal "čl. 16 st. 2", scope := fun f => covers f.age, deontic := .duty fun f paid => paid = help share f }

/-- '- dijete do 7 godine 80 % osnovice', seven included. -/
def toSeven : Norm Family Nat := band (fun n => n ≤ 7) 80

/-- '- dijete od 7 do 15 godina 90 % osnovice', both ends included. -/
def sevenToFifteen : Norm Family Nat := band (fun n => 7 ≤ n ∧ n ≤ 15) 90

/-- '- dijete od 15 do 18 godina … 100 % osnovice'. The extension for pupils and students up to 27 gives the same share and is left out. -/
def fromFifteen : Norm Family Nat := band (fun n => 15 ≤ n ∧ n ≤ 18) 100

/-- Two parents (80 each) without income and a child of the given age. -/
def family (age : Nat) : Family := { age, others := 160, income := 0 }

/-- Bands of one act that cover an age in common, and each another age the other leaves out, with different help there: a genuine conflict. -/
theorem genuine {p q : Nat → Prop} {x y n m k : Nat} (hp : p n) (hq : q n) (hd : help x (family n) ≠ help y (family n))
    (hm : p m) (hm' : ¬ q m) (hk : q k) (hk' : ¬ p k) : GenuineConflict (band p x) (band q y) :=
  ⟨family n,
    ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl hq, fun _ ⟨h1, h2⟩ => hd (h1.symm.trans h2)⟩,
    unsettled_within_act_of_incomparable rfl (not_moreSpecific_of (t := family m) hm hm') (not_moreSpecific_of (t := family k) hk hk')
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Two parents without income and a child of seven: 240 % of the base by the first band, 250 % by the second. -/
theorem conflict : GenuineConflict toSeven sevenToFifteen :=
  genuine (n := 7) (m := 3) (k := 10) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)

/-- The same family with a child of 15: 250 % by the second band, 260 % by the third. -/
theorem conflict_at_fifteen : GenuineConflict sevenToFifteen fromFifteen :=
  genuine (n := 15) (m := 10) (k := 17) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)

/-! ## Controls -/

/-- The first two bands meet at seven years and nowhere else. -/
theorem only_at_seven (f : Family) (h : Collide toSeven sevenToFifteen f) : f.age = 7 :=
  Nat.le_antisymm h.1.1 h.2.1.1.1

/-- Where the family's income is high enough, the floor of čl. 18 st. 3 gives the same help by both bands. -/
theorem no_collision_at_the_floor (f : Family) (h : f.others + 90 ≤ f.income + 100) : ¬ Collide toSeven sevenToFifteen f :=
  fun ⟨_, _, hc⟩ => hc 100 ⟨by show 100 = max _ _; omega, by show 100 = max _ _; omega⟩

/-- If 'do' stops short of its number, the bands never meet. -/
theorem apart_if_exclusive (f : Family) :
    ¬ Collide (band (fun n => n < 7) 80) (band (fun n => 7 ≤ n ∧ n < 15) 90) f ∧
      ¬ Collide (band (fun n => 7 ≤ n ∧ n < 15) 90) (band (fun n => 15 ≤ n ∧ n < 18) 100) f :=
  ⟨fun h => Nat.not_lt.2 h.2.1.1.1 h.1.1, fun h => Nat.not_lt.2 h.2.1.1.1 h.1.1.2⟩

/-- On that reading no child under 18 is left without a share, so a gap does not speak for including the end. -/
theorem every_age_has_a_share (n : Nat) (h : n < 18) : n < 7 ∨ (7 ≤ n ∧ n < 15) ∨ (15 ≤ n ∧ n < 18) := by
  omega

end BihLaw.Findings.Bih4324
