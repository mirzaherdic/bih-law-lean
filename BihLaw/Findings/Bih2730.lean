import BihLaw.Defeasible

/-!
# BIH-2730 (rejected): three or five modules of additional training in 2026

FBiH Program osnovnih i dodatnih edukacija hranitelja za 2026. godinu (broj 05-31/11-671/26):

* point 13.1: 'Dodatne edukacije će se tokom 2026. godine provoditi kroz sljedeća tri modula:', followed by five, a) Modul 1 to e) Modul 5;
* point 20.4: two educators 'zajednički, odnosno u paru realizuju svih 10 modula osnovnih edukacija, odnosno tri modula dodatnih edukacija
  utvrđenih ovim Programom edukacija.'

**Why nothing collides.** Both points say three. The list of five disagrees with the number above it, inside point 13.1, not with point 20.4, which refers
back to the modules 'utvrđenih ovim Programom'. So the two points are read by one answer to the question which of number and list counts: if the
number, both ask for three; if the list (the number left over from 2025, whose programme lists three), both ask for five. They differ only when the same
word 'tri' is a slip in one point and binds in the other, for which the text gives no ground.
-/

namespace BihLaw.Findings.Bih2730

open BihLaw

/-- Which part of point 13.1 says how many modules the additional training of 2026 has. -/
inductive Reading where
  /-- The number: 'tri modula'. -/
  | number
  /-- The list: a) to e). -/
  | list
  deriving DecidableEq, Repr

def Reading.modules : Reading → Nat
  | .number => 3
  | .list => 5

/-- An additional training held for one group while the programme applies. -/
structure Training where
  /-- A pair of educators was engaged for the group (point 20.4). -/
  pairEngaged : Bool

def programme (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Program osnovnih i dodatnih edukacija hranitelja u Federaciji Bosne i Hercegovine za 2026. godinu"
    gazette := "not in the gazette: website of the Federal Ministry of Labour and Social Policy, broj 05-31/11-671/26 of 20. 2. 2026"
    article := article }

/-- Point 13.1 (quoted above). The conduct is the number of modules held. -/
def content (r : Reading) : Norm Training Nat :=
  { source := programme "čl. 13"
    scope := fun _ => True
    deontic := .duty fun _ held => held = r.modules }

/-- Point 20.4 (quoted above), for a group with its pair of educators. Read as an exact number. -/
def pair (r : Reading) : Norm Training Nat :=
  { source := programme "čl. 20 st. 4"
    scope := fun s => s.pairEngaged = true
    deontic := .duty fun _ held => held = r.modules }

/-- Whichever of number and list counts, one number of modules honours both points. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict (content r) (pair r) :=
  fun ⟨_, h, _⟩ => h.2.2 r.modules ⟨rfl, rfl⟩

/-- Control: only if the list counts in point 13.1 and the number in point 20.4 does no number of modules honour both. -/
theorem collision_if_read_apart : Collide (content .list) (pair .number) ⟨true⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro held h
  have h1 : held = 5 := h.1
  have h2 : held = 3 := h.2
  omega

end BihLaw.Findings.Bih2730
