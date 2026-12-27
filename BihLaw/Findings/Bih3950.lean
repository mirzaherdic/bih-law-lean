import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3950 (rejected): no revision against a judgment that dissolved the marriage (RS Zakon o parničnom postupku čl. 433m st. 1) vs revision always allowed in family disputes (st. 2)

Decided in MH-2640. Act: Zakon o parničnom postupku (Službeni glasnik Republike Srpske 58/03 to 29/26; the corpus's consolidation, not an official one;
quoted here in Latin letters). Čl. 433m is of 27/24 čl. 17.

* St. 1: 'Protiv pravosnažne presude kojom je brak stranaka razveden ili poništen, revizija nije dozvoljena.'
* St. 2: 'U porodičnim sporovima revizija je uvijek dozvoljena.'

**St. 1 speaks to the decision on the marriage, st. 2 to the decision on the child.** Grounds:
* the heading of the chapter keeps two kinds of dispute apart: 'porodični sporovi' (parental care, contact with the child, paternity and maternity, maintenance of minors)
  and 'bračni sporovi'. Čl. 433z and 433k name both side by side. Čl. 433m has one paragraph for each;
* Porodični zakon (17/23, 27/24, 59/24, 20/25, 61/25) has every judgment that ends a marriage decide on the children too (čl. 72 st. 1, 53 st. 3 and 4), and its čl. 76 cuts it into parts: on a revision the final judgment
  may not be changed 'u dijelu o prestanku braka'. That supposes a revision which reaches the other parts;
* its čl. 107 st. 4 and 299a always allow a revision in disputes on parental care, contact and the maintenance of minors, without an exception for a decision given together with the divorce.
  Whether a child's case can go to the Supreme Court would otherwise hang on whether the parents' marriage ended in the same judgment,
  and in a divorce it always does.

This is an inference, no clause: st. 1 says 'presude', not 'dijela presude'. The whole-judgment reading is kept as `conflict_if_whole_judgment`. If a decision on the child given within
a matrimonial dispute were no 'porodični spor' at all, st. 2 would not reach it, and nothing would collide either.
-/

namespace BihLaw.Findings.Bih3950

open BihLaw

/-- The part of the final judgment the revision attacks. A revision against several parts is one case for each. -/
inductive Part where
  | endOfMarriage
  /-- parental care, contact or maintenance of a minor child: a family dispute as the chapter's heading defines it -/
  | child
  /-- anything else, such as the costs -/
  | other
  deriving DecidableEq, Repr

structure Revision where
  /-- the final judgment dissolved or annulled the marriage of the parties -/
  endsMarriage : Bool
  part : Part
  deriving DecidableEq, Repr

inductive Treatment where
  | admitted
  /-- rejected as not allowed -/
  | rejected
  deriving DecidableEq, Repr

inductive Reading where
  | partOnMarriage
  | wholeJudgment
  deriving DecidableEq, Repr

def zpp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о парничном поступку",
    gazette := "Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26", article }

def Reading.reaches : Reading → Revision → Prop
  | .partOnMarriage, s => s.part = .endOfMarriage
  | .wholeJudgment, _ => True

/-- Čl. 433m st. 1 (quoted above). Conditions encoded: the final judgment ended the marriage; the revision attacks what the paragraph reaches. -/
def barred (r : Reading) : Norm Revision Treatment :=
  { source := zpp "čl. 433m st. 1"
    scope := fun s => s.endsMarriage = true ∧ r.reaches s
    deontic := .duty fun _ c => c = .rejected }

/-- Čl. 433m st. 2 (quoted above). Condition encoded: a family dispute as the heading defines it. -/
def alwaysAllowed : Norm Revision Treatment :=
  { source := zpp "čl. 433m st. 2"
    scope := fun s => s.part = .child
    deontic := .permission fun _ c => c = .admitted }

/-- No part of a judgment falls under both paragraphs. -/
theorem no_collision (s : Revision) : ¬ Collide (barred .partOnMarriage) alwaysAllowed s := by
  rintro ⟨⟨⟨_, h₁⟩, _⟩, ⟨h₂, _⟩, _⟩
  exact Part.noConfusion (Eq.trans (Eq.symm h₁) h₂)

theorem not_genuine : ¬ GenuineConflict (barred .partOnMarriage) alwaysAllowed :=
  fun ⟨s, hg⟩ => no_collision s hg.1

/-- Control, the reading not taken: if st. 1 barred a revision against any part of such a judgment, the part on the child would collide, and nothing
would decide (the conditions cross). -/
theorem conflict_if_whole_judgment : GenuineConflict (barred .wholeJudgment) alwaysAllowed :=
  ⟨⟨true, .child⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, Norm.applies_of_no_exceptions rfl rfl, .admitted, rfl, fun e => Treatment.noConfusion e⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, .endOfMarriage⟩) ⟨rfl, trivial⟩ (fun e => Part.noConfusion e))
      (not_moreSpecific_of (t := ⟨false, .child⟩) rfl (fun e => Bool.noConfusion e.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3950
