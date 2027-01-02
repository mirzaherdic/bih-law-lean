import BihLaw.Defects

/-!
# BIH-4425: a social care trainee in Kanton 10 who passes the professional exam before the year of traineeship is over (law čl. 186 st. 2), though the right to sit it arises only after that year (st. 1)

Formalized in MH-3759. Zakon o socijalnoj skrbi, Narodne novine Hercegbosanske županije 5/98, 6/23 (amendments applied in `corpus/`).

* čl. 186 st. 1: 'Nakon isteka godine dana obavljenog vježbeničkog staža stručni djelatnici stječu pravo polaganja stručnog ispita pred ispitnim povjerenstvom
  ministarstva nadležnog za poslove socijalne skrbi.'
* čl. 186 st. 2: 'Ako vježbenik položi stručni ispit prije isteka roka iz stavka 1. ovoga članka može ostati u svojstvu vježbenika do isteka toga roka.'
* čl. 185 st. 1: 'Vježbenički staž za djelatnike s visokom i višom stručnom spremom traje 12 mjeseci, a za djelatnike srednje stručne spreme 6 mjeseci.'
  In 5/98: 20 and 12 months; 6/23 čl. 41 shortened them. St. 2 allows an extension 'i nakon proteka roka iz stavka 1.'.
* čl. 188 st. 4: 'Pravo na polaganje stručnog ispita ima i stručni djelatnik koji je vježbenički staž obavio kod pravne ili fizičke osobe koja obavlja poslove
  socijalne skrbi.'

**Readings (`Reading`).**
* `byRight`. Taken: 'položi stručni ispit' is an exam sat with the right of st. 1. If an exam to which a commission admitted the trainee without that right also
  counts, the rule has a case (`live_if_admitted_early`). For that: st. 2 itself supposes an early exam. Against: no provision lets a commission admit anyone early.
* `term`. Taken: 'roka iz stavka 1. ovoga članka' is the year of čl. 186 st. 1. If it was meant to be the traineeship of čl. 185 st. 1, the rule made sense in
  5/98 (exam after 12 of 20 months, `live_in_1998_with_the_term_of_185`), but since 6/23 it is dead on that reading too (`defect_with_the_term_of_185`).
* `elsewhere`. Taken: čl. 188 st. 4 only says where the traineeship may have been done and leaves the year as it is. If it gave a right of its own without the year,
  a worker with secondary education could pass after six months (`live_if_188_gives_its_own_right`).

Čl. 189 (an exam passed in another field) is about another exam, and čl. 190 about workers who are no trainees.
-/

namespace BihLaw.Findings.Bih4425

open BihLaw

/-- A professional worker of social care at the exam. Time is counted in completed months of traineeship. -/
structure Situation where
  /-- still a trainee when passing -/
  trainee : Bool
  passed : Bool
  /-- high or higher education; otherwise secondary -/
  higher : Bool
  monthsAtExam : Nat
  /-- čl. 188 st. 4: the traineeship was completed with a legal or natural person that does social care work -/
  completedElsewhere : Bool

inductive Term where
  | yearOf186
  | traineeshipOf185

structure Reading where
  byRight : Bool
  term : Term
  elsewhere : Bool

def taken : Reading := { byRight := true, term := .yearOf186, elsewhere := false }

/-- The lengths of traineeship in čl. 185 st. 1, in months. -/
structure Lengths where
  higher : Nat
  secondary : Nat

def lengths1998 : Lengths := { higher := 20, secondary := 12 }
def lengths2023 : Lengths := { higher := 12, secondary := 6 }

/-- When the period of čl. 186 st. 2 runs out. -/
def periodEnd (r : Reading) (l : Lengths) (s : Situation) : Nat :=
  match r.term with
  | .yearOf186 => 12
  | .traineeshipOf185 => if s.higher = true then l.higher else l.secondary

/-- Čl. 186 st. 1: the right to sit the exam, after a year of completed traineeship. -/
def RightToSit (r : Reading) (s : Situation) : Prop :=
  12 ≤ s.monthsAtExam ∨ (r.elsewhere = true ∧ s.completedElsewhere = true)

/-- Čl. 186 st. 2 (quoted above). Conditions: a trainee, who has passed the exam (with the right of st. 1), before the period runs out.
Conduct: whether the worker stays a trainee. -/
def staysTrainee (r : Reading) (l : Lengths) : Norm Situation Bool :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi"
                gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := "čl. 186 st. 2" }
    enacted := 19980405
    scope := fun s => s.trainee = true ∧ s.passed = true ∧ s.monthsAtExam < periodEnd r l s ∧ (r.byRight = true → RightToSit r s)
    deontic := .permission fun _ c => c = true }

/-- The rule as it stands since 6/23. Who passes before the year is over had no right to sit the exam; who has the right has the year behind them. -/
theorem defect : DeadRule (staysTrainee taken lengths2023) := by
  intro s ⟨_, _, hlt, hr⟩
  have h12 : s.monthsAtExam < 12 := hlt
  rcases hr rfl with h | h
  · omega
  · exact Bool.noConfusion h.1

/-- Dead also if 'roka iz stavka 1.' is the traineeship of čl. 185 st. 1: since 6/23 that is never longer than the year. -/
theorem defect_with_the_term_of_185 : DeadRule (staysTrainee { taken with term := .traineeshipOf185 } lengths2023) := by
  intro s ⟨_, _, hlt, hr⟩
  have h12 : s.monthsAtExam < 12 := by
    simp only [periodEnd, lengths2023] at hlt
    split at hlt <;> omega
  rcases hr rfl with h | h
  · omega
  · exact Bool.noConfusion h.1

/-! ## Controls -/

/-- On that reading the rule had a case in 5/98: a trainee with high education who passes after 14 of 20 months. -/
theorem live_in_1998_with_the_term_of_185 : ¬ DeadRule (staysTrainee { taken with term := .traineeshipOf185 } lengths1998) :=
  not_deadRule_of_scope (s := { trainee := true, passed := true, higher := true, monthsAtExam := 14, completedElsewhere := false })
    ⟨rfl, rfl, by show (14 : Nat) < 20; decide, fun _ => Or.inl (by show (12 : Nat) ≤ 14; decide)⟩

/-- On the reading taken the rule was dead in 5/98 already. -/
theorem defect_in_1998 : DeadRule (staysTrainee taken lengths1998) := defect

/-- If an exam sat without the right of st. 1 counts, the rule has a case. -/
theorem live_if_admitted_early : ¬ DeadRule (staysTrainee { taken with byRight := false } lengths2023) :=
  not_deadRule_of_scope (s := { trainee := true, passed := true, higher := true, monthsAtExam := 9, completedElsewhere := false })
    ⟨rfl, rfl, by show (9 : Nat) < 12; decide, fun h => Bool.noConfusion h⟩

/-- If čl. 188 st. 4 gives a right without the year, and the worker still counts as a trainee, the rule has a case. -/
theorem live_if_188_gives_its_own_right : ¬ DeadRule (staysTrainee { taken with elsewhere := true } lengths2023) :=
  not_deadRule_of_scope (s := { trainee := true, passed := true, higher := false, monthsAtExam := 7, completedElsewhere := true })
    ⟨rfl, rfl, by show (7 : Nat) < 12; decide, fun _ => Or.inr ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih4425
