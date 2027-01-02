import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3974, cross-check (MH-3716)

Second formalization, written without reading `BihLaw.Findings.Bih3974` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/articles.jsonl` (the law) and
`corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje/articles.jsonl`
(the standards; the original with its three amending acts applied by hand, as its `meta.json` says).

**The law, čl. 21 st. 2.** "Program obaveznog predškolskog odgoja i obrazovanja … za djecu koja nisu obuhvaćena nekim oblikom
institucionalnog predškolskog odgoja i obrazovanja, predškolska ustanova organizuje i provodi u periodu od 1. oktobra do 30.
juna naredne godine i traje od jedan do četiri sata dnevno, odnosno 300 sati (tokom šest mjeseci ili godinu dana)." St. 1: the
year before school, children of five to six. Čl. 33 st. 2: at least 300 hours. Čl. 92: from the pedagogical year 2026/27, step by step.

**The standards, čl. V st. 13.** "… namijenjen je djeci uzrasta od pet do šest godina koja nisu obuhvaćena nekim drugim oblikom
predškolskog odgoja i obrazovanja. Program obuhvata aktivnosti koje se mogu organizovati jednom ili više puta u sedmici u
razdoblju od 1. oktobra do 30. juna u maksimalnom dnevnom trajanju od tri sata, a u ukupnom trajanju od najmanje 150 sati".

**The open point.** Whether "traje od jedan do četiri sata dnevno" lets the institution hold four hours a day, or only draws
outer limits that another act may narrow. On the second reading three hours a day keep both (`no_collision_if_outer_limits`).
For the first: the paragraph is addressed to the institution that "organizuje i provodi" the programme; st. 4 leaves the
programme and "način njegove realizacije" to the minister, not to the standards of the Government; and čl. 5 st. 2 lists what
the standards measure (space, equipment, groups, qualifications) without the length of a programme. The 300 hours do not
collide with "najmanje 150": a programme of 300 keeps both.

**Čl. 96 st. 2 of the law.** "Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona
primjenjivat će se postojeći Pedagoški standardi i normativi za predškolski odgoj i obrazovanje („Službeni
glasnik Unsko-sanskog kantona“, broj: 27/18, 31/21, 26/22 i 25/25)." It keeps the standards applicable after the
law under which they were adopted ended, so both norms are in force together. It does not say that they
prevail over the law's own articles, so the law's norm has no `yields`. That is a reading: if the law stepped back
behind the standards until new ones are made, the pair would be settled (`settled_if_law_steps_back`).
No dates are given: *posterior* does not reach across ranks.
-/

namespace BihLaw.Findings.Bih3974CrossCheck

open BihLaw

def lawAct : String := "Zakon o predškolskom odgoju i obrazovanju"

def standardsAct : String := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje"

def lawSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := lawAct,
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := "čl. 21 st. 2" }

def standardsSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := standardsAct,
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25", article := "čl. V st. 13" }

/-- A programme for children in the year before school.

* `yearBeforeSchool`: the children are five to six, in the year before school;
* `uncovered`: they are in no other form of preschool education;
* `octoberToJune`: it is held between 1 October and 30 June. -/
structure Situation where
  yearBeforeSchool : Bool
  uncovered : Bool
  octoberToJune : Bool

/-- The timetable: so many days of so many hours. -/
structure Conduct where
  hoursPerDay : Nat
  days : Nat

/-- The programme both acts describe (law čl. 21 st. 1, 2; standards čl. V st. 13). -/
def programme (s : Situation) : Prop :=
  s.yearBeforeSchool = true ∧ s.uncovered = true ∧ s.octoberToJune = true

/-- The law's limits: "od jedan do četiri sata dnevno, odnosno 300 sati". -/
def lawRange (c : Conduct) : Prop := 1 ≤ c.hoursPerDay ∧ c.hoursPerDay ≤ 4 ∧ c.hoursPerDay * c.days = 300

/-- Law čl. 21 st. 2, as a permission of the institution that organizes the programme. -/
def lawNorm : Norm Situation Conduct :=
  { source := lawSource, scope := programme, deontic := .permission fun _ c => lawRange c }

/-- Standards čl. V st. 13: "u maksimalnom dnevnom trajanju od tri sata, a u ukupnom trajanju od najmanje 150 sati". -/
def standardsNorm : Norm Situation Conduct :=
  { source := standardsSource, scope := programme,
    deontic := .duty fun _ c => c.hoursPerDay ≤ 3 ∧ 150 ≤ c.hoursPerDay * c.days }

/-- A preschool institution holds the programme for five-year-olds who are in no other form of preschool education, between
October and June. The timetable in question is 75 days of four hours, 300 in all. -/
def witness : Situation := { yearBeforeSchool := true, uncovered := true, octoberToJune := true }

theorem collide : Collide lawNorm standardsNorm witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨4, 75⟩, ⟨by decide, by decide, by decide⟩, fun h => absurd (show 4 ≤ 3 from h.1) (by decide)⟩

/-- The law lets the programme last four hours a day; the standards stop it at three. -/

theorem conflict : GenuineConflict lawNorm standardsNorm :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior* says which norm to apply: the law. It does not settle the pair. -/
theorem law_prevails : Prevails lawNorm standardsNorm witness :=
  (superior_beats_posterior (a := lawNorm) (b := standardsNorm) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: the law's norm read as stepping back behind the standards čl. 96 st. 2 keeps applicable. -/
def lawNormSteppingBack : Norm Situation Conduct :=
  { lawNorm with yields := fun src => src.act = standardsAct }

/-- Control: on that reading the standards prevail by an express clause and nothing is left to certify. -/
theorem settled_if_law_steps_back : Settled standardsNorm lawNormSteppingBack := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: the law's range read only as a limit on the timetable. -/
def lawNormLimits : Norm Situation Conduct :=
  { lawNorm with deontic := .duty fun _ c => lawRange c }

/-- Control: on that reading 100 days of three hours keep both, and nothing collides. -/
theorem no_collision_if_outer_limits : ¬ GenuineConflict lawNormLimits standardsNorm := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨3, 100⟩ ⟨⟨by decide, by decide, by decide⟩, by decide, by decide⟩

end BihLaw.Findings.Bih3974CrossCheck
