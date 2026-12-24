import BihLaw.Defeasible

/-!
# BIH-1103, cross-check: change of primary school on the parents' request (Hercegovačko-neretvanski kanton)

Second formalization, written from the claim and the articles only (MH-1229).

**Texts.** The state law as in `corpus/` (Službeni glasnik BiH 18/03, no amending law). The cantonal law is an
unofficial consolidation; no gazette page was read. Its čl. 55 says the same in the second consolidation two
schools post, but that copy's čl. 22a has a paragraph more: 'Na zahtjev roditelja ili staratelja djeteta Ministarstvo
može, u iznimnim slučajevima, dijete izuzeti od obaveze pohađanja određene škole …' (read in MH-1229; not in
`corpus/`). Which of the two is in force is not known.

**Readings.**

* *'Pohađanje određene škole' (state čl. 12 st. 2)* is attendance of the school of the enrolment area in which the
  pupil lives (st. 1); it binds the canton's authorities and schools too (čl. 1 st. 16).
* *Cantonal čl. 55 as the corpus prints the law* (`changeSchool`): any pupil, in the course of schooling, on the
  parents' request, by decision of the receiving school's teachers' council, with no condition on the reason or on
  the area. čl. 22a st. 5 lets pupils be exempted 'kao što je predviđeno ovim Zakonom', and čl. 55 is the only
  provision of the corpus text that could be meant.
* *Cantonal čl. 55 with the other copy's čl. 22a* (`changeSchoolOtherCopy`): the canton repeats the state rule, and
  the council's decision can be read as presupposing the Ministry's exemption where the pupil leaves the
  area. On that reading nothing collides (`no_conflict_other_copy`).
-/

namespace BihLaw.Findings.Bih1103CrossCheck

/-- A pupil of a primary school in the canton whose move to another primary school is in question. -/
structure Situation where
  /-- the pupil is of the age of compulsory schooling (state čl. 12 st. 1, čl. 16; cantonal čl. 5 st. 2, čl. 56) -/
  compulsoryAge : Bool
  /-- the present school serves the enrolment area in which the pupil now lives -/
  presentServesArea : Bool
  presentPrivate : Bool
  /-- the receiving school serves that area (also where the pupil has moved home into it) -/
  otherServesArea : Bool
  otherPrivate : Bool
  /-- cantonal čl. 55 st. 1: the parent or guardian asked for the change of school -/
  parentsAskedChange : Bool
  /-- cantonal čl. 55 st. 2: the teachers' council of the receiving school decided for it -/
  councilApproved : Bool
  /-- state čl. 12 st. 3: the parents asked the ministry for an exemption -/
  parentsAskedExemption : Bool
  /-- state čl. 12 st. 3: the competent ministry exempted the pupil from attending the particular school -/
  ministryExempted : Bool
  /-- state čl. 19 st. 2: educated in a special institution because of serious difficulties in development -/
  specialInstitution : Bool

/-- The school the pupil attends afterwards. -/
inductive Conduct where
  | stays
  | movesToOther
  deriving DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o osnovnom odgoju i obrazovanju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22"
    article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03"
    article }

/-- The state law allows the pupil to attend the receiving school: it serves the pupil's area, or is private, or the
ministry exempted the pupil on the parents' request, or it is a special institution. -/
def LawfulMove (s : Situation) : Prop :=
  s.otherServesArea = true ∨ s.otherPrivate = true ∨
    (s.parentsAskedExemption = true ∧ s.ministryExempted = true) ∨ s.specialInstitution = true

/-- Cantonal čl. 55 st. 1: 'Učenik, u tijeku školovanja, može prijeći iz jedne u drugu osnovnu školu, a zahtjev za
prelazak podnosi roditelj, odnosno skrbnik učenika.' St. 2: 'Odluku iz stavka 1. ovoga članka donosi učiteljsko
vijeće škole u koju učenik prelazi.' -/
def changeSchool : Norm Situation Conduct :=
  { source := cantonSource "čl. 55 st. 1"
    scope := fun s => s.parentsAskedChange = true ∧ s.councilApproved = true
    deontic := .permission fun _ c => c = .movesToOther }

