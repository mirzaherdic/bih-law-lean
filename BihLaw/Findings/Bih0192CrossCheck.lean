import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0192, cross-check (MH-453)

Second formalization, written without reading `BihLaw.Findings.Bih0192` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-453 and the text in
`corpus/fbih/zakon-o-penzijskom-i-invalidskom-osiguranju/` (13/18 with 90/21, 19/22, 47/24, 19/25
and 6/26 applied by the corpus scripts; no official consolidated text; čl. 140 was not amended).

**The text.** Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21,
19/22, 47/24, 19/25, 6/26), čl. 140 ("Isplata penzija korisnicima koji ostvaruju pravo"), a
transitional article:

* st. 1: "Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili po
  propisima koji su primjenjivani do stupanja na snagu ovog zakona, ta prava se obezbjeđuju i dalje, u
  dostignutom iznosu posljednje isplaćene penzije …"
* st. 2: "Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili do
  31.07.1998. godine, zakonski iznos penzije se povećava za 10%, …"
* st. 3: "Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili od
  31.07.1998. godine do 31.12.2007. godine, zakonski iznos penzije se povećava za 5%, …"
* čl. 2 tač. h: "Korisnik penzije je osiguranik, odnosno lice kojem je priznato pravo na penziju";
  tač. j: the insurer is the Federalni zavod za penzijsko i invalidsko osiguranje ("nosilac
  osiguranja"), who determines and pays pensions.

**The collision.** A pensioner acquired the right to a pension on 31 July 1998, under the
regulations applied before this law. St. 2 covers rights acquired "do 31.07.1998." and st. 3 rights
acquired "od 31.07.1998.": the day belongs to both. The insurer must raise the statutory amount by
10 % (st. 2) and by 5 % (st. 3); no single increase is both. Two provisions of one act whose date
bands cross (neither band contains the other) and with no clause on priority: genuine (`conflict`).
It is exactly the one day (`collide_iff`).

**Readings.**

* *"do" and "od" both include the named day.* "do 31.12.2007." in st. 3 must include 31 December
  2007 (the law gives no other band for it, and "do" closes the band), so "do 31.07.1998." in st. 2
  is read alike; "od 31.07.1998." opens st. 3's band with the day. Read "do" as exclusive, there would
  be no overlap: the conflict rests on this ordinary reading of "do", which st. 3 itself confirms.
* *The day a right was acquired* is one calendar day (the day the right arose under the rules then
  applied), counted here in days from 1 January 1998 (day 0): 31 July 1998 is day 211 (181 days of
  January to June, then 30 more), 31 December 2007 is day 3651 (ten years, two leap years: 3652
  days). The count is done once here; the grid is not needed.
* *The increases are alternatives, not cumulative.* Each paragraph says the statutory amount "se
  povećava za" its percentage; an amount raised by 15 % (or by 10 % and then 5 %) is raised by
  neither 10 % nor 5 %. The conduct is the percentage by which the insurer raises the amount.
* *St. 1 is the frame of both:* both paragraphs concern beneficiaries whose rights were acquired
  under the regulations applied before the law (any date in 1998–2007 is such), encoded in both
  scopes alike. The rest of each paragraph (adjustment with the last coefficient, later adjustment
  under this law) is the same in both and does not separate them.
* *No exception or priority clause:* neither paragraph refers to the other or says "izuzetno";
  both are of the same act, so neither *posterior* nor *superior* applies.
-/

namespace BihLaw.Findings.Bih0192CrossCheck

open BihLaw

/-- A beneficiary whose pension the insurer determines under čl. 140. -/
structure Beneficiary where
  /-- a "korisnik prava iz penzijskog i invalidskog osiguranja" with a pension, the right acquired
  under the regulations applied before this law (čl. 140 st. 1; čl. 2 tač. h) -/
  priorLawPensioner : Bool
  /-- the day the right was acquired, in days from 1 January 1998 (day 0) -/
  acquiredDay : Nat
  deriving Repr, DecidableEq

/-- What the insurer does: the percentage by which it raises the statutory amount of the pension. -/
structure Increase where
  percent : Nat
  deriving Repr, DecidableEq

/-- 31 July 1998, in days from 1 January 1998. -/
def jul31_1998 : Nat := 211

/-- 31 December 2007, in days from 1 January 1998. -/
def dec31_2007 : Nat := 3651

def zpio (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- čl. 140 st. 2 (with st. 1): "Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su
prava ostvarili do 31.07.1998. godine, zakonski iznos penzije se povećava za 10%". Conditions: a
beneficiary under the earlier regulations, the right acquired on or before 31 July 1998. Duty: the
increase is 10 %. -/
def tenPercent : Norm Beneficiary Increase :=
  { source := zpio "čl. 140 st. 2"
    scope := fun b => b.priorLawPensioner = true ∧ b.acquiredDay ≤ jul31_1998
    deontic := .duty fun _ c => c.percent = 10 }

/-- čl. 140 st. 3 (with st. 1): "… koji su prava ostvarili od 31.07.1998. godine do 31.12.2007.
godine, zakonski iznos penzije se povećava za 5%". Conditions: a beneficiary under the earlier
regulations, the right acquired from 31 July 1998 to 31 December 2007, both days included. Duty: the
increase is 5 %. -/
def fivePercent : Norm Beneficiary Increase :=
  { source := zpio "čl. 140 st. 3"
    scope := fun b => b.priorLawPensioner = true ∧ jul31_1998 ≤ b.acquiredDay ∧
      b.acquiredDay ≤ dec31_2007
    deontic := .duty fun _ c => c.percent = 5 }

/-- The witness: a pensioner whose right was acquired on 31 July 1998. -/
def witness : Beneficiary := ⟨true, jul31_1998⟩

theorem collide : Collide tenPercent fivePercent witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl _⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl _, by decide⟩,
    fun c ⟨h10, h5⟩ => by simp only at h10 h5; rw [h10] at h5; cases h5⟩

/-- The bands cross: a right of 1 January 1998 is only in st. 2, one of 1 January 1999 only in
st. 3, so neither paragraph is the more special; one act, no priority clause: not settled. -/
theorem unsettled : ¬ Settled tenPercent fivePercent ∧ ¬ Settled fivePercent tenPercent :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, 0⟩) ⟨rfl, by decide⟩ fun ⟨_, h, _⟩ => by
      simp [jul31_1998] at h)
    (not_moreSpecific_of (t := ⟨true, 365⟩) ⟨rfl, by decide, by decide⟩ fun ⟨_, h⟩ => by
      simp [jul31_1998] at h)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A pension right acquired on 31 July 1998 under the earlier regulations: st. 2 ("do 31.07.1998.")
