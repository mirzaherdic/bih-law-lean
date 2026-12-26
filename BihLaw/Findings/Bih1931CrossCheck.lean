import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1931, cross-check (MH-1744)

Second formalization, written without reading `BihLaw.Findings.Bih1931` or the finding's explanation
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

* FBiH čl. 85 st. 2, 3: "Predmeti i akti stavljeni u arhivu izdaju se iz arhive isključivo uz revers."; "Reversi se čuvaju u
  posebnom fasciklu, a po povratku predmeta, odnosno akta, revers se poništava i vraća službeniku koji ga je potpisao." St. 4: a
  file issued to join late documents goes out without a receipt.
* Canton čl. 94 st. 2: "… samo uz izdavanje priznanice, koja se nakon izdavanja ulaže na mjesto gdje bi se trebao nalaziti izdani
  predmet, a po povratku predmeta, priznanica se poništava i vraća uposleniku koji ju je potpisao, a preslika iste se ostavlja u
  predmetu."

**Readings.** 'Revers' and 'priznanica' are the same signed receipt (forms 18 and 16). Each article means the one signed receipt:
it is cancelled and given back to its signer. The canton speaks of a copy only for the file, after its return. FBiH čl. 4 tač. f:
a 'fascikl' is a cover, box or the like; 'posebnom fasciklu', in the singular for all receipts ('Reversi'), is one folder for
receipts, not the place of each file. The conduct is therefore where the receipt lies while the file is out.

**Files under older rules.** Files registered before each rulebook began to apply are finished under the older rules (FBiH čl. 98,
applied from 1. 1. 2020; canton čl. 107, in force on the thirtieth day after 15. 1. 2021). `registered` keeps them out.
-/

namespace BihLaw.Findings.Bih1931CrossCheck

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

/-- A file issued from the archive and not yet returned. -/
structure Situation where
  body : Body
  /-- day the file was registered, `YYYYMMDD` -/
  registered : Nat
  /-- the file was in the archive -/
  archived : Bool
  /-- it was issued from the archive against a receipt -/
  issuedAgainstReceipt : Bool
  /-- it has come back (the receipt is then cancelled and given back) -/
  returned : Bool
  /-- it was issued to have documents received after its archiving joined to it (FBiH čl. 85 st. 4) -/
  toJoinLateDocuments : Bool
  deriving Repr, DecidableEq

/-- Where the signed receipt lies while the file is out. -/
inductive Place where
  | receiptsFolder
  | placeOfTheFile
  | elsewhere
  deriving Repr, DecidableEq

/-- FBiH čl. 85 st. 4: these files are issued without a receipt, so st. 3 has nothing to keep. -/
def lateDocuments : Exception Situation where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 96/19, 91/23", article := "čl. 85 st. 4" }
  holds s := s.toJoinLateDocuments = true

/-- FBiH čl. 85 st. 3: the receipts are kept in a separate folder until the file returns. -/
def federal : Norm Situation Place where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 96/19, 91/23", article := "čl. 85 st. 3" }
  scope s := s.body.federalRulebook ∧ federalFrom ≤ s.registered ∧ s.archived = true ∧ s.issuedAgainstReceipt = true ∧
    s.returned = false
  exceptions := [lateDocuments]
  deontic := .duty fun _ c => c = .receiptsFolder

/-- Canton čl. 94 st. 2: the receipt is put where the issued file should be, until the file returns. -/
def cantonal : Norm Situation Place where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
      act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article := "čl. 94 st. 2" }
  scope s := s.body.cantonalRulebook ∧ cantonalFrom ≤ s.registered ∧ s.archived = true ∧ s.issuedAgainstReceipt = true ∧
    s.returned = false
  deontic := .duty fun _ c => c = .placeOfTheFile

/-- A cantonal ministry's archived file registered in 2024, issued to an official for use against a signed receipt and not yet
returned; no late documents are to be joined to it. -/
def witness : Situation := ⟨.cantonalAdministration, 20240301, true, true, false, false⟩

/-- The witness falls under FBiH čl. 85 st. 3 and canton čl. 94 st. 2: a receipt was signed and the file is still out. The one
receipt cannot lie both in the folder for receipts and in the place of the file. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness,
    ⟨⟨⟨by simp [witness, Body.federalRulebook], by decide, rfl, rfl, rfl⟩, by simp [federal, lateDocuments, witness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.cantonalRulebook], by decide, rfl, rfl, rfl⟩, by
      intro c h
      have h1 : c = Place.receiptsFolder := h.1
      have h2 : c = Place.placeOfTheFile := h.2
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the file goes out to have late documents joined, st. 3 has no receipt to keep and nothing collides here (that
case is BIH-1930). -/
theorem no_collision_late_documents (s : Situation) (h : s.toJoinLateDocuments = true) : ¬ Collide federal cantonal s :=
  not_collide_of_defeated_left ⟨lateDocuments, by simp [federal], h⟩

/-- Control: once the file is back the receipt is given back under both, and nothing collides. -/
theorem no_collision_returned (s : Situation) (h : s.returned = true) : ¬ Collide federal cantonal s := by
  intro hc
  have h1 : s.returned = false := hc.1.1.2.2.2.2
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih1931CrossCheck
