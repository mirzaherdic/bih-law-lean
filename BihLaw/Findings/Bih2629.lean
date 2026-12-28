import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2629: Accredited association that no longer meets a condition: the Ministry may end the accreditation at once by a decision (Uputstvo 6/24 points 23 and 25) vs a final decision that gave a right or set obligations may be annulled, revoked or changed only in the cases a law provides (FBiH Zakon o upravnom postupku čl. 12)

Formalized in MH-2672. "ZUP": 2/98, 48/99, 61/22. "Law": Zakon o zaštiti civilnih žrtava rata, 60/23. "Instruction": 6/24, issued under čl. 40
st. 5 of the Law; its points are the corpus entries 'čl. N'.

Point 23: 'Ukoliko se u toku reakreditacije utvrdi da akreditirano udruženje dalje ne ispunjava jedan ili više uslova za akreditaciju, može se,
na osnovu zapisnika komisije, naložiti otklanjanje nedostataka sa odgovarajućim rokom ili odmah rješenjem utvrditi prestanak akreditacije.'
Point 25: when the defects are not repaired in time, 'Ministarstvo će … donijeti rješenje kojim se udruženju utvrđuje prestanak akreditacije'.
ZUP čl. 12: 'Rješenje protiv kojeg se ne može izjaviti redovno pravno sredstvo (žalba) u upravnom postupku (konačno u upravnom postupku), a kojim
je stranka stekla neko pravo, odnosno kojim su stranci određene neke obaveze, može se poništiti, ukinuti ili izmijeniti samo u slučajevima koji
su ovim ili drugim zakonom predviđeni.'

**Does 'utvrditi prestanak' revoke the accreditation?** Read as yes, an inference from three texts. (1) Point 23 gives a choice between a
period for repair and the end: an accreditation that had ended by itself with the missing condition could not be repaired, so it is the decision
that ends it. (2) Point 25 asks for a decision again after the period. (3) ZUP čl. 266 st. 2 says what revoking is: the effects produced so far
stay, and 'se onemogućava daljnje proizvođenje pravnih posljedica ukinutog rješenja'. That is what this decision does. Its name does not matter.
The other reading is the control `apart_if_it_ended_by_itself`.

**ZUP čl. 12 covers the accreditation.** It is given by a decision (point 15) under the rules of administrative procedure (point 14). No body
stands above a federal ministry and no law gives an appeal, so it is final (ZUP čl. 11 st. 2). It makes the association's papers evidence (Law
čl. 40 st. 3) and lays obligations on it (point 20, 'Akreditacijom udruženje preuzima sljedeće obaveze'): right 'odnosno' obligations.

**No law gives the ground.** The ZUP's cases (čl. 246, 258 to 260, 262 to 264) concern defects of the first decision, new evidence on the facts
it rested on, an administrative dispute, consent, or a grave danger. None is a condition that fell away later. The Law leaves 'postupak
akreditacije' to the minister (čl. 40 st. 5) and does not mention its end, while for the victims' own rights it does provide a decision 'o
prestanku' (čl. 47 st. 3).
-/

namespace BihLaw.Findings.Bih2629

/-- A case in which a law lets a final decision be annulled, revoked or changed. -/
inductive LegalGround where
  /-- ZUP čl. 246: reopening. -/
  | reopening
  /-- ZUP čl. 258: during an administrative dispute. -/
  | dispute
  /-- ZUP čl. 259: request for the protection of legality. -/
  | legality
  /-- ZUP čl. 260: supervision. -/
  | supervision
  /-- ZUP čl. 262: substantive law wrongly applied, with the party's consent. -/
  | consent
  /-- ZUP čl. 263: grave and immediate danger. -/
  | danger
  /-- ZUP čl. 264: nullity. -/
  | nullity
  /-- A case of another law ('ili drugim zakonom'). -/
  | otherLaw
  deriving Repr, DecidableEq

/-- An association accredited by a decision of the federal minister, under review (points 21, 22). -/
structure Accreditation where
  /-- No appeal lies against the decision that gave it. -/
  final : Bool
  /-- By it the association acquired a right (Law čl. 40 st. 3). -/
  gaveRight : Bool
  /-- By it obligations were set for the association (point 20). -/
  setObligations : Bool
  /-- The review found, in the commission's record, that a condition of point 18 is no longer met. -/
  conditionMissing : Bool
  /-- A period for repair was set and passed without repair. -/
  repairFailed : Bool
  /-- The accreditation had already ended by itself, by a period or condition written into the decision that gave it. -/
  endedByItself : Bool
  /-- A case in which a law allows the revocation, if there is one. -/
  ground : Option LegalGround
  deriving Repr

/-- What the Ministry does after the review. -/
inductive Act where
  | leaveInForce
  | orderRepair
  /-- 'rješenjem utvrditi prestanak akreditacije'. -/
  | endByDecision
  deriving Repr, DecidableEq

