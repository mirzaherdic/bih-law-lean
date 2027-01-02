import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3102: a first-grade pupil's grade in a subject: a number (Zakon o osnovnoj školi čl. 43 st. 2) vs a description only (rulebook on the assessment of primary school pupils čl. 14 st. 3)

Formalized in MH-3031. Srednjobosanski kanton.

Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; čl. 6 to 12 and 92 to 99 are missing in the source):
* čl. 43 st. 1: 'Praćenje, vrednovanje i ocjenjivanje u osnovnoj školi je stalno, u toku cijele školske godine.'
* čl. 43 st. 2: 'Ocjene su brojčane.' St. 3: 'Brojčane ocjene iz predmeta su: odličan (5), vrlo dobar (4), dobar (3), dovoljan (2) i nedovoljan (1).'
* čl. 43 st. 4: 'Bliže propise o napredovanju, vrednovanju i ocjenjivanju učenika donosi Ministarstvo.'
* čl. 46 st. 1: 'Učenik koji u I, II, ili III razredu na kraju školske godine ima jednu nedovoljnu ocjenu, može nastaviti obrazovanje …'
* čl. 30 st. 2: 'Za eksperimentalnu školu može se odobriti odstupanje od odredbe ovoga zakona o … načinu ocjenjivanja'.

Rulebook (5/10, 7/16, 7/20; Croatian edition), čl. 14 st. 3, added by 7/16:
* 'Učenička postignuća ocjenjuju se opisno u prvom razredu i na kraju prvoga polugodišta drugoga razreda devetogodišnje osnovne škole …
  U drugom polugodištu drugoga razreda učenička postignuća iskazuju se opisno i brojčano, s tim što se na kraju drugoga razreda izvodi brojčana ocjena.'

**What decides the doubts.**
* Čl. 43 covers the youngest pupils: čl. 46 st. 1 speaks of a 'nedovoljna ocjena', one of the five numbers, in grade I.
* 'Bliže propise' (čl. 43 st. 4) carry out st. 2 and 3 and may not replace them. Where the law wants another way of assessment to be possible it says so
  itself (čl. 30 st. 2). If the words did let the Ministry depart, the rulebook would prevail (`settled_if_closer_rules_may_depart`).
* 'Opisno', beside 'opisno i brojčano' for the next half-year, leaves no number. If it did, nothing would collide (`no_collision_if_number_may_stand_beside`).

Modelling choices.
* Situation: one child's grade in one subject the child attends, in a primary school of the canton. Adults are outside the type: the law on adult
  education (5/17) čl. 48 ends the law's application to them. A pupil exempted from the subject gets no grade (rulebook čl. 31) and is outside it too.
* Conduct grades are outside: the law has words for them (čl. 49 st. 2), and st. 3 speaks of grades in subjects.
-/

namespace BihLaw.Findings.Bih3102

open BihLaw

inductive Moment where
  | duringYear
  | endOfFirstHalf
  | endOfSecondHalf
  deriving DecidableEq, Repr

/-- A child's grade in a subject that is due. -/
structure Assessment where
  grade : Nat
  moment : Moment
  /-- taught by the nine-year programme ('devetogodišnje osnovne škole') -/
  nineYear : Bool
  /-- started school in 2016/2017 or later (7/16 čl. 1, transitional clause) -/
  startedFrom2016 : Bool
  /-- an experimental school with an approved departure on the way of assessment (law čl. 30 st. 2) -/
  approvedDeparture : Bool
  /-- a pupil with difficulties on a programme for independent life (rulebook čl. 30) -/
  independentLifeProgramme : Bool
  deriving DecidableEq, Repr

/-- The grade as the teacher gives it. -/
structure Given where
  number : Option Nat
  description : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20", article }

/-- Čl. 43 st. 2, with st. 1 and 3 (quoted above). Conditions encoded: a grade in a subject in a primary school (the type). Exception: an approved
departure of an experimental school (čl. 30 st. 2). Compliant: one of the five numbers. A description beside it is not forbidden. In force 1 September 2001. -/
def numerical : Norm Assessment Given :=
  { source := law "čl. 43 st. 2"
    enacted := 20010901
    scope := fun _ => True
    exceptions := [{ source := law "čl. 30 st. 2", holds := fun a => a.approvedDeparture = true }]
    deontic := .duty fun _ g => ∃ n, g.number = some n ∧ 1 ≤ n ∧ n ≤ 5 }

