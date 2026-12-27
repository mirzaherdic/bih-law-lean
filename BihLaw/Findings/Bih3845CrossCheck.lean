import BihLaw.Defeasible

/-!
# BIH-3845, blind cross-check (MH-2586)

Independent second formalization, from the claim and the corpus text only. A claimant is given back an incomplete claim with a
time limit and does not send it back. The article on submissions deems it withdrawn; the article on the examination of claims
has the court reject it by a ruling. Both are read as written, each with all the cases it covers.
-/

namespace BihLaw.Findings.Bih3845CrossCheck

/-- Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 28/18, 6/21"
    article }

/-- One submission in a civil case, and what became of its defects. -/
structure Situation where
  /-- the case is governed by this law (čl. 458: begun after it entered into force) -/
  underThisLaw : Bool
  /-- the submission is the claim ('tužba'); answers, appeals and motions are submissions too (čl. 72 st. 1) -/
  isClaim : Bool
  /-- the claim has been examined ('nakon prethodnog ispitivanja tužbe') -/
  examined : Bool
  /-- unintelligible, or without all it needs to be acted upon (for a claim: the elements of čl. 152) -/
  contentDefect : Bool
  /-- the court gave it back for correction, said what is wrong and set a time of at most eight days (čl. 74 st. 1) -/
  givenBack : Bool
  /-- that time, with any extension, has run out -/
  timeOut : Bool
  /-- it came back to the court in that time (by the rules on when a submission is in time) -/
  sentBack : Bool
  /-- it came back corrected or completed -/
  corrected : Bool
  /-- a defect of capacity, statutory representation or authority to sue (čl. 44) -/
  capacityDefect : Bool
  /-- the time the court set for removing that defect has run out -/
  capacityTimeOut : Bool
  capacityCured : Bool

/-- What the court does with the submission. -/
structure Conduct where
  /-- it treats the submission as withdrawn -/
  asWithdrawn : Bool
  /-- it gives a ruling that rejects the submission -/
  rejects : Bool

/-- čl. 74 st. 3: 'Smatra se da je podnesak povučen ako ne bude vraćen sudu u određenom roku, a ako bude vraćen bez ispravke, odnosno dopune, odbacuje se'. The first half: not sent back at all in the time set. It speaks of every
submission, not of claims only. A withdrawn claim counts as never filed (čl. 158 st. 10: 'Povučena tužba smatra se kao da nije ni bila podnesena'), and the second half keeps
rejection for what is sent back uncorrected, so nothing is left to reject: an inference, see `no_clash_if_both_allowed`. -/
def deemedWithdrawn : Norm Situation Conduct where
  source := law "čl. 74 st. 3"
  scope s := s.underThisLaw = true ∧ s.contentDefect = true ∧ s.givenBack = true ∧ s.timeOut = true ∧ s.sentBack = false
  deontic := .duty fun _ c => c.asWithdrawn = true ∧ c.rejects = false

/-- čl. 190 st. 1 tač. h: 'Osnovni sud donosi rješenje kojim se tužba odbacuje ako utvrdi: … da tužilac u roku koji je sud odredio nije otklonio nedostatke iz člana 189 ovog zakona'. The defects are those of
čl. 189: of content, dealt with under čl. 74 st. 1, and of capacity and representation, dealt with under čl. 44. A defect of content
is not removed when the claim is not sent back, nor when it is sent back uncorrected. -/
def rejected : Norm Situation Conduct where
  source := law "čl. 190 st. 1 tač. h, čl. 189"
  scope s := s.underThisLaw = true ∧ s.isClaim = true ∧ s.examined = true ∧
    ((s.contentDefect = true ∧ s.givenBack = true ∧ s.timeOut = true ∧ (s.sentBack && s.corrected) = false) ∨
     (s.capacityDefect = true ∧ s.capacityTimeOut = true ∧ s.capacityCured = false))
  deontic := .duty fun _ c => c.rejects = true

/-- A claim without its evidence or the value of the dispute is given back with eight days to complete it. The claimant does nothing. -/
def witness : Situation :=
  { underThisLaw := true, isClaim := true, examined := true, contentDefect := true, givenBack := true, timeOut := true
    sentBack := false, corrected := false, capacityDefect := false, capacityTimeOut := false, capacityCured := false }

/-- An answer to the claim, given back and not returned: only the article on submissions. -/
def answerNotSentBack : Situation := { witness with isClaim := false, examined := false }

/-- A claim sent back in time but uncorrected: only the article on claims has a duty here (the second half of čl. 74 st. 3 agrees). -/
def sentBackUncorrected : Situation := { witness with sentBack := true }

/-- The conditions cross, both norms stand in one act, and no clause orders them. -/
theorem unsettled : ¬ Settled deemedWithdrawn rejected ∧ ¬ Settled rejected deemedWithdrawn :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := answerNotSentBack) (by simp [deemedWithdrawn, answerNotSentBack, witness])
      (by simp [rejected, answerNotSentBack, witness]))
    (not_moreSpecific_of (t := sentBackUncorrected) (by simp [rejected, sentBackUncorrected, witness])
      (by simp [deemedWithdrawn, sentBackUncorrected, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem collide : Collide deemedWithdrawn rejected witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by simp [deemedWithdrawn, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [rejected, witness]), ?_⟩
  intro c ⟨h1, h2⟩
  have h := h1.2
  rw [show c.rejects = true from h2] at h
  cases h

/-- The witness falls under both: the claim is incomplete, was given back, and the time ran out without it coming back. One article
has the court treat it as withdrawn, the other has it reject the claim. -/
theorem conflict : GenuineConflict deemedWithdrawn rejected := ⟨witness, collide, unsettled⟩

/-- The article on submissions compared only as far as it concerns examined claims. -/
def deemedWithdrawnClaims : Norm Situation Conduct :=
  { deemedWithdrawn with scope := fun s => deemedWithdrawn.scope s ∧ s.isClaim = true ∧ s.examined = true }

/-- Control, the main objection: so compared, 'not sent back' is one case of 'not removed', the article on submissions is the
narrower rule and prevails, and rejection keeps the claims sent back uncorrected and the defects of capacity. -/
theorem settled_if_claims_only : Settled deemedWithdrawnClaims rejected := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, sentBackUncorrected, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨⟨h1, h2, h3, h4, h5⟩, h6, h7⟩
    exact ⟨h1, h6, h7, Or.inl ⟨h2, h3, h4, by simp [h5]⟩⟩
  · simp [rejected, sentBackUncorrected, witness]
  · simp [deemedWithdrawnClaims, deemedWithdrawn, sentBackUncorrected, witness]

/-- Control: if a claim deemed withdrawn could still be rejected, one court could do both. -/
theorem no_clash_if_both_allowed : ∃ c : Conduct, c.asWithdrawn = true ∧ c.rejects = true := ⟨⟨true, true⟩, rfl, rfl⟩

/-- Control: a claim sent back in time, corrected or not, is not under the deeming rule. -/
theorem no_collision_if_sent_back (s : Situation) (h : s.sentBack = true) : ¬ Collide deemedWithdrawn rejected s := by
  intro hc
  have := hc.1.1.2.2.2.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3845CrossCheck
