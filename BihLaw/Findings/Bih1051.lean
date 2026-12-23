import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1051: who appoints and dismisses the director of the Zeničko-dobojski kanton health insurance institute: the governing board with the Government's consent (ZDK Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje čl. 15 st. 1 alineja 11) vs the cantonal government (FBiH Zakon o zdravstvenom osiguranju čl. 105 st. 2)

Formalized in MH-917.

Canton: Službene novine Zeničko-dobojskog kantona 11/97 with 2/98 and 11/98 applied. Federation: Službene novine Federacije
BiH 30/97 with 7/02, 70/08, 48/11, 36/18 and 61/22 applied. No official consolidated text of either.

**Does the cantonal law still govern?** Yes, for the reasons given in `BihLaw.Findings.Bih1050`: federal čl. 128 ended the
earlier regulations on health insurance, not the acts founding the institutes that čl. 15, 120, 121 and 123 presuppose, and
the Assembly amended the law, čl. 15 included, after that date.

**Relation to BIH-1050.** Čl. 17 of the cantonal law has said the same as the federal rule since 2/98. That does not take
alineja 11 out of the act: no priority rule settles the two within it, so the alineja is still law and collides with the
federal rule on its own.

Modelling choices.
* Situation: the director of a cantonal institute is to be appointed or dismissed, on the cantonal minister's proposal
  ('na prijedlog ministra zdravlja'; 'na prijedlog kantonalnog ministra').
* Conduct: the organ that issues the act, and the Government's consent; one act has one author (as in BIH-0292). Reading:
  'imenuje i razriješava' is the act itself, not its preparation (`Reading.appointment`, reasons in BIH-1050); on the other
  reading nothing collides (`no_collision_preparatory`).
* Two legal orders; neither article yields to the other: `unsettled_of_order_ne`. No constitutional priority clause is
  encoded (as in BIH-0458).
-/

namespace BihLaw.Findings.Bih1051

open BihLaw

/-- The director of the canton's institute is to be appointed or dismissed. -/
structure Case where
  /-- The cantonal minister of health has made the proposal. -/
  ministerProposed : Bool
  deriving Repr

inductive Organ where
  | governingBoard
  | cantonalGovernment
  deriving DecidableEq, Repr

/-- How the director is appointed or dismissed. -/
structure Act where
  issuedBy : Organ
  /-- The governing board has taken a decision on it. -/
  boardDecided : Bool
  /-- The cantonal government has consented to the board's decision. -/
  governmentConsents : Bool
  deriving Repr

/-- What the board's 'imenuje i razriješava' is: the act itself, or a decision preparing another organ's act. -/
inductive Reading where
  | appointment
  | preparatory
  deriving DecidableEq, Repr

/-- ZDK čl. 15 st. 1 alineja 11: "Upravni odbor Zavoda: … imenuje i razriješava direktora Zavoda na prijedlog ministra
zdravlja uz saglasnost Vlade". Condition: the minister's proposal. Compliant on `.appointment`: the board issues the act,
with the Government's consent. -/
def cantonal (r : Reading) : Norm Case Act :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje",
        gazette := "Službene novine Zeničko-dobojskog kantona 11/97, 2/98, 11/98",
        article := "čl. 15 st. 1 alineja 11" }
    enacted := 19970826
    scope := fun s => s.ministerProposed = true
    deontic := .duty fun _ c => match r with
      | .appointment => c.issuedBy = .governingBoard ∧ c.governmentConsents = true
      | .preparatory => c.boardDecided = true ∧ c.governmentConsents = true }

/-- FBiH čl. 105 st. 2: "Direktora kantonalnog zavoda osiguranja imenuje i razrješava vlada kantona na prijedlog kantonalnog
ministra." Condition: the minister's proposal. Compliant: the cantonal government issues the act. -/
def federal : Norm Case Act :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22",
        article := "čl. 105 st. 2" }
    enacted := 19980102
    scope := fun s => s.ministerProposed = true
    deontic := .duty fun _ c => c.issuedBy = .cantonalGovernment }

/-- The two collide whenever the minister has made a proposal. -/
theorem collide_of (s : Case) (h : s.ministerProposed = true) : Collide (cantonal .appointment) federal s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h1, h2⟩
  exact Organ.noConfusion (h1.1.symm.trans h2)

/-- The witness in words: the cantonal minister of health proposes a director for the institute. The cantonal alineja has the
governing board appoint, the Government consenting; the federal law has the Government appoint. One act, one author; two
legal orders, neither norm yields. -/
theorem conflict : GenuineConflict (cantonal .appointment) federal :=
  ⟨⟨true⟩, collide_of ⟨true⟩ rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the board's decision only prepares the Government's act, both can always be honoured. -/
theorem no_collision_preparatory (s : Case) : ¬ Collide (cantonal .preparatory) federal s := by
  intro ⟨_, _, h⟩
  exact h ⟨.cantonalGovernment, true, true⟩ ⟨⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih1051
