import BihLaw.Defeasible

/-!
# BIH-3102, cross-check (MH-3699)

Second formalization, written from the claim and the articles' text only.

Zakon o osnovnoj školi (Srednjobosanski kanton, 11/01, 17/04):
* čl. 43 st. 1: "Praćenje, vrednovanje i ocjenjivanje u osnovnoj školi je stalno, u toku cijele školske godine."
* čl. 43 st. 2: "Ocjene su brojčane. …"; st. 3: "Brojčane ocjene iz predmeta su: odličan (5), … i nedovoljan (1)."
* čl. 44 st. 1 and 3: results in the subjects are summed up at the end of each half-year and the teacher fixes the final grade;
  čl. 46 st. 1: a pupil of the first grade can have a 'nedovoljna ocjena', so the law does not leave that grade out.
* čl. 30 st. 2: an experimental school may be allowed to depart from the law on 'načinu ocjenjivanja' (an exception).
* čl. 49: conduct ('vladanje') has word grades of its own, so čl. 43 st. 2 is read here for achievement in the subjects.

Rulebook on assessment (5/10, 7/16, 7/20) čl. 14 st. 3: "Učenička postignuća ocjenjuju se opisno u prvom razredu i na kraju
prvoga polugodišta drugoga razreda devetogodišnje osnovne škole …. U drugom polugodištu drugoga razreda učenička postignuća
iskazuju se opisno i brojčano, s tim što se na kraju drugoga razreda izvodi brojčana ocjena." By 7/16 čl. 1 it is applied
from the school year 2016/2017 to pupils who start school then (read: then or later).

Čl. 43 st. 4 lets the Ministry write 'bliže propise' on assessment: detail, no leave to depart from st. 2.
-/

namespace BihLaw.Findings.Bih3102CrossCheck

/-- When in the school year the achievement is assessed. -/
inductive Moment where
  | firstHalfYear
  | endOfFirstHalfYear
  | secondHalfYear
  | endOfSecondHalfYear
  deriving DecidableEq

/-- The achievement of one pupil in one subject is assessed in a primary school of the canton. -/
structure Situation where
  /-- The pupil's grade (razred). -/
  grade : Nat
  moment : Moment
  /-- The pupil follows the nine-year primary school. -/
  nineYearSchool : Bool
  /-- The calendar year in which the pupil's first school year began. -/
  startedSchool : Nat
  /-- An experimental school with an approved departure on the way of grading (law, čl. 30 st. 2). -/
  approvedDeparture : Bool

/-- The assessment given: a number, a description, or both. -/
structure Assessment where
  number : Option Nat
  description : Bool

def lawSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o osnovnoj školi"
  gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04"
  article := "čl. 43 st. 2"

def experimentalSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o osnovnoj školi"
  gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04"
  article := "čl. 30 st. 2"

def rulebookSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .bylaw
  act := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi"
  gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20"
  article := "čl. 14 st. 3"

/-- Čl. 43 st. 2 and 3: a grade is a number from 1 to 5, in every grade of the school and all year (st. 1). A description
beside the number is not forbidden. Čl. 30 st. 2 is the only exception. -/
def numerical : Norm Situation Assessment where
  source := lawSource
  enacted := 20010901
  scope := fun _ => True
  exceptions := [{ source := experimentalSource, holds := fun s => s.approvedDeparture = true }]
  deontic := .duty fun _ c => ∃ n, c.number = some n ∧ 1 ≤ n ∧ n ≤ 5

/-- The cases of the first sentence of čl. 14 st. 3. -/
def DescriptivePeriod (s : Situation) : Prop :=
  s.grade = 1 ∨ (s.grade = 2 ∧ s.moment = .endOfFirstHalfYear)

/-- Čl. 14 st. 3, first sentence: 'ocjenjuju se opisno'. The second sentence says 'opisno i brojčano' where a number is
wanted too, so here the description stands alone. -/
def descriptive : Norm Situation Assessment where
  source := rulebookSource
  enacted := 20160603
  scope := fun s => s.nineYearSchool = true ∧ 2016 ≤ s.startedSchool ∧ DescriptivePeriod s
  deontic := .duty fun _ c => c.description = true ∧ c.number = none

/-- A first-grade pupil who started the nine-year school in 2024, at the end of the school year, in an ordinary school. -/
def witness : Situation where
  grade := 1
  moment := .endOfSecondHalfYear
  nineYearSchool := true
  startedSchool := 2024
  approvedDeparture := false

/-- The same pupil a half-year later, at the end of the first half-year of the second grade. -/
def secondGradeWitness : Situation :=
  { witness with grade := 2, moment := .endOfFirstHalfYear }

theorem unsettled : ¬ Settled numerical descriptive ∧ ¬ Settled descriptive numerical :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem clash (s : Situation) : Deontic.Clash numerical.deontic descriptive.deontic s := by
  intro c ⟨⟨n, hn, _⟩, _, hnone⟩
  rw [hnone] at hn
  cases hn

/-- The two norms collide in every case of the rulebook's first sentence outside an approved experimental departure. -/
theorem genuine_at (s : Situation) (hs : descriptive.scope s) (he : s.approvedDeparture = false) :
    GenuineConflictAt numerical descriptive s := by
  refine ⟨⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl hs, clash s⟩, unsettled⟩
  intro e hmem hh
  simp only [numerical, List.mem_singleton] at hmem
  subst hmem
  simp [he] at hh

/-- **The conflict.** A first-grade pupil's achievement in a subject is assessed at the end of the year in an ordinary
nine-year school: the law wants a number from 1 to 5, the rulebook a description without one. -/
theorem conflict : GenuineConflict numerical descriptive :=
  ⟨witness, genuine_at witness ⟨rfl, by decide, Or.inl rfl⟩ rfl⟩

/-- The same at the end of the first half-year of the second grade, the claim's other case. -/
theorem conflict_second_grade : GenuineConflictAt numerical descriptive secondGradeWitness :=
  genuine_at secondGradeWitness ⟨rfl, by decide, Or.inr ⟨rfl, rfl⟩⟩ rfl

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails numerical descriptive witness :=
  have h := (genuine_at witness ⟨rfl, by decide, Or.inl rfl⟩ rfl).1
  (superior_beats_posterior (a := numerical) (b := descriptive) rfl (by decide) (fun h => h) (fun h => h) h.1 h.2.1).2

/-- Control: in an experimental school with an approved departure nothing collides. -/
theorem no_conflict_with_departure (s : Situation) (h : s.approvedDeparture = true) :
    ¬ GenuineConflictAt numerical descriptive s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h⟩)

/-- Control: if 'opisno' only asked for a description and left room for a number, giving both would honour both. The
second sentence of st. 3 ('opisno i brojčano') speaks against that reading. -/
theorem no_clash_if_number_may_be_added (s : Situation) :
    ¬ Deontic.Clash numerical.deontic (.duty fun _ c => c.description = true) s :=
  fun h => h ⟨some 5, true⟩ ⟨⟨5, rfl, by decide, by decide⟩, rfl⟩

end BihLaw.Findings.Bih3102CrossCheck
