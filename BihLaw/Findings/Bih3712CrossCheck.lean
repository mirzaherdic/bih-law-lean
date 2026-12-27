import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-3712, cross-check (MH-2543)

Second formalization, written without reading `BihLaw.Findings.Bih3712` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-2543 and `corpus/rs/zakon-o-likvidacionom-postupku/`.

**The texts** (Zakon o likvidacionom postupku, Službeni glasnik Republike Srpske 82/19):

* čl. 26 st. 5: "Nakon okončanja likvidacionih postupaka iz člana 8. t. 3) i 4) i člana 9. t. 1) i 3) ovog zakona, a
  prije namirenja povjerilaca, sud obavezno vrši povrat predujma iz stava 4. ovog člana u korist računa javnih
  prihoda."
* čl. 26 st. 4: "Izuzetno od stava 1. ovog člana predujam za pokriće troškova likvidacionih postupaka iz člana 8. t. 3)
  i 4) i člana 9. t. 1) i 3) ovog zakona, obezbjeđuje se iz sredstava suda."
* čl. 48 st. 1: "Nakon što izvrši potpunu diobu imovine, likvidacioni sudija rješenjem zaključuje likvidacioni postupak,
  a likvidacionog upravnika razrješava dužnosti."
* čl. 44 st. 1: "Nakon izmirenja troškova likvidacionog postupka, likvidacioni upravnik izmiruje potraživanja
  povjerilaca." Čl. 2 st. 1: the procedure secures "potpuno namirenje svih povjerilaca"; čl. 47: after the distribution
  the trustee delivers "dokaz[e] o izvršenom namirenju povjerilaca".
* čl. 42 st. 1: if the conditions for bankruptcy are met, the trustee moves "da se obustavi likvidacioni postupak i otvori
  stečajni postupak"; čl. 60: procedures begun before this law end under the earlier one.

**Meaning.** The refund has two limits in time: after the end of the procedure and before the creditors are paid. A
liquidation carried through ends with the decision of čl. 48 st. 1, after the full distribution, and paying the creditors
is part of that distribution (čl. 2 st. 1, 44 st. 1, 45 st. 1, 47). So the first limit comes after the second.

**Limits.** The duty can be met where there is no creditor to pay, and where the liquidation ends without a
distribution because bankruptcy is opened (`impossible_iff`). A creditor whose claim is in litigation may be paid later, from the
funds secured for it (čl. 44 st. 3; čl. 4 with Zakon o stečaju čl. 185 st. 8), so only creditors with undisputed claims are counted.
A later distribution of assets found after the conclusion (čl. 4 with Zakon o stečaju čl. 187) is not their payment: they
were paid in full before it.

**Reading not taken** (`possible_after_realisation`): 'okončanje' as the end of the realisation of the assets, before the
distribution. It would make the duty one that can be met, and fits čl. 43 (costs first), but st. 5 says 'okončanja likvidacionih
postupaka', the whole procedures, as čl. 60 does ('postupci … okončaće se'), and the act names a stage where it means one
('nakon okončane diobe', čl. 15 st. 3; 'po okončanom postupku diobe', čl. 47).
-/

namespace BihLaw.Findings.Bih3712CrossCheck

open BihLaw

/-- Why the liquidation is run (čl. 7, 8 st. 1 and 9 st. 1, by item). -/
inductive Ground where
  | voluntary
  | art8item1 | art8item2 | art8item3 | art8item4
  | art9item1 | art9item2 | art9item3
  deriving DecidableEq

/-- How the procedure ends: by the decision of čl. 48 st. 1, or by discontinuance for bankruptcy (čl. 42 st. 1). -/
inductive Ending where
  | conclusion
  | discontinuance
  deriving DecidableEq

structure Liquidation where
  ground : Ground
  /-- begun after this law entered into force (čl. 60) -/
  underThisLaw : Bool
  /-- the advance was provided from the court's funds (čl. 26 st. 4) -/
  advancedByCourt : Bool
  /-- creditors with undisputed claims, to be paid in the liquidation -/
  creditors : Nat
  ending : Ending

