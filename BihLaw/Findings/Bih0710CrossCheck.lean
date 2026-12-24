import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0710, cross-check (MH-1118)

Second formalization, written without reading `BihLaw.Findings.Bih0710` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-zenicko-dobojski/zakon-o-policijskim-sluzbenicima-zenicko-dobojskog-kantona/` (consolidated text 4/14
with 2/18, 1/25 and 16/25 applied; čl. 101 st. 2 as replaced by 16/25 čl. 1).

**The law.** Zakon o policijskim službenicima Zeničko-dobojskog kantona:

* čl. 101 st. 1: "Policijski službenici imaju pravo na najmanje 20, a najviše 36 radnih dana plaćenog godišnjeg odmora,
  zavisno od dužine radnog staža, stepena školske spreme i učešća u oružanim snagama".
* čl. 101 st. 2: "Polazni osnov za korištenje godišnjeg odmora od 20 radnih dana uvećava se prema sljedećim
  kriterijima: a) za ostvareni radni staž od 3 do 5 godina - 2 radna dana, b) za ostvareni radni staž od 5 do 7 godina -
  4 radna dana, c) … od 7 do 10 godina - 5 radnih dana, d) … od 10 do 12 godina - 6 radnih dana, e) … od 12 do 15
  godina - 7 radnih dana, f) … od 15 do 20 godina - 9 radnih dana, g) … od 20 do 25 godina - 11 radnih dana,
  h) za ostvareni radni staž preko 25 godina - 12 radnih dana, …".
* čl. 2 st. 1, 2: the law applies to police officers of the Uprava policije of the canton's ministry.

**Readings.**

* "do 5 godina" includes five years: item g) ends "do 25 godina" and h) begins "preko 25 godina", so only an inclusive
  "do" gives an officer with exactly 25 years any item (`strict_reading_leaves_25_out`). "od 5" includes five years.
* Items a) to h) are the steps of one criterion, the length of service; each fixes the increase for that criterion.
  They are not added to each other: 2 + 4 = 6 days at five years would exceed the 5 days of an officer with seven to
  ten. Items i) to p) are other criteria, added alike whichever step applies.
* Čl. 101 does not say on which day the service is measured (st. 5 only has the duration fixed before the end of the
  preceding year). The collision needs only that it can then be exactly five years. If only completed years counted,
  the shared value would last a whole year.
* The ceiling of 36 days (st. 1) does not remove the case: `total_differs`.
* Čl. 97 applies the labour law and collective agreements only "ukoliko nije drugačije određeno ovim Zakonom"; neither
  they nor this law say which of two steps of this table applies.
-/

namespace BihLaw.Findings.Bih0710CrossCheck

open BihLaw

/-- An officer whose annual leave is being determined. -/
structure Situation where
  /-- a police officer of the canton's Uprava policije (čl. 2 st. 1, 2) -/
  policijskiSluzbenik : Bool
  /-- full years of "ostvareni radni staž" -/
  godine : Nat
  /-- days of service beyond the full years -/
  dani : Nat
  deriving Repr, DecidableEq

/-- The working days by which the base of 20 is increased for the length of service. -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25", article }

/-- "od n … godina": at least `n` years. -/
def Od (n : Nat) (s : Situation) : Prop := n ≤ s.godine

/-- "do m godina": at most `m` years, `m` itself included. -/
def Do (m : Nat) (s : Situation) : Prop := s.godine < m ∨ (s.godine = m ∧ s.dani = 0)

/-- An item of čl. 101 st. 2, "za ostvareni radni staž od n do m godina - d radnih dana": for a police officer with
that service the base "uvećava se" by exactly `d` working days for the length of service. -/
def item (article : String) (n m d : Nat) : Norm Situation Conduct :=
  { source := src article,
    scope := fun s => s.policijskiSluzbenik = true ∧ Od n s ∧ Do m s,
    deontic := .duty fun _ c => c = d }

/-- "a) za ostvareni radni staž od 3 do 5 godina - 2 radna dana". -/
def tacA : Norm Situation Conduct := item "čl. 101 st. 2 tač. a" 3 5 2

/-- "b) za ostvareni radni staž od 5 do 7 godina - 4 radna dana". -/
def tacB : Norm Situation Conduct := item "čl. 101 st. 2 tač. b" 5 7 4

/-- Two consecutive items that share the year `m` and give different days collide for an officer with exactly `m`
years, and neither is narrower, so nothing in the act settles them. -/
theorem consecutive {x y : String} {n m k d e : Nat} (hnm : n < m) (hmk : m < k) (hde : d ≠ e) :
    GenuineConflict (item x n m d) (item y m k e) := by
  refine ⟨⟨true, m, 0⟩, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_of_lt hnm, Or.inr ⟨rfl, rfl⟩⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl m, Or.inl hmk⟩
  · intro c ⟨h1, h2⟩
    exact hde (Eq.trans (Eq.symm h1) h2)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, n, 0⟩) ⟨rfl, Nat.le_refl n, Or.inl hnm⟩ ?_)
      (not_moreSpecific_of (t := ⟨true, k, 0⟩) ⟨rfl, Nat.le_of_lt hmk, Or.inr ⟨rfl, rfl⟩⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      exact Nat.not_le_of_lt hnm h.2.1
    · intro h
      cases h.2.2 with
      | inl h => exact Nat.lt_asymm hmk h
      | inr h => exact Nat.ne_of_gt hmk h.1

/-- An officer with exactly five years of service: item a) "od 3 do 5 godina" increases the leave by 2 working days,
item b) "od 5 do 7 godina" by 4, and no increase is both. -/
theorem conflict : GenuineConflict tacA tacB :=
  consecutive (by decide) (by decide) (by decide)

/-- The same at 7, 10, 12, 15 and 20 years. -/
theorem shared_others :
    GenuineConflict tacB (item "čl. 101 st. 2 tač. c" 7 10 5) ∧
    GenuineConflict (item "čl. 101 st. 2 tač. c" 7 10 5) (item "čl. 101 st. 2 tač. d" 10 12 6) ∧
    GenuineConflict (item "čl. 101 st. 2 tač. d" 10 12 6) (item "čl. 101 st. 2 tač. e" 12 15 7) ∧
    GenuineConflict (item "čl. 101 st. 2 tač. e" 12 15 7) (item "čl. 101 st. 2 tač. f" 15 20 9) ∧
    GenuineConflict (item "čl. 101 st. 2 tač. f" 15 20 9) (item "čl. 101 st. 2 tač. g" 20 25 11) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> exact consecutive (by decide) (by decide) (by decide)

/-- The whole leave also differs, with the ceiling of 36 days (st. 1), unless the other criteria (items i to p) alone
add 14 days or more; they add at most 4 + 3 + 3 = 10. -/
theorem total_differs (ostalo : Nat) (h : ostalo ≤ 10) :
    min 36 (20 + 2 + ostalo) ≠ min 36 (20 + 4 + ostalo) := by
  omega

/-- Were "do" exclusive, an officer with exactly 25 years would have neither item g) nor item h) "preko 25 godina":
the list itself needs the inclusive reading. -/
theorem strict_reading_leaves_25_out :
    let s : Situation := ⟨true, 25, 0⟩
    ¬ s.godine < 25 ∧ ¬ (25 < s.godine ∨ (s.godine = 25 ∧ 0 < s.dani)) := by
  decide

end BihLaw.Findings.Bih0710CrossCheck
