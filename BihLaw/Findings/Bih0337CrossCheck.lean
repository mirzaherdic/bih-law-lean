import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0337, cross-check (MH-497)

Second formalization, written without reading `BihLaw.Findings.Bih0337` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-visokom-obrazovanju/` (67/20 with 107/24 applied by hand; 107/24 čl. 18 replaced
the whole of čl. 75).

**The provisions.** Zakon o visokom obrazovanju (RS), as amended by 107/24:

* čl. 75 st. 4: "Status redovnog studenta prvog ciklusa studija traje najduže u dvostrukom broju
  akademskih godina potrebnih za realizaciju studijskog programa."
* čl. 78 st. 2: "Status redovnog studenta prestaje i kada student ne završi studije u roku iz člana 75.
  stav 4. ovog zakona."
* čl. 75 st. 5: "Student završne godine prvog ciklusa studija koji nije ispunio sve obaveze određene
  studijskim programom obnavlja završnu godinu studija i ima status redovnog studenta." No limit and
  no reference to st. 4; compare st. 6 for the second cycle: "… može obnoviti završnu godinu studija
  najviše dva puta u statusu redovnog studenta."

**Scope articles read.** čl. 150 st. 1: the law does not apply to theological faculties, higher
theological schools and theological academies. čl. 142: "Studenti upisani u skladu sa ranije važećim
Zakonom o visokom obrazovanju imaju pravo da završe studij u skladu sa tim zakonom." čl. 144 st. 1:
enrolment under this law from the academic year 2020/2021. čl. 72: rights and obligations of a student
may be suspended ('mirovanje'); the law does not say whether such years count towards st. 4. čl. 78
st. 1 t. 4: student status ends "kada student ne obnovi upis u istu godinu u propisanom roku". These are
conditions of both norms alike (situation fields): a student of a non-theological institution, enrolled
under this law, renewing in time; the witness had no suspension, so the count of years is not in doubt.

**The collision.** A student enrolled in 2020/2021 in a three-year first-cycle programme who, by the
start of 2026/2027, has held full-time status for six academic years (twice three) and is in the final
year without having met all obligations. čl. 75 st. 4 with čl. 78 st. 2: the full-time status has
ended, the institution may not keep treating the student as full-time. čl. 75 st. 5: the student
renews the final year "i ima status redovnog studenta". No conduct of the institution does both.

**Priority.** One act, one legal order and rank; neither provision says which prevails (no 'bez obzira
na', no 'osim u slučaju iz stava 4.'). The conditions cross: st. 5 also governs a final-year student
within the period, st. 4 with čl. 78 st. 2 also a student in an earlier year past it. So neither is
narrower and posterior does not order one act's provisions: genuine
(`unsettled_within_act_of_incomparable`). That 107/24 replaced the whole of čl. 75 (the claim says it
dropped 'u skladu sa stavom 4.' from st. 5) does not by itself make st. 5 override st. 4: the earlier
text of st. 5 is not in `corpus/`, and a dropped cross-reference is no express clause.

**Readings.**

* Both provisions are read as rules on the status the institution must recognise; the conduct is
  whether, in the academic year that follows, the institution enrols the student in the final year and
  with full-time status.
* 'Dvostruki broj akademskih godina potrebnih za realizaciju studijskog programa' is twice the
  programme's length in academic years; the status has ended once that many academic years in full-time
  status have passed without the studies being completed.
-/

namespace BihLaw.Findings.Bih0337CrossCheck

open BihLaw

/-- A student at the start of an academic year. -/
structure Situation where
  /-- the cycle of studies (1, 2 or 3) -/
  cycle : Nat
  /-- academic years the programme needs ('broj akademskih godina potrebnih za realizaciju
  studijskog programa') -/
  programmeYears : Nat
  /-- academic years already spent in full-time status, suspension ('mirovanje', čl. 72) not counted -/
  fullTimeYears : Nat
  /-- the studies are completed -/
  completed : Bool
  /-- the student is in the final year of the programme -/
  finalYear : Bool
  /-- the student has met all obligations the programme sets -/
  obligationsMet : Bool
  /-- the institution is a theological faculty, school or academy (čl. 150 st. 1) -/
  theological : Bool
  /-- enrolled under this law, not under the earlier one (čl. 142, čl. 144 st. 1) -/
  underThisLaw : Bool
  /-- the student renews enrolment within the prescribed time (čl. 78 st. 1 t. 4) -/
  renewsInTime : Bool
  deriving Repr, DecidableEq

/-- What the institution does for the coming academic year. -/
structure Conduct where
  /-- enrols the student again in the final year -/
  renewsFinalYear : Bool
  /-- treats the student as a full-time student ('status redovnog studenta') -/
  fullTime : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

/-- The conditions of the law's reach common to both norms (čl. 150 st. 1, čl. 142, čl. 78 st. 1
t. 4). -/
def governed (s : Situation) : Prop :=
  s.theological = false ∧ s.underThisLaw = true ∧ s.renewsInTime = true

/-- čl. 75 st. 4 with čl. 78 st. 2: "Status redovnog studenta prvog ciklusa studija traje najduže u
dvostrukom broju akademskih godina potrebnih za realizaciju studijskog programa."; "Status redovnog
studenta prestaje i kada student ne završi studije u roku iz člana 75. stav 4." Conditions: a first-cycle
student who has spent twice the programme's years in full-time status without completing the studies.
Duty: no further full-time status. -/
def statusEnds : Norm Situation Conduct :=
  { source := src "čl. 75 st. 4, čl. 78 st. 2",
    scope := fun s => governed s ∧ s.cycle = 1 ∧ 2 * s.programmeYears ≤ s.fullTimeYears ∧
      s.completed = false,
    deontic := .duty fun _ c => c.fullTime = false }

/-- čl. 75 st. 5: "Student završne godine prvog ciklusa studija koji nije ispunio sve obaveze određene
studijskim programom obnavlja završnu godinu studija i ima status redovnog studenta." Conditions: a
first-cycle student in the final year who has not met all obligations (so has not completed). Duty: the
student renews the final year in full-time status. -/
def renewsFullTime : Norm Situation Conduct :=
  { source := src "čl. 75 st. 5",
    scope := fun s => governed s ∧ s.cycle = 1 ∧ s.finalYear = true ∧ s.obligationsMet = false ∧
      s.completed = false,
    deontic := .duty fun _ c => c.renewsFinalYear = true ∧ c.fullTime = true }

/-- A first-cycle student of a three-year programme, enrolled in 2020/2021, six years in full-time
status, in the final year with obligations outstanding, renewing in time. -/
def witness : Situation :=
  { cycle := 1, programmeYears := 3, fullTimeYears := 6, completed := false, finalYear := true,
    obligationsMet := false, theological := false, underThisLaw := true, renewsInTime := true }

/-- In the third year, within the period: only st. 5 governs. -/
def withinPeriod : Situation := { witness with fullTimeYears := 2 }

/-- Stuck in the second year past the period: only st. 4 with čl. 78 st. 2 governs. -/
def earlierYear : Situation := { witness with finalYear := false }

theorem collide : Collide statusEnds renewsFullTime witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨h1, _, h2⟩
  have h1 : c.fullTime = false := h1
  rw [h1] at h2
  cases h2

theorem not_moreSpecific_ends : ¬ MoreSpecific statusEnds renewsFullTime :=
  not_moreSpecific_of (t := earlierYear) ⟨⟨rfl, rfl, rfl⟩, rfl, by decide, rfl⟩
    (fun h => absurd h.2.2.1 (by decide))

theorem not_moreSpecific_renews : ¬ MoreSpecific renewsFullTime statusEnds :=
  not_moreSpecific_of (t := withinPeriod) ⟨⟨rfl, rfl, rfl⟩, rfl, rfl, rfl, rfl⟩
    (fun h => absurd h.2.2.1 (by decide))

/-- A first-cycle student of a three-year programme who has held full-time status for six academic
years and is in the final year with obligations outstanding: čl. 75 st. 4 with čl. 78 st. 2 end the
full-time status, čl. 75 st. 5 has the student renew the final year in full-time status. Provisions of
one act whose conditions cross, with no clause on priority: genuine. -/
theorem conflict : GenuineConflict statusEnds renewsFullTime :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_moreSpecific_ends not_moreSpecific_renews
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: within the period (two years in status) st. 4 does not govern, so there is no
collision. -/
theorem no_collision_within_period : ¬ Collide statusEnds renewsFullTime withinPeriod := by
  intro ⟨h, _, _⟩
  exact absurd h.1.2.2.1 (by decide)

end BihLaw.Findings.Bih0337CrossCheck
