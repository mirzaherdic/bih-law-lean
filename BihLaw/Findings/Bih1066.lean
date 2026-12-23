import BihLaw.Defeasible

/-!
# BIH-1066 (rejected): general success at an average of exactly 2,50, "dobar (3)" or "dovoljan (2)" (čl. 45 st. 3)

Formalized in MH-919.

Srednjobosanski kanton, Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; 17/04 applied in
`corpus/`, no official consolidated text; čl. 45 stands as in 11/01), čl. 45 st. 3: "Učenik je završio razred s uspjehom: -
odličan (5) ako je postigao prosječnu ocjenu najmanje 4,50 - vrlo dobar (4) ako je postigao prosječnu ocjenu najmanje 3,50 -
dobar (3) ako je postigao prosječnu ocjenu najmanje 2,50 - dovoljan (2) ako je postigao prosječnu ocjenu od 2,00 do 2,50".

**The reading.** The list has to be read from the top: the first line the average reaches gives the success. The first three
lines have only a lower end, so with each line standing alone a pupil with an average of 4,00 would finish "vrlo dobar" and
"dobar" at once, and one with 4,60 with three successes (`alone_collide_at_4`, `alone_collide_at_4_60`). A grade is finished with
one success, so the lines cannot stand alone: the text works for no average from 3,50 up unless a higher line shuts out the
lower ones. The same rule covers the fourth line. An average of 2,50 is "najmanje 2,50", so it is "dobar", and the fourth line takes
the averages below it. "do 2,50" then names where the third line begins. The lists of
BIH-0270 and BIH-0271 differ: their lower bands have upper ends, so they work at every count but the shared one without any
order, and nothing in them says which band comes first.

Modelling choices.
* Situation: the number of subjects and the sum of their grades, so that averages are exact. All grades are passing: st. 1 takes
  the average of the passing grades, and st. 4 gives a pupil with a failing grade the success "nedovoljan".
* Conduct: the success entered (5, 4, 3 or 2). Each line fixes one.
-/

namespace BihLaw.Findings.Bih1066

/-- A pupil with passing grades only. -/
structure Pupil where
  subjects : Nat
  /-- the sum of the grades -/
  total : Nat
  deriving Repr

/-- The average is at least `h` hundredths. -/
def Pupil.atLeast (p : Pupil) (h : Nat) : Prop := 0 < p.subjects ∧ h * p.subjects ≤ 100 * p.total

/-- The average is at most `h` hundredths. -/
def Pupil.atMost (p : Pupil) (h : Nat) : Prop := 0 < p.subjects ∧ 100 * p.total ≤ h * p.subjects

/-- Conduct: the general success entered. -/
abbrev Success := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- One line of st. 3: under `cond` the general success is `g`. -/
def line (article : String) (cond : Pupil → Prop) (g : Nat) : Norm Pupil Success :=
  { source := src article
    enacted := 20010901
    scope := cond
    deontic := .duty fun _ c => c = g }

/-! ## Each line standing alone -/

/-- "vrlo dobar (4) ako je postigao prosječnu ocjenu najmanje 3,50" -/
def veryGoodAlone : Norm Pupil Success := line "čl. 45 st. 3 alineja 2" (·.atLeast 350) 4
/-- "dobar (3) ako je postigao prosječnu ocjenu najmanje 2,50" -/
def goodAlone : Norm Pupil Success := line "čl. 45 st. 3 alineja 3" (·.atLeast 250) 3
/-- "dovoljan (2) ako je postigao prosječnu ocjenu od 2,00 do 2,50" -/
def sufficientAlone : Norm Pupil Success :=
  line "čl. 45 st. 3 alineja 4" (fun p => p.atLeast 200 ∧ p.atMost 250) 2
/-- "odličan (5) ako je postigao prosječnu ocjenu najmanje 4,50" -/
def excellentAlone : Norm Pupil Success := line "čl. 45 st. 3 alineja 1" (·.atLeast 450) 5

