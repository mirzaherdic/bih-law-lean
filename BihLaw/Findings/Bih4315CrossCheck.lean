import BihLaw.Defeasible

/-!
# BIH-4315, cross-check (MH-3959)

Second formalization, written without reading `BihLaw.Findings.Bih4315` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/`.

KZ = Zakon o zaštiti obitelji s djecom (Županija Posavska, 9/26); FZ = the federal law on support to families with children (52/22, 58/24).

* KZ čl. 35 st. 1: "Nezaposlena majka ima pravo na porodiljnu naknadu u trajanju 12 mjeseci, a pravo se ostvaruje od mjeseca podnošenja
  zahtjeva." St. 2: claim within 60 days of the birth. St. 3: a later claim counts from the first day of its month to the end of the first year.
* FZ čl. 20 st. 1: "pravo na novčanu pomoć će se priznati od dana rođenja djeteta"; st. 2: claim within 60 days; st. 3: a later claim counts from the
  first day of its month; st. 4: "traje dok postoje uslovi …, a najduže 12 mjeseci od dana rođenja djeteta"; st. 5: paid for the month in
  which it ends.

**Time** is counted in calendar months from the month of birth (month 0), since both laws pay by the month. That favours agreement: with the birthday in
month 12 and FZ st. 5, the federal benefit may fill the whole of month 12. So a claim in month 1 collides only at the start, one in month 2 at both ends.

**"Ostvaruje se od mjeseca podnošenja zahtjeva"** is read as the first month of the benefit: the same verb gives the right itself in KZ čl. 32 st. 1, and st. 1 joins
it to the twelve months. If it meant only that payment starts then, with the months since the birth paid later, nothing would collide at the
start (`start_met_if_only_payment`); the words do not say so.

One benefit, not two (the same 55 %, person, centre and budget; FZ čl. 45): an inference, as in BIH-4313. No clause of either law gives way.
-/

namespace BihLaw.Findings.Bih4315CrossCheck

open BihLaw

/-- The claim of an unemployed mother who meets the conditions of both laws (KZ čl. 32, 33; FZ čl. 9, 17, 18). -/
structure Claim where
  qualifiesCanton : Bool
  qualifiesFederal : Bool
  /-- days from the birth to the claim -/
  claimDay : Nat
  /-- calendar month of the claim, the month of birth being 0 -/
  claimMonth : Nat
  /-- no ground of ending (KZ čl. 36, FZ čl. 21) arises in the time considered -/
  conditionsLast : Bool

/-- The benefit as decided: its first calendar month and the number of months. -/
structure Benefit where
  first : Nat
  months : Nat

def canton (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Posavske 9/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article }

/-- KZ čl. 35 st. 1 and 2: claimed in time, twelve months from the month of the claim. -/
def cantonal : Norm Claim Benefit :=
  { source := canton "čl. 35 st. 1",
    enacted := 20260723,
    scope := fun c => c.qualifiesCanton = true ∧ c.claimDay ≤ 60 ∧ c.conditionsLast = true,
    deontic := .duty fun c b => b.first = c.claimMonth ∧ b.months = 12 }

/-- FZ čl. 20 st. 1, 2 and 4: claimed in time, from the day of birth (month 0) and not past the month in which twelve months from the birth end
(month 12). -/
def fromBirth : Norm Claim Benefit :=
  { source := federal "čl. 20 st. 1, 4",
    enacted := 20220709,
    scope := fun c => c.qualifiesFederal = true ∧ c.claimDay ≤ 60 ∧ c.conditionsLast = true,
    deontic := .duty fun _ b => b.first = 0 ∧ b.first + b.months ≤ 13 }

/-- A child born on 15 August 2026, the claim filed on 10 September 2026 (day 26, month 1). -/
def witness : Claim := ⟨true, true, 26, 1, true⟩

/-- Every claim in time but in a later month collides, whatever the centre decides. -/
theorem collide_of_later_month (c : Claim) (hk : c.qualifiesCanton = true) (hf : c.qualifiesFederal = true) (hd : c.claimDay ≤ 60)
    (hl : c.conditionsLast = true) (hm : 0 < c.claimMonth) : Collide cantonal fromBirth c := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hk, hd, hl⟩, Norm.applies_of_no_exceptions rfl ⟨hf, hd, hl⟩, ?_⟩
  intro b ⟨⟨h1, _⟩, h2, _⟩
  omega

/-- The cantonal law starts the benefit in September, the federal law on 15 August; two legal orders, no clause. -/
theorem conflict : GenuineConflict cantonal fromBirth :=
  ⟨witness, collide_of_later_month witness rfl rfl (by decide) rfl (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- A claim in the month of birth: both laws are honoured. -/
theorem no_collision_in_month_of_birth (c : Claim) (h : c.claimMonth = 0) : ¬ Collide cantonal fromBirth c := by
  intro ⟨_, _, hc⟩
  exact hc ⟨0, 12⟩ ⟨⟨h.symm, rfl⟩, rfl, by decide⟩

/-- The ends collide as well for a claim in month 2 or later: twelve months from there pass the federal maximum. -/
theorem ends_collide_from_second_month (m : Nat) (h : 2 ≤ m) : ¬ (m + 12 ≤ 13) := by omega

/-- If KZ fixed only the month in which payment starts, a benefit of twelve months from the birth would honour both. -/
theorem start_met_if_only_payment :
    ∃ b : Benefit, b.months = 12 ∧ b.first = 0 ∧ b.first + b.months ≤ 13 := ⟨⟨0, 12⟩, rfl, rfl, by decide⟩

end BihLaw.Findings.Bih4315CrossCheck
