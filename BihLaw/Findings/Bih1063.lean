import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1063: Ending a pupil's status at 15 before eight years of schooling: compulsory education 'traje bez prekida tokom perioda koji ne može biti kraći od osam godina' (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 2) vs in Srednjobosanski kanton a pupil sent to repeat a grade may, by decision of the teachers' council, lose the status of primary-school pupil on reaching 15, however long he has been at school (Zakon o osnovnoj školi čl. 46 st. 5)

Formalized in MH-918. The cantonal act is read in 11/01 with 17/04 applied (corpus `meta.json`); čl. 6–12 and 92–99 are
missing from the source, so nothing here rests on a rule being absent.

Okvirni zakon čl. 16 st. 1: 'Osnovno obrazovanje obavezno je za svu djecu.' st. 2: 'Obavezno obrazovanje počinje u
kalendarskoj godini u kojoj dijete do 1. aprila navršava šest godina života i traje bez prekida tokom perioda koji ne može
biti kraći od osam godina.' st. 4: the start may be put off by a year. st. 6: a child is a person under eighteen.

SBK čl. 46 st. 4: a pupil with three or more failing grades 'upućuje se da ponovi razred'. st. 5: 'Učenik koji je upućen
da ponovi razred, može zadržati status učenika do navršene 17. godine života, a u slučaju neprimjerenog odnosa prema
učenju, nastavnicima, drugim učenicima te školskoj imovini može, po odluci nastavničkog vijeća, izgubiti status učenika
osnovne škole kada navrši 15 godina života.' čl. 3 st. 1: primary education is compulsory 'od šeste do petnaeste godine
života'; st. 2 repeats the framework's eight years.

Modelling choices.
* Situation: a pupil of a primary school of the canton who has not finished it, with the dates of birth, of the start of
  compulsory education and of the council's decision. Conduct: whether the pupil's status as a primary-school pupil ends
  on that date.
* The framework norm: the period lasts 'bez prekida' and is not shorter than eight years, so until eight years from the
  start have passed the pupil's compulsory education may not be ended. It is a minimum of time, counted from the actual
  start; counted in school years (1 September to 31 August, SBK čl. 20 st. 1) the eighth ends on the same day. If the
  calendar years touched were counted instead, the witness would have them; 'perioda … osam godina' speaks of a duration.
* The framework has no age limit that would cut the period short; that SBK čl. 3 st. 1 has one is part of the clash, not
  an exception to the framework.
* Losing the status 'učenika osnovne škole' ends compulsory schooling. Adult education, open from fifteen (SBK Zakon o
  obrazovanju odraslih osoba 5/17 čl. 19 st. 3), is voluntary enrolment in a programme, not a continuation of it.
* 'neprimjerenog odnosa' is an open term the teachers' council determines.
* `no_collision_start_by_seven`: a pupil who began by the seventh birthday has eight years at fifteen. The cases are those
  who began later: after a deferral (`witness`), or because they were born after 1 June (`summerChild`, no deferral).
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1063

/-- A calendar date. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving Repr

/-- The date as `YYYYMMDD`, which orders dates; adding `n * 10000` gives the same day `n` years later. -/
def Date.num (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- A pupil of a primary school in Srednjobosanski kanton who has not finished it. -/
structure Pupil where
  birth : Date
  /-- The day the pupil's compulsory education began. -/
  start : Date
  /-- The day as of which the status is to end by the council's decision. -/
  decisionDay : Date
  /-- 'upućen da ponovi razred' (SBK čl. 46 st. 4, 5). -/
  sentToRepeat : Bool
  /-- The teachers' council decided that the pupil loses the status. -/
  councilDecided : Bool
  deriving Repr

/-- Whether the status of a primary-school pupil ends on `decisionDay`. -/
structure Outcome where
  statusEnds : Bool
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def sbkSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04",
    article := article }

