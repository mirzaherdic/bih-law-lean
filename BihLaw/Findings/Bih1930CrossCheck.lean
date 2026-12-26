import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1930, cross-check (MH-1744)

Second formalization, written without reading `BihLaw.Findings.Bih1930` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1744 and the texts in `corpus/`.

**Who is bound.** FBiH čl. 1: "u federalnim i kantonalnim organima uprave, općinskim i gradskim službama za upravu i upravnim
organizacijama, te u zakonodavnim i izvršnim organima vlasti i njihovim stručnim i drugim službama i tijelima, kao i pravnim
licima sa javnim ovlaštenjima i drugim pravnim licima javnog karaktera". Canton čl. 1: "u tijelima uprave i upravnim
organizacijama županije, grada i općine, gradskim i općinskim službama za upravu, institucijama osnovanim županijskim propisom,
županijskim, gradskim i općinskim javnim poduzećima i pravnim osobama s javnim ovlastima"; čl. 2 adds the legislative and
executive bodies. A cantonal body is under both. The federal law on the administration (35/05) čl. 153 has the federal minister
regulate office work in cantonal bodies too; the cantonal law čl. 131 st. 4 has the cantonal minister do so. Neither rulebook
gives way to the other in its text.

**The texts.**

* FBiH čl. 85 st. 2, 4: "Predmeti i akti stavljeni u arhivu izdaju se iz arhive isključivo uz revers."; "Ako predmetu koji je
  stavljen u arhivu treba radi združivanja (kompletiranja) priključiti akte primljene poslije njegovog arhiviranja, taj predmet
  izdaje se bez reversa i nakon združivanja ponovo vraća u arhivu."
* Canton čl. 94 st. 2: "Predmeti odloženi u pismohrani izdaju se iz pismohrane samo uz izdavanje priznanice, …". No other
  paragraph, and no article on joining documents (čl. 55), takes late documents out of it.

**Readings.** 'Arhiva' (FBiH čl. 4 tač. j) and 'pismohrana' (canton čl. 5 tač. b) are the same part of the registry; 'revers' and
'priznanica' are the same receipt (forms 18 and 16). Both speak of a file *issued* from the archive, so `issued` is a condition of
both: a document put into the file inside the archive, with nothing issued, is under neither.

**Files under older rules.** Files registered before each rulebook began to apply are finished under the older rules (FBiH čl. 98,
applied from 1. 1. 2020; canton čl. 107, in force on the thirtieth day after 15. 1. 2021). `registered` keeps them out.
-/

namespace BihLaw.Findings.Bih1930CrossCheck

open BihLaw

/-- Who carries on the office work. -/
inductive Body where
  | federalBody
  | cantonalAdministration
  | cityOrMunicipalService
  | legislativeOrExecutive
  | cantonalInstitution
  | publicEnterprise
  | withPublicPowers
  | privatePerson
  deriving Repr, DecidableEq

/-- FBiH čl. 1. Institutions and public enterprises are read as 'druga pravna lica javnog karaktera' (35/05 čl. 145 st. 1 names
'javna preduzeća i javne ustanove'). -/
def Body.federalRulebook (b : Body) : Prop := b ≠ .privatePerson

/-- Canton čl. 1 and 2, for a body of the canton, its cities and municipalities. -/
def Body.cantonalRulebook (b : Body) : Prop := b ≠ .privatePerson ∧ b ≠ .federalBody

/-- The file was registered once the FBiH rulebook applied (čl. 98, 100). -/
def federalFrom : Nat := 20200101

/-- The file was registered once the cantonal rulebook was in force (čl. 107, 109). -/
def cantonalFrom : Nat := 20210214

/-- A file and its issue from the archive. -/
structure Situation where
  body : Body
  /-- day the file was registered, `YYYYMMDD` -/
  registered : Nat
  /-- the file is in the archive ('stavljen u arhivu', 'odložen u pismohrani') -/
  archived : Bool
  /-- the file is issued from the archive -/
  issued : Bool
  /-- it is issued to have documents received after its archiving joined to it (FBiH čl. 85 st. 4) -/
  toJoinLateDocuments : Bool
  deriving Repr, DecidableEq

/-- How the file is issued. -/
inductive Issue where
  | withReceipt
  | withoutReceipt
  deriving Repr, DecidableEq

/-- FBiH čl. 85 st. 4, as a permission: the file may be issued without a receipt. -/
def federal : Norm Situation Issue where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 96/19, 91/23", article := "čl. 85 st. 4" }
  scope s := s.body.federalRulebook ∧ federalFrom ≤ s.registered ∧ s.archived = true ∧ s.issued = true ∧
    s.toJoinLateDocuments = true
  deontic := .permission fun _ c => c = .withoutReceipt

/-- Canton čl. 94 st. 2: a file is issued only against a receipt. -/
def cantonal : Norm Situation Issue where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
      act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article := "čl. 94 st. 2" }
  scope s := s.body.cantonalRulebook ∧ cantonalFrom ≤ s.registered ∧ s.archived = true ∧ s.issued = true
  deontic := .duty fun _ c => c = .withReceipt

/-- A cantonal ministry's file registered in 2024 and archived; a document for it arrives later, and the file is issued so that the
document can be joined to it. -/
def witness : Situation := ⟨.cantonalAdministration, 20240301, true, true, true⟩

/-- The witness falls under FBiH čl. 85 st. 4 (issued to join a document received after archiving) and under canton čl. 94 st. 2
(a file issued from the archive). The first lets it go without a receipt, the second forbids that. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.federalRulebook], by decide, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.cantonalRulebook], by decide, rfl, rfl⟩,
      .withoutReceipt, rfl, by intro h; cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The stricter reading of 'izdaje se bez reversa': no receipt is to be written. -/
def federalAsDuty : Norm Situation Issue :=
  { federal with deontic := .duty fun _ c => c = .withoutReceipt }

/-- The conflict does not rest on reading st. 4 as a permission: read as a duty it collides too. -/
theorem conflict_as_duty : GenuineConflict federalAsDuty cantonal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.federalRulebook], by decide, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.cantonalRulebook], by decide, rfl, rfl⟩, by
      intro c h
      have h1 : c = Issue.withoutReceipt := h.1
      have h2 : c = Issue.withReceipt := h.2
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a file issued for any other purpose is not under st. 4, and nothing collides. -/
theorem no_collision_other_purpose (s : Situation) (h : s.toJoinLateDocuments = false) : ¬ Collide federal cantonal s := by
  intro hc
  have h1 : s.toJoinLateDocuments = true := hc.1.1.2.2.2.2
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih1930CrossCheck
