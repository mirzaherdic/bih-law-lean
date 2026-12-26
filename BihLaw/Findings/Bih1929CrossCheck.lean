import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1929, cross-check (MH-1744)

Second formalization, written without reading `BihLaw.Findings.Bih1929` or the finding's explanation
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

* FBiH čl. 60 st. 1, 2: the head may use the facsimile "sve dok obavlja dužnost rukovodioca tog organa"; "Nakon prestanka mandata
  rukovodioca organa iz člana 1. ovog pravilnika, obavezno se vrši zaključivanje Knjige upotrebe faksimila putem za to posebno
  osnovane komisije."
* Canton čl. 73 st. 1 to 3: the right ends "prestankom obavljanja dužnosti"; "Neposredno prije prestanka obavljanja dužnosti
  rukovoditelj zaključuje Knjigu uporabe faksimila, faksimil se uništava …"; the commission of st. 3 has only "Poslove
  uništavanja".

**Readings.** Both books are the record of each use of the head's facsimile (FBiH čl. 56 st. 3, form 13; canton čl. 70 st. 3 and 7,
form 15): one book. It is closed once: a book already closed has nothing left to close, so the conduct is one closing, with who
does it and when. 'Prestanak mandata' and 'prestanak obavljanja dužnosti' are separate facts, since a head may stay on after the
mandate; the closings are compared where both happen together.
-/

namespace BihLaw.Findings.Bih1929CrossCheck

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

/-- A head of a body, at the end of the time in office. -/
structure Situation where
  body : Body
  /-- the head has a facsimile whose use is recorded in the book -/
  bookKept : Bool
  /-- the mandate ends (FBiH čl. 60 st. 2) -/
  mandateEnds : Bool
  /-- the head stops performing the duty (canton čl. 73 st. 1 and 2) -/
  dutyEnds : Bool
  deriving Repr, DecidableEq

inductive Closer where
  | head
  | specialCommission
  | other
  deriving Repr, DecidableEq

inductive Moment where
  | earlier
  | immediatelyBefore
  | after
  deriving Repr, DecidableEq

/-- The closing of the book: by whom, and when against the end of the head's time in office. -/
structure Closing where
  closer : Closer
  moment : Moment
  deriving Repr, DecidableEq

/-- FBiH čl. 60 st. 2: after the mandate ends, by a commission set up for it. -/
def federal : Norm Situation Closing where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 96/19, 91/23", article := "čl. 60 st. 2" }
  scope s := s.body.federalRulebook ∧ s.bookKept = true ∧ s.mandateEnds = true
  deontic := .duty fun _ c => c.closer = .specialCommission ∧ c.moment = .after

/-- Canton čl. 73 st. 2: immediately before the duty ends, by the head. -/
def cantonal : Norm Situation Closing where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
      act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article := "čl. 73 st. 2" }
  scope s := s.body.cantonalRulebook ∧ s.bookKept = true ∧ s.dutyEnds = true
  deontic := .duty fun _ c => c.closer = .head ∧ c.moment = .immediatelyBefore

/-- The head of a cantonal ministry, whose facsimile was used and recorded, leaves office on the day the mandate ends. -/
def witness : Situation := ⟨.cantonalAdministration, true, true, true⟩

/-- The witness falls under FBiH čl. 60 st. 2 (the mandate of the head of a cantonal administrative body ends) and under canton
čl. 73 st. 2 (the head stops performing the duty). The closing cannot be both the head's before and the commission's after. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.federalRulebook], rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Body.cantonalRulebook], rfl, rfl⟩, by
      intro c h
      have h1 : c.closer = Closer.specialCommission := h.1.1
      have h2 : c.closer = Closer.head := h.2.1
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Who closes it is enough: even without the moments, no one closing is both the head's and the commission's. -/
theorem closer_alone_collides (c : Closing) : ¬ (c.closer = .specialCommission ∧ c.closer = .head) := by
  intro ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- Control: at a federal body the cantonal rulebook does not apply, and nothing collides. -/
theorem no_collision_federal_body (s : Situation) (h : s.body = .federalBody) : ¬ Collide federal cantonal s :=
  fun hc => hc.2.1.1.1.2 h

end BihLaw.Findings.Bih1929CrossCheck
