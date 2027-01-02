import BihLaw.Defeasible

/-!
# BIH-2975 (rejected): first month of the early pension of a veteran who reaches the lowered age in 2026: 1 January 2014 (FBiH ZPP čl. 14 st. 6) and the age of čl. 4 item 3

Formalized in MH-3082. "ZPP": Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata (41/13, 90/17, 29/22, 6/26).

* Čl. 14 st. 6: 'Isplata penzija za lica iz stava (1) ovog člana koja ostvare pravo na penziju u skladu sa ovim zakonom, pripada od 01.01. 2014. godine, osim za korisnike iz člana 4. tačka 5. ovog zakona
  kojima isplata pripada od dana izdavanja rješenja.' St. 1: whoever claims the rights of čl. 4.
* Čl. 4 item 3: '… stiču pravo na starosnu penziju u iznosu najniže penzije isplaćene u decembru 2024. godine …, usklađene za sva pripadajuća povećanja na dan ostvarivanja prava, … i prije navršenih 65
  godina života …' and '… ostvaruje se tako da se od 65 godina života oduzima period koji je licu priznat u učestvovanju u odbrani …'
* Čl. 14 st. 3 sets no last day for the claims of items 3 and 4.

**Why rejected.** St. 6 says from when the pension of those who have the right is paid. It presupposes the right ('koja ostvare pravo … u skladu sa ovim zakonom') and does not say that the right existed on
that day. For a right that begins later, payment begins with it (`Reading.ofRight`): then one first month keeps both (`no_collision`, `not_genuine`). The amount shows it too: item 3 fixes it by the increases
up to the day the right is obtained, so for the months before there is no amount to pay. What the law leaves open from there the PIO fills (čl. 14 st. 4, 22; PIO čl. 112: from the day the conditions are met).
This is an inference: st. 6 does not say 'najranije', as čl. 11 st. 6 (90/17) does, and it makes an exception for item 5 only.

**The reading not taken.** With 1 January 2014 as the first month for everyone (`Reading.fixed`) the two collide. Compared whole their conditions cross, since item 3 also denies the right to whoever has claimed
nothing (`conflict_if_fixed_day`); compared on claimants alone item 3 is the rule for one group and prevails (`settled_if_fixed_day_among_claimants`), with the same result as the rejection.
-/

namespace BihLaw.Findings.Bih2975

open BihLaw

structure Veteran where
  /-- the item of čl. 4 whose conditions the person meets or will meet -/
  item : Nat
  /-- claimed under čl. 14 st. 1 and obtained the right -/
  claimed : Bool
  /-- the month from which the right exists, counted from January 2000 (0); for item 3 the month in which the lowered age is reached -/
  rightFrom : Nat
  deriving DecidableEq, Repr

/-- The first month for which the pension is paid. -/
abbrev FirstMonth := Nat

/-- January 2014. -/
def january2014 : Nat := 14 * 12

inductive Reading where
  /-- paid from January 2014, or from the day of the right where that is later (taken) -/
  | ofRight
  /-- paid from January 2014, whenever the right arose (not taken) -/
  | fixed
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata",
    gazette := "Službene novine Federacije BiH 41/13, 90/17, 29/22, 6/26", article }

/-- Čl. 14 st. 6 (quoted above). Condition: a claimant who obtained the right; exception: item 5. Compliant: the first month of the reading. -/
def payment (r : Reading) : Norm Veteran FirstMonth :=
  { source := src "čl. 14 st. 6"
    enacted := 20130530
    scope := fun v => v.claimed = true
    exceptions := [{ source := src "čl. 14 st. 6", holds := fun v => v.item = 5 }]
    deontic := .duty fun v c => match r with
      | .ofRight => c = max january2014 v.rightFrom
      | .fixed => c = january2014 }

/-- Čl. 4 item 3 (quoted above). Condition: a person of item 3, with or without a claim. Compliant: nothing is paid for a month before the right. -/
def age : Norm Veteran FirstMonth :=
  { source := src "čl. 4 st. 1 tač. 3"
    enacted := 20130530
    scope := fun v => v.item = 3
    deontic := .duty fun v c => v.rightFrom ≤ c }

/-- One first month keeps both. -/
theorem no_collision (v : Veteran) : ¬ Collide (payment .ofRight) age v :=
  fun ⟨_, _, h⟩ => h (max january2014 v.rightFrom) ⟨rfl, Nat.le_max_right _ _⟩

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict (payment .ofRight) age :=
  fun ⟨v, h, _⟩ => no_collision v h

/-! ## The reading not taken -/

/-- Born in June 1964, three years in the defence: 62 in June 2026. -/
def witness : Veteran := { item := 3, claimed := true, rightFrom := 26 * 12 + 5 }

theorem collide_if_fixed_day : Collide (payment .fixed) age witness := by
  refine ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  · intro e he hh
    cases List.mem_singleton.1 he
    exact absurd (show (3 : Nat) = 5 from hh) (by decide)
  · intro c ⟨h1, h2⟩
    have h1' : c = january2014 := h1
    have h2' : 26 * 12 + 5 ≤ c := h2
    subst h1'
    exact absurd h2' (by decide)

/-- Control: with January 2014 as the first month for everyone the conflict would be genuine. -/
theorem conflict_if_fixed_day : GenuineConflict (payment .fixed) age :=
  ⟨witness, collide_if_fixed_day,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨1, true, 0⟩) rfl (fun h => absurd (show (1 : Nat) = 3 from h) (by decide)))
      (not_moreSpecific_of (t := ⟨3, false, 0⟩) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Item 3 as a rule for claimants. -/
def ageOfClaimants : Norm Veteran FirstMonth :=
  { age with scope := fun v => v.claimed = true ∧ v.item = 3 }

/-- Control: even then item 3, compared on claimants, is the narrower rule and prevails. -/
theorem settled_if_fixed_day_among_claimants : Settled ageOfClaimants (payment .fixed) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨⟨1, true, 0⟩, rfl, fun h => absurd h.2 (by decide)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2975
