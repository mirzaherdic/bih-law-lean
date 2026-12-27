import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3333: incomplete claim not sent back in time: deemed withdrawn (FBiH ZPP čl. 336 st. 3) vs rejected by a ruling (čl. 67 st. 1 tač. 8)

Formalized in MH-2365. Act: Zakon o parničnom postupku (Službene novine Federacije BiH 53/03, 73/05, 19/06, 98/15; "ZPP"; the corpus's
consolidation, not an official one). Čl. 59 and 73 st. 2 are of 98/15; čl. 66, 67 and 336 have their text of 53/03.

* Čl. 336 st. 1: an unintelligible or incomplete submission is returned with a time limit of at most eight days. St. 3: 'Smatrat će se da je podnesak
  povučen ako ne bude vraćen sudu u određenom roku, a ako bude vraćen bez ispravke odnosno dopune, odbacit će se.'
* Čl. 67 st. 1 tač. 8: 'sud donosi rješenje kojim se tužba odbacuje ako utvrdi: … da tužilac u roku koji je sud odredio nije otklonio nedostatke iz
  člana 66. ovog zakona.'
* Čl. 66: for a claim that is unintelligible or incomplete, or has defects of capacity, representation or authority, 'sud će radi otklanjanja tih
  nedostataka poduzeti potrebne radnje predviđene odredbama čl. 295. i 336. ovog zakona'.

A claim is a submission (čl. 334 st. 1 names it first).

**Does čl. 66 make čl. 336 st. 3 the special rule?** No. It calls in the acts by which the court has the defects removed: the return, the instruction,
the time limit. What follows when they are not removed is no such act, and čl. 67 st. 1 tač. 8 says it for all 'nedostatke iz člana 66'. Čl. 73 st. 1,
on the answer to the claim, is worded more widely ('postupiti u skladu s odredbom člana 336.'), and its st. 2 (98/15) names both consequences of čl. 336
st. 3; but the law has no rule like tač. 8 for an answer. All this is an inference; the other reading is `no_conflict_if_reference_takes_consequence`.

**Is čl. 67 the special rule?** Its tač. 8 is on claims alone, but on every defect left in place; the first limb of čl. 336 st. 3 is on every
submission, but only on one not sent back. The conditions cross, also for the defects of čl. 336 alone (`conflict_same_defects`). Only if st. 3 is
taken as one rule with both its limbs, and tač. 8 is cut down to the defects of čl. 336, is tač. 8 narrower (`settled_if_limbs_joined`). The limbs
are different facts with different consequences, so they are compared one by one.

**The proviso at the hearings** (added in the cross-check, MH-2484). Čl. 79 st. 2 and 98 st. 1 have the court act under čl. 67 'ako odredbama ovog zakona nije
drugačije određeno' ('predviđeno'). They speak of the hearings; čl. 67 st. 1 itself, on the preliminary examination, has no such words, and that is where an
incomplete claim is dealt with (čl. 69: only a complete claim is served). So it is an exception for the hearings alone (`no_collision_at_hearing`).

**It matters.** A withdrawal undoes the interruption of limitation (Zakon o obligacionim odnosima čl. 389 st. 1); after a rejection a new claim within
three months keeps it (čl. 390 st. 1).

Modelling choices.
* Conduct: what the court does with the submission. One submission is not both withdrawn and rejected: a withdrawn claim counts as never filed
  (čl. 59 st. 8), so nothing is left to reject.
* Too few copies (čl. 336 st. 4) have their own rule and are outside the situations. An appeal has its own scheme (čl. 206, 213): an exception.
-/

namespace BihLaw.Findings.Bih3333

open BihLaw

inductive Kind where
  | claim
  | answer
  | appeal
  | other
  deriving DecidableEq, Repr

inductive Defect where
  | none
  /-- unintelligible or incomplete: čl. 336 st. 1, čl. 66 with čl. 53 -/
  | incomplete
  /-- capacity to be a party, legal representation, authority to sue: čl. 66 with čl. 295 -/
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
  /-- Decided only at the preparatory or the main hearing (čl. 79 st. 2, 98 st. 1), not on the preliminary examination (čl. 67). -/
  atHearing : Bool
  deriving DecidableEq, Repr

inductive Outcome where
  | withdrawn
  | rejected
  | proceeds
  deriving DecidableEq, Repr

def zpp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o parničnom postupku",
    gazette := "Službene novine Federacije BiH 53/03, 73/05, 19/06, 98/15", article }

/-- Čl. 206, 213: an incomplete appeal has its own scheme. -/
def appealScheme : Exception Submission := { source := zpp "čl. 206, 213", holds := fun s => s.kind = .appeal }

/-- Čl. 336 st. 3, first limb (quoted above). Conditions encoded: any submission; unintelligible or incomplete; returned with a time limit (st. 1),
which has passed; not sent back. Compliant: it counts as withdrawn. -/
def deemedWithdrawn : Norm Submission Outcome :=
  { source := zpp "čl. 336 st. 3"
    enacted := 20031105
    scope := fun s => s.defect = .incomplete ∧ s.limitPassed = true ∧ s.response = .nothing
    exceptions := [appealScheme]
    deontic := .duty fun _ o => o = .withdrawn }

