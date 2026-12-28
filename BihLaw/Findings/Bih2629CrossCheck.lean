import BihLaw.Defeasible

/-!
# BIH-2629, cross-check (MH-2760): ending an accreditation under an instruction against čl. 12 of the administrative procedure law

Written from the articles, before the first module was opened.

* Uputstvo o postupku za priznavanje statusa civilne žrtve rata (Službene novine Federacije BiH 6/24) point 23: 'Ukoliko se u toku reakreditacije utvrdi
  da akreditirano udruženje dalje ne ispunjava jedan ili više uslova za akreditaciju, može se, na osnovu zapisnika komisije, naložiti otklanjanje
  nedostataka sa odgovarajućim rokom ili odmah rješenjem utvrditi prestanak akreditacije.' Point 25: when the defects are not removed in time, the
  Ministry 'će … donijeti rješenje kojim se udruženju utvrđuje prestanak akreditacije'. Point 21: re-accreditation every four years as a rule, and also
  'izvan ovog perioda' on suspicion. Points 14, 15: accreditation is given by a decision (rješenje) under the rules of administrative procedure.
* Zakon o upravnom postupku (2/98, 48/99, 61/22) čl. 12: a decision against which no appeal lies, 'a kojim je stranka stekla neko pravo, odnosno kojim su
  stranci određene neke obaveze, može se poništiti, ukinuti ili izmijeniti samo u slučajevima koji su ovim ili drugim zakonom predviđeni'.
  Čl. 266 st. 2: 'Ukidanjem rješenja ne poništavaju se pravne posljedice koje je rješenje već proizvelo …, ali se onemogućava daljnje proizvođenje
  pravnih posljedica'.
* Zakon o zaštiti civilnih žrtava rata (60/23) čl. 40 st. 5: the minister regulates 'postupak akreditacije i obaveze akreditovanih udruženja' by bylaw.

**Final, and a right.** No federal law gives an appeal against the minister's accreditation decision (čl. 11 st. 2, 222 st. 1, 224 st. 7), so it is final
once made. It makes the association's certificates written evidence (čl. 40 st. 3) and lays duties on it (point 20); čl. 12 covers either.

**Cases a law provides**: reopening (čl. 246), annulment and revocation by supervision (260, 261), revocation or change with consent (262), danger (263),
nullity (264), a court case (258), the prosecutor's request (259). None is the later loss of a condition: čl. 246 t. 1 is about facts that
would have led to another decision *then*, and čl. 260 about a decision that was unlawful when made.
Nor do the laws on associations (45/02 čl. 50) and on the administration (35/05 čl. 26, 28) provide it: they speak of bodies a law entrusts with public
powers, and let the authority order measures and take 'druge mjere u okviru svojih prava i dužnosti', which presupposes a right given elsewhere.

**The weak points**, proved as controls. (1) 'Utvrditi prestanak' might be read as merely noting that the accreditation has ended, outside čl. 12. But
the accreditation lasts until that decision, and the decision stops its effects for the future, which is what čl. 266 st. 2 calls 'ukidanje'
(`no_collision_if_only_noted`). (2) Čl. 40 st. 5 might be read as the 'other law' that provides the case. It names the procedure and the
associations' duties, not the ending; the same law writes 'rješenje o prestanku' itself where it wants one (čl. 47 st. 3)
(`no_collision_if_delegation_suffices`). (3) Where the accreditation's own time has run out nothing is taken away: outside the situation.
-/

namespace BihLaw.Findings.Bih2629CrossCheck

/-- The cases in which the administrative procedure law, or another law, lets a final decision be annulled, revoked or changed. -/
inductive Ground where
  | reopening | supervision | consent | danger | nullity | courtCase | prosecutor
  /-- A case another law lays down. -/
  | otherLaw
  deriving DecidableEq

structure Case where
  /-- The association was accredited by a decision whose time has not run out. -/
  accredited : Bool
  /-- No appeal lies against that decision. -/
  final : Bool
  /-- It gave the party a right or laid duties on it. -/
  rightOrDuty : Bool
  /-- A re-accreditation is under way (point 21). -/
  reaccreditation : Bool
  /-- The commission's record finds that one or more conditions of point 18 are no longer met. -/
  conditionLost : Bool
  /-- A time to remove the defects was set and ran out without result (point 25). -/
  timeRanOut : Bool
  /-- The grounds given by a law that are present. -/
  grounds : List Ground

