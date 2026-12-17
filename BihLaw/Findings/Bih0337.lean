import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0337: first-cycle student repeating the final year: full-time status lasts at most twice the programme's years and ends when that period passes (RS Zakon o visokom obrazovanju čl. 75 st. 4, čl. 78 st. 2) vs a final-year student who has not met all obligations repeats the year 'i ima status redovnog studenta' with no limit (čl. 75 st. 5)

Zakon o visokom obrazovanju (Republika Srpska; Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 applied by hand
in `corpus/`, not an official consolidated text). 107/24 (čl. 18) replaced the whole of čl. 75; čl. 78 is the 67/20
text. Formalized in MH-493.

čl. 75 st. 4: 'Status redovnog studenta prvog ciklusa studija traje najduže u dvostrukom broju akademskih godina
potrebnih za realizaciju studijskog programa.'
čl. 75 st. 5: 'Student završne godine prvog ciklusa studija koji nije ispunio sve obaveze određene studijskim programom
obnavlja završnu godinu studija i ima status redovnog studenta.'
čl. 75 st. 6: 'Student završne godine drugog ciklusa studija koji nije ispunio sve obaveze određene studijskim
programom može obnoviti završnu godinu studija najviše dva puta u statusu redovnog studenta.'
čl. 78 st. 2: 'Status redovnog studenta prestaje i kada student ne završi studije u roku iz člana 75. stav 4. ovog
zakona.'
čl. 144 st. 1: 'Upis studenata u prvu godinu studija u skladu sa odredbama ovog zakona vršiće se od akademske
2020/2021. godine.'

Modelling choices.
* Situation: a full-time (redovni) first-cycle student at the moment of enrolment in an academic year: the programme's
  length in academic years, the academic years already spent in full-time status, whether the student is in the final
  year, whether all obligations of the programme are met, whether the student is on leave of rights and obligations
  (čl. 72; left out of the witness). Conduct: the status in which the institution enrols the student.
* čl. 78 st. 2 with čl. 75 st. 4 is one duty: when the full-time years already spent reach twice the programme's years
  and the student has not finished, full-time status has ended, so the student is not enrolled as full-time.
* čl. 75 st. 5 is a duty of the institution as much as a status rule: the final-year student who has not met all
  obligations repeats the final year 'i ima status redovnog studenta'. No limit is written (st. 6 writes one for the
  second cycle, 'najviše dva puta'); 'u skladu sa stavom 4.' of the 67/20 wording is no longer there.
* Priority: one act once 107/24 is consolidated, so posterior does not apply (same `source.act`); no clause yields or
  overrides; the scopes cross (a final-year repeater within the cap; a student past the cap who is not in the final
  year), so specialis does not decide (`unsettled_within_act_of_incomparable`).
* Reading: st. 5 is read by its words, as giving full-time status. A reading of st. 5 as saying only that repeating the
  final year does not by itself take full-time status away (unlike st. 3), leaving the cap to st. 4, removes the
  collision; so does a reading of the deletion as making st. 5 a special rule that overrides the cap by purpose. Both
  are recorded in the finding's explanation.
-/

namespace BihLaw.Findings.Bih0337

/-- A full-time first-cycle student enrolling in an academic year. -/
structure Enrolment where
  /-- Academic years the study programme needs (three or four, čl. 16 st. 2). -/
  programmeYears : Nat
  /-- Academic years already spent in full-time status. -/
  yearsUsed : Nat
  /-- The student is in the final year of the programme. -/
  finalYear : Bool
  /-- The student has met every obligation of the study programme (has finished). -/
  allObligationsMet : Bool
  deriving Repr

/-- The status in which the institution enrols the student. -/
inductive Status where
  | fullTime
  | notFullTime
  deriving DecidableEq, Repr

def act : String := "Zakon o visokom obrazovanju"

def gazette : String := "Službeni glasnik Republike Srpske 67/20, 107/24"

/-- čl. 78 st. 2 with čl. 75 st. 4: "Status redovnog studenta prestaje i kada student ne završi studije u roku iz člana
75. stav 4. ovog zakona." / "Status redovnog studenta prvog ciklusa studija traje najduže u dvostrukom broju akademskih
godina potrebnih za realizaciju studijskog programa."

Conditions encoded: a first-cycle student who has not finished (not all obligations met) and has already spent twice
the programme's academic years in full-time status. Compliant: not enrolled as full-time. -/
def capEnds : Norm Enrolment Status :=
  { source := { jurisdiction := .rs, rank := .law, act := act, gazette := gazette,
                article := "čl. 78 st. 2 (with čl. 75 st. 4)" }
    scope := fun e => e.allObligationsMet = false ∧ 2 * e.programmeYears ≤ e.yearsUsed
    deontic := .duty fun _ st => st = .notFullTime }

/-- čl. 75 st. 5: "Student završne godine prvog ciklusa studija koji nije ispunio sve obaveze određene studijskim
programom obnavlja završnu godinu studija i ima status redovnog studenta."

Conditions encoded: a first-cycle student in the final year who has not met all obligations; no limit on the years
used. Compliant: enrolled (repeating the final year) as full-time. -/
def finalYearRepeat : Norm Enrolment Status :=
  { source := { jurisdiction := .rs, rank := .law, act := act, gazette := gazette, article := "čl. 75 st. 5" }
    scope := fun e => e.finalYear = true ∧ e.allObligationsMet = false
    deontic := .duty fun _ st => st = .fullTime }

/-- Witness: a student enrolled full-time in the first year of a three-year programme in 2020/21 (the first enrolment
under this law, čl. 144 st. 1), reached the third year and repeated it in 2024/25 and 2025/26 without meeting all
obligations; in October 2026 the student enrols for 2026/27, after six full-time years. -/
def witness : Enrolment := { programmeYears := 3, yearsUsed := 6, finalYear := true, allObligationsMet := false }

theorem collide : Collide capEnds finalYearRepeat witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro st ⟨h1, h2⟩
  exact Status.noConfusion (h1.symm.trans h2)

/-- A final-year repeater within the cap: under st. 5, not under the cap. -/
def withinCap : Enrolment := { programmeYears := 3, yearsUsed := 3, finalYear := true, allObligationsMet := false }

/-- A student past the cap who is not in the final year (repeating the second year): under the cap, not under st. 5. -/
def pastCapSecondYear : Enrolment :=
  { programmeYears := 3, yearsUsed := 6, finalYear := false, allObligationsMet := false }

theorem unsettled : ¬ Settled capEnds finalYearRepeat ∧ ¬ Settled finalYearRepeat capEnds :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := pastCapSecondYear) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := withinCap) ⟨rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a student enrolled full-time in 2020/21 in a three-year first-cycle programme (180 ECTS)
repeats the final year in 2024/25 and 2025/26 without meeting all obligations and enrols again in October 2026. Six
full-time years, twice the programme's three, have passed, so under čl. 75 st. 4 and čl. 78 st. 2 the student's
full-time status has ended; under čl. 75 st. 5 the student repeats the final year 'i ima status redovnog studenta'. The
institution cannot enrol the student both as full-time and as no longer full-time. Both provisions are of one act, no
clause yields, and neither scope lies inside the other, so no reconciling rule decides. -/
theorem conflict : GenuineConflict capEnds finalYearRepeat :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0337
