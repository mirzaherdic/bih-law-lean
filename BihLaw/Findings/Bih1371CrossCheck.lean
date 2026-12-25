import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1371, cross-check (MH-1324)

Second formalization, written without reading `BihLaw.Findings.Bih1371` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1324 and the texts in
`corpus/canton-unsko-sanski/zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-kantonu/` (USK law) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (FBiH law).

**The texts.** USK čl. 56 st. 2 b): "napuštanje posla u toku radnog vremena bez odobrenja ili iz neopravdanih razloga" is a light
breach; čl. 59 st. 1 a): for light breaches "izriču se disciplinske mjere: 1) opomena, 2) javna pismena opomena, 3) novčana
kazna do 10% od mjesečne plaće državnog službenika za period do tri mjeseca". FBiH čl. 53 st. 2 tač. 2: the same words, a
light breach; čl. 54 st. 1 tač. 1: "izriču se disciplinske mjere: - opomena, - javna opomena".

**Only 'bez odobrenja'.** Both laws add "ili iz neopravdanih razloga". Leaving without approval is enough under each, so that
alternative, an open term, is left out of both norms; both therefore cover a little less than their articles.

**Who.** The USK law governs "radno-pravni status državnih službenika i namještenika u organima uprave i upravnim
organizacijama Unsko-sanskog kantona" (čl. 1); the FBiH law the status of namještenici "u organima državne uprave
Federacije Bosne i Hercegovine …, kantona, grada i općina" (čl. 1). Both mean by namještenik a person doing the
supplementary or auxiliary work of the body (USK čl. 2 st. 2, 67; FBiH čl. 3, 6). USK čl. 93 extends that law to
municipal and other bodies "ako posebnim zakonom nije drugačije propisano"; those bodies are left out of the USK norm.

**The extension.** USK čl. 84 st. 1: "Odredbe ovog Zakona o državnim službenicima koje se odnose na … disciplinsku odgovornost …
primjenjuju se i na namještenike u organima državne službe, ako ovim Zakonom nije drugačije propisano." Part III of the
law (čl. 67 to 84) has no other rule on this for namještenici.

**FBiH čl. 53 st. 3.** "Teške povrede službene dužnosti namještenika predstavljaju povrede službene dužnosti utvrđene za
državne službenike u Zakonu o državnoj službi"; čl. 55 st. 2 of that law lists, without a degree, "kršenje pravila radne discipline u državnoj službi".
Read alone, st. 3 would make leaving work severe too. But st. 2 names exactly this conduct
as light for namještenici, and in one article the express narrower item is the exception to the general reference;
otherwise st. 2 tač. 2 would never apply. That is the reading taken; `no_collision_if_severe` shows what the other
would give. FBiH čl. 52 lets another law or a cantonal regulation establish breaches; it does not say that they may regrade a
breach the federal law itself grades.

**Priority.** The norms are of different legal orders, so *specialis* and *posterior* do not order them, and neither has a
clause giving way to the other (USK čl. 84 st. 1 speaks only of "ovim Zakonom"; FBiH čl. 2 gives way to nothing). FBiH
čl. 79 told the cantons to repeal their own laws on namještenici.
-/

namespace BihLaw.Findings.Bih1371CrossCheck

open BihLaw

/-- The level of the body that employs the namještenik. -/
inductive Level where
  | federal
  | canton
  | cityOrMunicipality
  deriving DecidableEq, Repr

/-- A person employed in a body of the civil service leaves work and is called to account. -/
structure Situation where
  level : Level
  /-- the person is a namještenik, not a civil servant -/
  namjestenik : Bool
  /-- the person left work during working hours -/
  leftInWorkingHours : Bool
  /-- with approval -/
  approved : Bool
  /-- the breach is the result of the person's fault (USK čl. 55 st. 1) -/
  atFault : Bool
  deriving DecidableEq, Repr