/-- Rulebook čl. 14 st. 3, first sentence (quoted above). Conditions encoded: the nine-year school; a pupil who started in 2016/2017 or later; the
first grade, or the end of the first half-year of the second. Exception: pupils of čl. 30, for whom notes are kept. Compliant: a description and no
number. Dated by the publication of 7/16, 27 June 2016 (its own čl. 2 says the day of adoption, BIH-3110); no priority rule here turns on the date. -/
def descriptive : Norm Assessment Given :=
  { source := rulebook "čl. 14 st. 3"
    enacted := 20160627
    scope := fun a => a.nineYear = true ∧ a.startedFrom2016 = true ∧
      (a.grade = 1 ∨ (a.grade = 2 ∧ a.moment = .endOfFirstHalf))
    exceptions := [{ source := rulebook "čl. 30", holds := fun a => a.independentLifeProgramme = true }]
    deontic := .duty fun _ g => g.description = true ∧ g.number = none }

/-- A first-grade pupil of a regular nine-year school who started in 2016/2017 or later, at the end of the school year. -/
def witness : Assessment := ⟨1, .endOfSecondHalf, true, true, false, false⟩

theorem numerical_applies : numerical.applies witness :=
  ⟨trivial, by simp [numerical, witness]⟩

theorem descriptive_applies : descriptive.applies witness :=
  ⟨⟨rfl, rfl, Or.inl rfl⟩, by simp [descriptive, witness]⟩

theorem collide : Collide numerical descriptive witness := by
  refine ⟨numerical_applies, descriptive_applies, ?_⟩
  rintro g ⟨⟨n, hn, _⟩, _, h⟩
  exact Option.noConfusion (hn.symm.trans h)

/-- The witness in words: the teacher sets the grade of a first-grade pupil in a subject at the end of the year. A number breaks the rulebook, a
description alone breaks the law. The law ranks above the rulebook, which does not settle a bylaw that departs from it. -/
theorem conflict : GenuineConflict numerical descriptive :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: where both govern, the law is the norm to apply. -/
theorem law_prevails (a : Assessment) (ha : numerical.applies a) (hb : descriptive.applies a) :
    Prevails numerical descriptive a :=
  (superior_beats_posterior (a := numerical) (b := descriptive) rfl (by decide) (fun h => h) (fun h => h) ha hb).2

/-! ## Controls -/

/-- The reading not taken of čl. 43 st. 4: the Ministry's closer rules may depart from st. 2. -/
def numericalUnlessMinistry : Norm Assessment Given :=
  { numerical with yields := fun src => src.act = (rulebook "").act }

theorem settled_if_closer_rules_may_depart : Settled descriptive numericalUnlessMinistry := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Rank.noConfusion h.2.1
  | posterior => exact Rank.noConfusion h.2.1
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The reading not taken of 'opisno': a description is due and a number may stand beside it. -/
def descriptiveWithRoom : Norm Assessment Given :=
  { descriptive with deontic := .duty fun _ g => g.description = true }

theorem no_collision_if_number_may_stand_beside (a : Assessment) : ¬ Collide numerical descriptiveWithRoom a :=
  fun ⟨_, _, h⟩ => h ⟨some 5, true⟩ ⟨⟨5, rfl, by decide, by decide⟩, rfl⟩

/-- Čl. 43 st. 2 read as fixing only the form of a grade that is given (the doubt of BIH-3103). -/
def numericalFormOnly : Norm Assessment Given :=
  { numerical with deontic := .duty fun _ g => g.description = true → g.number ≠ none }

/-- The conflict does not rest on a duty to grade every pupil: the rulebook orders a grade, and in words alone. -/
theorem conflict_formOnly : GenuineConflict numericalFormOnly descriptive :=
  ⟨witness, ⟨numerical_applies, descriptive_applies, fun _ ⟨h, hd, hn⟩ => h hd hn⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- An experimental school with an approved departure is no case of the conflict. -/
theorem no_collision_experimental (a : Assessment) (h : a.approvedDeparture = true) : ¬ Collide numerical descriptive a :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- From the second half-year of the second grade on the first sentence of st. 3 no longer governs. -/
theorem no_collision_later (a : Assessment) (h₁ : a.grade ≠ 1) (h₂ : a.grade = 2 → a.moment ≠ .endOfFirstHalf) :
    ¬ Collide numerical descriptive a := by
  rintro ⟨_, ⟨⟨_, _, h | ⟨h, h'⟩⟩, _⟩, _⟩
  · exact h₁ h
  · exact h₂ h h'

end BihLaw.Findings.Bih3102
