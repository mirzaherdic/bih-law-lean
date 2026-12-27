import BihLaw.Defects

/-!
# BIH-3712: refund of the costs the court advanced, after the end of the liquidation and before the creditors are paid (RS Zakon o likvidacionom postupku čl. 26 st. 5)

Formalized in MH-2461. Liquidation law ("L"): Službeni glasnik Republike Srpske 82/19 (not amended). Bankruptcy law ("ZS"): 16/16.

* L čl. 26 st. 4: 'predujam za pokriće troškova likvidacionih postupaka iz člana 8. t. 3) i 4) i člana 9. t. 1) i 3) ovog zakona, obezbjeđuje se iz sredstava suda.'
* L čl. 26 st. 5: 'Nakon okončanja likvidacionih postupaka iz člana 8. t. 3) i 4) i člana 9. t. 1) i 3) ovog zakona, a prije namirenja povjerilaca, sud obavezno vrši povrat predujma iz
  stava 4. ovog člana u korist računa javnih prihoda.'
* L čl. 43: 'Iz likvidacione mase likvidacioni upravnik prvo izmiruje troškove likvidacionog postupka.' Čl. 44 st. 1: 'Nakon izmirenja troškova likvidacionog postupka, likvidacioni
  upravnik izmiruje potraživanja povjerilaca.'
* L čl. 47: after the distribution the liquidator files the report 'sa dokazima o izvršenom namirenju povjerilaca'. Čl. 48 st. 1: 'Nakon što izvrši potpunu diobu imovine, likvidacioni
  sudija rješenjem zaključuje likvidacioni postupak'.
* L čl. 42 st. 1: if the conditions for bankruptcy are met, the liquidation is stopped ('da se obustavi likvidacioni postupak') and bankruptcy opened.

**What 'okončanje' means.** The end of the whole procedure, not of a part of it. The law names the parts when it means them ('po okončanom postupku diobe', čl. 47; 'nakon okončane diobe',
čl. 15 st. 3), uses the word for the final end of lawsuits (čl. 44 st. 4) and of old liquidations (čl. 60), and the bankruptcy law, which applies in addition (čl. 4), has
'okončanja stečajnog postupka' for what is entered in the register at the end (ZS čl. 103 tač. 3) and before which the accounts are audited (ZS čl. 151 st. 5). A liquidation that runs its
course ends by the ruling of čl. 48.

Modelling choices.
* **Claims** are those paid in the distribution. A disputed claim for which money is only set aside (čl. 44 st. 3) is not counted.
* **A liquidation stopped for bankruptcy** (čl. 42) ends with the creditors unpaid; there the duty can be met (`met_if_turned_into_bankruptcy`). The defect is in the ordinary course.
* **Readings not taken**: 'okončanje' as the end of the sale of the property (`met_if_end_of_sale`), and 'prije namirenja' as an order of rank, not of time, which would only repeat čl. 43
  (`met_if_rank_only`). Both give the paragraph a use, but each changes one of its two words of time.
-/

namespace BihLaw.Findings.Bih3712

open BihLaw

/-- The grounds of čl. 8 st. 1 and čl. 9 st. 1. -/
inductive Ground where
  /-- čl. 8 st. 1 tač. 1, 2: conditions for the activity not met -/
  | conditionsNotMet
  /-- čl. 8 st. 1 tač. 3 -/
  | permanentBan
  /-- čl. 8 st. 1 tač. 4 -/
  | penaltyOfTermination
  /-- čl. 9 st. 1 tač. 1 -/
  | timeExpired
  /-- čl. 9 st. 1 tač. 2 -/
  | formNotAligned
  /-- čl. 9 st. 1 tač. 3 -/
  | nullEntry
  deriving Repr, DecidableEq

/-- The four grounds čl. 26 st. 4 and 5 name. -/
def Ground.advancedByCourt : Ground → Bool
  | .permanentBan | .penaltyOfTermination | .timeExpired | .nullEntry => true
  | .conditionsNotMet | .formNotAligned => false

/-- How the liquidation ends. -/
inductive Ending where
  /-- by the ruling of čl. 48 after the full distribution -/
  | distribution
  /-- stopped, with bankruptcy opened (čl. 42) -/
  | bankruptcy
  deriving Repr, DecidableEq

/-- A liquidation. Amounts in KM. -/
structure Liquidation where
  ground : Ground
  /-- advance paid from the court's funds -/
  advance : Nat
  /-- claims to be paid in the distribution -/
  claims : Nat
  ending : Ending
  deriving Repr

/-- The days on which the steps are taken. -/
structure Course where
  /-- the property has been sold -/
  sold : Nat
  /-- money for the refund is set aside as a cost (čl. 43) -/
  setAside : Nat
  /-- the first and the last creditor is paid -/
  firstPaid : Nat
  lastPaid : Nat
  /-- the procedure ends -/
  ended : Nat
  /-- the court refunds the advance -/
  refunded : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o likvidacionom postupku",
    gazette := "Službeni glasnik Republike Srpske 82/19", article }

