import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0350, cross-check (MH-511)

Second formalization, written without reading `BihLaw.Findings.Bih0350` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/brcko/zakon-o-obrazovanju-u-osnovnim-i-srednjim-skolama-brcko-distrikta-bosne-i-hercegovine/`
(21/24 prečišćeni tekst, with 27/26 and 35/26 applied as the corpus records; 27/26 adds čl. 55 st. 3,
čl. 56 st. 3 and čl. 148b, none of which touches the provisions below beyond renumbering čl. 55).

**The law.** Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine
(Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)):

*Expulsion.*
* čl. 83 st. 2: "Teže povrede discipline propisuju se ovim zakonom." čl. 85 lists them, e.g. tač. e)
  "krađa", tač. h) "izazivanje i učestvovanje u tuči u školi ili na praksi": a serious breach is a fact the
  law lists, not an open term.
* čl. 86 st. 1: "Odgojno-disciplinske mjere su: … e) premještaj u drugo odjeljenje škole ili u drugu
  najbližu osnovnu školu i f) isključenje iz škole." (tač. e names primary schools: the measures are
  written for primary pupils too.)
* čl. 86 st. 3: "Odgojno-disciplinske mjere iz stava 1 tački d), e) i f) ovog člana izriču se za teže
  povrede discipline i obaveza učenika."
* čl. 86 st. 4: "Odluku o izricanju odgojno-disciplinskih mjera iz stava 3 ovog člana donosi nastavničko
  vijeće." No provision restricts expulsion to secondary pupils or to pupils past compulsory age.
* čl. 65 st. 1: "Status učenika osnovne i srednje škole prestaje: … c) isključenjem iz škole;".
* čl. 88 st. 2: "Izrečena odgojno-disciplinska mjera se odnosi na školsku godinu za koju je izrečena …":
  for that school year the expelled pupil is not the school's pupil.

*Compulsory attendance of the enrolment-area school.*
* čl. 8 st. 1: "Osnovno obrazovanje je obavezno."
* čl. 19 st. 1: "Sve osnovne škole čiji je osnivač Distrikt imaju svoje upisno područje."
* čl. 19 st. 2: "Svi učenici u dobi obaveznog osnovnog obrazovanja upisuju se u školu upisnog područja u
  kojem su nastanjeni."
* čl. 19 st. 3: "Pohađanje škole upisnog područja je obavezno, osim ako učenik ne pohađa privatnu školu."
* čl. 19 st. 4: the Department "može, u izuzetnim slučajevima, izuzeti dijete od obaveze pohađanja škole
  iz stava 2 ovog člana" on the parent's request (an exception; the witness has no such decision).
* čl. 19 st. 5: "Podzakonskim aktom koji donosi Vlada Distrikta utvrđuju se slučajevi u kojima dijete može
  pohađati školu drugog upisnog područja." (an exception; that bylaw is not in `corpus/`, so the witness is
  a child for whom no such case has been granted, a fact of the situation, not a reading of the bylaw).
* čl. 55 st. 1: "Učeniku koji je navršio 15 godina prestaje obaveza pohađanja osnovne škole istekom te
  školske godine." (the end of compulsory age)
* čl. 54 st. 1 (the parent "je obavezan da djetetu osigura redovno pohađanje nastave u toku trajanja
  osnovnog obrazovanja") and čl. 143 (the parent's fine) back the duty; they are not needed for the proof.

**The collision.** A 12-year-old pupil of the Distrikt primary school of the enrolment area he lives in
steals from a classmate (čl. 85 tač. e). The teachers' council may expel him (čl. 86 st. 1 tač. f, st. 3,
st. 4); his status in the school then ends (čl. 65 st. 1 tač. c) for the school year (čl. 88 st. 2), so he
does not attend the school of his enrolment area, which čl. 19 st. 3 makes compulsory for him. The law
allows what it forbids. One act, conditions that cross (expulsion reaches secondary pupils and pupils past
compulsory age; the attendance duty reaches pupils who committed no breach), no priority clause: genuine
(`unsettled_within_act_of_incomparable`).

**Reading.** "Isključenje iz škole" is read as removal from the school (as čl. 65 st. 1 tač. c says, the
pupil's status there ends), not as a transfer to another school (that is the separate measure of tač. e).
The duty of čl. 19 st. 3 is read as binding while the pupil is of compulsory age (čl. 55 st. 1).
-/

namespace BihLaw.Findings.Bih0350CrossCheck

open BihLaw

/-- A pupil of a Distrikt school against whom a disciplinary measure is considered. -/
structure Situation where
  /-- the pupil attends a primary school -/
  primarySchool : Bool
  /-- his obligation to attend primary school has ended (čl. 55 st. 1: he turned 15 and that school
  year has ended) -/
  compulsoryObligationEnded : Bool
  /-- the school is the Distrikt primary school of the enrolment area he lives in (čl. 19 st. 1, 2) -/
  enrolmentAreaSchool : Bool
  /-- he attends a private school instead (čl. 19 st. 3, "osim ako …") -/
  privateSchool : Bool
  /-- the Department has exempted him from attending the area school (čl. 19 st. 4) -/
  departmentExemption : Bool
  /-- he has been allowed to attend a school of another area in a case of the Government's bylaw
  (čl. 19 st. 5) -/
  otherAreaCase : Bool
  /-- he committed a serious breach of discipline listed in čl. 85 -/
  seriousBreach : Bool
  deriving Repr, DecidableEq

/-- The outcome: whether the pupil is expelled from the school (his status there ends, čl. 65 st. 1
tač. c, so he no longer attends it). -/
structure Conduct where
  expelled : Bool
  deriving Repr, DecidableEq

def zoo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article }

/-- čl. 86 st. 1 tač. f, st. 3 and 4: for a serious breach (čl. 85), the teachers' council may impose
"isključenje iz škole" on a pupil of a primary or secondary school. -/
def expulsion : Norm Situation Conduct :=
  { source := zoo "čl. 86 st. 3",
    scope := fun s => s.seriousBreach = true,
    deontic := .permission fun _ c => c.expelled = true }

def privateException : Exception Situation :=
  { source := zoo "čl. 19 st. 3", holds := fun s => s.privateSchool = true }

def departmentException : Exception Situation :=
  { source := zoo "čl. 19 st. 4", holds := fun s => s.departmentExemption = true }

def otherAreaException : Exception Situation :=
  { source := zoo "čl. 19 st. 5", holds := fun s => s.otherAreaCase = true }

/-- čl. 19 st. 2 and 3 (with čl. 8 st. 1 and čl. 55 st. 1): a pupil of compulsory primary-school age
attends the school of the enrolment area he lives in ("Pohađanje škole upisnog područja je obavezno").
Exceptions: a private school (st. 3), the Department's exemption (st. 4), a case of the Government's
bylaw (st. 5). An expelled pupil does not attend it. -/
def areaAttendance : Norm Situation Conduct :=
  { source := zoo "čl. 19 st. 3",
    scope := fun s => s.primarySchool = true ∧ s.compulsoryObligationEnded = false ∧
      s.enrolmentAreaSchool = true,
    exceptions := [privateException, departmentException, otherAreaException],
    deontic := .duty fun _ c => c.expelled = false }

/-- The witness: a 12-year-old pupil of the Distrikt primary school of his area, no private school, no
exemption, no other-area case, who committed theft in school (čl. 85 tač. e). -/
def witness : Situation :=
  { primarySchool := true, compulsoryObligationEnded := false, enrolmentAreaSchool := true,
    privateSchool := false, departmentExemption := false, otherAreaCase := false,
    seriousBreach := true }

theorem collide : Collide expulsion areaAttendance witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl, rfl⟩, ?_⟩,
    ⟨{ expelled := true }, rfl, by simp⟩⟩
  intro e he
  simp only [areaAttendance, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;>
    simp [privateException, departmentException, otherAreaException, witness]

/-- A secondary pupil who committed a serious breach: under the expulsion power, not under čl. 19. -/
def secondaryOffender : Situation := { witness with primarySchool := false }

/-- A primary pupil who committed no breach: under čl. 19, not under the expulsion power. -/
def wellBehaved : Situation := { witness with seriousBreach := false }

theorem unsettled :
    ¬ Settled expulsion areaAttendance ∧ ¬ Settled areaAttendance expulsion :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := secondaryOffender) rfl (by simp [areaAttendance, secondaryOffender]))
    (not_moreSpecific_of (t := wellBehaved) ⟨rfl, rfl, rfl⟩ (by simp [expulsion, wellBehaved]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The 12-year-old who stole in school: the teachers' council may expel him, which ends his status in
the school of his enrolment area, whose attendance the same law makes compulsory for him. -/
theorem conflict : GenuineConflict expulsion areaAttendance :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0350CrossCheck
