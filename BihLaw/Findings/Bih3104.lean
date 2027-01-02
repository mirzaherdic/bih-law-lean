import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3104: a parent's objection to a descriptive grade the teachers' council has rejected: a further objection to the Ministry (Zakon o osnovnoj školi čl. 47 st. 5) vs the council's decision is final (rulebook on the assessment of primary school pupils čl. 16 st. 3)

Formalized in MH-3031. Srednjobosanski kanton.

Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; čl. 6 to 12 and 92 to 99 are missing in the source):
* čl. 47 st. 1: 'Roditelj, odnosno staratelj učenika ima pravo prigovora na utvrđenu ocjenu ili opći uspjeh na kraju drugog polugodišta, odnosno na kraju
  školske godine.' St. 2: to the teachers' council, 'u roku tri dana od dana saopćavanja uspjeha učenika'.
* čl. 47 st. 5 (from 17/04): 'Ako nastavničko vijeće ne usvoji prigovor, učenik ili roditelj imaju pravo prigovora Ministarstvu, koje će donijeti odluku u
  roku od tri dana. Odluka je obavezujuća za školu.'

Rulebook (5/10, 7/16, 7/20; Croatian edition), čl. 16:
* st. 1: 'Opisna ocjena rada – zalaganja učenika daje se na osnovi praćenja njegova rada – zalaganja te odnosa prema radu i obrazovnim postignućima za svaki
  nastavni predmet prema nastavnom programu.'
* st. 2: 'Učenik ili roditelj koji ima primjedbu na opisnu ocjenu učenikova rada – zalaganja može podnijeti razrednom i/ili učiteljskom/nastavničkom vijeću
  pisani zahtjev za preispitivanje te ocjene u roku od tri dana od dana njezina priopćenja.' St. 3: 'Odluka učiteljskoga/nastavničkoga vijeća konačna je.'

**The readings it rests on.**
* `GradeReading.anySetGrade` (taken): 'utvrđenu ocjenu' is the grade the teacher has set in a subject, in whatever form. Čl. 47 does not say 'brojčanu'; in
  the first grade the rulebook leaves the description as the only grade (čl. 14 st. 3); it is given for every subject and covers achievements, so the
  commission of st. 4 can check the pupil's knowledge. On `.numberOnly` (čl. 43 st. 2: grades are numerical) nothing collides (`no_collision_numberOnly`).
* `Finality.noFurther` (taken): a final decision leaves no further ordinary remedy. The law used the word so in this very paragraph until 17/04 ('Ocjena
  komisije je konačna', 11/01) and then replaced it by the objection to the Ministry; the FBiH Zakon o upravnom postupku čl. 12 explains 'konačno' so too. On
  `.withinSchool` nothing collides (`no_collision_withinSchool`).
-/

namespace BihLaw.Findings.Bih3104

open BihLaw

inductive GradeForm where
  | number
  | description
  deriving DecidableEq, Repr

inductive CouncilDecision where
  | pending
  | accepted
  | rejected
  deriving DecidableEq, Repr

/-- A child's grade in a subject, set in a primary school of the canton, and the objection of the child's parent or guardian to it. -/
structure Objection where
  form : GradeForm
  /-- set at the end of the second half-year or of the school year, not at the end of the first half-year -/
  endOfYear : Bool
  /-- lodged within three days of the day the grade was told -/
  inTime : Bool
  /-- what the teachers' council decided -/
  council : CouncilDecision
  deriving DecidableEq, Repr

/-- What the parent does next. -/
structure Next where
  objectsToMinistry : Bool
  deriving DecidableEq, Repr

inductive GradeReading where
  | anySetGrade
  | numberOnly
  deriving DecidableEq, Repr

inductive Finality where
  | noFurther
  | withinSchool
  deriving DecidableEq, Repr

/-- Čl. 47 st. 5 with st. 1 and 2 (quoted above). Conditions encoded: a set grade (on the reading `g`) at the end of the second half-year or school
year; the parent's objection in time; rejected by the teachers' council. Allowed: a further objection to the Ministry. St. 5 is in force since 31 December 2004
(17/04). -/
def toMinistry (g : GradeReading) : Norm Objection Next :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 47 st. 5" }
    enacted := 20041231
    scope := fun o => (g = .numberOnly → o.form = .number) ∧ o.endOfYear = true ∧ o.inTime = true ∧ o.council = .rejected
    deontic := .permission fun _ n => n.objectsToMinistry = true }

/-- Rulebook čl. 16 st. 3 with st. 2 (quoted above). Conditions encoded: a descriptive grade; the request in time; the teachers' council has decided.
Compliant on `.noFurther`: no further objection. The day 5/10 was published is not known, so no date is given; no priority rule here turns on it. -/
def councilFinal (f : Finality) : Norm Objection Next :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
        act := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20", article := "čl. 16 st. 3" }
    scope := fun o => o.form = .description ∧ o.inTime = true ∧ o.council ≠ .pending
    deontic := .duty fun _ n => f = .noFurther → n.objectsToMinistry = false }

def witness : Objection := ⟨.description, true, true, .rejected⟩

theorem collide : Collide (toMinistry .anySetGrade) (councilFinal .noFurther) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => GradeReading.noConfusion h, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => CouncilDecision.noConfusion h⟩,
    ⟨true⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩

/-- The witness in words: a first-grade pupil gets a descriptive grade in a subject at the end of the year; the parent objects within three days and the
teachers' council rejects it. The law lets the parent object to the Ministry; the rulebook ends the matter with the council. -/
theorem conflict : GenuineConflict (toMinistry .anySetGrade) (councilFinal .noFurther) :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: where both govern, the law is the norm to apply. -/
theorem law_prevails (g : GradeReading) (f : Finality) (o : Objection) (ha : (toMinistry g).applies o) (hb : (councilFinal f).applies o) :
    Prevails (toMinistry g) (councilFinal f) o :=
  (superior_beats_posterior (a := toMinistry g) (b := councilFinal f) rfl (show Rank.Above .law .bylaw by decide) (fun h => h) (fun h => h) ha hb).2

/-! ## Controls -/

theorem no_collision_numberOnly (f : Finality) (o : Objection) : ¬ Collide (toMinistry .numberOnly) (councilFinal f) o :=
  fun ⟨ha, hb, _⟩ => GradeForm.noConfusion ((ha.1.1 rfl).symm.trans hb.1.1)

theorem no_collision_withinSchool (g : GradeReading) (o : Objection) : ¬ Collide (toMinistry g) (councilFinal .withinSchool) o :=
  fun ⟨_, _, _, _, h⟩ => h fun e => Finality.noConfusion e

/-- A grade of the first half-year is outside čl. 47. -/
theorem no_collision_first_half (g : GradeReading) (f : Finality) (o : Objection) (h : o.endOfYear = false) :
    ¬ Collide (toMinistry g) (councilFinal f) o :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.2.1)

end BihLaw.Findings.Bih3104
