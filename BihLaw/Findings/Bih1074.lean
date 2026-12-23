import BihLaw.Defeasible

/-!
# BIH-1074 (rejected): general success at an average of exactly 2,50, "dobar" or "dovoljan" (čl. 67 st. 2)

Formalized in MH-921. Twin of BIH-1066 (primary school law čl. 45 st. 3), decided on the same reading.

Srednjobosanski kanton, Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; 17/04 applied in
`corpus/`, no official consolidated text; čl. 67 stands as in 11/01; the amending law 15/12 is missing), čl. 67 st. 2: "Učenik je
završio razred: - odličnim uspjehom ako je postigao prosječnu ocjenu najmanje 4,50 - vrlo dobrim uspjehom ako je postigao
prosječnu ocjenu najmanje 3,50 - dobrim uspjehom ako je postigao prosječnu ocjenu najmanje 2,50 - dovoljnim uspjehom ako je imao
sve prolazne ocjene i prosječnu ocjenu od 2,00 do 2,50".

**The reading.** The list has to be read from the top: the first line the average reaches gives the success. The first three
lines have only a lower end, so with each line standing alone a pupil with an average of 4,00 would finish "vrlo dobrim" and
"dobrim" success at once, and one with 4,60 with three successes (`alone_collide_at_4`, `alone_collide_at_4_60`). A grade is
finished with one success, so the lines cannot stand alone: the text works for no average from 3,50 up unless a higher line shuts
out the lower ones. The same rule covers the fourth line. An average of 2,50 is "najmanje 2,50", so it is "dobar", and the fourth
line takes the averages below it. "do 2,50" then names where the third line begins. The lists of BIH-0270 and BIH-0271 differ:
their lower bands have upper ends, so they work at every count but the shared one without any order, and nothing in them says
which band comes first.

**What differs from the primary school law.** The fourth line also asks for "sve prolazne ocjene". It is kept as a condition
of that line only, as printed. It does not separate the lines at 2,50: the pupil of the candidate has passing grades only.
What the first three lines mean for a pupil with a failing grade (čl. 59 st. 1, čl. 68) is not decided here.