/-- What the Ministry does about the accreditation. -/
inductive Act where
  /-- It leaves it in force. -/
  | keep
  /-- It orders the defects removed in a time. -/
  | orderRepair
  /-- It ends it by a decision. -/
  | terminate
  deriving DecidableEq

def uputstvo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o postupku za priznavanje statusa civilne žrtve rata"
    gazette := "Službene novine Federacije BiH 6/24", article := article }

/-- Point 23. Conditions: an accredited association, a re-accreditation, a condition no longer met on the commission's record. Allowed: an
order to remove the defects, or the end of the accreditation at once. -/
def endAtOnce : Norm Case Act where
  source := uputstvo "čl. 23"
  scope := fun s => s.accredited = true ∧ s.reaccreditation = true ∧ s.conditionLost = true
  deontic := .permission fun _ a => a = .orderRepair ∨ a = .terminate

/-- Point 25. Conditions: as in point 23, and the time to remove the defects ran out. Required: a decision that ends the accreditation. -/
def endAfterTime : Norm Case Act where
  source := uputstvo "čl. 25"
  scope := fun s => s.accredited = true ∧ s.reaccreditation = true ∧ s.conditionLost = true ∧ s.timeRanOut = true
  deontic := .duty fun _ a => a = .terminate

/-- Čl. 12. Conditions: a decision in force, final, that gave a right or laid duties on the party. Required: it is ended only on a ground a law provides.
`touches` says which acts annul, revoke or change the decision, `given` which grounds count as provided by a law. -/
def finalityWith (touches : Act → Prop) (given : Case → Prop) : Norm Case Act where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
      gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 12" }
  scope := fun s => s.accredited = true ∧ s.final = true ∧ s.rightOrDuty = true
  deontic := .duty fun s a => touches a → given s

/-- Čl. 12 as read here: ending the accreditation is a revocation (čl. 266 st. 2), and only the grounds of a law count. -/
def finality : Norm Case Act := finalityWith (· = .terminate) (fun s => s.grounds ≠ [])

/-- Accredited by a final decision; two years later the association strikes the support of victims from its statute (point 18 b), a re-accreditation finds
it, and no ground of a law is present: the decision was lawful when made, and the association does not consent. -/
def witness : Case :=
  { accredited := true, final := true, rightOrDuty := true, reaccreditation := true, conditionLost := true, timeRanOut := false, grounds := [] }

theorem unsettled : ¬ Settled endAtOnce finality ∧ ¬ Settled finality endAtOnce :=
  unsettled_of_rank_ne (by simp [endAtOnce, finality, finalityWith, uputstvo]) (fun h => h) (fun h => h)

/-- **BIH-2629.** In the witness point 23 lets the Ministry end the accreditation at once; čl. 12 forbids it, since no law provides the case. -/
theorem conflict : GenuineConflict endAtOnce finality := by
  refine ⟨witness, ⟨?_, ?_, .terminate, Or.inr rfl, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · intro h
    exact h rfl rfl

/-- Point 25 collides as well, and harder: it orders the end. -/
theorem conflict_after_time : GenuineConflict endAfterTime finality := by
  refine ⟨{ witness with timeRanOut := true }, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · intro a ⟨h1, h2⟩
    exact h2 h1 rfl
  · exact unsettled_of_rank_ne (by simp [endAfterTime, finality, finalityWith, uputstvo]) (fun h => h) (fun h => h)

/-- Control (1): if noting the end touched no decision, nothing would collide. -/
theorem no_collision_if_only_noted (given : Case → Prop) (s : Case) :
    ¬ Collide endAtOnce (finalityWith (fun _ => False) given) s := by
  intro ⟨_, _, _, _, h⟩
  exact h fun hf => hf.elim

/-- Control (2): if čl. 40 st. 5 made the loss of a condition a case provided by a law, nothing would collide. -/
theorem no_collision_if_delegation_suffices (s : Case) :
    ¬ Collide endAtOnce (finalityWith (· = .terminate) (fun s => s.grounds ≠ [] ∨ s.conditionLost = true)) s := by
  intro ⟨ha, _, _, _, h⟩
  exact h fun _ => Or.inr ha.1.2.2

/-- Control: with a ground of a law present, such as the association's consent, nothing collides. -/
theorem no_collision_with_ground (s : Case) (hg : s.grounds ≠ []) : ¬ Collide endAtOnce finality s := by
  intro ⟨_, _, _, _, h⟩
  exact h fun _ => hg

end BihLaw.Findings.Bih2629CrossCheck
