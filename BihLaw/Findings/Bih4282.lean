import BihLaw.Defects

/-!
# BIH-4282: general success of a first-grade pupil in Kanton 10 (Zakon o osnovnom školstvu čl. 47 st. 4 with st. 1 to 3, čl. 45 st. 1, 3)

`impossible_duty`. Formalized in MH-3703. Text: 12/04 with 12/08 applied (corpus `meta.json`). Until 12/08 all subjects were graded with numbers ('Ocjene iz nastavnih predmeta utvrđuju se brojčano'); 12/08 changed čl. 45 st. 1 and čl. 46, not čl. 47.

* čl. 45 st. 1: 'Učenici se ocjenjuju iz svakog nastavnog predmeta i iz vladanja. Ocjene iz nastavnog predmeta utvrđuju opisno u prvom razredu, a brojčano od drugog polugodišta II. razreda do IX. razreda.' st. 3: 'Na kraju nastavne godine utvrđuje se
  opći uspjeh učenika.'
* čl. 46 st. 1: 'Brojčana ocjena učenika u pojedinim nastavnim predmetima utvrđuje se kao: odličan (5), vrlo dobar (4), dobar (3), dovoljan (2) i nedovoljan (1).'
* čl. 47 st. 1: 'Učeniku koji je ocijenjen iz svih nastavnih predmeta utvrđuje se opći uspjeh. Opći uspjeh utvrđuje se kao: odličan, vrlo dobar, dobar, dovoljan i nedovoljan.'
* čl. 47 st. 2: 'Učenik koji nema negativnih ocjena, postigao je opći uspjeh: a) odličan- ako ima srednju ocjenu najmanje 4,50, b) vrlo dobar - ako ima srednju ocjenu od 3,50 do 4,49, c) dobar - ako ima srednju ocjenu od 2,50 do 3,49,dovoljan d) dovoljan -
  ako ima srednju ocjenu 2 do 2,49.'
* čl. 47 st. 3: 'Srednja ocjena utvrđuje se kao aritmetička sredina pozitivnih ocjena iz svakog nastavnog predmeta. Učenik ima nedovoljan uspjeh ako ima barem jednu ocjenu nedovoljan (1)'
* čl. 47 st. 4: 'Opći uspjeh učenika od prvog do četvrtog razreda utvrđuje razredni učitelj.'

**The reading** (`Reading.byTheMean`): a pupil graded descriptively is 'ocijenjen' (čl. 45 st. 1 calls descriptive grades 'ocjene' and says all pupils 'se ocjenjuju'), st. 4 names the first grade, and the five levels of st. 1 are fixed by the mean or by a mark
of 1. A descriptive grade is no number: there is no mean and no 1, so no level can be determined.

**Controls.** Nothing is impossible if čl. 47 covers only pupils graded with numbers (`possible_if_only_numerical`), or if the general success of a first-grade pupil may itself be descriptive (`possible_if_descriptive`). No words of the law say either; the
rulebook on assessment (6/11, 9/21) čl. 12 st. 4 has first-grade pupils graded descriptively and says nothing of their general success. For a pupil graded with numbers a level can always be determined (`level_exists`).

A mean between two bands (4,495) is given to the lower one; the witness has no mean at all.
-/

namespace BihLaw.Findings.Bih4282

open BihLaw

/-- The grade in one subject at the end of the year. -/
inductive Grade where
  /-- 'brojčana ocjena' (čl. 46), 1 to 5 -/
  | number (n : Nat)
  /-- 'opisno' (čl. 45 st. 1) -/
  | descriptive
  deriving DecidableEq, Repr

/-- A pupil of a class teacher at the end of the teaching year, graded in every subject. -/
structure Pupil where
  /-- grade of school, 1 to 9 -/
  year : Nat
  endOfYear : Bool
  /-- the grade in each subject -/
  grades : List Grade
  deriving DecidableEq, Repr

/-- The five levels of čl. 47 st. 1. -/
inductive Level where
  | odlican | vrloDobar | dobar | dovoljan | nedovoljan
  deriving DecidableEq, Repr

