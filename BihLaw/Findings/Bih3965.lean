import BihLaw.Defeasible

/-!
# BIH-3965 (rejected): contract by which a minor's share in an estate goes to a co-heir: certification by the court is enough (RS Zakon o nasljeđivanju čl. 167 st. 2) vs void unless notarially processed (RS Porodični zakon čl. 336)

Formalized in MH-2713 from the corpus text of the Zakon o nasljeđivanju (1/09, čl. 167 st. 2 as written by 91/16 čl. 11) and of the Porodični zakon (17/23; čl. 336 never amended).

Modelling choices.
* **The conditions cross.** Čl. 167 st. 2 speaks of the contract on an inherited share, whoever the heir is. Čl. 336 st. 1 speaks of property of minors and persons without legal
  capacity, whatever the contract. Neither is narrower, and the later law prevails (`settled`): the contract must be notarially processed.
* What a minor receives by inheritance is the minor's property (Porodični zakon čl. 334 st. 1), so the share is covered.
* A share that includes an immovable must be notarially processed under both laws and is left out of the permission.
* The consent of the guardianship authority (Porodični zakon čl. 226, 335) is a further condition and concerns another matter than the form.
-/

namespace BihLaw.Findings.Bih3965

/-- A contract that disposes of property. -/
structure Contract where
  /-- It transfers an heir's share to a co-heir before the division ('Ugovor o prenosu nasljednog dijela', čl. 167 st. 1, 2). -/
  shareToCoheir : Bool
  /-- An immovable is part of what is transferred. -/
  immovable : Bool
  /-- The property is that of a minor or of a person without legal capacity. -/
  ofMinor : Bool
  deriving Repr

inductive Form where
  | courtCertified
  | notarial
  deriving DecidableEq, Repr

/-- Zakon o nasljeđivanju čl. 167 st. 2: 'Ugovor o prenosu nasljednog dijela se sudski ovjerava ili notarski obrađuje, a ako je predmet tog nasljednog dijela nepokretnost, notarski se obrađuje.'
Conditions: a transfer of a share to a co-heir; no immovable. Allowed: either form. The wording is of 91/16 (published 28. 10. 2016, in force on the eighth day, 5. 11. 2016). -/
def eitherForm : Norm Contract Form :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o nasljeđivanju"
                gazette := "Službeni glasnik Republike Srpske 1/09, 55/09 (Ispravka), 91/16, 28/19 (odluka Ustavnog suda), 82/19"
                article := "čl. 167 st. 2" }
    enacted := 20161105
    scope := fun s => s.shareToCoheir = true ∧ s.immovable = false
    deontic := .permission fun _ f => f = .courtCertified ∨ f = .notarial }

/-- Porodični zakon čl. 336 st. 1: 'Pravni poslovi … o raspolaganju imovinom maloljetnih i poslovno nesposobnih lica moraju biti notarski obrađeni.' St. 2: 'Pravni poslovi koji su
zaključeni suprotno stavu 1. ovog člana su ništavi.' Condition: the property of a minor or a person without legal capacity. In force 1. 9. 2023 (čl. 349). -/
def notarialOnly : Norm Contract Form :=
  { source := { jurisdiction := .rs, rank := .law, act := "Porodični zakon"
                gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25"
                article := "čl. 336 st. 1, 2" }
    enacted := 20230901
    scope := fun s => s.ofMinor = true
    deontic := .duty fun _ f => f = .notarial }

/-- The guardian of a minor transfers the minor's share in an estate of movables and savings to the minor's sister, by a contract certified by the court. -/
def share : Contract := { shareToCoheir := true, immovable := false, ofMinor := true }

/-- The two rules collide on that contract. -/
theorem collide : Collide eitherForm notarialOnly share :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .courtCertified, Or.inl rfl, fun h => Form.noConfusion h⟩

/-- The conditions cross: an adult heir's share; the sale of a minor's car. -/
theorem conditions_cross : ¬ MoreSpecific eitherForm notarialOnly ∧ ¬ MoreSpecific notarialOnly eitherForm :=
  ⟨not_moreSpecific_of (t := { share with ofMinor := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h),
    not_moreSpecific_of (t := { share with shareToCoheir := false }) rfl (fun h => Bool.noConfusion h.1)⟩

/-- *Lex posterior*: the family law prevails, and the contract must be notarially processed. -/
theorem settled : Settled notarialOnly eitherForm := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict eitherForm notarialOnly :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

end BihLaw.Findings.Bih3965
