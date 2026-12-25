import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1376, cross-check (MH-1324)

Second formalization, written without reading `BihLaw.Findings.Bih1376` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1324 and the texts in
`corpus/canton-unsko-sanski/zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-kantonu/` (USK law) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (FBiH law).

**The texts.** USK čl. 80 st. 8: "Sadržaj i način polaganja stručnog ispita namještenika uređuje se propisom koji donosi ministar
pravosuđa uz prethodno pribavljeno mišljenje Federalnog ministarstva pravde"; čl. 81: "Namještenici srednje i više školske spreme
iz organa državne službe stručni ispit polažu pred kantonalnom komisijom za polaganje stručnog ispita koju imenuje ministar
pravosuđa." FBiH čl. 31 st. 2: "Namještenici više školske spreme iz organa državne službe na svim nivoima vlasti u Federaciji i
namještenici srednje školske spreme iz federalnih i kantonalnih organa državne službe stručni ispit polažu pred komisijom koju
imenuje federalni ministar pravde, a namještenici srednje školske spreme iz općinskih i gradskih organa … koju imenuje rukovodilac
kantonalnog organa uprave nadležnog za poslove uprave"; čl. 32 st. 6: "Sadržaj i način polaganja … uređuje se propisom
federalnog ministra pravde."

**Who must sit it.** Namještenici on posts with 'dopunski poslovi osnovne djelatnosti' (USK čl. 80 st. 1; FBiH čl. 31 st. 1).
"Ministar pravosuđa" in the USK law is the canton's: čl. 80 st. 8 sets the federal ministry beside that minister. The federal ministry's
prior opinion does not make the regulation the federal minister's.

**One exam.** The exam each law speaks of is one ('stručni ispit'), sat before one commission under one regulation. The
conduct is that exam. A second exam would not help: neither law counts the other's as the exam it requires. The two halves
of the claim collide each alone (`conflict_content`, `conflict_commission`).

**Who.** The USK law governs "radno-pravni status državnih službenika i namještenika u organima uprave i upravnim
organizacijama Unsko-sanskog kantona" (čl. 1); the FBiH law the status of namještenici "u organima državne uprave
Federacije Bosne i Hercegovine …, kantona, grada i općina" (čl. 1). Both mean by namještenik a person doing the
supplementary or auxiliary work of the body (USK čl. 2 st. 2, 67; FBiH čl. 3, 6). USK čl. 93 extends that law to
municipal and other bodies "ako posebnim zakonom nije drugačije propisano"; those bodies are left out of the USK norm.

**Priority.** The norms are of different legal orders, so *specialis* and *posterior* do not order them, and neither has a
clause giving way to the other (USK čl. 84 st. 1 speaks only of "ovim Zakonom"; FBiH čl. 2 gives way to nothing). FBiH
čl. 79 told the cantons to repeal their own laws on namještenici.
-/

namespace BihLaw.Findings.Bih1376CrossCheck

open BihLaw

/-- The level of the body that employs the namještenik. -/
inductive Level where
  | federal
  | canton
  | cityOrMunicipality
  deriving DecidableEq, Repr

inductive Schooling where
  /-- srednja školska sprema -/
  | secondary
  /-- viša školska sprema -/
  | higher
  deriving DecidableEq, Repr

/-- A person employed in a body of the civil service who is to sit the professional exam. -/
structure Situation where
  level : Level
  /-- the person is a namještenik, not a civil servant -/
  namjestenik : Bool
  schooling : Schooling
  /-- the post is one with 'dopunski poslovi osnovne djelatnosti' -/
  supplementaryWork : Bool
  deriving DecidableEq, Repr

inductive Authority where
  | federalMinisterOfJustice
  | cantonalMinisterOfJustice
  /-- "rukovodilac kantonalnog organa uprave nadležnog za poslove uprave" -/
  | headOfCantonalAdministrationBody
  deriving DecidableEq, Repr