and st. 3 ("od 31.07.1998.") both govern it, and the insurer cannot raise the statutory amount by
10 % and by 5 % at once. -/
theorem conflict : GenuineConflict tenPercent fivePercent :=
  ⟨witness, collide, unsettled⟩

/-- Exactly where they collide: rights acquired on 31 July 1998. -/
theorem collide_iff (b : Beneficiary) :
    Collide tenPercent fivePercent b ↔ b.priorLawPensioner = true ∧ b.acquiredDay = jul31_1998 := by
  constructor
  · intro ⟨⟨⟨hp, h1⟩, _⟩, ⟨⟨_, h2, _⟩, _⟩, _⟩
    exact ⟨hp, Nat.le_antisymm h1 h2⟩
  · intro ⟨hp, hd⟩
    refine ⟨Norm.applies_of_no_exceptions rfl ⟨hp, Nat.le_of_eq hd⟩,
      Norm.applies_of_no_exceptions rfl ⟨hp, Nat.le_of_eq hd.symm, ?_⟩,
      fun c ⟨h10, h5⟩ => by simp only at h10 h5; rw [h10] at h5; cases h5⟩
    rw [hd]; decide

/-- Control: read "do 31.07.1998." as excluding the day, the bands would not meet. -/
theorem no_overlap_if_exclusive (b : Beneficiary) :
    ¬ (b.acquiredDay < jul31_1998 ∧ jul31_1998 ≤ b.acquiredDay) :=
  fun ⟨h1, h2⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h1 h2)

end BihLaw.Findings.Bih0192CrossCheck