/-- A course of the procedure: the moments, on one scale, of its steps and of the refund. -/
structure Course where
  refunded : Bool
  refundAt : Nat
  /-- the assets are realised -/
  realisedAt : Nat
  /-- the creditors with undisputed claims are paid -/
  paidAt : Nat
  /-- the procedure ends -/
  endedAt : Nat

/-- "likvidacionih postupaka iz člana 8. t. 3) i 4) i člana 9. t. 1) i 3)" -/
def Listed : Ground → Prop
  | .art8item3 | .art8item4 | .art9item1 | .art9item3 => True
  | _ => False

/-- čl. 48 st. 1 with čl. 2 st. 1, 44 st. 1 and 47: a conclusion comes after the full distribution, so not before the
creditors are paid. The other ending has no such condition. -/
def LawfulOrder (s : Liquidation) (c : Course) : Prop :=
  s.ending = .conclusion → 0 < s.creditors → c.paidAt ≤ c.endedAt

/-- The refund is made after the moment `from_` and, if there are creditors, before they are paid, in a course the act
allows. -/
def Refund (from_ : Course → Nat) (s : Liquidation) (c : Course) : Prop :=
  c.refunded = true ∧ from_ c < c.refundAt ∧ (0 < s.creditors → c.refundAt < c.paidAt) ∧ LawfulOrder s c

/-- The duty of st. 5, by the moment after which the refund is made. Conditions: one of the four listed procedures, run
under this law, with an advance "iz stava 4. ovog člana". -/
def rule (from_ : Course → Nat) : Norm Liquidation Course :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o likvidacionom postupku",
        gazette := "Službeni glasnik Republike Srpske 82/19", article := "čl. 26 st. 5" }
    scope := fun s => Listed s.ground ∧ s.underThisLaw = true ∧ s.advancedByCourt = true
    deontic := .duty (Refund from_) }

/-- čl. 26 st. 5 as written: "Nakon okončanja likvidacionih postupaka …, a prije namirenja povjerilaca". -/
def duty : Norm Liquidation Course := rule Course.endedAt

/-- In its scope the duty is impossible exactly where the procedure ends by conclusion and there is a creditor to pay. -/
theorem impossible_iff (s : Liquidation) (h : duty.scope s) :
    ImpossibleDutyAt duty s ↔ s.ending = .conclusion ∧ 0 < s.creditors := by
  constructor
  · intro hi
    apply Classical.byContradiction
    intro hn
    exact hi.2 ⟨true, 1, 0, 2, 0⟩
      ⟨rfl, Nat.zero_lt_one, fun _ => Nat.lt_succ_self 1, fun he hc => absurd ⟨he, hc⟩ hn⟩
  · intro ⟨he, hc⟩
    refine ⟨Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro c ⟨_, h1, h2, h3⟩
    exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (Nat.lt_trans h1 (h2 hc)) (h3 he hc))

/-- A company sentenced to the penalty of ceasing to exist (čl. 8 st. 1 tač. 4), the costs advanced by the court, one creditor
with an undisputed claim, the liquidation carried through to its conclusion. -/
def witness : Liquidation :=
  { ground := .art8item4, underThisLaw := true, advancedByCourt := true, creditors := 1, ending := .conclusion }

/-- The court must refund the advance after the conclusion and before the creditor is paid, but it concludes the procedure
only once the creditor is paid. The case falls under st. 5: a procedure under čl. 8 tač. 4 with an advance under st. 4. -/
theorem defect : ImpossibleDuty duty :=
  ⟨witness, (impossible_iff witness ⟨trivial, rfl, rfl⟩).2 ⟨rfl, Nat.zero_lt_one⟩⟩

/-- Control, reading not taken: the refund after the assets are realised and before the creditors are paid. -/
theorem possible_after_realisation : ¬ ImpossibleDuty (rule Course.realisedAt) :=
  not_impossibleDuty_of_meetable (compliant := Refund Course.realisedAt) rfl
    fun _ _ => ⟨⟨true, 1, 0, 2, 3⟩, rfl, Nat.zero_lt_one, fun _ => Nat.lt_succ_self 1,
      fun _ _ => Nat.le_succ 2⟩

end BihLaw.Findings.Bih3712CrossCheck
