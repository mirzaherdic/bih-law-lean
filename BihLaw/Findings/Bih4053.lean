import BihLaw.Findings.Bih4052

/-!
# BIH-4053 (rejected): property ordered to be given back and not collected within a year becomes the Republic's (RS Zakon o oduzimanju imovine čl. 64 st. 1) vs ownership may be taken by law only with fair compensation (Ustav Republike Srpske čl. 56 st. 1)

Decided in MH-3546: no conduct is missing that honours both, so the pair does not collide.

**The law** (65/18), čl. 64 st. 1: 'Ако власник … не преузме имовину у року од годину дана од дана уредног достављања правоснажне судске одлуке којом је одређено враћање одузете имовине, суд ће рјешењем утврдити да имовина постаје својина Републике Српске.'
It fixes who becomes the owner. Neither it nor čl. 65 and 66, to which st. 3 sends, says that nothing is owed for it.

**The Constitution**, čl. 56 st. 1: 'Zakonom se može ograničiti ili oduzeti pravo svojine, uz pravičnu naknadu.' Rights are exercised directly on the basis of the Constitution (čl. 49 st. 1), and the RS law on real rights (124/08) čl. 20 repeats the rule:
'Право својине може у јавном интересу бити одузето или ограничено уз накнаду, у складу са законом.'

**Readings of the silence** (`Silence`):
* `.open`, the one taken: the ruling passes the ownership and leaves a claim for compensation to the Constitution.
* `.excludes`: the law settles everything, so nothing is paid. Then the two collide (`conflict_if_silence_excludes`, a control).

That a year without collecting is a giving up of the property is another way out, not relied on: the law on real rights čl. 137 asks for a will shown 'на несумњив начин' and, for land, a declaration. If it were one, čl. 56 would not apply
(`no_collision_if_given_up`).
-/

namespace BihLaw.Findings.Bih4053

open Bih3756 (unsettled)
open Bih4051 (constSource)
open Bih4052 (lawSource)

structure Case where
  /-- a final court decision ordered temporarily confiscated property to be given back -/
  returnOrdered : Bool
  /-- that decision was duly served and a year has passed -/
  yearSinceService : Bool
  /-- the owner has collected the property -/
  collected : Bool
  /-- the owner gave the property up -/
  givenUp : Bool
  deriving Repr

/-- What becomes of the property. -/
structure Outcome where
  /-- the court rules that it is the Republic's -/
  passes : Bool
  /-- the owner is paid fair compensation -/
  compensated : Bool
  deriving Repr

inductive Silence where
  | open
  | excludes
  deriving Repr, DecidableEq

/-- Čl. 64 st. 1 (quoted above). -/
def becomesRepublics (r : Silence) : Norm Case Outcome :=
  { source := lawSource "čl. 64 st. 1"
    scope := fun s => s.returnOrdered = true ∧ s.yearSinceService = true ∧ s.collected = false
    deontic := .duty fun _ c => c.passes = true ∧ (r = .excludes → c.compensated = false) }

/-- Constitution čl. 56 st. 1 (quoted above): ownership that was not given up is taken only with compensation. -/
def onlyCompensated : Norm Case Outcome :=
  { source := constSource "čl. 56 st. 1"
    scope := fun s => s.givenUp = false
    deontic := .duty fun _ c => c.passes = true → c.compensated = true }

/-- The ruling together with fair compensation honours both, in every situation. -/
theorem not_genuine : ¬ GenuineConflict (becomesRepublics .open) onlyCompensated := by
  rintro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨true, true⟩ ⟨⟨rfl, fun h => Silence.noConfusion h⟩, fun _ => rfl⟩

/-! ## Controls -/

/-- An owner working abroad has not collected the property in a year and never gave it up. If the law's silence excluded compensation, the ruling would collide with the Constitution. -/
theorem conflict_if_silence_excludes : GenuineConflict (becomesRepublics .excludes) onlyCompensated :=
  ⟨⟨true, true, false, false⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion ((h.1.2 rfl).symm.trans (h.2 h.1.1))⟩, unsettled rfl rfl id id⟩

/-- If the owner gave the property up, nothing is taken from them, whatever the silence means. -/
theorem no_collision_if_given_up (r : Silence) (s : Case) (h : s.givenUp = true) : ¬ Collide (becomesRepublics r) onlyCompensated s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih4053