/-- State čl. 12 st. 1: 'Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' St. 2: 'Pohađanje određene škole je obavezno,
osim ako učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom.'
The private school is part of the duty's content, since it depends on which school the pupil attends afterwards.
Exceptions: st. 3 ('Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti
… ako je to potrebno da bi se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta') and čl. 19
st. 2 (special institutions). -/
def attendAreaSchool : Norm Situation Conduct :=
  { source := stateSource "čl. 12 st. 2"
    scope := fun s => s.compulsoryAge = true
    exceptions :=
      [{ source := stateSource "čl. 12 st. 3"
         holds := fun s => s.parentsAskedExemption = true ∧ s.ministryExempted = true },
       { source := stateSource "čl. 19 st. 2", holds := fun s => s.specialInstitution = true }]
    deontic := .duty fun s c =>
      match c with
      | .stays => s.presentServesArea = true ∨ s.presentPrivate = true
      | .movesToOther => s.otherServesArea = true ∨ s.otherPrivate = true }

/-- A pupil of compulsory age in the public school of the area where they live. The parents ask for a change to a
public school of another area, and its teachers' council agrees. Nobody asked the ministry for an exemption. -/
def witness : Situation :=
  { compulsoryAge := true, presentServesArea := true, presentPrivate := false, otherServesArea := false
    otherPrivate := false, parentsAskedChange := true, councilApproved := true, parentsAskedExemption := false
    ministryExempted := false, specialInstitution := false }

/-- On the corpus text of the cantonal law the pupil of `witness` may change school by the council's decision alone;
the state law makes attendance of the school of the pupil's area compulsory until the ministry exempts the
pupil. The laws are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict changeSchool attendAreaSchool := by
  refine ⟨witness, ⟨?_, ⟨rfl, ?_⟩, .movesToOther, rfl, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · intro e hm hh
    rcases List.mem_cons.1 hm with rfl | hm
    · exact Bool.noConfusion hh.1
    · cases List.mem_singleton.1 hm
      exact Bool.noConfusion hh
  · intro hd
    cases hd with
    | inl h' => exact Bool.noConfusion h'
    | inr h' => exact Bool.noConfusion h'

/-! ## Controls and the other reading -/

/-- Nothing collides where the state law itself allows the move, for example after the family moved home into the
receiving school's area. -/
theorem no_collision_of_lawful_move (s : Situation) (h : LawfulMove s) :
    ¬ Collide changeSchool attendAreaSchool s := by
  intro ⟨_, hd, c, hc, hn⟩
  cases (show c = .movesToOther from hc)
  rcases h with h | h | h | h
  · exact hn (Or.inl h)
  · exact hn (Or.inr h)
  · exact hd.2 _ (List.mem_cons_self _ _) h
  · exact hd.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self _ _)) h

/-- čl. 55 read with the schools' copy of čl. 22a: the council decides, but a pupil leaves the area only with the
Ministry's exemption, as the state law asks. -/
def changeSchoolOtherCopy : Norm Situation Conduct :=
  { changeSchool with
    scope := fun s => s.parentsAskedChange = true ∧ s.councilApproved = true ∧ LawfulMove s }

/-- On that reading the two laws never collide. -/
theorem no_conflict_other_copy : ¬ GenuineConflict changeSchoolOtherCopy attendAreaSchool := by
  intro ⟨s, ⟨ha, hd, hc⟩, _⟩
  exact no_collision_of_lawful_move s ha.1.2.2
    ⟨Norm.applies_of_no_exceptions rfl ⟨ha.1.1, ha.1.2.1⟩, hd, hc⟩

end BihLaw.Findings.Bih1103CrossCheck