/-- What the disciplinary body pronounces. Fines: percent of the monthly pay, for so many months. -/
inductive Sanction where
  | warning
  | publicWarning
  | fine (percent months : Nat)
  /-- USK čl. 59 st. 1 b) 1): no part in public competitions, up to two years -/
  | barFromCompetitions
  /-- FBiH čl. 54 tač. 2: no pay rise, up to two years -/
  | noPayRise
  | lowerPost
  | dismissal
  deriving DecidableEq, Repr

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- "napuštanje posla u toku radnog vremena bez odobrenja" -/
def LeftWithoutApproval (s : Situation) : Prop := s.leftInWorkingHours = true ∧ s.approved = false

/-- USK čl. 59 st. 1 a) -/
def UskLight : Sanction → Prop
  | .warning | .publicWarning => True
  | .fine p m => p ≤ 10 ∧ m ≤ 3
  | _ => False

/-- FBiH čl. 54 st. 1 tač. 1 -/
def FbihLight : Sanction → Prop
  | .warning | .publicWarning => True
  | _ => False

/-- FBiH čl. 54 st. 1 tač. 2 -/
def FbihSevere : Sanction → Prop
  | .noPayRise | .dismissal => True
  | .fine p m => p ≤ 40 ∧ m ≤ 6
  | _ => False

/-- USK čl. 56 st. 2 b), 59 st. 1 a), 84 st. 1: "se mogu izreći" the measures for light breaches, a fine among them. -/
def cantonMeasures : Norm Situation Sanction :=
  { source := usk "čl. 56 st. 2 tač. b, čl. 59 st. 1, čl. 84 st. 1"
    enacted := 20170816
    scope := fun s => s.level = .canton ∧ s.namjestenik = true ∧ LeftWithoutApproval s ∧ s.atFault = true
    deontic := .permission fun _ c => UskLight c }

/-- FBiH čl. 53 st. 2 tač. 2, 54 st. 1 tač. 1, 1: any sanction for it is a warning or a public warning. -/
def federalMeasures : Norm Situation Sanction :=
  { source := fbih "čl. 53 st. 2 tač. 2, čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun s => s.namjestenik = true ∧ LeftWithoutApproval s
    deontic := .duty fun _ c => FbihLight c }

/-- A namještenik of a cantonal ministry leaves work during working hours without approval. -/
def witness : Situation :=
  { level := .canton, namjestenik := true, leftInWorkingHours := true, approved := false, atFault := true }

theorem unsettled : ¬ Settled cantonMeasures federalMeasures ∧ ¬ Settled federalMeasures cantonMeasures :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a namještenik of a cantonal ministry leaves work without approval. The canton's law allows a fine of 10 %
of the monthly pay for three months; the federal law allows only a warning or a public warning. -/
theorem conflict : GenuineConflict cantonMeasures federalMeasures :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ⟨rfl, rfl⟩, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .fine 10 3, ⟨by decide, by decide⟩, fun h => h⟩, unsettled⟩

/-- The reading not taken: čl. 53 st. 3 alone, leaving work a severe breach under the federal law too. -/
def federalIfSevere : Norm Situation Sanction :=
  { federalMeasures with source := fbih "čl. 53 st. 3, čl. 54 st. 1 tač. 2", deontic := .duty fun _ c => FbihSevere c }

/-- Control: on that reading the canton's fine is within the federal one (40 %, six months). -/
theorem no_collision_if_severe (p m : Nat) (h : UskLight (.fine p m)) : FbihSevere (.fine p m) :=
  ⟨Nat.le_trans h.1 (by decide), Nat.le_trans h.2 (by decide)⟩

/-- Control: leaving with approval is no breach under either. -/
theorem no_collision_approved : ¬ Collide cantonMeasures federalMeasures { witness with approved := true } :=
  fun h => absurd h.1.1.2.2.1.2 (by decide)

end BihLaw.Findings.Bih1371CrossCheck