structure Conduct where
  /-- the level the class teacher determines -/
  level : Option Level
  /-- the class teacher describes the pupil's general success in words -/
  described : Bool
  deriving DecidableEq, Repr

/-- The marks, when every subject has one: otherwise there is no mean of the marks 'iz svakog nastavnog predmeta'. -/
def marks : List Grade → Option (List Nat)
  | [] => some []
  | .number n :: gs => (marks gs).map (n :: ·)
  | .descriptive :: _ => none

/-- The mean of the marks `ms`, in hundredths, is at least `h` (`h` times the number of marks is at most a hundred times their sum). -/
def MeanAtLeast (ms : List Nat) (h : Nat) : Prop := h * ms.length ≤ 100 * ms.sum

/-- čl. 47 st. 2 and 3: when a pupil with these grades has the level. -/
def Has (gs : List Grade) : Level → Prop
  | .nedovoljan => Grade.number 1 ∈ gs
  | .odlican => Grade.number 1 ∉ gs ∧ ∃ ms, marks gs = some ms ∧ ms ≠ [] ∧ MeanAtLeast ms 450
  | .vrloDobar => Grade.number 1 ∉ gs ∧ ∃ ms, marks gs = some ms ∧ ms ≠ [] ∧ MeanAtLeast ms 350 ∧ ¬ MeanAtLeast ms 450
  | .dobar => Grade.number 1 ∉ gs ∧ ∃ ms, marks gs = some ms ∧ ms ≠ [] ∧ MeanAtLeast ms 250 ∧ ¬ MeanAtLeast ms 350
  | .dovoljan => Grade.number 1 ∉ gs ∧ ∃ ms, marks gs = some ms ∧ ms ≠ [] ∧ MeanAtLeast ms 200 ∧ ¬ MeanAtLeast ms 250

/-- Every subject is graded with a mark from 1 to 5 (čl. 46). -/
def Numerical (gs : List Grade) : Prop := ∀ g ∈ gs, ∃ n, g = .number n ∧ 1 ≤ n ∧ n ≤ 5

/-- čl. 45 st. 1: in the first grade every subject is graded descriptively. -/
def Lawful (s : Pupil) : Prop := s.year = 1 → ∀ g ∈ s.grades, g = .descriptive

inductive Reading where
  /-- čl. 47 covers every graded pupil, and the level is fixed by st. 2 and 3 (the finding's reading) -/
  | byTheMean
  /-- čl. 47 covers only pupils graded with numbers -/
  | onlyNumerical
  /-- a first-grade pupil's general success may be stated in words -/
  | descriptiveAllowed
  deriving DecidableEq, Repr

def Covered : Reading → Pupil → Prop
  | .onlyNumerical, s => Numerical s.grades
  | _, _ => True

def Determines : Reading → Pupil → Conduct → Prop
  | .descriptiveAllowed, s, c => (∃ l, c.level = some l ∧ Has s.grades l) ∨ (s.year = 1 ∧ c.described = true)
  | _, s, c => ∃ l, c.level = some l ∧ Has s.grades l

/-- čl. 47 st. 4 with st. 1 to 3 and čl. 45 st. 1, 3 (quoted above). Conditions: a pupil of the first to the fourth grade, at the end of the teaching year, graded in every subject as čl. 45 st. 1 orders. Compliant: the class teacher determines
a level the pupil has by st. 2 and 3. -/
def determine (r : Reading) : Norm Pupil Conduct :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
                gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article := "čl. 47 st. 4" }
    scope := fun s => 1 ≤ s.year ∧ s.year ≤ 4 ∧ s.endOfYear = true ∧ s.grades ≠ [] ∧ Lawful s ∧ Covered r s
    deontic := .duty (Determines r) }

/-- No level of čl. 47 fits a pupil whose first subject, and every other, is graded in words. -/
theorem no_level {gs : List Grade} (hne : gs ≠ []) (hd : ∀ g ∈ gs, g = .descriptive) (l : Level) : ¬ Has gs l := by
  have h1 : Grade.number 1 ∉ gs := fun h => Grade.noConfusion (hd _ h)
  have h2 : marks gs = none := by
    cases gs with
    | nil => exact absurd rfl hne
    | cons g gs => rw [hd g (List.mem_cons_self _ _)]; rfl
  cases l <;> simp [Has, h1, h2]