theorem lines_collide {a₁ a₂ : String} {c₁ c₂ : Pupil → Prop} {g₁ g₂ : Nat} {p : Pupil}
    (h₁ : c₁ p) (h₂ : c₂ p) (hg : g₁ ≠ g₂) : Collide (line a₁ c₁ g₁) (line a₂ c₂ g₂) p :=
  ⟨Norm.applies_of_no_exceptions rfl h₁, Norm.applies_of_no_exceptions rfl h₂,
    fun _ h => hg (Eq.trans (Eq.symm h.1) h.2)⟩

/-- Ten subjects, five graded 2 and five graded 3: the average is exactly 2,50. Alone, lines 3 and 4 collide. -/
theorem alone_collide_at_2_50 : Collide goodAlone sufficientAlone ⟨10, 25⟩ :=
  lines_collide (show Pupil.atLeast ⟨10, 25⟩ 250 by unfold Pupil.atLeast; decide)
    (show Pupil.atLeast ⟨10, 25⟩ 200 ∧ Pupil.atMost ⟨10, 25⟩ 250 by
      unfold Pupil.atLeast Pupil.atMost; decide)
    (by decide)

/-- But alone, lines 2 and 3 collide just as well for an ordinary average of 4,00 … -/
theorem alone_collide_at_4 : Collide veryGoodAlone goodAlone ⟨10, 40⟩ :=
  lines_collide (show Pupil.atLeast ⟨10, 40⟩ 350 by unfold Pupil.atLeast; decide)
    (show Pupil.atLeast ⟨10, 40⟩ 250 by unfold Pupil.atLeast; decide) (by decide)

/-- … and lines 1 and 3 for 4,60. The lines were not written to stand alone. -/
theorem alone_collide_at_4_60 : Collide excellentAlone goodAlone ⟨10, 46⟩ :=
  lines_collide (show Pupil.atLeast ⟨10, 46⟩ 450 by unfold Pupil.atLeast; decide)
    (show Pupil.atLeast ⟨10, 46⟩ 250 by unfold Pupil.atLeast; decide) (by decide)

/-! ## Read from the top -/

/-- Line 1. -/
def excellent : Norm Pupil Success := excellentAlone
/-- Line 2, where line 1 is not reached. -/
def veryGood : Norm Pupil Success :=
  line "čl. 45 st. 3 alineja 2" (fun p => p.atLeast 350 ∧ ¬ p.atLeast 450) 4
/-- Line 3, where lines 1 and 2 are not reached. -/
def good : Norm Pupil Success :=
  line "čl. 45 st. 3 alineja 3" (fun p => p.atLeast 250 ∧ ¬ p.atLeast 450 ∧ ¬ p.atLeast 350) 3
/-- Line 4, where lines 1 to 3 are not reached. -/
def sufficient : Norm Pupil Success :=
  line "čl. 45 st. 3 alineja 4" (fun p => (p.atLeast 200 ∧ p.atMost 250) ∧
    ¬ p.atLeast 450 ∧ ¬ p.atLeast 350 ∧ ¬ p.atLeast 250) 2

/-- Lines 3 and 4 never govern one pupil. -/
theorem no_collision (p : Pupil) : ¬ Collide good sufficient p :=
  fun h => h.2.1.1.2.2.2 h.1.1.1

theorem not_genuine : ¬ GenuineConflict good sufficient :=
  fun ⟨p, h⟩ => no_collision p h.1

/-- At exactly 2,50 the success is "dobar". -/
theorem good_at_2_50 : good.scope ⟨10, 25⟩ := by
  show Pupil.atLeast _ _ ∧ ¬ Pupil.atLeast _ _ ∧ ¬ Pupil.atLeast _ _
  unfold Pupil.atLeast
  decide

/-- Read from the top the list leaves nobody out: every pupil with passing grades (an average of at least 2,00) falls under a
line. -/
theorem every_pupil_has_a_line (p : Pupil) (h : p.atLeast 200) :
    excellent.scope p ∨ veryGood.scope p ∨ good.scope p ∨ sufficient.scope p := by
  simp only [excellent, excellentAlone, veryGood, good, sufficient, line, Pupil.atLeast, Pupil.atMost] at *
  omega

end BihLaw.Findings.Bih1066