/-- How the exam is held. -/
structure Exam where
  /-- who issued the regulation on its content and manner -/
  regulatedBy : Authority
  /-- who appointed the commission -/
  commissionBy : Authority
  deriving DecidableEq, Repr

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- USK čl. 80 st. 1: namještenici on posts with supplementary work must sit the exam; čl. 1: of cantonal bodies. -/
def CantonScope (s : Situation) : Prop :=
  s.level = .canton ∧ s.namjestenik = true ∧ s.supplementaryWork = true

/-- FBiH čl. 31 st. 1 and čl. 1: the same persons at every level. -/
def FederalScope (s : Situation) : Prop :=
  s.namjestenik = true ∧ s.supplementaryWork = true

/-- FBiH čl. 31 st. 2: who appoints the commission. -/
def federalCommission (s : Situation) : Authority :=
  if s.schooling = .secondary ∧ s.level = .cityOrMunicipality then .headOfCantonalAdministrationBody
  else .federalMinisterOfJustice

/-- USK čl. 80 st. 8. -/
def cantonContent : Norm Situation Exam :=
  { source := usk "čl. 80 st. 8", enacted := 20170816, scope := CantonScope
    deontic := .duty fun _ c => c.regulatedBy = .cantonalMinisterOfJustice }

/-- USK čl. 81: for secondary and higher schooling, the only two kinds namještenici have. -/
def cantonCommission : Norm Situation Exam :=
  { source := usk "čl. 81", enacted := 20170816, scope := CantonScope
    deontic := .duty fun _ c => c.commissionBy = .cantonalMinisterOfJustice }

/-- FBiH čl. 32 st. 6, for the namještenici of čl. 31 st. 1 and 2. -/
def federalContent : Norm Situation Exam :=
  { source := fbih "čl. 32 st. 6", enacted := 20050816, scope := FederalScope
    deontic := .duty fun _ c => c.regulatedBy = .federalMinisterOfJustice }

/-- FBiH čl. 31 st. 2. -/
def federalCommissionRule : Norm Situation Exam :=
  { source := fbih "čl. 31 st. 2", enacted := 20050816, scope := FederalScope
    deontic := .duty fun s c => c.commissionBy = federalCommission s }

/-- USK čl. 80 st. 8 and 81 together. -/
def cantonExam : Norm Situation Exam :=
  { source := usk "čl. 80 st. 8, čl. 81", enacted := 20170816, scope := CantonScope
    deontic := .duty fun _ c =>
      c.regulatedBy = .cantonalMinisterOfJustice ∧ c.commissionBy = .cantonalMinisterOfJustice }

/-- FBiH čl. 31 st. 2 and 32 st. 6 together. -/
def federalExam : Norm Situation Exam :=
  { source := fbih "čl. 31 st. 2, čl. 32 st. 6", enacted := 20050816, scope := FederalScope
    deontic := .duty fun s c =>
      c.regulatedBy = .federalMinisterOfJustice ∧ c.commissionBy = federalCommission s }

/-- A namještenik with secondary schooling on a post with supplementary work in a cantonal ministry. -/
def witness : Situation :=
  { level := .canton, namjestenik := true, schooling := .secondary, supplementaryWork := true }

theorem unsettled : ¬ Settled cantonExam federalExam ∧ ¬ Settled federalExam cantonExam :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The content alone: one regulation cannot be issued by both ministers. -/
theorem conflict_content : GenuineConflict cantonContent federalContent :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The commission alone. -/
theorem conflict_commission : GenuineConflict cantonCommission federalCommissionRule :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The witness: a namještenik with secondary schooling in a cantonal ministry, on a post for which the exam is required.
The canton's law wants the exam regulated, and its commission appointed, by the cantonal minister of justice, the federal
law by the federal minister. -/
theorem conflict : GenuineConflict cantonExam federalExam :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => absurd (h.1.1.symm.trans h.2.1) (by decide)⟩, unsettled⟩

/-- Control: for auxiliary work no exam is required, and nothing collides. -/
theorem no_collision_auxiliary : ¬ Collide cantonExam federalExam { witness with supplementaryWork := false } :=
  fun h => absurd h.1.1.2.2 (by decide)

end BihLaw.Findings.Bih1376CrossCheck
