import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2644 (rejected): adult with epilepsy: a check-up may be set only for a child (FBiH law 13/25 čl. 33 st. 1) vs the condition of adults is to be reviewed after five years (Lista invaliditeta 63/21, point 81)

Rejected in MH-3072.

* Law čl. 33 st. 1: 'Mogućnost kontrolnog pregleda se utvrđuje djetetu do navršene 18. godine života.' St. 2: 'Ukoliko je ocjenom medicinskog
  vještačenja … određen kontrolni pregled, rješenje ima privremeni karakter …'
* Law čl. 32 st. 5: 'Pribavljanje ocjene medicinskog vještačenja se obavlja na zahtjev lica sa invaliditetom ili po zahtjevu nadležnog organa.'
* List point 81: for children 'uz obavezne kontrolne preglede …'; 'Kod odraslih osoba zavisno od tipa epileptičnih napada i učestalosti istih
  potrebno je napraviti reviziju funkcionalnog stanja nakon 5. godina od posljednje ocjene.'

Even read a contrario, čl. 33 st. 1 bars one thing for an adult: a check-up set in the assessment, which makes the decision temporary (st. 2). Point
81 asks for another: a review of the condition five years later. It uses 'kontrolne preglede' for children and 'reviziju' for adults in
neighbouring sentences, and the List's čl. 4 st. 2 allows a 'kontrolni pregled' only where a special regulation provides it. The review can be a
new assessment at the request of the person or of the competent body (law čl. 32 st. 5, 35), with no check-up set before it. So both are kept
(`both_kept`). That 'revizija' is not a set check-up is an inference; if it could only be done as one, the bylaw would collide with the law
(`conflict_if_review_is_check_up`).
-/

namespace BihLaw.Findings.Bih2644

/-- A person assessed by the Institute under the law 13/25. -/
structure Person where
  /-- Has reached the age of 18. -/
  adult : Bool
  /-- Clinically established epilepsy (point 81). -/
  epilepsy : Bool
  deriving Repr, DecidableEq

/-- What is done about the person's condition after the assessment. -/
structure Handling where
  /-- The assessment sets a 'kontrolni pregled'. -/
  checkUpSet : Bool
  /-- The condition is assessed again five years later. -/
  reviewed : Bool
  deriving Repr, DecidableEq

def law : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article := "čl. 33 st. 1" }

def list : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta"
    gazette := "Službene novine Federacije BiH 63/21", article := "Prilog tač. 81" }

/-- Čl. 33 st. 1 (quoted above), read a contrario: no check-up is set for an adult. -/
def noCheckUp : Norm Person Handling :=
  { source := law
    enacted := 20250301
    scope := fun p => p.adult = true
    deontic := .duty fun _ c => c.checkUpSet = false }

/-- Point 81 (quoted above). Conditions encoded: an adult; epilepsy. That the type and frequency of the seizures call for it ('zavisno od') is
taken as given: without it nothing is asked. -/
def review : Norm Person Handling :=
  { source := list
    enacted := 20210910
    scope := fun p => p.adult = true ∧ p.epilepsy = true
    deontic := .duty fun _ c => c.reviewed = true }

/-- No check-up is set, and the condition is assessed again at the request of the person or the body. -/
theorem both_kept (p : Person) : ¬ Collide noCheckUp review p :=
  fun h => h.2.2 { checkUpSet := false, reviewed := true } ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict noCheckUp review :=
  fun ⟨p, h⟩ => both_kept p h.1

/-- Point 81 on the other reading: the review is a check-up set in the assessment. -/
def reviewAsCheckUp : Norm Person Handling :=
  { review with deontic := .duty fun _ c => c.reviewed = true ∧ c.checkUpSet = true }

/-- Control: on that reading the bylaw collides with the law. -/
theorem conflict_if_review_is_check_up : GenuineConflict noCheckUp reviewAsCheckUp :=
  ⟨{ adult := true, epilepsy := true },
   ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2.2)⟩,
   unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2644
