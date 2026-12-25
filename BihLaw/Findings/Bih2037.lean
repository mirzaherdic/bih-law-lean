import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2037 (rejected): a vacant school post filled by an internal advertisement where employees are surplus (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 117 st. 3), public employees chosen by open competition (Statut čl. 20 st. 2)

Formalized in MH-1468.

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (21/24, consolidated, 27/26, 35/26):
* čl. 117 st. 2: 'Slobodna radna mjesta popunjavaju se javnim konkursom.';
* čl. 117 st. 3: 'Prije raspisivanja javnog konkursa, slobodno radno mjesto se može popuniti raspisivanjem internog oglasa u slučaju
  prekobrojnosti, u skladu s odredbama Zakona o državnoj službi.';
* čl. 113 st. 1: teachers 'zasnivaju radni odnos u školi na osnovu javnog konkursa'.

Statut Brčko distrikta Bosne i Hercegovine (17/08, 39/09, 40/26) čl. 20:
* st. 1: 'Zapošljavanje u javnom sektoru Distrikta vrši se na osnovu profesionalnih sposobnosti …';
* st. 2: 'Svaki javni zaposlenik Distrikta … biraju se na osnovu otvorenog konkursa uz javni oglas za upražnjeno radno mjesto …';
* st. 3: no public institution 'neće zaposliti niti jedno lice' save under a law of the District.

The subject of st. 2 is the employee, not the post, and st. 1 and 3 are about employing a person ('zapošljavanje', 'zaposliti'): the paragraph
says how one becomes a public employee. The internal advertisement of čl. 117 st. 3 is for the case of surplus staff, so for persons who are
employees already and move to another post. They were to be chosen by open competition when they entered. The norms then never meet
(`not_genuine`). They would collide only if st. 2 asked for an open competition at every filling of a post (`clash_if_everyFilling`).

The Zakon o državnoj službi, to which čl. 117 st. 3 refers, is not in the corpus and was not read. That the internal advertisement is for serving
employees is taken from the words 'internog' and 'u slučaju prekobrojnosti'.
-/

namespace BihLaw.Findings.Bih2037

/-- The filling of a vacant post in a District school with a person. -/
structure Filling where
  /-- The person is already a public employee of the District. -/
  serving : Bool
  /-- There are surplus employees ('u slučaju prekobrojnosti'). -/
  surplus : Bool
  /-- No public competition has been announced for the post yet. -/
  beforePublicCompetition : Bool
  deriving Repr

/-- How the person is chosen for the post. -/
inductive Way where
  | internalAdvertisement
  | openCompetition
  deriving Repr, DecidableEq

/-- What Statut čl. 20 st. 2 governs. -/
inductive Reading where
  /-- Becoming a public employee. -/
  | entry
  /-- Every filling of a post, also with a serving employee. -/
  | everyFilling
  deriving Repr, DecidableEq

/-- Čl. 117 st. 3: 'slobodno radno mjesto se može popuniti raspisivanjem internog oglasa u slučaju prekobrojnosti'. Conditions encoded: before
the public competition, surplus staff, a serving employee ('interni'). Allowed: choosing by an internal advertisement. -/
def internal : Norm Filling Way :=
  { source := { jurisdiction := .brcko, rank := .law,
                act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)", article := "čl. 117 st. 3" }
    scope := fun f => f.beforePublicCompetition = true ∧ f.surplus = true ∧ f.serving = true
    deontic := .permission fun _ w => w = .internalAdvertisement }

/-- Statut čl. 20 st. 2: 'Svaki javni zaposlenik Distrikta … biraju se na osnovu otvorenog konkursa'. Conditions encoded: on `.entry` the person
is not yet a public employee. Compliant: chosen by open competition. School posts are not among the exempted ones. -/
def chosenOpenly (r : Reading) : Norm Filling Way :=
  { source := { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
                article := "čl. 20 st. 2" }
    scope := fun f => r = .entry → f.serving = false
    deontic := .duty fun _ w => w = .openCompetition }

/-- The internal advertisement moves serving employees; the Statute governs entry. No filling falls under both. -/
theorem not_genuine : ¬ GenuineConflict internal (chosenOpenly .entry) := by
  intro ⟨f, ⟨⟨⟨_, _, hs⟩, _⟩, ⟨he, _⟩, _⟩, _⟩
  have h := he rfl
  rw [hs] at h
  exact Bool.noConfusion h

/-- What the rejection rests on: if the Statute governed every filling of a post, the two would collide. -/
theorem clash_if_everyFilling : GenuineConflict internal (chosenOpenly .everyFilling) :=
  ⟨⟨true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Reading.noConfusion h),
      ⟨.internalAdvertisement, rfl, fun h => Way.noConfusion h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2037
