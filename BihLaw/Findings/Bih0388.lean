import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0388 (rejected): equipment of the eye diseases department listed as required and again "po mogućnosti" (čl. 75)

Unsko-sanski kanton, Pravilnik o uvjetima za rad Kantonalne bolnice (Službeni glasnik Unsko-sanskog kantona
21/17, 24/20), čl. 75 (Oprema odjela za očne bolesti): "Odjel za očne bolesti treba raspolagati sljedećom opremom:
… • operacioni mikroskop, • UZV aparat, • kompjuterizirani perimetar, • fundus kamera, … • te po mogućnosti:
ultrazvučni aparat, kompjuterizirani perimetar, OCT, fundus kamera uz dodatak operacionog mikroskopa."

**The reading taken.** The whole list, its last item included, hangs on one verb, "treba raspolagati", which in this
rulebook states its conditions. "Po mogućnosti" (where possible) qualifies that duty for the items of the last
line; it does not say the department may do without them, as čl. 20 st. 4 says "može imati i" of spaces that are
not required. So the article states two duties on the four devices named twice (an ultrasound device, a computerised
perimeter, a fundus camera, an operating microscope): to have them, and to have them where possible. A department
that has the four devices meets both in every situation, however "po mogućnosti" is judged (`no_collision`,
`not_genuine`). The repetition is a drafting redundancy (the cantonal list joins the federal base list and its "po
mogućnosti" line), not a conflict. OCT, named only in the last line, is not modelled.
-/

namespace BihLaw.Findings.Bih0388

open BihLaw

/-- The eye diseases department of the cantonal hospital (čl. 3 tač. 7). Whether a device is possible to have is
judged by the open term below, not by a field. -/
structure Department where

/-- The devices named in both parts of the list. -/
structure Devices where
  /-- "UZV aparat" / "ultrazvučni aparat" -/
  ultrasound : Bool
  /-- "kompjuterizirani perimetar" -/
  perimeter : Bool
  /-- "fundus kamera" -/
  fundusCamera : Bool
  /-- "operacioni mikroskop" / "operacionog mikroskopa" -/
  microscope : Bool

def Devices.all (d : Devices) : Prop :=
  d.ultrasound = true ∧ d.perimeter = true ∧ d.fundusCamera = true ∧ d.microscope = true

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

/-- čl. 75 last item "po mogućnosti": whether having the devices is possible for the department. -/
def possible : OpenTerm Department :=
  { term := "po mogućnosti",
    source := src "čl. 75",
    decidedBy := "the hospital, and in the verification procedure the minister on the expert commission's record (čl. 92-93)",
    why := "the rulebook gives no criterion for what is possible" }

/-- čl. 75, the items of the list: "Odjel za očne bolesti treba raspolagati sljedećom opremom: … • operacioni
mikroskop, • UZV aparat, • kompjuterizirani perimetar, • fundus kamera,"

Conditions encoded: none beyond the department. Compliant: it has the four devices. -/
def listed : Norm Department Devices :=
  { source := src "čl. 75",
    scope := fun _ => True,
    deontic := .duty fun _ c => c.all }

/-- čl. 75, the last item: "• te po mogućnosti: ultrazvučni aparat, kompjuterizirani perimetar, OCT, fundus
kamera uz dodatak operacionog mikroskopa."

Conditions encoded: none beyond the department. Compliant: it has the four devices where that is possible. -/
def wherePossible : Norm Department Devices :=
  { source := src "čl. 75 (last item)",
    scope := fun _ => True,
    deontic := .duty fun s c => possible.Holds s → c.all }

/-- Having the four devices meets both duties, whatever is judged possible: the two never collide. -/
theorem no_collision (s : Department) : ¬ Collide listed wherePossible s := by
  intro ⟨_, _, h⟩
  have hall : Devices.all { ultrasound := true, perimeter := true, fundusCamera := true, microscope := true } :=
    ⟨rfl, rfl, rfl, rfl⟩
  exact h _ ⟨hall, fun _ => hall⟩

/-- The rejection: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict listed wherePossible :=
  fun ⟨s, h, _⟩ => no_collision s h

end BihLaw.Findings.Bih0388
