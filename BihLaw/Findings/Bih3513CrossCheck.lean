import BihLaw.Defeasible

/-!
# BIH-3513, second formalization (MH-2511)

Written from the claim and the articles alone, before the first module was opened. Read: Ustav Bosansko-podrinjskog kantona
Goražde čl. 4, 15, 33, 33a; Ustav Bosne i Hercegovine čl. III st. 3, čl. VI, Amandman I; on the words, Pravila Ustavnog suda
Bosne i Hercegovine čl. 19 st. 1, 21.

Two readings of čl. 33a tač. c are possible, and both are formalized. *Literal*: the premier may file requests ('zahtjevi') with
the Court. *Conforming*: the item only says who acts for the canton in whatever proceedings the BiH Constitution opens to it
(for example an appeal, čl. VI st. 3 b). The conflict exists on the literal reading only (`no_conflict_if_conforming`). For the
literal one speaks the word 'zahtjev', which the Court's rules use for čl. VI/3.a) and c) and never for an appeal ('apelacija'),
and that representing the canton is already item a).
-/

namespace BihLaw.Findings.Bih3513CrossCheck

/-- In what capacity somebody turns to the Court. -/
inductive Applicant where
  | premierBPK
  | memberOfPresidency
  | chairOfCouncilOfMinisters
  /-- chair or deputy chair of a house of the Parliamentary Assembly -/
  | chairOfStateHouse
  /-- `n` of the `total` members of a house of the Parliamentary Assembly -/
  | membersOfStateHouse (n total : Nat)
  /-- `n` of the `total` members of a house of an entity's legislature -/
  | membersOfEntityHouse (n total : Nat)
  | court
  | other
  deriving DecidableEq

/-- The Court's jurisdictions in čl. VI st. 3. -/
inductive Proceeding where
  /-- tač. a: a dispute under the Constitution, conformity of an entity's constitution or law included -/
  | dispute
  /-- tač. b: appeal from a judgment -/
  | appeal
  /-- tač. c: question referred by a court -/
  | referral
  deriving DecidableEq

structure Situation where
  applicant : Applicant
  proceeding : Proceeding
  deriving DecidableEq

inductive Conduct where
  | file
  | refrain
  deriving DecidableEq

/-- Čl. VI st. 3 tač. a: "Sporove može pokrenuti član Predsjedništva, predsjedavajući Vijeća ministara, predsjedavajući, ili
njegov zamjenik, bilo kojeg doma Parlamentarne skupštine; jedna četvrtina članova/ delegata bilo kojeg doma Parlamentarne
skupštine, ili jedna četvrtina članova bilo kojeg doma zakonodavnog organa jednog entiteta." -/
def MayStart : Applicant → Prop
  | .memberOfPresidency | .chairOfCouncilOfMinisters | .chairOfStateHouse => True
  | .membersOfStateHouse n total | .membersOfEntityHouse n total => 0 < total ∧ total ≤ 4 * n
  | _ => False

def cantonSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution
    act := "Ustav Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04"
    article := "čl. 33a tač. c" }

def stateSource : Source :=
  { jurisdiction := .state, rank := .constitution
    act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. VI st. 3 tač. a" }

/-- Čl. 33a tač. c, literally: "Premijer Bosansko-podrinjskog kantona Goražde nadležan je za: … c) podnošenje zahtjeva Ustavnom
sudu Federacije i Ustavnom sudu Bosne i Hercegovine". Condition: the applicant is the premier. No kind of request is left out,
and no clause gives way to the BiH Constitution. -/
def premierPower : Norm Situation Conduct :=
  { source := cantonSource
    scope := fun s => s.applicant = .premierBPK
    deontic := .permission fun _ c => c = .file }

/-- The same item on the conforming reading: only where the BiH Constitution does not reserve the proceeding to others. -/
def premierPowerConforming : Norm Situation Conduct :=
  { premierPower with scope := fun s => s.applicant = .premierBPK ∧ s.proceeding = .appeal }

/-- Čl. VI st. 3 tač. a as a prohibition: a dispute is started by nobody but those listed. The list is read as closed: it sets
quarters and named offices, which would mean nothing if others could start disputes too, and the Court's rules refuse a
request filed by an unauthorised person (čl. 19 st. 1 tač. c). -/
def standing : Norm Situation Conduct :=
  { source := stateSource
    scope := fun s => s.proceeding = .dispute
    deontic := .duty fun s c => c = .file → MayStart s.applicant }

def witness : Situation := { applicant := .premierBPK, proceeding := .dispute }

/-- **BIH-3513, literal reading.** The premier of the canton files a request that starts a dispute under čl. VI st. 3 tač. a, for
instance on whether an entity's law conforms to the BiH Constitution. Čl. 33a tač. c counts it among the premier's powers; the
premier is not among those who may start a dispute. -/
theorem conflict : GenuineConflict premierPower standing :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      .file, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The BiH Constitution is the one to apply (čl. III st. 3 tač. b). -/
theorem state_constitution_prevails : PrevailsBy .superior standing premierPower :=
  ⟨.inr (.inl ⟨rfl, rfl, .inr (.inr ⟨_, rfl⟩)⟩), fun h => h⟩

/-- On the conforming reading the two never meet. -/
theorem no_conflict_if_conforming : ¬ GenuineConflict premierPowerConforming standing := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.proceeding = .appeal := ha.1.2
  have h2 : s.proceeding = .dispute := hb.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3513CrossCheck
