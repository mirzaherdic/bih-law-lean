import BihLaw.Defeasible

/-!
# BIH-2656, second formalization (MH-2304)

Written from the claim and the corpus text only, before the first module was opened.

In Bosansko-podrinjski kanton the teaching council dismisses a dean finally convicted of any criminal offence. The FBiH
Krivični zakon lets no legal consequence follow a conviction to a fine, a judicial admonition or a suspended sentence, or
one that releases the offender from punishment.
-/

namespace BihLaw.Findings.Bih2656CrossCheck

/-- What the court imposed for the offence as the main sanction (KZ čl. 41, 62, 117 st. 2). -/
inductive Sanction where
  | prison
  | longTermPrison
  | fine
  | judicialAdmonition
  | suspendedSentence
  | releasedFromPunishment
  deriving DecidableEq

structure Situation where
  /-- The institution is in the area of the canton (Закон о високом образовању čl. 1). -/
  institutionInCanton : Bool
  /-- The convicted person is the dean of a faculty, academy or college that is a unit of the university (čl. 71 st. 1). -/
  isDean : Bool
  /-- The period of appointment has not expired. -/
  mandateRunning : Bool
  convicted : Bool
  judgmentFinal : Bool
  /-- A reasoned request for dismissal was made by one of those čl. 72 st. 3 names. -/
  requestMade : Bool
  /-- The rector agrees to the dismissal (čl. 70 st. 3 tač. д). -/
  rectorAgrees : Bool
  /-- The offence is laid down by a law in the Federation (KZ čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  sanction : Sanction

/-- What happens to the office because of the conviction. Other grounds for dismissal are not this conduct. -/
inductive Conduct where
  /-- The council decides on dismissal for the conviction. -/
  | dismissedForConviction
  /-- The office ends for the conviction by force of law, without a decision. -/
  | endsByForceOfLaw
  | staysInOffice
  deriving DecidableEq

/-- Закон о високом образовању čl. 72 st. 2 tač. a: "Научно-наставно, односно умјетничко-наставно вијеће доноси одлуку о
разрјешењу декана и прије истека периода на који је изабран односно именован: а) ако буде правоснажно осуђен за
кривично дјело". The council 'доноси одлуку', while the senate 'може донијети одлуку' on the rector (čl. 60 st. 2): it has no
choice. No kind of offence or sentence is named. The request (st. 3) and the rector's consent (čl. 70 st. 3 tač. д: "бира,
именује и разрјешава декана факултета уз сагласност ректора") are conditions of the decision. `enacted`: 3/26 of
19 February 2026, in force on the eighth day after publication (čl. 161). -/
def deanDismissed : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Bosansko-podrinjski"
    rank := .law
    act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26"
    article := "čl. 72 st. 2 tač. a" }
  enacted := 20260227
  scope s := s.institutionInCanton = true ∧ s.isDean = true ∧ s.mandateRunning = true ∧ s.convicted = true ∧
    s.judgmentFinal = true ∧ s.requestMade = true ∧ s.rectorAgrees = true
  deontic := .duty fun _ c => c = .dismissedForConviction

/-- The sanctions after which KZ čl. 117 st. 2 lets no legal consequence follow. -/
def Sanction.excludesConsequences : Sanction → Prop
  | .prison | .longTermPrison => False
  | .fine | .judicialAdmonition | .suspendedSentence | .releasedFromPunishment => True

def criminalCode : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := "čl. 117 st. 2; čl. 118 st. 1 tač. a"

/-- Where KZ čl. 117 st. 2 applies: a final conviction, for an offence of a law in the Federation (čl. 14 st. 1), to one of the
sanctions it names. -/
def codeScope (s : Situation) : Prop :=
  s.convicted = true ∧ s.judgmentFinal = true ∧ s.offenceUnderFederationLaw = true ∧ s.sanction.excludesConsequences

/-- KZ FBiH čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne." Čl. 118 st. 1 tač. a names among them
"prestanak vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim pravnim osobama"; a
faculty belongs to an 'ustanova', a legal person (čl. 2 st. 18). Čl. 118 describes the consequence by what the person loses, so a
dismissal the council must decide because of the conviction alone is read as one too. `enacted`: 1 August 2003 (čl. 421). -/
def noConsequence : Norm Situation Conduct where
  source := criminalCode
  enacted := 20030801
  scope := codeScope
  deontic := .duty fun _ c => c = .staysInOffice

/-- The narrower reading, after čl. 117 st. 3 ("nastupaju po sili zakona kojim su propisane"): only an end of office by force of
law is a legal consequence, and a dismissal by decision is not. -/
def noConsequenceByForceOfLaw : Norm Situation Conduct :=
  { noConsequence with deontic := .duty fun _ c => c ≠ .endsByForceOfLaw }

/-- A serving dean finally given a suspended sentence for an offence of the Krivični zakon FBiH; the founder asks for the
dismissal and the rector agrees. -/
def witness : Situation where
  institutionInCanton := true
  isDean := true
  mandateRunning := true
  convicted := true
  judgmentFinal := true
  requestMade := true
  rectorAgrees := true
  offenceUnderFederationLaw := true
  sanction := .suspendedSentence

/-- Wherever both norms govern, they collide. -/
theorem collide_of_applies {s : Situation} (ha : deanDismissed.applies s) (hb : noConsequence.applies s) :
    Collide deanDismissed noConsequence s :=
  ⟨ha, hb, fun _ h => by have := h.1.symm.trans h.2; cases this⟩

/-- A dean in Bosansko-podrinjski kanton receives a suspended sentence by a final judgment for an offence under the
Federation's criminal law. The council must dismiss, since čl. 72 st. 2 tač. a asks only for a final conviction; KZ čl. 117 st. 2 says
that no loss of office can follow a suspended sentence. The laws are of different legal orders and neither yields, so no rule
reconciles them. -/
theorem conflict : GenuineConflict deanDismissed noConsequence :=
  ⟨witness,
    collide_of_applies
      (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩)
      (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, trivial⟩),
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- Control: after a prison sentence that is not suspended nothing collides. -/
theorem no_collision_after_prison {s : Situation} (h : s.sanction = .prison ∨ s.sanction = .longTermPrison) :
    ¬ Collide deanDismissed noConsequence s := by
  intro hc
  have hs := hc.2.1.1.2.2.2
  rcases h with h | h <;> rw [h] at hs <;> exact hs

/-- Control: on the narrower reading, which leaves dismissals by decision outside čl. 117, nothing collides. -/
theorem no_conflict_if_only_by_force_of_law : ¬ GenuineConflict deanDismissed noConsequenceByForceOfLaw := by
  intro ⟨_, hc, _⟩
  exact hc.2.2 .dismissedForConviction ⟨rfl, by intro h; cases h⟩

end BihLaw.Findings.Bih2656CrossCheck