/-- The act takes from a decision still in force its further effects (ZUP čl. 266 st. 2). -/
def Revokes (s : Accreditation) (a : Act) : Prop := a = .endByDecision ∧ s.endedByItself = false

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 12" }

def instructionSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o postupku za priznavanje statusa civilne žrtve rata",
    gazette := "Službene novine Federacije BiH 6/24", article }

/-- Point 23 (quoted above). Condition: the review found that a condition is no longer met. Allowed: a period for repair, or the end at once. -/
def mayEndAtOnce : Norm Accreditation Act :=
  { source := instructionSource "čl. 23"
    scope := fun s => s.conditionMissing = true
    deontic := .permission fun _ a => a = .orderRepair ∨ a = .endByDecision }

/-- Point 25 (quoted above). Condition: the defects were not repaired in the period set. Compliant: the decision on the end. -/
def mustEndAfterPeriod : Norm Accreditation Act :=
  { source := instructionSource "čl. 25"
    scope := fun s => s.conditionMissing = true ∧ s.repairFailed = true
    deontic := .duty fun _ a => a = .endByDecision }

/-- ZUP čl. 12 (quoted above). Conditions: a final decision by which the party acquired a right or obligations were set for it. Compliant: no
revocation without a case a law provides. -/
def onlyInCasesOfLaw : Norm Accreditation Act :=
  { source := zupSource
    scope := fun s => s.final = true ∧ (s.gaveRight = true ∨ s.setObligations = true)
    deontic := .duty fun s a => Revokes s a → s.ground ≠ none }

/-- An association accredited in 2024 without a period or condition in the decision. The review finds that its list of projects no longer covers
the last three years (point 18 f). Its papers were true when it was accredited, and no case of the ZUP or another law is met. -/
def witness : Accreditation :=
  { final := true, gaveRight := true, setObligations := true, conditionMissing := true, repairFailed := false, endedByItself := false,
    ground := none }

theorem ending_is_barred (s : Accreditation) (h : s.endedByItself = false) (hg : s.ground = none) :
    ¬ (Revokes s .endByDecision → s.ground ≠ none) :=
  fun hc => hc ⟨rfl, h⟩ hg

/-- Point 23 lets the Ministry end the witness's accreditation at once; ZUP čl. 12 forbids it. A bylaw against a law is not settled. -/
theorem conflict : GenuineConflict mayEndAtOnce onlyInCasesOfLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, .endByDecision, Or.inr rfl,
    ending_is_barred witness rfl rfl⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for point 25: after a period that passed without repair the Ministry must end the accreditation, and may not. -/
theorem conflict_after_period : GenuineConflict mustEndAfterPeriod onlyInCasesOfLaw :=
  ⟨{ witness with repairFailed := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, fun a ⟨h1, h2⟩ => by
      have h1' : a = .endByDecision := h1
      subst h1'
      exact ending_is_barred { witness with repairFailed := true } rfl rfl h2⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The finding does not depend on calling the accreditation a right: the obligations of point 20 are enough. -/
theorem conflict_if_only_obligations :
    GenuineConflictAt mayEndAtOnce onlyInCasesOfLaw { witness with gaveRight := false } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, .endByDecision, Or.inr rfl,
    ending_is_barred { witness with gaveRight := false } rfl rfl⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: where the accreditation had ended by itself, the decision only declares it and nothing collides. -/
theorem apart_if_it_ended_by_itself (s : Accreditation) (h : s.endedByItself = true) :
    ¬ Collide mayEndAtOnce onlyInCasesOfLaw s ∧ ¬ Collide mustEndAfterPeriod onlyInCasesOfLaw s := by
  have ok : ∀ a, Revokes s a → s.ground ≠ none := fun _ hr => Bool.noConfusion (hr.2.symm.trans h)
  exact ⟨fun ⟨_, _, a, _, hn⟩ => hn (ok a), fun ⟨_, _, hc⟩ => hc .endByDecision ⟨rfl, ok _⟩⟩

/-- Control: where a law provides the case, nothing collides. Whoever reads the authorisation of čl. 40 st. 5 of the Law ('postupak
akreditacije') as such a case (`otherLaw`) comes to this result. -/
theorem apart_if_a_law_provides (s : Accreditation) (g : LegalGround) (h : s.ground = some g) :
    ¬ Collide mayEndAtOnce onlyInCasesOfLaw s ∧ ¬ Collide mustEndAfterPeriod onlyInCasesOfLaw s := by
  have ok : ∀ a, Revokes s a → s.ground ≠ none := fun _ _ hn => by rw [h] at hn; cases hn
  exact ⟨fun ⟨_, _, a, _, hn⟩ => hn (ok a), fun ⟨_, _, hc⟩ => hc .endByDecision ⟨rfl, ok _⟩⟩

end BihLaw.Findings.Bih2629
