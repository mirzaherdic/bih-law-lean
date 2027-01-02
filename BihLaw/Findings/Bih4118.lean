import BihLaw.Defects

/-!
# BIH-4118: the speech therapist of a primary school of Kanton 10: tasks of 45 hours within a week of 40 (rulebook 7/06 čl. 11 st. 1)

Pravilnik o normi neposrednog odgojno-obrazovnog rada po nastavnim predmetima i načinu utvrđivanja broja izvršitelja na odgojno-obrazovnim poslovima u osnovnoj školi (Narodne novine Hercegbosanske županije 7/06, 1/24). Formalized in MH-3651.

The texts.
* Čl. 11 st. 1: "Logoped u okviru 40 - satnoga radnoga tjedna obavlja sljedeće radne zadaće: … Logopedska dijagnostika | 1; Logopedske vježbe | 30; Priprema tehničkih sredstava | 1; Priprema jezičnog materijala | 1; Priprema didaktičkog
  materijala | 6; Logopedska dokumentacija | 2; Stručno usavršavanje | 1,5; Sudjelovanje u radu stručnih tijela | 1; Rad s roditeljima | 1,5; UKUPNO: | 40".
* Čl. 14: the director makes the schedule of the staff "sukladno ovom Pravilniku" and issues each employee "rješenje o 40-satnom tjednom radu". Law (12/04, 12/08) čl. 70: "Tjedno radno vrijeme učitelja i stručnih suradnika u osnovnoj školi traje 40 sati."

Readings the proof rests on.
* Each row fixes the hours of its task, and together they stay within the 40 hours ('u okviru', the printed total, čl. 14, the law).
* An hour is the same hour in every row and in the week.

The readings on which the duty can be met.
* The rows are upper limits or an orientation the school adapts to its size and needs (čl. 10 st. 1, on the professional associates of the regular school): `met_if_upper_limits`. Against it: čl. 10 st. 1 has the school set the norm 'prema odredbama ovoga Pravilnika', and čl. 9,
  which does want an orientation, says 'u pravilu'.
* The 30 hours of exercises are lessons of 45 minutes, as čl. 4 says of the extended stay ('sat po 45 minuta'): `met_if_lessons_of_45_minutes`. Against it: čl. 11 does not say so, and the printed total adds the rows as equal hours.
* A misprint. One wrong row can explain the total in two ways only: 1 for the 6 hours of didactic material, or 25 for the 30 of exercises (`one_row_repairs`). The act does not say which, so the plain sense of the table corrects nothing. The first is the
  likelier: a table of the same kind in another canton (Unsko-sanski kanton, preschool standards čl. XI) has 1 for didactic material and 30 for exercises.

Modelling choices. Situation: a speech therapist and an ordinary working week. Conduct: the minutes spent on each task.
-/

namespace BihLaw.Findings.Bih4118

open BihLaw

/-- A speech therapist of a primary school of the canton in one week. -/
structure Week where
  /-- employed full time, so that the week of 40 hours is theirs -/
  fullTime : Bool
  /-- an ordinary week: no leave or holiday shortens it -/
  ordinary : Bool
  deriving Repr

/-- The minutes of the week given to each task of čl. 11 st. 1. -/
structure Schedule where
  diagnostics : Nat
  exercises : Nat
  technicalMeans : Nat
  languageMaterial : Nat
  didacticMaterial : Nat
  documentation : Nat
  training : Nat
  professionalBodies : Nat
  parents : Nat
  deriving Repr, DecidableEq

def Schedule.total (c : Schedule) : Nat :=
  c.diagnostics + c.exercises + c.technicalMeans + c.languageMaterial + c.didacticMaterial + c.documentation + c.training + c.professionalBodies + c.parents

/-- The rows of the table, in minutes; the length of an hour of exercises is given (60 on the reading taken). -/
def table (lesson : Nat) : Schedule :=
  { diagnostics := 60, exercises := 30 * lesson, technicalMeans := 60, languageMaterial := 60, didacticMaterial := 6 * 60, documentation := 2 * 60,
    training := 90, professionalBodies := 60, parents := 90 }

