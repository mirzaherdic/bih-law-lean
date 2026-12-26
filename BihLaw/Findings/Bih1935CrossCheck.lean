import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1935, cross-check (MH-1744)

Second formalization, written without reading `BihLaw.Findings.Bih1935` or the finding's explanation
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

* FBiH čl. 62 st. 1 (as amended by 91/23 čl. 10, in force 2. 12. 2023): "Službenik ovlašten za rješavanje predmeta i akata dužan je
  sve riješene predmete i akte vratiti pisarnici putem interne dostavne knjige, odnosno putem elektronskog sistema za upravljanje
  dokumentima." Čl. 4 tač. l: the system is office work "u digitalnom obliku, u svim njegovim fazama".
* Canton čl. 74 st. 1: "Uposlenik obrađivač predmeta dužan je predmet nakon obrade vratiti pisarnici putem interne dostavne
  knjige."

**Readings.** The duty to return the file is common; the amendment adds a second channel, and that is the permission formalized:
where the body has the system, the return may go through it alone. If 'odnosno' means 'where there is a system, through it', the
system alone is lawful all the more. The canton names one channel. Its electronic books are only the *basic* ones (čl. 22 st. 1);
the internal delivery book is an auxiliary one, so an entry in the system is not an entry in it. FBiH čl. 7 st. 6 has all books
kept electronically too, but says so of the FBiH books.

**Files under older rules.** Files registered before each rulebook began to apply are finished under the older rules (FBiH čl. 98,
applied from 1. 1. 2020; canton čl. 107, in force on the thirtieth day after 15. 1. 2021). `registered` keeps them out.
-/

namespace BihLaw.Findings.Bih1935CrossCheck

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

/-- FBiH čl. 62 st. 1 has named the system since 91/23 came into force. -/
def systemFrom : Nat := 20231202

/-- A finished file to be returned to the registry. -/
structure Situation where
  body : Body
  /-- day the file was registered, `YYYYMMDD` -/
  registered : Nat
  /-- day of the return, `YYYYMMDD` -/
  returnedOn : Nat
  /-- the official who handled the file has finished it ('riješen', 'nakon obrade') -/
  finished : Bool
  /-- the body has an electronic document management system (FBiH čl. 4 tač. l) -/
  hasSystem : Bool
  deriving Repr, DecidableEq

/-- Through what the file is returned; both may be used. -/
structure Return where
  deliveryBook : Bool
  system : Bool
  deriving Repr, DecidableEq

/-- FBiH čl. 62 st. 1: the return may go through the document management system, without the book. -/
def federal : Norm Situation Return where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 96/19, 91/23", article := "čl. 62 st. 1" }
  scope s := s.body.federalRulebook ∧ federalFrom ≤ s.registered ∧ systemFrom ≤ s.returnedOn ∧ s.finished = true ∧
    s.hasSystem = true
  deontic := .permission fun _ c => c.deliveryBook = true ∨ c.system = true

/-- Canton čl. 74 st. 1: the return goes through the internal delivery book. -/
def cantonal : Norm Situation Return where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
      act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article := "čl. 74 st. 1" }
  scope s := s.body.cantonalRulebook ∧ cantonalFrom ≤ s.registered ∧ cantonalFrom ≤ s.returnedOn ∧ s.finished = true
  deontic := .duty fun _ c => c.deliveryBook = true

/-- A cantonal ministry with a document management system; a file registered in 2024 is finished and returned in 2025. -/
def witness : Situation := ⟨.cantonalAdministration, 20240301, 20250301, true, true⟩

/-- The witness falls under both articles: a finished file goes back to the registry of a cantonal body. Returned through the
system alone, it is returned as FBiH čl. 62 st. 1 allows and not as canton čl. 74 st. 1 requires. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.federalRulebook], by decide, by decide, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.cantonalRulebook], by decide, by decide, rfl⟩,
      ⟨false, true⟩, Or.inr rfl, by intro h; cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The extent of the finding: both articles can be obeyed together, by using the book. What collides is the freedom to leave the
book out. -/
theorem both_can_be_met : ∃ c : Return, (c.deliveryBook = true ∨ c.system = true) ∧ c.deliveryBook = true :=
  ⟨⟨true, true⟩, Or.inl rfl, rfl⟩

/-- Control: before 91/23 the federal rulebook named no system, and nothing collides. -/
theorem no_collision_before_amendment (s : Situation) (h : s.returnedOn < systemFrom) : ¬ Collide federal cantonal s :=
  fun hc => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hc.1.1.2.2.1)

end BihLaw.Findings.Bih1935CrossCheck
