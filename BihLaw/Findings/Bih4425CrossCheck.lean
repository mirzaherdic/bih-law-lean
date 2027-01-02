import BihLaw.Defects

/-!
# BIH-4425, cross-check (MH-3957): a trainee who passes the professional exam before the period after which it may be taken

Written from the articles, before the first module was opened. Zakon o socijalnoj skrbi (NN HBŽ 5/98, 6/23).

* Čl. 186 st. 1: 'Nakon isteka godine dana obavljenog vježbeničkog staža stručni djelatnici stječu pravo polaganja stručnog ispita pred ispitnim povjerenstvom
  ministarstva nadležnog za poslove socijalne skrbi.'
* Čl. 186 st. 2: 'Ako vježbenik položi stručni ispit prije isteka roka iz stavka 1. ovoga članka može ostati u svojstvu vježbenika do isteka toga roka.'
* Čl. 185 st. 1: traineeship of 12 months (higher education) or 6 months (secondary); 5/98 had 20 and 12. St. 2: it may be prolonged.

**What is read.** St. 2 names the period of 'stavka 1. ovoga članka', the year of completed traineeship, and 'stručni ispit' is the exam of st. 1, passed by who has
the right to sit it. Every way to it needs the traineeship: čl. 188 st. 4 gives the right to who did it elsewhere, without another period. Čl. 190 st. 1 takes
persons with longer work experience out of the rules on traineeship: no trainees. Čl. 189 concerns an exam passed in another activity: not this exam.
The minister's rules on the exam (čl. 187) were not found in the corpus; a bylaw could not give the right earlier.

**Where it comes from.** With the traineeship of 20 months in 5/98 the exam could be passed after twelve and the trainee could stay to the end of the twenty: a period of
čl. 185 st. 1, not of čl. 186 st. 1 (`live_in_1998_with_other_reference`). Čl. 186 was not changed; its letter was dead then too.
-/

namespace BihLaw.Findings.Bih4425CrossCheck

/-- A trainee who sat the exam. Times in months of completed traineeship. -/
structure Trainee where
  higherEducation : Bool
  /-- Traineeship completed when the exam was passed. -/
  atExam : Nat
  passed : Bool

/-- The period of čl. 186 st. 1: 'godine dana'. -/
def examPeriod : Nat := 12

/-- Čl. 186 st. 1: the right to sit the exam. -/
def MaySit (s : Trainee) : Prop := examPeriod ≤ s.atExam

def source : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi"
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := "čl. 186 st. 2" }

/-- Čl. 186 st. 2 for a period `period`: the trainee passed the exam, which st. 1 lets them sit, before the period ran out. Content: may stay a trainee up to a month not
after the end of the period. -/
def stay (period : Trainee → Nat) : Norm Trainee Nat :=
  { source := source
    enacted := 19980405
    scope := fun s => s.passed = true ∧ MaySit s ∧ s.atExam < period s
    deontic := .permission fun s month => s.atExam ≤ month ∧ month ≤ period s }

/-- **BIH-4425.** The exam is passed after the year at the earliest, so never before the year runs out. -/
theorem defect : DeadRule (stay fun _ => examPeriod) := by
  intro s ⟨_, h, h'⟩
  exact Nat.not_lt_of_le h h'

/-! ## Controls -/

/-- Traineeship of čl. 185 st. 1 as written in 5/98. -/
def traineeship1998 (s : Trainee) : Nat := if s.higherEducation then 20 else 12

/-- Traineeship of čl. 185 st. 1 since 6/23. -/
def traineeship (s : Trainee) : Nat := if s.higherEducation then 12 else 6

/-- Had st. 2 named the period of čl. 185 st. 1, the rule would have lived in 1998: exam in the thirteenth month of twenty. -/
theorem live_in_1998_with_other_reference : ¬ DeadRule (stay traineeship1998) :=
  not_deadRule_of_scope (s := ⟨true, 13, true⟩) ⟨rfl, by unfold MaySit examPeriod; decide, by show (13 : Nat) < 20; omega⟩

/-- With the traineeship of today that reading does not save it either (a prolonged traineeship, čl. 185 st. 2, aside). -/
theorem dead_today_with_other_reference : DeadRule (stay traineeship) := by
  intro s ⟨_, h, h'⟩
  unfold MaySit examPeriod at h
  unfold traineeship at h'
  split at h' <;> omega

/-- Without the condition of st. 1 the rule lives: that condition alone kills it. So it would live if a commission could admit a trainee before the right arises, which
no provision says. -/
theorem live_without_first_paragraph : ∃ s : Trainee, s.passed = true ∧ s.atExam < examPeriod :=
  ⟨⟨true, 9, true⟩, rfl, by show (9 : Nat) < 12; omega⟩

end BihLaw.Findings.Bih4425CrossCheck