/-- The week of 40 hours, in minutes. -/
def week : Nat := 40 * 60

def src : Source :=
  { jurisdiction := .canton "10", rank := .bylaw
    act := "Pravilnik o normi neposrednog odgojno-obrazovnog rada po nastavnim predmetima i načinu utvrđivanja broja izvršitelja na odgojno-obrazovnim poslovima u osnovnoj školi"
    gazette := "Narodne novine Hercegbosanske županije 7/06, 1/24", article := "čl. 11 st. 1" }

/-- The duty with its compliance left open. Conditions: full-time employment and an ordinary week ('40 - satnoga radnoga tjedna'). -/
def dutyWith (compliant : Schedule → Prop) : Norm Week Schedule :=
  { source := src, enacted := 20060712, scope := fun s => s.fullTime = true ∧ s.ordinary = true, deontic := .duty fun _ c => compliant c }

/-- Čl. 11 st. 1 (quoted above): every task for its hours, all within the week of 40 hours. -/
def tasks : Norm Week Schedule := dutyWith fun c => c = table 60 ∧ c.total ≤ week

/-- The rows give 45 hours. -/
theorem rows_total : (table 60).total = 45 * 60 := by decide

/-- The witness: a full-time speech therapist in any ordinary week. The nine tasks take 45 hours and the week has 40. -/
theorem defect : ImpossibleDuty tasks :=
  (impossibleDuty_iff rfl).2 ⟨⟨true, true⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, by
    rintro c ⟨rfl, h⟩
    exact absurd h (by decide)⟩

/-! ## The other readings -/

/-- The hours as least hours help no more: each row at least as printed is over 40 too. -/
theorem impossible_if_minimum : ImpossibleDuty (dutyWith fun c =>
    60 ≤ c.diagnostics ∧ 1800 ≤ c.exercises ∧ 60 ≤ c.technicalMeans ∧ 60 ≤ c.languageMaterial ∧ 360 ≤ c.didacticMaterial ∧ 120 ≤ c.documentation ∧
      90 ≤ c.training ∧ 60 ≤ c.professionalBodies ∧ 90 ≤ c.parents ∧ c.total ≤ week) :=
  (impossibleDuty_iff rfl).2 ⟨⟨true, true⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, by
    rintro c ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h⟩
    have h' : c.diagnostics + c.exercises + c.technicalMeans + c.languageMaterial + c.didacticMaterial + c.documentation + c.training + c.professionalBodies + c.parents ≤ 2400 := h
    omega⟩

/-- The table with one hour of didactic material. -/
def didacticOne : Schedule := { table 60 with didacticMaterial := 60 }

/-- The rows as upper limits: a week of 40 hours keeps them, for instance with one hour of didactic material. -/
theorem met_if_upper_limits : ¬ ImpossibleDuty (dutyWith fun c =>
    c.diagnostics ≤ 60 ∧ c.exercises ≤ 1800 ∧ c.technicalMeans ≤ 60 ∧ c.languageMaterial ≤ 60 ∧ c.didacticMaterial ≤ 360 ∧ c.documentation ≤ 120 ∧
      c.training ≤ 90 ∧ c.professionalBodies ≤ 60 ∧ c.parents ≤ 90 ∧ c.total = week) :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨didacticOne, by decide⟩

/-- The exercises in lessons of 45 minutes: the week has room for all tasks. -/
theorem met_if_lessons_of_45_minutes : ¬ ImpossibleDuty (dutyWith fun c => c = table 45 ∧ c.total ≤ week) :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨table 45, rfl, by decide⟩

/-- The hours of the nine rows in half hours, in the order printed. -/
def rows : List Nat := [2, 60, 2, 2, 12, 4, 3, 2, 3]

/-- To bring 45 hours to 40 by one row, that row must lose five hours. Only the rows of 30 and of 6 hours have as much. -/
theorem one_row_repairs : rows.sum = 90 ∧ rows.filter (fun r => 10 ≤ r) = [60, 12] := by decide

end BihLaw.Findings.Bih4118
