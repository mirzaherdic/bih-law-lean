import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1081, cross-check (MH-1224)

Second formalization, written without reading `BihLaw.Findings.Bih1081` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in
`corpus/canton-srednjobosanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (10/17 with 11/21 applied; 11/21 changed only
čl. 25 and 32 and added čl. 32a) and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/` (88/07, no amending law).

**Why the state norm binds the canton's institutions.** State čl. 3: the competent authorities of the cantons and the
registered preschool institutions "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom"; čl. 51:
the cantons "obavezni su donijeti svoje zakone i uskladiti ih s ovim zakonom" within six months.

**Readings.**

* "po principu paritetne zastupljenosti": the three groups are represented in equal numbers. The clause "u skladu s
  procedurom koja se utvrđuje propisima" leaves the canton the procedure of selection, not the proportion.
* Canton: exactly five members, 2 + 2 + 1. Čl. 55 st. 3 is for a public institution; st. 2 and 4 are for private ones,
  as state čl. 36 st. 1 speaks of the public institution.
* The groups are not worded alike: the canton has representatives of "zaposlenika" and of "roditelja / staratelja", the
  state law of "stručnog osoblja" and of the "vijeća roditelja". The model keeps them apart and uses only that a
  representative of the professional staff is one of the employees, and one of the parents' council one of the parents.
* The national composition (state čl. 36 st. 5, canton čl. 55 st. 5) concerns who the members are, not how many each
  group has.

**Priority.** Two legal orders, no clause of either text yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih1081CrossCheck

open BihLaw

def sbkSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- A preschool institution in the canton whose governing board is being chosen. -/
structure Situation where
  preschoolInstitution : Bool
  /-- "kao javne ustanove" / "u javnoj predškolskoj ustanovi" -/
  isPublic : Bool
  deriving Repr, DecidableEq

/-- The board chosen: its members by the group they represent. -/
structure Board where
  members : Nat
  founder : Nat
  /-- "roditelja / staratelja djece" -/
  parents : Nat
  /-- of these, representatives of the parents' council -/
  parentsCouncil : Nat
  /-- "zaposlenika predškolske ustanove" -/
  employees : Nat
  /-- of these, representatives of the professional staff -/
  professionalStaff : Nat
  council_le : parentsCouncil ≤ parents
  staff_le : professionalStaff ≤ employees

/-- Canton čl. 55 st. 3: "Upravni odbor predškolske ustanove, kao javne ustanove, ima pet članova, a čine ga: dva
predstavnika osnivača, dva predstavnika roditelja / staratelja djece i jedan predstavnik zaposlenika predškolske
ustanove." -/
def cantonBoard : Norm Situation Board :=
  { source := sbkSrc "čl. 55 st. 3",
    enacted := 20170816,
    scope := fun s => s.preschoolInstitution = true ∧ s.isPublic = true,
    deontic := .duty fun _ b => b.members = 5 ∧ b.founder = 2 ∧ b.parents = 2 ∧ b.employees = 1 }

/-- State čl. 36 st. 2: "Članovi upravnog odbora biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti
osnivača, vijeća roditelja i stručnog osoblja predškolske ustanove …"; st. 1: "Organ upravljanja u javnoj predškolskoj
ustanovi je upravni odbor." -/
def stateParity : Norm Situation Board :=
  { source := stateSrc "čl. 36 st. 2",
    enacted := 20071121,
    scope := fun s => s.preschoolInstitution = true ∧ s.isPublic = true,
    deontic := .duty fun _ b => b.founder = b.parentsCouncil ∧ b.parentsCouncil = b.professionalStaff }

/-- A public preschool institution in the canton. -/
def witness : Situation := { preschoolInstitution := true, isPublic := true }

theorem collide : Collide cantonBoard stateParity witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro b ⟨⟨_, hf, _, he⟩, h1, h2⟩
  have := b.staff_le
  omega

theorem unsettled : ¬ Settled cantonBoard stateParity ∧ ¬ Settled stateParity cantonBoard :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A municipal kindergarten chooses its board: canton čl. 55 st. 3 requires two members from the founder and one from the
employees, so the professional staff has at most one; state čl. 36 st. 2 requires as many from the professional staff as
from the founder. -/
theorem conflict : GenuineConflict cantonBoard stateParity :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- The state duty can be met: a board of two, two and two. -/
theorem parity_possible : ∃ b : Board, b.founder = 2 ∧ b.founder = b.parentsCouncil ∧
    b.parentsCouncil = b.professionalStaff :=
  ⟨⟨6, 2, 2, 2, 2, 2, by decide, by decide⟩, rfl, rfl, rfl⟩

/-- For a private institution these two norms do not collide (canton čl. 55 st. 2 and 4 apply). -/
theorem no_collision_private (s : Situation) (h : s.isPublic = false) : ¬ Collide cantonBoard stateParity s := by
  intro ⟨ha, _, _⟩
  have h' : s.isPublic = true := ha.1.2
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih1081CrossCheck
