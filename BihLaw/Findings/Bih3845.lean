import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3845: incomplete claim not sent back in time: deemed withdrawn (Brčko čl. 74 st. 3) vs rejected by a ruling (čl. 190 st. 1 tač. h)

Formalized in MH-90. Act: Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 28/18, 6/21; the
corpus's consolidation, not an official one). All the articles cited are of 28/18; its day of publication was not found, so `enacted` is left out
(within one act it decides nothing).

* Čl. 74 st. 1: an unintelligible or incomplete submission is returned with a time limit of at most eight days. St. 3: 'Smatra se da je podnesak
  povučen ako ne bude vraćen sudu u određenom roku, a ako bude vraćen bez ispravke, odnosno dopune, odbacuje se.'
* Čl. 190 st. 1 tač. h: 'Nakon prethodnog ispitivanja tužbe Osnovni sud donosi rješenje kojim se tužba odbacuje ako utvrdi: … da tužilac u roku koji
  je sud odredio nije otklonio nedostatke iz člana 189 ovog zakona.'
* Čl. 189: for a claim that is unintelligible or incomplete, or has defects of capacity, representation or authority, 'Osnovni sud, radi otklanjanja
  tih nedostataka preduzima potrebne radnje propisane članovima 44 i 74 ovog zakona'.

A claim is a submission (čl. 72 st. 1 names it first).

**Does čl. 189 make čl. 74 st. 3 the special rule?** Not by its words. It calls in the acts by which the court has the defects removed: the return,
the instruction, the time limit. What follows when they stay is no such act, and čl. 190 st. 1 tač. h says it for all 'nedostatke iz člana 189'. On
the reply to the claim the law names both consequences of čl. 74 st. 3 (čl. 196 st. 2), but it has no rule like tač. h for a reply. This is an
inference; the other reading is `no_conflict_if_reference_takes_consequence`.

**Is čl. 190 the special rule?** Its tač. h is on claims alone, but on every defect left in place; the first limb of čl. 74 st. 3 is on every
submission, but only on one not sent back. The conditions cross, also for the defects of čl. 74 alone (`conflict_same_defects`). Only if st. 3 is
taken as one rule with both limbs, and tač. h is cut down to the defects of čl. 74, is tač. h narrower (`settled_if_limbs_joined`).

**The proviso at the hearings.** Čl. 203 st. 2 and 221 st. 1 (which cites čl. 193 by mistake) have the court act under čl. 190 'ako odredbama ovog
zakona nije drugačije propisano'. They speak of the preparatory and the main hearing; čl. 190 st. 1 itself, on the preliminary examination, has no
such words. So the proviso is an exception for the hearings alone (`no_collision_at_hearing`).

**It matters.** A withdrawal undoes the interruption of limitation (Brčko Zakon o obligacionim odnosima čl. 389 st. 1); after a rejection a new
claim within three months keeps it (čl. 390 st. 1). A claimant who withdraws pays the costs under a rule of its own (čl. 124 st. 1).

The clause of čl. 1 ('ako posebnim zakonom nije drugačije propisano') is for special laws, not for the articles of this one.

Modelling choices.
* Conduct: what the court does with the submission. One submission is not both withdrawn and rejected: a withdrawn claim counts as never filed (čl.
  158 st. 10), so nothing is left to reject.
* Too few copies (čl. 74 st. 4) have their own rule and are outside the situations.
* Incomplete appeals, revisions, proposals to reopen and requests to exclude a judge have rules of their own (čl. 112, 326, 366, 382): an exception.
-/

namespace BihLaw.Findings.Bih3845

open BihLaw

inductive Kind where
  /-- a claim or a counterclaim -/
  | claim
  | reply
  /-- a submission whose incompleteness other articles deal with (čl. 112, 326, 366, 382) -/
  | ownScheme
  | other
  deriving DecidableEq, Repr

inductive Defect where
  | none
  /-- unintelligible or incomplete: čl. 74 st. 1, čl. 189 with čl. 152 -/
  | incomplete
  /-- capacity to be a party, legal representation, authority to sue: čl. 189 with čl. 44 -/
  | capacity
  deriving DecidableEq, Repr

/-- What the party did within the time limit. -/
inductive Response where
  | nothing
  /-- sent back without the correction -/
  | uncorrected
  | corrected
  deriving DecidableEq, Repr

structure Submission where
  kind : Kind
  defect : Defect
  /-- The court returned it, or called for the defect to be removed, with a time limit, which has passed. -/
  limitPassed : Bool
  response : Response
  /-- Decided only at the preparatory or the main hearing (čl. 203 st. 2, 221 st. 1), not on the preliminary examination (čl. 190). -/
  atHearing : Bool
  deriving DecidableEq, Repr

inductive Outcome where
  | withdrawn
  | rejected
  | proceeds
  deriving DecidableEq, Repr

