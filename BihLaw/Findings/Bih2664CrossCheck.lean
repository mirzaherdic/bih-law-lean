import BihLaw.Defeasible

/-!
# BIH-2664: second, independent formalization (MH-2306)

A police officer of Županija Posavska found guilty of giving a bribe: dismissal is the obligatory disciplinary penalty
(čl. 119 st. 10) against no legal consequence of a conviction after a fine or a suspended sentence (Krivični zakon FBiH
čl. 117 st. 2).

Written from the claim and the articles in `corpus/` only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2664CrossCheck

/-- What the final judgment pronounced (Krivični zakon FBiH čl. 41 st. 1: the punishments are "kazna zatvora",
"kazna dugotrajnog zatvora" and "novčana kazna"; čl. 59: the "mjere upozorenja" are "sudska opomena" and "uvjetna
osuda"; čl. 52: release from punishment). A fine beside a prison sentence (čl. 41 st. 2, "sporedna kazna") is its
own case, so that no result rests on it. -/
inductive Sanction where
  | prison
  | longTermPrison
  | prisonWithFine
  | fine
  | suspendedSentence
  | courtAdmonition
  | releasedFromPunishment
  deriving DecidableEq, Repr

/-- The offences of čl. 119 st. 10 tač. a to d, and any other. -/
inductive Offence where
  | takingBribe
  | givingBribe
  | takingRewardForInfluence
  | givingRewardForInfluence
  | other
  deriving DecidableEq, Repr

/-- A police officer found guilty by a court, before the disciplinary commission. -/
structure Situation where
  /-- Employed in the Uprava policije with police powers (čl. 2 st. 1, 2). -/
  policeOfficer : Bool
  /-- The disciplinary procedure was carried out and the officer declared responsible (čl. 116 st. 2, čl. 118, čl. 120 st. 1):
  the commission is at the choice of the penalty. -/
  disciplinaryResponsibility : Bool
  offence : Offence
  /-- The judgment is final ("pravomoćna", "pravosnažnost"). -/
  finalJudgment : Bool
  /-- The offence is one "propisan[o] zakonima u Federaciji" (Krivični zakon FBiH čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  sanction : Sanction
  /-- A ground for dismissal that does not rest on the court's finding exists: čl. 119 st. 8 (an intentional or grossly
  negligent graver breach under čl. 114 st. 1 tač. m to e1 without mitigating circumstances), st. 9 (60 points), the
  commission's own choice of that penalty under st. 2 tač. c, or čl. 129. -/
  otherGround : Bool
  deriving DecidableEq, Repr

/-- What is done about the employment after the judgment: it ends, or it goes on. -/
structure Conduct where
  ends : Bool
  deriving DecidableEq, Repr

/-- Zakon o policijskim službenicima Županije Posavske čl. 119 st. 10: "Obvezna stegovna kazna prestanak radnog odnosa
izriče se ako je policijskom službeniku pravomoćnom sudskom presudom utvrđena krivnja za slijedeća kaznena djela: a)
primanje dara i drugih oblika koristi; b) davanja dara i drugih oblika koristi; c) primanje nagrade ili drugog oblika
koristi za trgovinu utjecajem; d) davanje nagrade ili drugog oblika."

"Utvrđena krivnja" asks for the finding of guilt and names no punishment, unlike st. 11 ("na kaznu zatvora od tri mjeseca
ili težu kaznu"): every sanction meets it. The penalty is "obvezna", without the mitigating circumstances of st. 8. -/
def mandatoryDismissal : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Posavski"
      rank := .law
      act := "Zakon o policijskim službenicima Županije Posavske"
      gazette := "Narodne novine Županije Posavske 17/25"
      article := "čl. 119 st. 10" }
  scope := fun s =>
    s.policeOfficer = true ∧ s.disciplinaryResponsibility = true ∧ s.finalJudgment = true ∧
      (s.offence = .takingBribe ∨ s.offence = .givingBribe ∨ s.offence = .takingRewardForInfluence ∨
        s.offence = .givingRewardForInfluence)
  deontic := .duty fun _ c => c.ends = true

/-- Krivični zakon FBiH čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju
izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."

* Which convictions: čl. 14 st. 1, "Odredbe Općeg dijela ovog zakona primjenjuju se prema učiniteljima svih krivičnih
  djela propisanih zakonima u Federaciji" (`offenceUnderFederationLaw`).
* When: čl. 119 st. 1, "danom pravosnažnosti presude" (`finalJudgment`).
* What may not follow: "prestanak zaposlenja ili prestanak vršenja određenog zvanja, poziva ili zanimanja" (čl. 118 st. 1 tač. b). čl. 117 st. 3 lets only a law attach it, and nothing in čl. 117 to 119 leaves room for
  a cantonal law to attach it to one of these sanctions.
* The clause forbids the end of the employment **as a consequence of the conviction**; an end for which another ground
  exists (`otherGround`) stays lawful, so it is met either by no end or by an end on that other ground.
* Reading: a law that obliges a body to end the employment because of the conviction alone attaches the consequence to
  the conviction, although a decision carries it out (čl. 117 st. 3: "nastupaju po sili zakona kojim su propisane"). -/
def noLegalConsequence : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Krivični zakon Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
      article := "čl. 117 st. 2; čl. 118 st. 1 tač. b" }
  scope := fun s =>
    s.finalJudgment = true ∧ s.offenceUnderFederationLaw = true ∧
      (s.sanction = .fine ∨ s.sanction = .courtAdmonition ∨ s.sanction = .suspendedSentence ∨
        s.sanction = .releasedFromPunishment)
  deontic := .duty fun s c => c.ends = true → s.otherGround = true

/-- An officer fined by a final judgment for giving a bribe (Krivični zakon FBiH čl. 381 st. 2: "kaznit će se novčanom kaznom
ili kaznom zatvora do tri godine"), with mitigating circumstances and few points, so that only st. 10 requires dismissal. -/
def finedForBribe : Situation where
  policeOfficer := true
  disciplinaryResponsibility := true
  offence := .givingBribe
  finalJudgment := true
  offenceUnderFederationLaw := true
  sanction := .fine
  otherGround := false

/-- The commission must dismiss `finedForBribe` for the court's finding of guilt alone, and čl. 117 st. 2 forbids the end of
employment as a consequence of a conviction that brought only a fine. The result rests on the reading stated at
`noLegalConsequence`: st. 10 is a consequence of the conviction although it has the form of a disciplinary penalty. -/
theorem conflict : GenuineConflict mandatoryDismissal noLegalConsequence := by
  refine ⟨finedForBribe, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [mandatoryDismissal, finedForBribe])
  · exact Norm.applies_of_no_exceptions rfl (by simp [noLegalConsequence, finedForBribe])
  · intro c h
    have := h.2 h.1
    simp [finedForBribe] at this
  · exact unsettled_of_order_ne (by simp [mandatoryDismissal, noLegalConsequence]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih2664CrossCheck
