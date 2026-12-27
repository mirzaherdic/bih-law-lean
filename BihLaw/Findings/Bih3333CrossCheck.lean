import BihLaw.Defeasible

/-!
# BIH-3333, cross-check (MH-2484): an incomplete claim not sent back in time is deemed withdrawn, or rejected

Second, independent formalization, written from the claim and the articles in `corpus/` only.

FBiH Zakon o parničnom postupku (ZPP). A claim is a submission (čl. 334 st. 1: 'Tužba, odgovor na tužbu … (podnesci)'). If it is unintelligible or lacks
what čl. 53 asks for, the court takes 'potrebne radnje predviđene odredbama čl. 295. i 336.' (čl. 66): it returns the claim and sets a time of at most
eight days (čl. 336 st. 1). If the claim does not come back in that time:

* čl. 336 st. 3: 'Smatrat će se da je podnesak povučen ako ne bude vraćen sudu u određenom roku';
* čl. 67 st. 1 tač. 8: 'sud donosi rješenje kojim se tužba odbacuje ako utvrdi: … da tužilac u roku koji je sud odredio nije otklonio nedostatke iz
  člana 66.' A claimant who sends nothing back has not removed the defects.

Conduct (`Ending`): how the court ends the case. The endings exclude each other: a withdrawn claim 'smatra se kao da nije ni bila podnesena' (čl. 59 st. 8), so
nothing is left to reject, and the law names them as alternatives (čl. 336 st. 3 itself; čl. 73 st. 2: 'odbačen ili povučen'). They also differ in effect: for
costs the law has a rule on the claimant who withdraws (čl. 390 st. 1).

Clauses on priority. Čl. 67 has none for the preliminary examination. At the preparatory hearing and the main hearing the court acts under čl. 67 'ako odredbama
ovog zakona nije drugačije određeno' (čl. 79 st. 2; čl. 98 st. 1: 'predviđeno'): there čl. 336 st. 3 is such another provision, written as an exception.
An incomplete claim is dealt with before that: only an 'ispravna i potpuna' claim is served (čl. 69).

Two readings that would avoid the conflict are kept as controls at the end; no word of the law chooses either, and they lead to opposite results.
-/

namespace BihLaw.Findings.Bih3333CrossCheck

inductive Submission where
  | claim
  /-- a reply to the claim (čl. 73) or any other submission -/
  | other
  deriving Repr, DecidableEq

inductive Defect where
  /-- unintelligible, or without what it must contain (čl. 53, 334; čl. 336 st. 1) -/
  | content
  /-- capacity to be a party, statutory representation or authorisation (čl. 66, 295) -/
  | partyOrRepresentative
  deriving Repr, DecidableEq

/-- What came of the court's order by the end of the time it set. -/
inductive Response where
  | notReturned
  | returnedUncorrected
  | corrected
  deriving Repr, DecidableEq

inductive Stage where
  /-- the preliminary examination of the claim (čl. 62 st. 2, čl. 67) -/
  | preliminary
  /-- the preparatory hearing or the main hearing (čl. 79, čl. 98) -/
  | hearing
  deriving Repr, DecidableEq

structure Case where
  submission : Submission
  defect : Defect
  /-- The court ordered the defect to be removed and set a time for it (čl. 336 st. 1: at most eight days; čl. 295 st. 3). -/
  timeSet : Bool
  /-- That time has passed. -/
  timePassed : Bool
  response : Response
  stage : Stage
  deriving Repr

inductive Ending where
  | deemedWithdrawn
  | rejected
  /-- the case goes on -/
  | goesOn
  deriving Repr, DecidableEq

def zpp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o parničnom postupku",
    gazette := "Službene novine Federacije BiH 53/03, 73/05, 19/06, 98/15", article }

/-- The conditions of čl. 336 st. 3, first half, with st. 1. -/
def NotSentBack (s : Case) : Prop :=
  s.defect = .content ∧ s.timeSet = true ∧ s.timePassed = true ∧ s.response = .notReturned

/-- ZPP čl. 336 st. 3: 'Smatrat će se da je podnesak povučen ako ne bude vraćen sudu u određenom roku', after st. 1: 'Ako je podnesak nerazumljiv ili ne
sadrži sve što je potrebno da bi se po njemu moglo postupiti, sud će podnositelju vratiti podnesak radi ispravke ili dopune … i odredit će rok'. Every submission. -/
def deemedWithdrawn : Norm Case Ending :=
  { source := zpp "čl. 336 st. 3"
    enacted := 20031105
    scope := NotSentBack
    deontic := .duty fun _ c => c = .deemedWithdrawn }

