import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0305: return to regular schooling: a pupil may change status once in a school year (RS Pravilnik o upisu i načinu polaganja ispita vanrednih učenika 98/19, čl. 2 st. 4) vs a regular pupil who moved to part-time education during the year cannot continue regular education (Zakon o srednjem obrazovanju i vaspitanju čl. 97 st. 12)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text; čl. 97 as in 41/18, no
amending act changed it) and the Minister's Правилник о упису и начину полагања испита ванредних ученика (Službeni
glasnik Republike Srpske 98/19, the Ministry's own copy; not amended), adopted under čl. 98 st. 5 of the law.
Formalized in MH-486.

Law čl. 97 st. 3: 'Izuzetno, osim lica iz stava 2. ovog člana, pravo na vanredno obrazovanje mogu steći i sljedeća lica:
1) redovan učenik koji u toku školske godine odluči da pređe na vanredno obrazovanje, …'
Law čl. 97 st. 12: 'Učenik iz stava 3. tačka 1) ovog člana ne može nastaviti redovno obrazovanje.'
Rulebook čl. 2 st. 1–3: copies law čl. 97 st. 1–3 (st. 3 tač. 1 word for word in Cyrillic); it has no counterpart of
st. 12.
Rulebook čl. 2 st. 4: 'Ученик може у току једне школске године једном промијенити статус ученика.'
Rulebook čl. 2 st. 1: 'Ванредни ученик је ученик …': a part-time pupil is a pupil.

Modelling choices.
* Situation: a part-time pupil of an RS secondary school (the restriction to part-time pupils is in the type, for both
  norms alike), whether he became part-time as a regular pupil who decided during the school year to move to part-time
  education (law čl. 97 st. 3 tač. 1), and how many changes of status he has made in the current school year.
* Conduct: the status in which he continues his schooling (regular or part-time).
* Law čl. 97 st. 12 'ne može nastaviti redovno obrazovanje' is a prohibition with no time limit and no exception: the
  compliant conduct is to stay part-time.
* Reading of rulebook čl. 2 st. 4: 'може … једном промијенити статус' allows a pupil one change of status in each
  school year, in either direction; it names no direction and no class of pupil, and the only statuses of the rulebook
  are regular and part-time (čl. 2 st. 1–3). Read only as a limit ('at most once'), it still allows the one change it
  counts. Whether the rulebook meant to allow the return that the law forbids, or merely forgot st. 12, the text as
  adopted allows it.
* Within one school year the two agree (the move to part-time is that year's one change); the collision arises from
  the next school year on, which the witness takes. Other conditions of enrolment are not in question: the witness is
  16 and continues in the third grade (law čl. 62 st. 1, the age limit, concerns the first grade).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`. Law čl. 97 st. 12 was in force when the rulebook was
  adopted (2019).
-/

namespace BihLaw.Findings.Bih0305

/-- A part-time pupil of an RS secondary school. -/
structure PartTimePupil where
  /-- He became part-time as a regular pupil who decided during the school year to move to part-time education (law
  čl. 97 st. 3 tač. 1). -/
  movedDuringYear : Bool
  /-- Changes of status he has made in the current school year. -/
  changesThisYear : Nat
  deriving Repr

/-- The status in which the pupil continues his schooling. -/
inductive Status where
  | regular
  | partTime
  deriving DecidableEq, Repr

def lawSrc : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article := "čl. 97 st. 12" }

def rulebookSrc : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о упису и начину полагања испита ванредних ученика",
    gazette := "Službeni glasnik Republike Srpske 98/19", article := "čl. 2 st. 4" }

/-- Law čl. 97 st. 12: "Učenik iz stava 3. tačka 1) ovog člana ne može nastaviti redovno obrazovanje."

Conditions encoded: the pupil of čl. 97 st. 3 tač. 1. Compliant: he does not continue regular education. -/
def noReturn : Norm PartTimePupil Status :=
  { source := lawSrc
    scope := fun p => p.movedDuringYear = true
    deontic := .duty fun _ st => st = .partTime }

/-- Rulebook čl. 2 st. 4: "Ученик може у току једне школске године једном промијенити статус ученика."

Conditions encoded: a pupil who has not yet changed status in the current school year. Allows: either status (keeping
his status, or the one change, here to regular). -/
def oneChangeAYear : Norm PartTimePupil Status :=
  { source := rulebookSrc
    scope := fun p => p.changesThisYear = 0
    deontic := .permission fun _ _ => True }

/-- Witness: a second-grade regular pupil moved to part-time education in November 2024 (his one change in 2024/25); in
September 2025 he asks to continue the third grade as a regular pupil, his first change in 2025/26. -/
def witness : PartTimePupil := { movedDuringYear := true, changesThisYear := 0 }

theorem collide : Collide oneChangeAYear noReturn witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    .regular, trivial, fun h => Status.noConfusion h⟩

/-- The witness in words: a regular second-grade pupil decides in November 2024 to move to part-time education (law
čl. 97 st. 3 tač. 1; rulebook čl. 2 st. 3 tač. 1). In September 2025 he asks to continue the third grade as a regular
pupil. He has made no change of status in the school year 2025/26, so rulebook čl. 2 st. 4 allows him one; law čl. 97
st. 12 says a pupil of st. 3 tač. 1 cannot continue regular education. Enrolling him as a regular pupil is allowed by
the rulebook and forbidden by the law. The rulebook is a bylaw of the law and neither yields, so no reconciling rule
decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict oneChangeAYear noReturn :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0305
