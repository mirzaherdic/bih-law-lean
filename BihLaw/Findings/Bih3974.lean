import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3974: a four-hour day of the compulsory programme in the year before school: allowed (Zakon o predškolskom odgoju i obrazovanju čl. 21 st. 2) vs forbidden, at most three hours (Pedagoški standardi i normativi čl. V st. 13)

Formalized in MH-3212.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26):
* čl. 21 st. 2: 'Program obaveznog predškolskog odgoja i obrazovanja zasnovanog na ishodima učenja i razvoja za djecu koja nisu obuhvaćena
  nekim oblikom institucionalnog predškolskog odgoja i obrazovanja, predškolska ustanova organizuje i provodi u periodu od 1. oktobra do 30.
  juna naredne godine i traje od jedan do četiri sata dnevno, odnosno 300 sati (tokom šest mjeseci ili godinu dana).'
* čl. 21 st. 4: the minister adopts this programme 'i način njegove realizacije'.
* čl. 33 st. 2: every child must spend 'najmanje 300 sati' in it. Čl. 92 st. 1: it starts gradually from the pedagogical year 2026/27.

Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (27/18, 31/21, 26/22, 25/25), čl. V st. 13: 'Program predškolskog odgoja i
obrazovanja pred polazak u školu namijenjen je djeci uzrasta od pet do šest godina koja nisu obuhvaćena nekim drugim oblikom predškolskog
odgoja i obrazovanja. Program obuhvata aktivnosti koje se mogu organizovati jednom ili više puta u sedmici u razdoblju od 1. oktobra do 30.
juna u maksimalnom dnevnom trajanju od tri sata, a u ukupnom trajanju od najmanje 150 sati, …'

Modelling choices.
* Conduct: the programme's hours a day and its number of days. The days vary in length in practice; equal days are enough for the witness.
* **The law's range is read as a permission**: it names the institution that organises the programme and gives it both ends of the range, so
  a day of four hours is one the law allows. A cap of three takes away a length the law names.
* **The other reading**: the range only limits, and a lower act may narrow it. Then the two are limits kept together by days of three hours
  or less, 300 hours in all, and nothing collides (`no_collision_if_limit`). No clause decides between the two readings.
* The minister's programme (čl. 21 st. 4) may itself fix the length of the day; the permission is taken where it does not
  (`ministerLeavesLength`).
* The totals do not collide: 300 hours are 'najmanje 150'.

Law čl. 96 st. 2: 'Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona primjenjivat će se postojeći Pedagoški
standardi i normativi za predškolski odgoj i obrazovanje („Službeni glasnik Unsko-sanskog kantona“, broj: 27/18, 31/21, 26/22 i 25/25).'
The standards apply only until new ones are adopted (`newStandards`), and stay a bylaw: the clause keeps them in application and does not
raise their rank (the reading of BIH-0286).

Priority: a law against the bylaw it keeps in application. *Superior* names the law and does not settle; *specialis* and *posterior* do not
reach across ranks; neither text has a clause giving way to the other (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih3974

/-- A programme in the year before school that a preschool institution organises. -/
structure Programme where
  /-- For children aged five to six who are in no other form of preschool education. -/
  childrenNotCovered : Bool
  /-- Held between 1 October and 30 June, in or after the pedagogical year 2026/27 (law čl. 92 st. 1). -/
  inPeriod : Bool
  /-- The minister's programme (law čl. 21 st. 4) leaves the length of the day to the institution. -/
  ministerLeavesLength : Bool
  /-- New standards under the law have been adopted (čl. 96 st. 2). -/
  newStandards : Bool
  deriving Repr

/-- The timetable: hours a day on a number of days. -/
structure Timetable where
  hoursPerDay : Nat
  days : Nat
  deriving Repr

def Timetable.total (t : Timetable) : Nat := t.hoursPerDay * t.days

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
    article := article }

def standardsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25",
    article := article }

/-- What čl. 21 st. 2 names: one to four hours a day, 300 hours. -/
def inLawRange (t : Timetable) : Prop := 1 ≤ t.hoursPerDay ∧ t.hoursPerDay ≤ 4 ∧ t.total = 300

/-- Law čl. 21 st. 2: 'traje od jedan do četiri sata dnevno, odnosno 300 sati'.
Conditions encoded: children in no other form, the period, and a minister's programme that does not fix the day. -/
def lawRange : Norm Programme Timetable :=
  { source := lawSource "čl. 21 st. 2"
    scope := fun p => p.childrenNotCovered = true ∧ p.inPeriod = true ∧ p.ministerLeavesLength = true
    deontic := .permission fun _ t => inLawRange t }

/-- Standards čl. V st. 13: 'u maksimalnom dnevnom trajanju od tri sata, a u ukupnom trajanju od najmanje 150 sati'.
Conditions encoded: children in no other form, the period; no new standards yet. -/
def standardsCap : Norm Programme Timetable :=
  { source := standardsSource "čl. V st. 13"
    scope := fun p => p.childrenNotCovered = true ∧ p.inPeriod = true ∧ p.newStandards = false
    deontic := .duty fun _ t => t.hoursPerDay ≤ 3 ∧ 150 ≤ t.total }

/-- Witness: a kindergarten holds the programme for five-year-olds who attend no kindergarten, between October and June. -/
def witness : Programme :=
  { childrenNotCovered := true, inPeriod := true, ministerLeavesLength := true, newStandards := false }

/-- In the witness the law allows 75 days of four hours, 300 hours in all; the standards forbid a day over three hours. -/
theorem conflict : GenuineConflict lawRange standardsCap :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      ⟨⟨4, 75⟩, ⟨by decide, by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: every timetable of the law with days of up to three hours also keeps to the standards; the totals never collide. -/
theorem only_the_fourth_hour (t : Timetable) (h : inLawRange t) (h3 : t.hoursPerDay ≤ 3) :
    t.hoursPerDay ≤ 3 ∧ 150 ≤ t.total :=
  ⟨h3, by have := h.2.2; omega⟩

/-- The other reading: čl. 21 st. 2 only limits the programme. -/
def lawLimit : Norm Programme Timetable :=
  { lawRange with deontic := .duty fun _ t => inLawRange t }

/-- Control: on that reading 100 days of three hours keep both, in every situation. -/
theorem no_collision_if_limit : ¬ GenuineConflict lawLimit standardsCap := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨3, 100⟩ ⟨⟨by decide, by decide, by decide⟩, by decide, by decide⟩

end BihLaw.Findings.Bih3974