/-- SBK čl. 46 st. 5. -/
def improperConduct : OpenTerm Pupil :=
  { term := "neprimjerenog odnosa prema učenju, nastavnicima, drugim učenicima te školskoj imovini"
    source := sbkSource "čl. 46 st. 5"
    decidedBy := "the teachers' council of the school"
    why := "the law does not say which conduct is improper" }

/-- Framework čl. 16 st. 2: 'Obavezno obrazovanje … traje bez prekida tokom perioda koji ne može biti kraći od osam
godina.'

Conditions encoded: compulsory education has begun and less than eight years have passed since. Compliant: the pupil's
status does not end. -/
def frameworkEightYears : Norm Pupil Outcome :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun p => p.start.num ≤ p.decisionDay.num ∧ p.decisionDay.num < p.start.num + 8 * 10000
    deontic := .duty fun _ o => o.statusEnds = false }

/-- SBK čl. 46 st. 5: 'u slučaju neprimjerenog odnosa … može, po odluci nastavničkog vijeća, izgubiti status učenika
osnovne škole kada navrši 15 godina života.'

Conditions encoded: sent to repeat a grade; improper conduct (open term); the council's decision; fifteen turned and
seventeen not yet (at seventeen the status ends anyway). Allowed: the status ends. -/
def sbkLosesStatus : Norm Pupil Outcome :=
  ({ source := sbkSource "čl. 46 st. 5"
     applies := fun p => p.sentToRepeat = true ∧ improperConduct.Holds p ∧ p.councilDecided = true ∧
       p.birth.num + 15 * 10000 ≤ p.decisionDay.num ∧ p.decisionDay.num < p.birth.num + 17 * 10000
     allows := fun _ o => o.statusEnds = true } : Permission Pupil Outcome).toNorm

/-- Witness: a child born on 10 March 2011 would begin in 2017 under both laws; at the parents' request the Ministry puts
the start off by a year and the child begins on 3 September 2018. In June 2025 the pupil is sent to repeat grade VII. On
10 March 2026 the pupil turns fifteen, and for improper conduct the teachers' council ends the status. -/
def witness : Pupil :=
  { birth := ⟨2011, 3, 10⟩, start := ⟨2018, 9, 3⟩, decisionDay := ⟨2026, 3, 10⟩, sentToRepeat := true,
    councilDecided := true }

/-- A second case, with no deferral: born on 2 June 2011, the child turns six after 1 April and after 1 June 2017, so both
laws have it begin in 2018. It turns fifteen on 2 June 2026, seven years and nine months later. -/
def summerChild : Pupil :=
  { witness with birth := ⟨2011, 6, 2⟩, decisionDay := ⟨2026, 6, 2⟩ }

/-- If the council determines the conduct to be improper (`h`), both norms govern the witness: the cantonal law allows the
status to end seven and a half years after the start, the framework requires compulsory education to go on without a break
for at least eight. Different legal orders, no deferring clause: genuine. -/
theorem conflict (h : Determined [improperConduct] witness) : GenuineConflict frameworkEightYears sbkLosesStatus :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (by simp), rfl, by decide, by decide⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The norms collide for the summer child too, whose start nobody put off. -/
theorem collide_summerChild (h : Determined [improperConduct] summerChild) :
    Collide frameworkEightYears sbkLosesStatus summerChild :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (by simp), rfl, by decide, by decide⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Control: a pupil who began by the seventh birthday has eight years behind at fifteen; nothing collides. -/
theorem no_collision_start_by_seven (p : Pupil) (h : p.start.num ≤ p.birth.num + 7 * 10000) :
    ¬ Collide frameworkEightYears sbkLosesStatus p := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, _, _, h2, _⟩, _⟩, _⟩
  omega

/-- Control: without the council's decision the pupil keeps the status. -/
theorem no_collision_without_decision (p : Pupil) (h : p.councilDecided = false) :
    ¬ Collide frameworkEightYears sbkLosesStatus p := by
  intro ⟨_, ⟨⟨_, _, h', _⟩, _⟩, _⟩
  rw [h] at h'
  exact Bool.noConfusion h'

end BihLaw.Findings.Bih1063