/-- What the law makes possible: creditors are paid after the sale and the costs (čl. 43, 44 st. 1), and a liquidation that runs its course ends only after the full distribution, so after the last
creditor is paid (čl. 47, 48 st. 1). One stopped for bankruptcy ends before they are. -/
def lawful (s : Liquidation) (c : Course) : Prop :=
  c.sold ≤ c.setAside ∧ c.setAside ≤ c.firstPaid ∧ c.firstPaid ≤ c.lastPaid ∧ (s.ending = .distribution → 0 < s.claims → c.lastPaid ≤ c.ended)

/-- L čl. 26 st. 5 (quoted above). Conditions: one of the four grounds, and an advance from the court's funds (st. 4). The refund comes after the end of the procedure and, where there are claims,
before the first creditor is paid. -/
def refund : Norm Liquidation Course :=
  { source := src "čl. 26 st. 5"
    scope := fun s => s.ground.advancedByCourt = true ∧ 0 < s.advance
    deontic := .duty fun s c => lawful s c ∧ c.ended ≤ c.refunded ∧ (0 < s.claims → c.refunded < c.firstPaid) }

/-- Where the duty governs, it cannot be met exactly when the liquidation ends by distribution and there is a creditor to pay. -/
theorem impossible_iff (s : Liquidation) (h : refund.scope s) :
    ImpossibleDutyAt refund s ↔ s.ending = .distribution ∧ 0 < s.claims := by
  constructor
  · intro hi
    refine ⟨?_, ?_⟩
    · cases he : s.ending with
      | distribution => rfl
      | bankruptcy =>
        refine absurd ?_ (hi.2 ⟨0, 0, 1, 1, 0, 0⟩)
        exact ⟨⟨by simp, by simp, by simp, by simp [he]⟩, by simp, by simp⟩
    · refine Nat.pos_of_ne_zero fun h0 => hi.2 ⟨0, 0, 0, 0, 0, 0⟩ ?_
      exact ⟨⟨by simp, by simp, by simp, by simp⟩, by simp, by simp [h0]⟩
  · intro ⟨he, hp⟩
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun c hc => ?_⟩
    obtain ⟨⟨_, _, h1, h2⟩, h3, h4⟩ := hc
    have h2 := h2 he hp
    have h4 := h4 hp
    omega

/-- A court banned a company from its activity for good and advanced 3.000 KM; one creditor has a claim of 10.000 KM and is paid in the distribution. -/
def witness : Liquidation := { ground := .permanentBan, advance := 3000, claims := 10000, ending := .distribution }

/-- The liquidation of the witness ends by the ruling of čl. 48, after the creditor is paid. No day is after that end and before that payment. -/
theorem defect : ImpossibleDuty refund :=
  ⟨witness, (impossible_iff _ ⟨rfl, by simp [witness]⟩).2 ⟨rfl, by simp [witness]⟩⟩

/-! ## Controls and other readings -/

/-- A liquidation stopped for bankruptcy ends before the creditors are paid: there the duty can be met. -/
theorem met_if_turned_into_bankruptcy (s : Liquidation) (h : s.ending = .bankruptcy) : ¬ ImpossibleDutyAt refund s := by
  intro hi
  have := ((impossible_iff s hi.1.1).1 hi).1
  rw [h] at this
  cases this

/-- 'Okončanje' as the end of the sale of the property: the refund falls between the sale and the payment. -/
def refundAfterSale : Norm Liquidation Course :=
  { refund with deontic := .duty fun s c => lawful s c ∧ c.sold ≤ c.refunded ∧ (0 < s.claims → c.refunded < c.firstPaid) }

theorem met_if_end_of_sale : ¬ ImpossibleDuty refundAfterSale :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨⟨0, 0, 1, 1, 1, 0⟩, by simp [lawful], by simp, by simp⟩

/-- 'Prije namirenja' as rank: the money is set aside before the creditors are paid and refunded after the end. -/
def refundByRank : Norm Liquidation Course :=
  { refund with deontic := .duty fun s c => lawful s c ∧ c.ended ≤ c.refunded ∧ c.setAside ≤ c.firstPaid }

theorem met_if_rank_only : ¬ ImpossibleDuty refundByRank :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨⟨0, 0, 1, 1, 1, 1⟩, by simp [lawful], by simp, by simp⟩

/-- The repaired rule: the advance is refunded as a cost, before the creditors are paid (čl. 43, 44 st. 1), with no word on the end of the procedure. -/
def refundAsCost : Norm Liquidation Course :=
  { refund with deontic := .duty fun s c => lawful s c ∧ (0 < s.claims → c.refunded < c.firstPaid) }

theorem repaired : ¬ ImpossibleDuty refundAsCost :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨⟨0, 0, 1, 1, 1, 0⟩, by simp [lawful], by simp⟩

end BihLaw.Findings.Bih3712
