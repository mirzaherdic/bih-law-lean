import BihLaw.Defeasible

/-!
# BIH-3104, cross-check (MH-3699)

Second formalization, written from the claim and the articles' text only.

Zakon o osnovnoj školi (Srednjobosanski kanton, 11/01, 17/04) čl. 47:
* st. 1: "Roditelj, odnosno staratelj učenika ima pravo prigovora na utvrđenu ocjenu ili opći uspjeh na kraju drugog
  polugodišta, odnosno na kraju školske godine."
* st. 2: "Prigovor se podnosi nastavničkom vijeću škole u roku tri dana od dana saopćavanja uspjeha učenika."
* st. 5 (from 17/04): "Ako nastavničko vijeće ne usvoji prigovor, učenik ili roditelj imaju pravo prigovora Ministarstvu,
  koje će donijeti odluku u roku od tri dana. Odluka je obavezujuća za školu." It replaced 'Ocjena komisije je konačna.'

Rulebook on assessment (5/10, 7/16, 7/20) čl. 16:
* st. 1: "Opisna ocjena rada – zalaganja učenika daje se … za svaki nastavni predmet …";
* st. 2: "Učenik ili roditelj koji ima primjedbu na opisnu ocjenu učenikova rada – zalaganja može podnijeti razrednom i/ili
  učiteljskom/nastavničkom vijeću pisani zahtjev za preispitivanje te ocjene u roku od tri dana od dana njezina priopćenja.";
* st. 3: "Odluka učiteljskoga/nastavničkoga vijeća konačna je." Čl. 17 speaks of the 'konačna opisna ocjena'; čl. 1 counts a
  guardian as 'roditelj'.
-/

namespace BihLaw.Findings.Bih3104CrossCheck

/-- What the objection is about. -/
inductive Target where
  /-- The descriptive grade of work in a subject (rulebook čl. 16 st. 1, 17). -/
  | descriptiveGrade
  /-- A numerical grade in a subject. -/
  | numericalGrade
  /-- The general success (opći uspjeh). -/
  | generalSuccess
  deriving DecidableEq

/-- A parent or guardian objected to the teachers' council. -/
structure Situation where
  target : Target
  /-- The grade was fixed at the end of the second half-year or of the school year. -/
  endOfYear : Bool
  /-- The objection was made in writing. -/
  written : Bool
  /-- Days from the communication of the grade to the objection. -/
  daysToObjection : Nat
  /-- The teachers' council has decided on it. -/
  councilDecided : Bool
  /-- The council did not accept it. -/
  councilRejected : Bool

/-- What the parent does after the council's decision. -/
inductive Act where
  | objectToMinistry
  | leaveItThere
  deriving DecidableEq

def lawSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o osnovnoj školi"
  gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04"
  article := "čl. 47 st. 5"

def rulebookSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .bylaw
  act := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi"
  gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20"
  article := "čl. 16 st. 3, čl. 16 st. 2"

/-- Čl. 47 st. 5 with st. 1 and 2: after a timely objection to a grade or the general success fixed at the end of the year,
which the council did not accept, the parent may object to the Ministry. 'Utvrđenu ocjenu' is not limited to numbers. -/
def furtherObjection : Norm Situation Act where
  source := lawSource
  enacted := 20041231
  scope := fun s => s.endOfYear = true ∧ s.daysToObjection ≤ 3 ∧ s.councilDecided = true ∧ s.councilRejected = true
  deontic := .permission fun _ c => c = .objectToMinistry

/-- Čl. 16 st. 3 with st. 2: once the council has decided on a timely written request about a descriptive grade, its decision
is final: no further objection. The day 5/10 entered into force is not known, so `enacted` is left out. -/
def finalDecision : Norm Situation Act where
  source := rulebookSource
  scope := fun s => s.target = .descriptiveGrade ∧ s.written = true ∧ s.daysToObjection ≤ 3 ∧ s.councilDecided = true
  deontic := .duty fun _ c => c ≠ .objectToMinistry

/-- A parent objects in writing, two days after it was communicated, to the final descriptive grade of a first-grade pupil
at the end of the school year; the council rejects the objection. -/
def witness : Situation where
  target := .descriptiveGrade
  endOfYear := true
  written := true
  daysToObjection := 2
  councilDecided := true
  councilRejected := true

theorem collide : Collide furtherObjection finalDecision witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩,
    .objectToMinistry, rfl, fun h => h rfl⟩

/-- **The conflict.** In the witness case the law lets the parent object to the Ministry; the rulebook makes the council's
decision final. -/
theorem conflict : GenuineConflict furtherObjection finalDecision :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails furtherObjection finalDecision witness :=
  (superior_beats_posterior (a := furtherObjection) (b := finalDecision) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: for a descriptive grade given during the year the law has no objection, so nothing collides. -/
theorem no_conflict_during_year (s : Situation) (h : s.endOfYear = false) :
    ¬ GenuineConflictAt furtherObjection finalDecision s := by
  intro hg
  have h1 : s.endOfYear = true := hg.1.1.1.1
  rw [h] at h1
  cases h1

/-- Control: if 'konačna' only ended the procedure inside the school, the objection to the Ministry would be open and nothing
would clash. The law itself used 'konačna' for the last word until 17/04 put the objection to the Ministry in its place. -/
theorem no_clash_if_final_within_school (s : Situation) :
    ¬ Deontic.Clash furtherObjection.deontic (.duty fun _ _ => True) s :=
  fun ⟨_, _, hn⟩ => hn trivial

/-- Control: if 'utvrđena ocjena' in čl. 47 meant a numerical grade only (čl. 43 st. 2), no situation would fall under both.
Čl. 47 st. 1 has no such words, and the descriptive grade is the only one the rulebook gives in the first grade. -/
theorem no_conflict_if_numerical_only :
    ¬ GenuineConflict
      { furtherObjection with scope := fun s => furtherObjection.scope s ∧ s.target ≠ .descriptiveGrade } finalDecision :=
  fun ⟨_, hg⟩ => hg.1.1.1.2 hg.1.2.1.1.1

end BihLaw.Findings.Bih3104CrossCheck