def zpp (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 28/18, 6/21", article }

/-- Čl. 112, 326, 366, 382: these submissions, when incomplete, are rejected under their own articles. -/
def ownRules : Exception Submission := { source := zpp "čl. 112, 326, 366, 382", holds := fun s => s.kind = .ownScheme }

/-- Čl. 74 st. 3, first limb (quoted above). Conditions encoded: any submission; unintelligible or incomplete; returned with a time limit (st. 1), which
has passed; not sent back. Compliant: it counts as withdrawn. -/
def deemedWithdrawn : Norm Submission Outcome :=
  { source := zpp "čl. 74 st. 3"
    scope := fun s => s.defect = .incomplete ∧ s.limitPassed = true ∧ s.response = .nothing
    exceptions := [ownRules]
    deontic := .duty fun _ o => o = .withdrawn }

/-- Čl. 203 st. 2, 221 st. 1 (quoted above). Čl. 74 st. 3 provides otherwise for a claim not sent back. -/
def hearingProviso : Exception Submission :=
  { source := zpp "čl. 203 st. 2, 221 st. 1", holds := fun s => s.atHearing = true ∧ s.defect = .incomplete ∧ s.response = .nothing }

/-- Čl. 190 st. 1 tač. h with čl. 189 (quoted above), for the defects in `defects`. Conditions encoded: a claim; a defect of čl. 189; the court's time limit has passed;
the defect was not removed. Compliant: a ruling rejects the claim. -/
def rejectedFor (defects : Defect → Prop) : Norm Submission Outcome :=
  { source := zpp "čl. 190 st. 1 tač. h"
    scope := fun s => s.kind = .claim ∧ defects s.defect ∧ s.limitPassed = true ∧ s.response ≠ .corrected
    exceptions := [hearingProviso]
    deontic := .duty fun _ o => o = .rejected }

/-- Tač. h as written: every defect of čl. 189. -/
def rejected : Norm Submission Outcome := rejectedFor (· ≠ .none)

/-- A claim without the facts it rests on, returned with eight days, never sent back; decided on the preliminary examination. -/
def neverSentBack : Submission := ⟨.claim, .incomplete, true, .nothing, false⟩

theorem genuine {defects : Defect → Prop} (h : defects .incomplete) : GenuineConflict deemedWithdrawn (rejectedFor defects) := by
  refine ⟨neverSentBack, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, h, rfl, fun e => Response.noConfusion e⟩, ?_⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.reply, .incomplete, true, .nothing, false⟩) ⟨rfl, rfl, rfl⟩ (fun e => Kind.noConfusion e.1))
      (not_moreSpecific_of (t := ⟨.claim, .incomplete, true, .uncorrected, false⟩) ⟨rfl, h, rfl, fun e => Response.noConfusion e⟩
        (fun e => Response.noConfusion e.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [deemedWithdrawn, ownRules, neverSentBack]
  · simp [rejectedFor, hearingProviso, neverSentBack]
  · intro o ⟨h₁, h₂⟩
    exact Outcome.noConfusion (h₁.symm.trans h₂)

/-- Witness: `neverSentBack`. Čl. 74 st. 3 has the claim count as withdrawn; the defect was not removed in time, so čl. 190 st. 1 tač. h has the court reject it by a
ruling. -/
theorem conflict : GenuineConflict deemedWithdrawn rejected := genuine (fun e => Defect.noConfusion e)

/-- The same with tač. h cut down to the defects čl. 74 is about. -/
theorem conflict_same_defects : GenuineConflict deemedWithdrawn (rejectedFor (· = .incomplete)) := genuine rfl

/-- Control: for a claim sent back uncorrected only the second limb of čl. 74 st. 3 speaks, and it rejects too. -/
theorem no_collision_if_sent_back (s : Submission) (h : s.response = .uncorrected) : ¬ Collide deemedWithdrawn rejected s := by
  rintro ⟨⟨⟨_, _, hr⟩, _⟩, _, _⟩
  rw [h] at hr
  cases hr

/-- Control: at the hearings čl. 74 st. 3 goes first, so nothing collides. -/
theorem no_collision_at_hearing (s : Submission) (h : s.atHearing = true) : ¬ Collide deemedWithdrawn rejected s :=
  fun hc => hc.2.1.2 hearingProviso (List.Mem.head _) ⟨h, hc.1.1.1, hc.1.1.2.2⟩

/-- The reading not taken: čl. 189 brings in čl. 74 with its st. 3, as an exception of tač. h for the claim not sent back. -/
def rejectedUnlessNotReturned : Norm Submission Outcome :=
  { rejected with
    exceptions := [{ source := zpp "čl. 189, čl. 74 st. 3", holds := fun s => s.defect = .incomplete ∧ s.response = .nothing }] }

theorem no_conflict_if_reference_takes_consequence : ¬ GenuineConflict deemedWithdrawn rejectedUnlessNotReturned := by
  rintro ⟨s, hg⟩
  have hs := hg.1.1.1
  have hd : rejectedUnlessNotReturned.Defeated s := ⟨_, List.Mem.head _, ⟨hs.1, hs.2.2⟩⟩
  exact not_genuine_of_defeated (Or.inr hd) hg

/-- Čl. 74 st. 3 as one rule with both limbs. -/
def bothLimbs : Norm Submission Outcome :=
  { source := zpp "čl. 74 st. 3"
    scope := fun s => s.defect = .incomplete ∧ s.limitPassed = true ∧ s.response ≠ .corrected
    exceptions := [ownRules]
    deontic := .duty fun s o => (s.response = .nothing → o = .withdrawn) ∧ (s.response = .uncorrected → o = .rejected) }

/-- The other reading not taken: st. 3 as one rule, tač. h only for its defects. Then tač. h is narrower, and the claim is rejected. -/
theorem settled_if_limbs_joined : Settled (rejectedFor (· = .incomplete)) bothLimbs :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, h.2.2.1, h.2.2.2⟩,
      ⟨.reply, .incomplete, true, .nothing, false⟩, ⟨rfl, rfl, fun e => Response.noConfusion e⟩, fun e => Kind.noConfusion e.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3845
