import BihLaw.Defeasible

/-!
# BIH-3692: Brčko District Zakon o stečaju: pre-bankruptcy stopped because its reason is gone, and bankruptcy opened with the same decision (čl. 42 st. 1 tač. a, st. 3, čl. 103 st. 4) without a reason for it (čl. 6 st. 1, 102 st. 6)

* Čl. 42 st. 1 tač. a: the court stops the pre-bankruptcy procedure 'ako utvrdi da više ne postoji razlog za otvaranje predstečajnog postupka'. That reason is threatened insolvency (čl. 5).
* Čl. 42 st. 3: 'U slučajevima iz stava 1 ovog člana, sud će po službenoj dužnosti postupiti u skladu s članom 103 stavom 4 ovog zakona.'
* Čl. 103 st. 4: 'Ako je otvoren predstečajni postupak koji je završen bez uspjeha, rješenje o otvaranju stečajnog postupka bez provođenja prethodnog postupka sud donosi istovremeno s
  rješenjem o obustavi predstečajnog postupka, osim ako se predstečajni postupak obustavlja zato što je dužnik ispunio sve obaveze prema povjeriocima.'
* Čl. 6 st. 1: 'Stečajni postupak može se otvoriti ako sud utvrdi postojanje stečajnog razloga.' Čl. 102 st. 6 opens it 'ako postoji stečajni razlog'.

Formalized in MH-2446. **The texts leave the reading open, and it decides the finding.** `conflict` rests on two choices: a stop under tač. a is an end 'bez uspjeha' (an open term), and čl. 6 is a
rule for debtors without a reason. The other readings are proved below: nothing collides if such a stop is no failure (`no_collision_if_no_failure`) or if čl. 103 st. 4 leaves out only the
preliminary procedure and still needs a reason (`no_collision_if_reason_needed`); čl. 103 st. 4 prevails if čl. 6 is a general limit on every opening (`settled_if_general_limit`).
-/

namespace BihLaw.Findings.Bih3692

open BihLaw

/-- An article of the Zakon o stečaju. -/
def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju", gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- Why the pre-bankruptcy procedure was stopped (čl. 42 st. 1). -/
inductive Ground where
  /-- tač. a: its reason no longer exists -/
  | reasonGone
  /-- any other point -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- the pre-bankruptcy procedure that is being stopped, if there was one -/
  stopped : Option Ground
  /-- one of the reasons of čl. 6 st. 2 exists: insolvency, threatened insolvency, a plan not followed or obtained by fraud -/
  reason : Bool
  /-- the debtor has met all obligations to the creditors -/
  allPaid : Bool
  deriving Repr

inductive Ruling where
  | opens
  | doesNotOpen
  deriving DecidableEq, Repr

/-- 'završen bez uspjeha', asked of the ground on which the procedure was stopped. -/
def withoutSuccess : OpenTerm Ground :=
  { term := "završen bez uspjeha"
    source := law "čl. 103 st. 4"
    decidedBy := "the bankruptcy court, under review on appeal"
    why := "the law does not say when a pre-bankruptcy procedure ends without success; čl. 42 st. 3 sends every stop there, also one because the reason is gone" }

/-- 'osim ako se predstečajni postupak obustavlja zato što je dužnik ispunio sve obaveze prema povjeriocima' (čl. 103 st. 4). -/
def paidUp : Exception Case := { source := law "čl. 103 st. 4", holds := fun s => s.allPaid = true }

/-- Čl. 42 st. 3 with čl. 103 st. 4 (quoted above): the pre-bankruptcy procedure is stopped and ended without success; the court opens bankruptcy with the same decision. -/
def opensAtOnce : Norm Case Ruling :=
  { source := law "čl. 42 st. 1, st. 3, čl. 103 st. 4"
    scope := fun s => ∃ g, s.stopped = some g ∧ withoutSuccess.Holds g
    exceptions := [paidUp]
    deontic := .duty fun _ c => c = .opens }

/-- Čl. 6 st. 1 with čl. 102 st. 6 (quoted above): without a reason for bankruptcy the court may not open it. 'Može … ako' is read as 'only if': st. 2 lists the reasons. -/
def noReasonNoOpening : Norm Case Ruling :=
  { source := law "čl. 6 st. 1, čl. 102 st. 6"
    scope := fun s => s.reason = false
    deontic := .duty fun _ c => c ≠ .opens }

/-- A company in pre-bankruptcy for threatened insolvency receives a large payment: it pays its due debts in time and will do so for the next 12 months. Some claims are not yet due, so not all are
paid. -/
def recovered : Case := ⟨some .reasonGone, false, false⟩

/-- **The conflict**, if a stop because the reason is gone is an end 'bez uspjeha'. The recovered company falls under both: its procedure is stopped and not everything is paid, so the court must open
bankruptcy; it has no reason for bankruptcy, so the court may not. The conditions cross: čl. 103 st. 4 also covers a debtor whose threatened insolvency has become actual (its reason under čl. 5 gone
too), čl. 6 a debtor that was never in pre-bankruptcy. -/
theorem conflict (h : Determined [withoutSuccess] .reasonGone) : GenuineConflict opensAtOnce noReasonNoOpening := by
  have hw : withoutSuccess.Holds .reasonGone := h _ (List.mem_singleton.2 rfl)
  refine ⟨recovered, ⟨⟨⟨_, rfl, hw⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, ?_⟩
  · intro e he hs
    cases List.mem_singleton.1 he
    exact Bool.noConfusion hs
  · intro c hc
    exact hc.2 hc.1
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨some .reasonGone, true, false⟩) ⟨_, rfl, hw⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨none, false, false⟩) rfl (fun ⟨_, h, _⟩ => Option.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Where all obligations are met, čl. 103 st. 4 gives way itself. -/
theorem no_collision_if_all_paid (s : Case) (h : s.allPaid = true) : ¬ Collide opensAtOnce noReasonNoOpening s :=
  not_collide_of_defeated_left ⟨paidUp, List.mem_singleton.2 rfl, h⟩

/-! ## The other readings -/

/-- If a stop because the reason is gone is no failure, čl. 103 st. 4 does not reach it. -/
theorem no_collision_if_no_failure (h : ¬ withoutSuccess.Holds .reasonGone) (s : Case) (hs : s.stopped = some .reasonGone) :
    ¬ Collide opensAtOnce noReasonNoOpening s := by
  intro ⟨⟨⟨g, hg, hw⟩, _⟩, _⟩
  rw [hs] at hg
  cases hg
  exact h hw

/-- Čl. 103 st. 4 leaving out only the 'prethodni postupak': the reason for bankruptcy is still needed. St. 1 of the same article writes 'bez istraživanja razloga' where it means more. -/
def opensIfReason : Norm Case Ruling :=
  { opensAtOnce with scope := fun s => opensAtOnce.scope s ∧ s.reason = true }

theorem no_collision_if_reason_needed (s : Case) : ¬ Collide opensIfReason noReasonNoOpening s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.reason = true := ha.1.2
  have h2 : s.reason = false := hb.1
  rw [h1] at h2
  exact Bool.noConfusion h2

/-- Čl. 6 as a limit on every opening of bankruptcy: open only with a reason. -/
def openingNeedsReason : Norm Case Ruling :=
  { source := law "čl. 6 st. 1, čl. 102 st. 6"
    scope := fun _ => True
    deontic := .duty fun s c => c = .opens → s.reason = true }

/-- Then čl. 103 st. 4 is the special rule and prevails. -/
theorem settled_if_general_limit : Settled opensAtOnce openingNeedsReason :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨none, false, false⟩, trivial, fun ⟨_, h, _⟩ => Option.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3692
