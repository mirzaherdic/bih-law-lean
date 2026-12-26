import BihLaw.Defeasible

/-!
# BIH-2662: second, independent formalization (MH-2306)

The director of the police of Tuzlanski kanton fined by a final judgment: dismissal is obligatory (čl. 68 tač. e)
against no legal consequence of a conviction after a fine (Krivični zakon FBiH čl. 117 st. 2).

Written from the claim and the articles in `corpus/` only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2662CrossCheck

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

/-- A convicted person and the office of director of the police administration. -/
structure Situation where
  /-- He or she is the "ravnatelj Uprave policije". -/
  isDirector : Bool
  /-- The mandate has not expired ("prije isteka mandata"). -/
  mandateRunning : Bool
  /-- The judgment is final ("pravomoćna", "pravosnažnost"). -/
  finalJudgment : Bool
  /-- The offence is one "propisan[o] zakonima u Federaciji" (Krivični zakon FBiH čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  sanction : Sanction
  /-- Another ground of čl. 68 exists: own request, lasting incapacity, failure to do the work, or final disciplinary
  responsibility for a graver breach (tač. a to d). -/
  otherGround : Bool
  deriving DecidableEq, Repr

/-- What is done about the office after the judgment: it ends, or it goes on. -/
structure Conduct where
  ends : Bool
  deriving DecidableEq, Repr

/-- Zakon o policijskim službenicima Tuzlanskog kantona, čl. 68 tač. e: "Nadležni organ koji imenuje ravnatelja Uprave policije razriješit će ga sa dužnosti
prije isteka mandata: … e) ukoliko je njemu izrečena pravomoćna kazna za kazneno djelo."

"Kazna" is read with Krivični zakon FBiH čl. 41 st. 1: prison, long-term prison and the fine. A suspended sentence only
"utvrđuje" a punishment and is a "mjera upozorenja" (čl. 59, 62 st. 1), so it is left out of this norm. The points a) to
e) are alternatives ("ili"): one suffices, and none leaves the appointing body a choice ("razriješit će ga"). -/
def dismissDirector : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski"
      rank := .law
      act := "Zakon o policijskim službenicima Tuzlanskog kantona"
      gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26"
      article := "čl. 68 tač. e" }
  scope := fun s =>
    s.isDirector = true ∧ s.mandateRunning = true ∧ s.finalJudgment = true ∧
      (s.sanction = .prison ∨ s.sanction = .longTermPrison ∨ s.sanction = .prisonWithFine ∨ s.sanction = .fine)
  deontic := .duty fun _ c => c.ends = true

/-- Krivični zakon FBiH čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju
izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."

* Which convictions: čl. 14 st. 1, "Odredbe Općeg dijela ovog zakona primjenjuju se prema učiniteljima svih krivičnih
  djela propisanih zakonima u Federaciji" (`offenceUnderFederationLaw`).
* When: čl. 119 st. 1, "danom pravosnažnosti presude" (`finalJudgment`).
* What may not follow: "prestanak vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim
  pravnim osobama" (čl. 118 st. 1 tač. a). čl. 117 st. 3 lets only a law attach it, and nothing in čl. 117 to 119 leaves room for
  a cantonal law to attach it to one of these sanctions.
* The clause forbids the end of the office **as a consequence of the conviction**; an end for which another ground
  exists (`otherGround`) stays lawful, so it is met either by no end or by an end on that other ground.
* Reading: a law that obliges a body to end the office because of the conviction alone attaches the consequence to
  the conviction, although a decision carries it out (čl. 117 st. 3: "nastupaju po sili zakona kojim su propisane"). -/
def noLegalConsequence : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Krivični zakon Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
      article := "čl. 117 st. 2; čl. 118 st. 1 tač. a" }
  scope := fun s =>
    s.finalJudgment = true ∧ s.offenceUnderFederationLaw = true ∧
      (s.sanction = .fine ∨ s.sanction = .courtAdmonition ∨ s.sanction = .suspendedSentence ∨
        s.sanction = .releasedFromPunishment)
  deontic := .duty fun s c => c.ends = true → s.otherGround = true

/-- A director in the middle of the mandate, fined by a final judgment for a light bodily injury (čl. 173 st. 1: "novčanom
kaznom ili kaznom zatvora do jedne godine"); no other ground for dismissal. -/
def finedDirector : Situation where
  isDirector := true
  mandateRunning := true
  finalJudgment := true
  offenceUnderFederationLaw := true
  sanction := .fine
  otherGround := false

/-- `finedDirector` falls under čl. 68 tač. e because a fine is a "kazna", and under čl. 117 st. 2 because the fine is what was
pronounced. The canton's law requires the dismissal; the Criminal Code forbids it, as no other ground exists. The norms
belong to two legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict dismissDirector noLegalConsequence := by
  refine ⟨finedDirector, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [dismissDirector, finedDirector])
  · exact Norm.applies_of_no_exceptions rfl (by simp [noLegalConsequence, finedDirector])
  · intro c h
    have := h.2 h.1
    simp [finedDirector] at this
  · exact unsettled_of_order_ne (by simp [dismissDirector, noLegalConsequence]) (fun h => h) (fun h => h)

/-- On this reading a suspended sentence is outside tač. e: there the two norms do not collide. -/
theorem suspended_not_covered (s : Situation) (h : s.sanction = .suspendedSentence) :
    ¬ dismissDirector.applies s := by
  intro ha
  have := ha.1
  simp [dismissDirector, h] at this

end BihLaw.Findings.Bih2662CrossCheck
