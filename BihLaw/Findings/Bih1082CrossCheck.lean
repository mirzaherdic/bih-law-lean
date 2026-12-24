import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1082, cross-check (MH-1224)

Second formalization, written without reading `BihLaw.Findings.Bih1082` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in
`corpus/canton-srednjobosanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (10/17 with 11/21 applied; 11/21 changed only
čl. 25 and 32 and added čl. 32a) and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/` (88/07, no amending law).

**Why the state norm binds the canton's institutions.** State čl. 3: the competent authorities of the cantons and the
registered preschool institutions "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom"; čl. 51:
the cantons "obavezni su donijeti svoje zakone i uskladiti ih s ovim zakonom" within six months.

**Readings.**

* Canton čl. 56 tač. f names no kind of institution. Čl. 54 st. 1 gives every preschool institution a governing board,
  and čl. 55 st. 2 and 4 regulate the board of a private one, so čl. 56 lists that board's tasks too.
* Contrary signs, considered: čl. 57 st. 5 describes the appointment (consent of the founder, opinion of the Ministry)
  only for "direktora javne predškolske ustanove", and st. 3 the competition of a public institution. They add a
  procedure for public ones; where the law limits a rule to public institutions it says so (čl. 57 st. 3 and 5, čl. 60),
  and čl. 56 does not. Čl. 24 st. 2 tač. b has the founding act contain provisions "o imenovanju direktora"; it does not
  say they may give the appointment to another body than čl. 56 does.
* "imenuje" gives the decision to one body. The founder and the board are different bodies: the private board has
  representatives of the founder, the parents and the employees (čl. 55 st. 4). A proposal or consent by the other
  body is not the appointment.
* State čl. 37 st. 4 is the special rule for private institutions beside st. 1 (the board appoints); the state law
  covers private institutions (čl. 53 st. 2).

**Priority.** Two legal orders, no clause of either text yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih1082CrossCheck

open BihLaw

def sbkSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- A director is to be appointed in an institution in the canton. -/
structure Situation where
  preschoolInstitution : Bool
  /-- "privatne predškolske ustanove"; otherwise public -/
  isPrivate : Bool
  /-- a director is appointed (canton čl. 57), or an acting one (canton čl. 58 st. 2) -/
  acting : Bool
  deriving Repr, DecidableEq

/-- The body that takes the decision on the appointment. -/
inductive Appointer where
  | governingBoard
  | founder
  | other
  deriving Repr, DecidableEq

/-- Canton čl. 56 tač. f: "Upravni odbor predškolske ustanove, osim poslova utvrđenih Zakonom, obavlja i sljedeće
poslove: … f) imenuje i razrješuje direktora predškolske ustanove te vršioca dužnosti direktora predškolske ustanove";
čl. 54 st. 1: "Tijelo upravljanja u predškolskoj ustanovi je upravni odbor predškolske ustanove"; čl. 55 st. 4:
"Upravni odbor predškolske ustanove, kao privatne ustanove, ima od tri do pet članova …". Public and private, directors
and acting directors. -/
def cantonAppointer : Norm Situation Appointer :=
  { source := sbkSrc "čl. 56 tač. f",
    enacted := 20170816,
    scope := fun s => s.preschoolInstitution = true,
    deontic := .duty fun _ a => a = .governingBoard }

/-- State čl. 37 st. 4: "Direktora privatne predškolske ustanove imenuje osnivač."; čl. 53 st. 2: "Odredbe ovog zakona
odnose se i na privatne predškolske ustanove." Read for the director only, not an acting one. -/
def stateAppointer : Norm Situation Appointer :=
  { source := stateSrc "čl. 37 st. 4",
    enacted := 20071121,
    scope := fun s => s.preschoolInstitution = true ∧ s.isPrivate = true ∧ s.acting = false,
    deontic := .duty fun _ a => a = .founder }

/-- A private preschool institution appoints its director. -/
def witness : Situation := { preschoolInstitution := true, isPrivate := true, acting := false }

theorem collide : Collide cantonAppointer stateAppointer witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro a ⟨h1, h2⟩
  have h1' : a = .governingBoard := h1
  have h2' : a = .founder := h2
  rw [h1'] at h2'
  cases h2'

theorem unsettled : ¬ Settled cantonAppointer stateAppointer ∧ ¬ Settled stateAppointer cantonAppointer :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A private kindergarten in the canton appoints its director: canton čl. 56 tač. f gives the appointment to the
governing board, state čl. 37 st. 4 to the founder. -/
theorem conflict : GenuineConflict cantonAppointer stateAppointer :=
  ⟨witness, collide, unsettled⟩

/-! ## Control -/

/-- In a public institution the state norm does not govern (state čl. 37 st. 1: the board appoints there too). -/
theorem no_collision_public (s : Situation) (h : s.isPrivate = false) :
    ¬ Collide cantonAppointer stateAppointer s := by
  intro ⟨_, hb, _⟩
  have h' : s.isPrivate = true := hb.1.2.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih1082CrossCheck
