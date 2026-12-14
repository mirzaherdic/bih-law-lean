import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0058, cross-check (MH-281)

Second formalization, written without reading `BihLaw.Findings.Bih0058` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/rs/`.

**The law.** Zakon o radu of Republika Srpska (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21
(odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26), čl. 255
("8. Registracija i javno objavljivanje kolektivnih ugovora"):

* st. 1: "Kolektivni ugovori, kao i njihove izmjene i dopune, registruju se kod ministarstva."
* st. 2: "Sadržinu i postupak registracije kolektivnih ugovora pravilnikom propisuje ministar."

Read with čl. 239 st. 1 ("Kolektivni ugovor se zaključuje kao opšti, posebni i kolektivni ugovor kod
poslodavca."), čl. 240 st. 4 ("Kolektivni ugovor kod poslodavca zaključuju poslodavac i
reprezentativni sindikati kod poslodavca.") and čl. 256 (after registration, general and special
agreements are published in the gazette; st. 2: "Način objavljivanja kolektivnih ugovora kod
poslodavca utvrđuje se tim kolektivnim ugovorima." — publication, not registration, is left to the
employer-level agreement). St. 1 names no kind, so it covers all three kinds of čl. 239 st. 1.
Scope clause: čl. 1 st. 1 "ako posebnim zakonima nije drugačije određeno", a `yields` to other laws.

**The pravilnik.** Правилник о регистрацији колективних уговора (Službeni glasnik Republike Srpske
40/16; the minister under čl. 255 st. 2):

* čl. 1: "Овим правилником прописују се поступак и начин уписа колективних уговора у Регистар
  колективних уговора …, који води Министарствo рада и борачко-инвалидске заштите" — registration
  is entry in the Register.
* čl. 2 st. 1: general and special agreements and their amendments "уписују" (are entered) before
  publication.
* čl. 2 st. 2: "Колективни уговор код послодавца, као и његове измјене могу се уписати у Регистар
  уколико је таква могућност предвиђена тим колективним уговором."

**The collision.** An employer-level collective agreement concluded by an employer in Republika Srpska
and the representative union there, which says nothing about registration, is not entered in the
Register. The law says it is to be registered with the ministry; the pravilnik makes entry of an
employer-level agreement possible only where the agreement provides for it, so leaving this one
unregistered is lawful under it (`conflict`). A bylaw against the law it implements, neither yielding:
no reconciling rule decides it; `superior` makes the law prevail.

**Readings.**

* "могу се уписати уколико је таква могућност предвиђена" is read as allowing an employer-level
  agreement to stay out of the Register in two cases: where the agreement does not provide for entry
  (entry is then not possible, the claim's "only if"), and where it does ("могу": entry is an option,
  not a duty). The witness is the first case, which needs only the "only if" reading; `allowsUnregistered`
  covers both, and `unregistered_allowed_with_clause` shows the second.
* The law's "registruju se" is a duty in the passive voice: the agreement must end up registered,
  whoever files it. The conduct is only whether it is registered.
* A special law providing otherwise (čl. 1 st. 1) would defeat the law's duty; none is known and the
  pravilnik is not a law, so the `yields` clause does not reach it.
-/

namespace BihLaw.Findings.Bih0058CrossCheck

open BihLaw

/-- The kinds of collective agreement (čl. 239 st. 1). -/
inductive Kind where
  | general
  | special
  | employerLevel
  deriving Repr, DecidableEq

/-- A collective agreement, or an amendment of one, concluded under the Zakon o radu.

* `kind`: its kind (čl. 239 st. 1).
* `amendment`: it is an amendment ("izmjene i dopune") rather than the agreement itself.
* `providesForEntry`: the agreement itself provides for entry in the Register (pravilnik čl. 2 st. 2).
* `specialLawOtherwise`: a special law provides otherwise for it (Zakon o radu čl. 1 st. 1). -/
structure Agreement where
  kind : Kind
  amendment : Bool
  providesForEntry : Bool
  specialLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- Whether the agreement is registered (entered in the Register kept by the ministry). -/
abbrev Registered := Bool

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о регистрацији колективних уговора",
    gazette := "Službeni glasnik Republike Srpske 40/16",
    article }

/-- Zakon o radu čl. 1 st. 1: the law governs "ako posebnim zakonima nije drugačije određeno". -/
def specialLaw : Exception Agreement :=
  { source := lawSrc "čl. 1 st. 1", holds := fun a => a.specialLawOtherwise = true }

/-- Zakon o radu čl. 255 st. 1 with čl. 239 st. 1. Conditions: a collective agreement of any kind, or
an amendment of one; unless a special law provides otherwise. Duty: "registruju se kod ministarstva".
It yields to other laws (čl. 1 st. 1), never to a bylaw. -/
def mustRegister : Norm Agreement Registered :=
  { source := lawSrc "čl. 255 st. 1",
    scope := fun _ => True,
    exceptions := [specialLaw],
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu",
    deontic := .duty fun _ r => r = true }

/-- What pravilnik čl. 2 st. 2 allows for an employer-level agreement: entry only where the agreement
provides for it, and leaving it out of the Register in any case. -/
def allowsUnregistered (a : Agreement) (r : Registered) : Prop :=
  r = false ∨ (r = true ∧ a.providesForEntry = true)

/-- Pravilnik čl. 2 st. 2. Conditions: a collective agreement at the employer, or its amendment
("Колективни уговор код послодавца, као и његове измјене"). Permission: it "могу се уписати у Регистар
уколико је таква могућност предвиђена тим колективним уговором". -/
def mayRegister : Norm Agreement Registered :=
  { source := pravSrc "čl. 2 st. 2",
    scope := fun a => a.kind = .employerLevel,
    deontic := .permission allowsUnregistered }

/-- The witness: an employer-level collective agreement that says nothing about registration, with no
special law providing otherwise. -/
def witness : Agreement :=
  { kind := .employerLevel, amendment := false, providesForEntry := false, specialLawOtherwise := false }

theorem collide : Collide mayRegister mustRegister witness := by
  refine ⟨⟨rfl, fun e he => by cases he⟩, ⟨trivial, ?_⟩, false, Or.inl rfl, ?_⟩
  · intro e he
    simp [mustRegister] at he
    subst he
    simp [specialLaw, witness]
  · show ¬ (false = true)
    decide

/-- Under the "могу" reading, even an agreement that provides for entry may stay unregistered. -/
theorem unregistered_allowed_with_clause (a : Agreement) (h : a.kind = .employerLevel) :
    mayRegister.applies a ∧ allowsUnregistered a false :=
  ⟨⟨h, fun e he => by cases he⟩, Or.inl rfl⟩

/-- A bylaw against its law; the law yields only to laws, the pravilnik to nothing: not settled
either way. -/
theorem unsettled : ¬ Settled mayRegister mustRegister ∧ ¬ Settled mustRegister mayRegister :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => by
    have : (pravSrc "čl. 2 st. 2").rank = .law := h.1
    cases this)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails mustRegister mayRegister witness :=
  (superior_beats_posterior (a := mustRegister) (b := mayRegister) rfl (by decide)
    (fun h => by
      have : (pravSrc "čl. 2 st. 2").rank = .law := h.1
      cases this)
    (fun h => h) collide.2.1 collide.1).2

/-- An employer-level collective agreement silent on registration, left unregistered: lawful under
the pravilnik's čl. 2 st. 2, contrary to the law's čl. 255 st. 1. -/
theorem conflict : GenuineConflict mayRegister mustRegister :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0058CrossCheck