Modelling choices.
* Situation: the number of passing grades and their sum, so that averages are exact (st. 1: "na osnovu prosjeka prolaznih ocjena
  iz svih nastavnih predmeta"), and whether all the pupil's grades are passing.
* Conduct: the success entered (5, 4, 3 or 2). Each line fixes one.
-/

namespace BihLaw.Findings.Bih1074

/-- A pupil at the end of a grade. -/
structure Pupil where
  /-- the number of passing grades -/
  subjects : Nat
  /-- the sum of the passing grades -/
  total : Nat
  /-- "imao sve prolazne ocjene" -/
  allPassing : Bool
  deriving Repr

/-- The average is at least `h` hundredths. -/
def Pupil.atLeast (p : Pupil) (h : Nat) : Prop := 0 < p.subjects ∧ h * p.subjects ≤ 100 * p.total

/-- The average is at most `h` hundredths. -/
def Pupil.atMost (p : Pupil) (h : Nat) : Prop := 0 < p.subjects ∧ 100 * p.total ≤ h * p.subjects

/-- Conduct: the general success entered. -/
abbrev Success := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- One line of st. 2: under `cond` the general success is `g`. -/
def line (article : String) (cond : Pupil → Prop) (g : Nat) : Norm Pupil Success :=
  { source := src article
    enacted := 20010901
    scope := cond
    deontic := .duty fun _ c => c = g }

/-! ## Each line standing alone -/

/-- "vrlo dobrim uspjehom ako je postigao prosječnu ocjenu najmanje 3,50" -/
def veryGoodAlone : Norm Pupil Success := line "čl. 67 st. 2 alineja 2" (·.atLeast 350) 4
/-- "dobrim uspjehom ako je postigao prosječnu ocjenu najmanje 2,50" -/
def goodAlone : Norm Pupil Success := line "čl. 67 st. 2 alineja 3" (·.atLeast 250) 3
/-- "dovoljnim uspjehom ako je imao sve prolazne ocjene i prosječnu ocjenu od 2,00 do 2,50" -/
def sufficientAlone : Norm Pupil Success :=
  line "čl. 67 st. 2 alineja 4" (fun p => p.allPassing = true ∧ p.atLeast 200 ∧ p.atMost 250) 2
/-- "odličnim uspjehom ako je postigao prosječnu ocjenu najmanje 4,50" -/
def excellentAlone : Norm Pupil Success := line "čl. 67 st. 2 alineja 1" (·.atLeast 450) 5

theorem lines_collide {a₁ a₂ : String} {c₁ c₂ : Pupil → Prop} {g₁ g₂ : Nat} {p : Pupil}
    (h₁ : c₁ p) (h₂ : c₂ p) (hg : g₁ ≠ g₂) : Collide (line a₁ c₁ g₁) (line a₂ c₂ g₂) p :=
  ⟨Norm.applies_of_no_exceptions rfl h₁, Norm.applies_of_no_exceptions rfl h₂,
    fun _ h => hg (Eq.trans (Eq.symm h.1) h.2)⟩

/-- Ten subjects, five graded 2 and five graded 3: the average is exactly 2,50. Alone, lines 3 and 4 collide. -/
theorem alone_collide_at_2_50 : Collide goodAlone sufficientAlone ⟨10, 25, true⟩ :=
  lines_collide (show Pupil.atLeast ⟨10, 25, true⟩ 250 by unfold Pupil.atLeast; decide)
    (show true = true ∧ Pupil.atLeast ⟨10, 25, true⟩ 200 ∧ Pupil.atMost ⟨10, 25, true⟩ 250 by
      unfold Pupil.atLeast Pupil.atMost; decide)
    (by decide)

/-- But alone, lines 2 and 3 collide just as well for an ordinary average of 4,00 … -/
theorem alone_collide_at_4 : Collide veryGoodAlone goodAlone ⟨10, 40, true⟩ :=
  lines_collide (show Pupil.atLeast ⟨10, 40, true⟩ 350 by unfold Pupil.atLeast; decide)
    (show Pupil.atLeast ⟨10, 40, true⟩ 250 by unfold Pupil.atLeast; decide) (by decide)

/-- … and lines 1 and 3 for 4,60. The lines were not written to stand alone. -/
theorem alone_collide_at_4_60 : Collide excellentAlone goodAlone ⟨10, 46, true⟩ :=
  lines_collide (show Pupil.atLeast ⟨10, 46, true⟩ 450 by unfold Pupil.atLeast; decide)
    (show Pupil.atLeast ⟨10, 46, true⟩ 250 by unfold Pupil.atLeast; decide) (by decide)

/-! ## Read from the top -/

/-- Line 1. -/
def excellent : Norm Pupil Success := excellentAlone
/-- Line 2, where line 1 is not reached. -/
def veryGood : Norm Pupil Success :=
  line "čl. 67 st. 2 alineja 2" (fun p => p.atLeast 350 ∧ ¬ p.atLeast 450) 4
/-- Line 3, where lines 1 and 2 are not reached. -/
def good : Norm Pupil Success :=
  line "čl. 67 st. 2 alineja 3" (fun p => p.atLeast 250 ∧ ¬ p.atLeast 450 ∧ ¬ p.atLeast 350) 3
/-- Line 4, where lines 1 to 3 are not reached. -/
def sufficient : Norm Pupil Success :=
  line "čl. 67 st. 2 alineja 4" (fun p => (p.allPassing = true ∧ p.atLeast 200 ∧ p.atMost 250) ∧
    ¬ p.atLeast 450 ∧ ¬ p.atLeast 350 ∧ ¬ p.atLeast 250) 2

/-- Lines 3 and 4 never govern one pupil. -/
theorem no_collision (p : Pupil) : ¬ Collide good sufficient p :=
  fun h => h.2.1.1.2.2.2 h.1.1.1

theorem not_genuine : ¬ GenuineConflict good sufficient :=
  fun ⟨p, h⟩ => no_collision p h.1

/-- At exactly 2,50 the success is "dobar". -/
theorem good_at_2_50 : good.scope ⟨10, 25, true⟩ := by
  show Pupil.atLeast _ _ ∧ ¬ Pupil.atLeast _ _ ∧ ¬ Pupil.atLeast _ _
  unfold Pupil.atLeast
  decide

/-- Read from the top the list leaves nobody out: every pupil whose grades are all passing (so an average of at least 2,00) falls under a
line. -/
theorem every_pupil_has_a_line (p : Pupil) (hp : p.allPassing = true) (h : p.atLeast 200) :
    excellent.scope p ∨ veryGood.scope p ∨ good.scope p ∨ sufficient.scope p := by
  simp only [excellent, excellentAlone, veryGood, good, sufficient, line, Pupil.atLeast, Pupil.atMost, hp, true_and] at *
  omega

end BihLaw.Findings.Bih1074