/-- The duty is impossible for every first-grade pupil it covers. -/
theorem impossible_in_first_grade (s : Pupil) (h : (determine .byTheMean).applies s) (h1 : s.year = 1) :
    ImpossibleDutyAt (determine .byTheMean) s :=
  ⟨h, fun _ ⟨l, _, hl⟩ => no_level h.1.2.2.2.1 (h.1.2.2.2.2.1 h1) l hl⟩

/-- A first-grade pupil in June, graded in words in three subjects. -/
def pupil : Pupil := { year := 1, endOfYear := true, grades := [.descriptive, .descriptive, .descriptive] }

/-- **The defect.** The class teacher must determine the first-grade pupil's general success, and none of the five levels can be determined without marks. -/
theorem defect : ImpossibleDuty (determine .byTheMean) :=
  ⟨pupil, impossible_in_first_grade pupil
    (Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, by decide, fun _ => by decide, trivial⟩) rfl⟩

/-! ## Controls -/

theorem marks_of_numerical : ∀ {gs : List Grade}, Numerical gs → Grade.number 1 ∉ gs →
    ∃ ms, marks gs = some ms ∧ ms.length = gs.length ∧ MeanAtLeast ms 200
  | [], _, _ => ⟨[], rfl, rfl, Nat.le_refl _⟩
  | g :: gs, h, h1 => by
    obtain ⟨n, rfl, hn, _⟩ := h g (List.mem_cons_self _ _)
    obtain ⟨ms, hm, hl, ha⟩ := marks_of_numerical (gs := gs) (fun g hg => h g (List.mem_cons_of_mem _ hg))
      (fun hg => h1 (List.mem_cons_of_mem _ hg))
    have hn1 : n ≠ 1 := fun e => h1 (by rw [e]; exact (List.mem_cons_self _ _))
    refine ⟨n :: ms, by simp [marks, hm], by simp [hl], ?_⟩
    simp only [MeanAtLeast, List.length_cons, List.sum_cons] at ha ⊢
    omega

/-- A pupil graded with numbers in every subject always has a level. -/
theorem level_exists {gs : List Grade} (hne : gs ≠ []) (h : Numerical gs) : ∃ l, Has gs l := by
  by_cases h1 : Grade.number 1 ∈ gs
  · exact ⟨.nedovoljan, h1⟩
  · obtain ⟨ms, hm, hl, h2⟩ := marks_of_numerical h h1
    have hms : ms ≠ [] := by
      intro e
      rw [e] at hl
      exact hne (List.eq_nil_of_length_eq_zero hl.symm)
    by_cases h450 : MeanAtLeast ms 450
    · exact ⟨.odlican, h1, ms, hm, hms, h450⟩
    · by_cases h350 : MeanAtLeast ms 350
      · exact ⟨.vrloDobar, h1, ms, hm, hms, h350, h450⟩
      · by_cases h250 : MeanAtLeast ms 250
        · exact ⟨.dobar, h1, ms, hm, hms, h250, h350⟩
        · exact ⟨.dovoljan, h1, ms, hm, hms, h2, h250⟩

theorem possible_if_only_numerical : ¬ ImpossibleDuty (determine .onlyNumerical) :=
  not_impossibleDuty_of_meetable (n := determine .onlyNumerical) rfl fun _ h =>
    (level_exists h.1.2.2.2.1 h.1.2.2.2.2.2).elim fun l hl => ⟨⟨some l, false⟩, l, rfl, hl⟩

/-- In the first grade a description is enough on this reading. -/
theorem possible_if_descriptive (s : Pupil) (h1 : s.year = 1) : ¬ ImpossibleDutyAt (determine .descriptiveAllowed) s :=
  fun h => h.2 ⟨none, true⟩ (Or.inr ⟨h1, rfl⟩)

end BihLaw.Findings.Bih4282
