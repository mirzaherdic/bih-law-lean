import BihLaw.Defeasible

/-!
# BIH-3578, blind cross-check (MH-2537)

Independent second formalization, from the claim and the corpus text only. Čl. 236 st. 1 and čl. 241 st. 1 both punish the person who
by force, a threat or a promised benefit brings a witness in criminal proceedings to a false statement. The court must keep to the range
of the offence (čl. 48 st. 1). The sentence used lies above a ceiling, so mitigation (čl. 49, 50) does not matter.
-/

namespace BihLaw.Findings.Bih3578CrossCheck

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- The main punishment for the one offence (čl. 40, čl. 41 st. 3). -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- A range of prison without a fine in its place, in months. Where the article names no maximum it is the general one of čl. 42 st. 1,
twenty years: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- How the person acts on the one who testifies. -/
inductive Means where
  /-- 'sila', 'fizička sila' -/
  | force
  /-- 'prijetnja' -/
  | threat
  /-- 'zastrašivanje' (čl. 241); for čl. 236 a 'drugi oblik prisile' -/
  | intimidation
  /-- another form of compulsion, neither force nor threat nor intimidation -/
  | otherCompulsion
  /-- 'obećanje' of a gift or other undue benefit -/
  | promise
  /-- the benefit is offered or given at once, without a promise -/
  | offerOrGift
  deriving DecidableEq

/-- Where the statement is given or the evidence taken. -/
inductive Proceeding where
  /-- 'krivični postupak koji se vodi po zakonu Bosne i Hercegovine', before the Court of BiH: also a 'sudski postupak' -/
  | criminal
  /-- another court proceeding before the institutions of BiH -/
  | otherCourt
  /-- 'prekršajni, upravni ili disciplinski postupak' before the institutions of BiH -/
  | misdemeanourAdministrativeDisciplinary
  deriving DecidableEq

structure Situation where
  /-- the person worked on is a 'svjedok ili vještak' -/
  witnessOrExpert : Bool
  proceeding : Proceeding
  means : Means
  /-- the aim is a false statement ('kako bi naveo na davanje lažnog iskaza') -/
  aimFalseStatement : Bool
  /-- the aim is to stop a statement or the taking of evidence -/
  aimPreventEvidence : Bool
  /-- the false statement is given ('navede na lažan iskaz') -/
  falseStatementGiven : Bool

/-- Čl. 236 st. 1: 'Ko svjedoka ili vještaka u sudskom, prekršajnom, upravnom ili disciplinskom postupku pred institucijama Bosne i
Hercegovine, silom, prijetnjom ili drugim oblikom prisile, ili obećanjem dara ili kakve druge koristi navede na lažan iskaz, kaznit će se
kaznom zatvora od šest mjeseci do pet godina.' All the proceedings of `Proceeding` are named. A benefit only given is not. -/
def preventingEvidence : Norm Situation Penalty where
  source := kz "čl. 236 st. 1, čl. 48 st. 1"
  scope s := s.witnessOrExpert = true ∧ s.means ≠ .offerOrGift ∧ s.aimFalseStatement = true ∧ s.falseStatementGiven = true
  deontic := .duty fun _ p => Prison 6 60 p

/-- Čl. 241 st. 1: 'Ko koristi fizičku silu, prijetnju, zastrašivanje ili obećava, nudi ili daje nedopuštenu korist, kako bi naveo na
davanje lažnog iskaza ili spriječio davanje iskaza ili izvođenje dokaza u krivičnom postupku koji se vodi po zakonu Bosne i Hercegovine,
kaznit će se kaznom zatvora od jedne do deset godina.' No result is asked for, nor that the other be a witness or expert. -/
def obstruction : Norm Situation Penalty where
  source := kz "čl. 241 st. 1, čl. 48 st. 1"
  scope s := s.proceeding = .criminal ∧ s.means ≠ .otherCompulsion ∧ (s.aimFalseStatement = true ∨ s.aimPreventEvidence = true)
  deontic := .permission fun _ p => Prison 12 120 p

/-- In a trial before the Court of BiH a friend of the accused threatens a witness, who then testifies falsely. -/
def witness : Situation :=
  { witnessOrExpert := true, proceeding := .criminal, means := .threat, aimFalseStatement := true, aimPreventEvidence := false
    falseStatementGiven := true }

/-- The same by the promise of a gift. -/
def witnessPromise : Situation := { witness with means := .promise }

/-- Only čl. 236: a witness in an administrative dispute. -/
def administrativeDispute : Situation := { witness with proceeding := .otherCourt }

/-- Only čl. 241: the witness is threatened and tells the truth. -/
def threatFails : Situation := { witness with falseStatementGiven := false }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled obstruction preventingEvidence ∧ ¬ Settled preventingEvidence obstruction :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := threatFails)
      (by simp [obstruction, threatFails, witness]) (by simp [preventingEvidence, threatFails, witness]))
    (not_moreSpecific_of (t := administrativeDispute)
      (by simp [preventingEvidence, administrativeDispute, witness]) (by simp [obstruction, administrativeDispute, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The threat brought a witness in a court proceeding to a false statement (čl. 236) and was used in criminal proceedings for that end
(čl. 241). Seven years of prison lie in the range of čl. 241 st. 1 and above that of čl. 236 st. 1. -/
theorem conflict : GenuineConflict obstruction preventingEvidence := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 84, ?_, ?_⟩, unsettled⟩
  · simp [obstruction, witness]
  · simp [preventingEvidence, witness]
  · simp [Prison]
  · simp [Prison]

/-- The same with a promised gift. -/
theorem conflict_promise : GenuineConflictAt obstruction preventingEvidence witnessPromise := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 84, ?_, ?_⟩, unsettled⟩
  · simp [obstruction, witnessPromise, witness]
  · simp [preventingEvidence, witnessPromise, witness]
  · simp [Prison]
  · simp [Prison]

/-- Control: a gift handed over without a promise is outside the words of čl. 236 st. 1, so nothing collides there. -/
theorem no_conflict_gift_only (s : Situation) (h : s.means = .offerOrGift) : ¬ GenuineConflictAt obstruction preventingEvidence s :=
  fun hg => hg.1.2.1.1.2.1 h

/-- Control: were the act two offences (čl. 53 st. 1), a sentence in each range would honour both. The finding reads it as one: the same
pressure on the same witness and the same harm to the finding of the truth in court. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 12 120 a ∧ Prison 6 60 b :=
  ⟨.prison 84, .prison 60, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3578CrossCheck