/-- Čl. 79 st. 2 and čl. 98 st. 1: at the hearings čl. 67 is applied 'ako odredbama ovog zakona nije drugačije određeno'. -/
def otherwiseProvided : Exception Case :=
  { source := zpp "čl. 79 st. 2, čl. 98 st. 1", holds := fun s => s.stage = .hearing ∧ NotSentBack s }

/-- ZPP čl. 67 st. 1 tač. 8 with čl. 66: 'Nakon prethodnog ispitivanja tužbe sud donosi rješenje kojim se tužba odbacuje ako utvrdi: … da tužilac u roku koji je sud
odredio nije otklonio nedostatke iz člana 66. ovog zakona.' Both kinds of defects are in čl. 66. Claims only. -/
def rejected : Norm Case Ending :=
  { source := zpp "čl. 67 st. 1 tač. 8"
    enacted := 20031105
    scope := fun s => s.submission = .claim ∧ s.timeSet = true ∧ s.timePassed = true ∧ s.response ≠ .corrected
    exceptions := [otherwiseProvided]
    deontic := .duty fun _ c => c = .rejected }

/-- A claim does not state the facts it rests on (čl. 53 st. 2 tač. 2). On its preliminary examination the court returns it and gives the claimant eight days to
supplement it. The claimant sends nothing back. -/
def witness : Case :=
  { submission := .claim, defect := .content, timeSet := true, timePassed := true, response := .notReturned, stage := .preliminary }

theorem unsettled : ¬ Settled deemedWithdrawn rejected ∧ ¬ Settled rejected deemedWithdrawn :=
  unsettled_within_act_of_incomparable rfl
    -- a reply to the claim that is not sent back: only čl. 336 st. 3
    (not_moreSpecific_of (t := { witness with submission := .other }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Submission.noConfusion h.1))
    -- a claim sent back without the supplement: only čl. 67
    (not_moreSpecific_of (t := { witness with response := .returnedUncorrected }) ⟨rfl, rfl, rfl, by decide⟩
      (fun h => Response.noConfusion h.2.2.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **The conflict.** In `witness` the claim is a submission not returned in the time set, so it is deemed withdrawn (čl. 336 st. 3); and the claimant has not removed
the defects of čl. 66 in the time set, so the court must reject it by a ruling (čl. 67 st. 1 tač. 8). -/
theorem conflict : GenuineConflict deemedWithdrawn rejected := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl, by decide⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he hh
    simp only [rejected, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Stage.noConfusion hh.1
  · rintro c ⟨h1, h2⟩
    exact Ending.noConfusion (h1.symm.trans h2)

/-! ## Controls -/

/-- At the hearings nothing collides: čl. 79 st. 2 and čl. 98 st. 1 let čl. 336 st. 3 go first. -/
theorem no_collision_at_hearing (s : Case) (h : s.stage = .hearing) : ¬ Collide deemedWithdrawn rejected s :=
  fun hc => hc.2.1.2 otherwiseProvided (List.mem_cons_self _ _) ⟨h, hc.1.1⟩

/-- First reading not taken: the reference of čl. 66 to čl. 336 takes over its consequence too, and čl. 67 is left with the rest. Čl. 66 takes over 'radnje' 'radi
otklanjanja tih nedostataka', not what follows when they fail. -/
def rejectedTheRest : Norm Case Ending :=
  { rejected with exceptions := [{ source := zpp "čl. 66", holds := NotSentBack }] }

theorem no_collision_if_consequence_taken_over (s : Case) : ¬ Collide deemedWithdrawn rejectedTheRest s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) hc.1.1

/-- Second reading not taken: the whole of čl. 336 st. 3 (withdrawn, or rejected if sent back uncorrected) as one general rule on submissions … -/
def wholeParagraph : Norm Case Ending :=
  { source := zpp "čl. 336 st. 3"
    scope := fun s => s.defect = .content ∧ s.timeSet = true ∧ s.timePassed = true ∧ s.response ≠ .corrected
    deontic := .duty fun s c => c = if s.response = .notReturned then .deemedWithdrawn else .rejected }

/-- … against tač. 8 cut down to defects of content, as the rule on claims. -/
def rejectedForContent : Norm Case Ending :=
  { rejected with
    scope := fun s => s.submission = .claim ∧ s.defect = .content ∧ s.timeSet = true ∧ s.timePassed = true ∧ s.response ≠ .corrected
    exceptions := [] }

/-- Then *lex specialis* would settle it for the rejection, the opposite result. -/
theorem settled_if_one_general_rule : Settled rejectedForContent wholeParagraph :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with submission := .other }, ⟨rfl, rfl, rfl, by decide⟩, fun h => Submission.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3333CrossCheck
