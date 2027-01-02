import BihLaw.Defeasible

/-!
# BIH-4457, cross-check (MH-3968)

Second formalization, written without reading `BihLaw.Findings.Bih4457` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3968 and the texts in `corpus/`.

**Canton, čl. 151.** St. 1: "Rješenje doneseno u prvom stupnju iz članka 148. ovog Zakona podliježe reviziji." Čl. 148: "O pravima
civilnih žrtava rata rješava u prvom stupnju centar za socijalni rad, a u općinama gdje centar nije utemeljen nadležna je općinska
služba socijalne skrbi". St. 5: "Revizija ne odlaže izvršenje rješenja."

**Federation, čl. 39.** St. 1: "Rješenje o priznavanju prava, za podnosioce koji su zahtjev za ostvarivanje prava podnijeli nakon
stupanja na snagu ovog zakona, podliježe reviziji." St. 3: the cantonal body reviews "po službenoj dužnosti". St. 7: "Revizija
odlaže izvršenje rješenja." In force 17. 8. 2023, applied from 1. 1. 2024 (čl. 58).

**One decision, one review.** In both laws the municipal body (the centre or the service) decides first, sends the file within eight
days after the time for appeal, and the cantonal body reviews. Read here as the same decision on the same rights, which the
canton regulates beside the Federation (federal čl. 3, 4, 11 st. 2, 56). No clause says so; `none_if_separate_rights` is the other reading.
-/

namespace BihLaw.Findings.Bih4457CrossCheck

open BihLaw

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26",
    article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- The law that gives the right decided on. -/
inductive Basis where
  | federalLaw
  | cantonalLaw
  deriving DecidableEq

/-- A first-instance decision on the rights of a civilian victim of war in the canton, seen on one day. -/
structure Situation where
  /-- made in first instance by the centre or the municipal service (canton čl. 148, federal čl. 38) -/
  firstInstance : Bool
  /-- "o priznavanju prava": it grants a right, so there is something to carry out -/
  grantsRight : Bool
  basis : Basis
  /-- day the request was filed, `YYYYMMDD` -/
  filed : Nat
  /-- the day looked at, `YYYYMMDD` -/
  today : Nat
  /-- the review ex officio has not ended -/
  underReview : Bool
  /-- nothing but the review stands in the way: the time for appeal has passed without an appeal -/
  otherwiseEnforceable : Bool

/-- The conduct: whether the decision is carried out (the benefit paid) while the review lasts. -/
abbrev CarriedOut := Bool

/-- The facts both articles ask for. -/
def Reviewed (s : Situation) : Prop :=
  s.firstInstance = true ∧ s.underReview = true ∧ s.grantsRight = true ∧ s.otherwiseEnforceable = true

/-- Canton čl. 151 st. 1, 5: the review is no reason to hold back a decision that is otherwise enforceable. The act entered into
force on the eighth day after 28. 12. 2001 (čl. 203). -/
def notPostponed : Norm Situation CarriedOut :=
  { source := cantonSource "čl. 151 st. 1, 5", enacted := 20020105,
    scope := fun s => Reviewed s ∧ 20020105 ≤ s.today,
    deontic := .duty fun _ c => c = true }

/-- Federal čl. 39 st. 1, 3, 7: for a request filed after the law entered into force, the review holds the decision back. -/
def postponed : Norm Situation CarriedOut :=
  { source := federalSource "čl. 39 st. 1, 3, 7", enacted := 20230817,
    scope := fun s => Reviewed s ∧ 20230817 < s.filed ∧ 20240101 ≤ s.today,
    deontic := .duty fun _ c => c = false }

/-- A request of February 2024; the decision granting personal disability allowance became enforceable but for the review, which
is still open on 1. 9. 2024. -/
def witness : Situation := ⟨true, true, .federalLaw, 20240205, 20240901, true, true⟩

/-- The canton has the allowance paid during the review, the Federation forbids it until the review ends. Two legal orders, and
neither article gives way to the other (federal čl. 56 orders the cantons to align their rules, which is no rule of priority). -/
theorem conflict : GenuineConflict notPostponed postponed := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne ?_ (fun h => h) (fun h => h)⟩
  · simp [notPostponed, Reviewed, witness]
  · simp [postponed, Reviewed, witness]
  · intro c h
    have h1 : c = true := h.1
    have h2 : c = false := h.2
    rw [h1] at h2
    cases h2
  · simp [notPostponed, postponed, cantonSource, federalSource]

/-! ## Controls -/

/-- A request filed before the federal law entered into force: its čl. 39 does not reach the decision, and nothing collides. -/
theorem none_for_older_requests (s : Situation) (h : s.filed ≤ 20230817) : ¬ Collide notPostponed postponed s :=
  fun hc => Nat.not_lt.mpr h hc.2.1.1.2.1

/-- The other reading: each law speaks only of decisions on the rights it gives itself. Then no decision falls under both. -/
theorem none_if_separate_rights :
    ¬ GenuineConflict { notPostponed with scope := fun s => notPostponed.scope s ∧ s.basis = .cantonalLaw }
      { postponed with scope := fun s => postponed.scope s ∧ s.basis = .federalLaw } := by
  intro ⟨s, h⟩
  have h1 : s.basis = .cantonalLaw := h.1.1.1.2
  have h2 : s.basis = .federalLaw := h.1.2.1.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih4457CrossCheck