/-- Čl. 79 st. 2 and 98 st. 1: at the hearings the court acts under čl. 67 'ako odredbama ovog zakona nije drugačije određeno' ('predviđeno'). Čl. 336 st. 3
provides otherwise for a claim not sent back. -/
def hearingProviso : Exception Submission :=
  { source := zpp "čl. 79 st. 2, 98 st. 1", holds := fun s => s.atHearing = true ∧ s.defect = .incomplete ∧ s.response = .nothing }

/-- Čl. 67 st. 1 tač. 8 with čl. 66 (quoted above), for the defects in `defects`. Conditions encoded: a claim; a defect of čl. 66; the court's time
limit has passed; the defect was not removed. Compliant: a ruling rejects the claim. -/
def rejectedFor (defects : Defect → Prop) : Norm Submission Outcome :=
  { source := zpp "čl. 67 st. 1 tač. 8"
    enacted := 20031105
    scope := fun s => s.kind = .claim ∧ defects s.defect ∧ s.limitPassed = true ∧ s.response ≠ .corrected
    exceptions := [hearingProviso]
    deontic := .duty fun _ o => o = .rejected }

/-- Tač. 8 as written: every defect of čl. 66. -/
def rejected : Norm Submission Outcome := rejectedFor (· ≠ .none)

/-- A claim without the facts it rests on, returned with eight days, never sent back. -/
def neverSentBack : Submission := ⟨.claim, .incomplete, true, .nothing, false⟩

theorem genuine {defects : Defect → Prop} (h : defects .incomplete) : GenuineConflict deemedWithdrawn (rejectedFor defects) := by
  refine ⟨neverSentBack, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, h, rfl, fun e => Response.noConfusion e⟩, ?_⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.answer, .incomplete, true, .nothing, false⟩) ⟨rfl, rfl, rfl⟩ (fun e => Kind.noConfusion e.1))
      (not_moreSpecific_of (t := ⟨.claim, .incomplete, true, .uncorrected, false⟩) ⟨rfl, h, rfl, fun e => Response.noConfusion e⟩
        (fun e => Response.noConfusion e.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [deemedWithdrawn, appealScheme, neverSentBack]
  · simp [rejectedFor, hearingProviso, neverSentBack]
  · intro o ⟨h₁, h₂⟩
    exact Outcome.noConfusion (h₁.symm.trans h₂)

/-- Witness: `neverSentBack`. Čl. 336 st. 3 has the claim count as withdrawn; the defect was not removed in time, so čl. 67 st. 1 tač. 8 has the
court reject it by a ruling. -/
theorem conflict : GenuineConflict deemedWithdrawn rejected := genuine (fun e => Defect.noConfusion e)

/-- The same with tač. 8 cut down to the defects čl. 336 is about. -/
theorem conflict_same_defects : GenuineConflict deemedWithdrawn (rejectedFor (· = .incomplete)) := genuine rfl

/-- Control: for a claim sent back uncorrected the two articles agree; only čl. 336's second limb, which rejects, speaks to it. -/
theorem no_collision_if_sent_back (s : Submission) (h : s.response = .uncorrected) : ¬ Collide deemedWithdrawn rejected s := by
  rintro ⟨⟨⟨_, _, hr⟩, _⟩, _, _⟩
  rw [h] at hr
  cases hr

/-- Control: at the hearings čl. 336 st. 3 goes first, so nothing collides. -/
theorem no_collision_at_hearing (s : Submission) (h : s.atHearing = true) : ¬ Collide deemedWithdrawn rejected s :=
  fun hc => hc.2.1.2 hearingProviso (List.Mem.head _) ⟨h, hc.1.1.1, hc.1.1.2.2⟩

/-- The reading not taken: čl. 66 brings in čl. 336 with its st. 3, as an exception of tač. 8 for the claim not sent back. -/
def rejectedUnlessNotReturned : Norm Submission Outcome :=
  { rejected with
    exceptions := [{ source := zpp "čl. 66, 336 st. 3", holds := fun s => s.defect = .incomplete ∧ s.response = .nothing }] }

theorem no_conflict_if_reference_takes_consequence : ¬ GenuineConflict deemedWithdrawn rejectedUnlessNotReturned := by
  rintro ⟨s, hg⟩
  have hs := hg.1.1.1
  have hd : rejectedUnlessNotReturned.Defeated s := ⟨_, List.Mem.head _, ⟨hs.1, hs.2.2⟩⟩
  exact not_genuine_of_defeated (Or.inr hd) hg

/-- Čl. 336 st. 3 as one rule with both limbs. -/
def bothLimbs : Norm Submission Outcome :=
  { source := zpp "čl. 336 st. 3"
    enacted := 20031105
    scope := fun s => s.defect = .incomplete ∧ s.limitPassed = true ∧ s.response ≠ .corrected
    exceptions := [appealScheme]
    deontic := .duty fun s o => (s.response = .nothing → o = .withdrawn) ∧ (s.response = .uncorrected → o = .rejected) }

/-- The other reading not taken: st. 3 as one rule, tač. 8 only for its defects. Then tač. 8 is narrower, and the claim is rejected. -/
theorem settled_if_limbs_joined : Settled (rejectedFor (· = .incomplete)) bothLimbs :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, h.2.2.1, h.2.2.2⟩,
      ⟨.answer, .incomplete, true, .nothing, false⟩, ⟨rfl, rfl, fun e => Response.noConfusion e⟩, fun e => Kind.noConfusion e.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3333
