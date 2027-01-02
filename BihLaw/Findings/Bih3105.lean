import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3105 (rejected): a parent's objection to the conduct grade: a further objection to the Ministry (Zakon o osnovnoj školi čl. 47 st. 5) vs the council's decision is final (rulebook on the assessment of primary school pupils čl. 11 st. 6)

Decided in MH-3031. Srednjobosanski kanton.

Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; čl. 6 to 12 and 92 to 99 are missing in the source):
* čl. 47 st. 1: an objection 'na utvrđenu ocjenu ili opći uspjeh na kraju drugog polugodišta, odnosno na kraju školske godine'. St. 2: within three days 'od dana
  saopćavanja uspjeha učenika'.
* čl. 47 st. 4: 'Ako nastavničko vijeće usvoji prigovor, osnovat će komisiju koja će provjeriti znanje učenika, u roku dva dana.'
* čl. 47 st. 5: 'Ako nastavničko vijeće ne usvoji prigovor, učenik ili roditelj imaju pravo prigovora Ministarstvu'.
* čl. 47 st. 6: 'Prigovorom se može zahtijevati izuzeće predmetnog nastavnika u radu komisije.'
* čl. 49 st. 1: 'U osnovnoj školi ocjenjuje se i vladanje učenika.' St. 3: 'Ocjenu vladanja u razrednoj nastavi utvrđuje nastavnik razredne nastave'.

Rulebook (5/10, 7/16, 7/20; Croatian edition), čl. 11:
* st. 5: 'Učenik ili roditelj koji ima primjedbu na ocjenu vladanja može podnijeti pisani zahtjev za njezinim preispitivanjem, razrednom i/ili
  učiteljskom/nastavničkom vijeću u roku od tri dana od dana njezina priopćenja.' St. 6: 'Odluka učiteljskog/nastavničkog vijeća konačna je.'

**Čl. 47 is about grades in subjects.** Every objection the council accepts goes to a commission that checks the pupil's knowledge (st. 4), and the
subject teacher may be excluded from it (st. 6). Conduct is not knowledge, so for a conduct grade an accepted objection would lead nowhere. The days run from
the telling of the pupil's success (st. 2), which čl. 44 st. 2 and 45 st. 1 draw from the grades in subjects. Conduct comes only afterwards, 'i vladanje' (čl. 49), with its
own grades and graders and no remedy. So the conduct grade falls under the rulebook alone.

This is an inference from the article's structure, not a clause. The literal reading, on which 'utvrđenu ocjenu' takes in the conduct grade (čl. 49 st. 3 also says
'utvrđuje'), is kept as a control: there the conflict would be genuine (`conflict_if_conduct_covered`).
-/

namespace BihLaw.Findings.Bih3105

open BihLaw

inductive GradeOf where
  | subject
  | generalSuccess
  | conduct
  deriving DecidableEq, Repr

inductive CouncilDecision where
  | pending
  | accepted
  | rejected
  deriving DecidableEq, Repr

/-- A grade of a child in a primary school of the canton and the parent's objection to it. -/
structure Objection where
  gradeOf : GradeOf
  /-- set at the end of the second half-year or of the school year -/
  endOfYear : Bool
  /-- lodged within three days -/
  inTime : Bool
  council : CouncilDecision
  deriving DecidableEq, Repr

structure Next where
  objectsToMinistry : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- čl. 47 covers grades in subjects and the general success drawn from them -/
  | subjects
  /-- čl. 47 covers every grade that is set, the conduct grade too -/
  | everyGrade
  deriving DecidableEq, Repr

/-- Čl. 47 st. 5 with st. 1, 2, 4 and 6 (quoted above). Conditions encoded: a grade (on the reading `r`) at the end of the second half-year or school year; the
objection in time; rejected by the council. Allowed: a further objection to the Ministry. In force 31 December 2004 (17/04). -/
def toMinistry (r : Reading) : Norm Objection Next :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 47 st. 5" }
    enacted := 20041231
    scope := fun o => (r = .subjects → o.gradeOf ≠ .conduct) ∧ o.endOfYear = true ∧ o.inTime = true ∧ o.council = .rejected
    deontic := .permission fun _ n => n.objectsToMinistry = true }

/-- Rulebook čl. 11 st. 6 with st. 5 (quoted above), 'konačna' read as leaving no further objection. Conditions encoded: a conduct grade; the request in time;
the teachers' council has decided. -/
def councilFinal : Norm Objection Next :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
        act := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20", article := "čl. 11 st. 6" }
    scope := fun o => o.gradeOf = .conduct ∧ o.inTime = true ∧ o.council ≠ .pending
    deontic := .duty fun _ n => n.objectsToMinistry = false }

/-- No objection falls under both norms. -/
theorem no_common_situation (o : Objection) : ¬ ((toMinistry .subjects).applies o ∧ councilFinal.applies o) :=
  fun ⟨ha, hb⟩ => ha.1.1 rfl hb.1.1

theorem not_genuine : ¬ GenuineConflict (toMinistry .subjects) councilFinal :=
  fun ⟨o, hg⟩ => no_common_situation o ⟨hg.1.1, hg.1.2.1⟩

/-! ## Control: the reading not taken -/

def witness : Objection := ⟨.conduct, true, true, .rejected⟩

/-- If čl. 47 covered the conduct grade, the claim as filed would hold. -/
theorem conflict_if_conduct_covered : GenuineConflict (toMinistry .everyGrade) councilFinal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Reading.noConfusion h, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => CouncilDecision.noConfusion h⟩,
      ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3105
