import BihLaw.Defeasible

/-!
# BIH-2451, cross-check (MH-2274)

Second formalization, written without reading `BihLaw.Findings.Bih2451` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2274 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 9: "Ako policijski službenik u toku probnog rada mora odsustvovati sa posla zbog bolesti ili drugog opravdanog razloga,
  trajanje probnog rada će se produžiti za onoliko dana koliko je bio opravdano odsutan."
* Agreement čl. 8: "Probni rad i ocjena probnog rada … vršit će se u skladu sa propisima koji regulišu ovo pitanje i ovim Kolektivnim
  ugovorom."
* Law čl. 69 st. 1: "… policijski službenik je na probnom radu, koji obuhvata uvođenje u posao i radni period koji traje ukupno 12 mjeseci,
  osim ako nije drugačije određeno ovim Zakonom."

**Reading.** The twelve months run by the calendar: 'po isteku probnog roka' (čl. 69 st. 2), and where the law counts only work done it
says 'efektivno provedenih 12 mjeseci' (čl. 115 st. 1). Time worked is the control `no_conflict_if_time_worked`. No other article of the law
prolongs the probation (čl. 58, 68, 69, 81, 87 and 136 were read), and the exception names this law alone, not an agreement.
Absence through illness needs no determination; 'drugi opravdani razlog' would, and is left out of the situation.

**Conduct.** The days by which the probation goes on after the twelve months (0: it ends with them).

**Priority.**
* Law čl. 108: "Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori … primjenjuju se na policijskog službenika
  ukoliko nije drugačije određeno ovim Zakonom." The law does not give way to the agreement; where it speaks, it is the norm to apply.
  The agreement is made for these very officers, so the clause does not make its rule lawful (`docs/method/conflicts--pay-and-collective-agreements.md`).
* Agreement čl. 8 names the regulations and the agreement side by side and gives way to neither. Read as giving way it would empty čl. 9,
  which speaks of police officers only, all under čl. 69 (`settled_if_article_8_yields`).
* Agreement čl. 3 st. 2 (the most favourable right): a longer probation delays security but also gives time to be assessed, so the clause
  points to neither for certain. Read for the shorter one it would empty čl. 9 too (the same control).

-/

namespace BihLaw.Findings.Bih2451CrossCheck

open BihLaw

/-- The collective agreement of the ministry and the police of Bosansko-podrinjski kanton Goražde. It is to be 'u skladu sa zakonom i
drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so it stands below a law: rank `bylaw`, the lowest the schema has. In force from
4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days longer (čl. 71, 73). -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26"
    article := article }

/-- The police officers' law of the canton. -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article := article }

structure Situation where
  /-- a police officer of the Uprava policije of the canton on probation after the first posting (law čl. 68, 69) -/
  onProbation : Bool
  /-- the probation runs while the agreement is applied (čl. 71, 73) -/
  agreementApplied : Bool
  /-- days of the probation on which the officer was absent because of illness -/
  sickDays : Nat
  deriving DecidableEq, Repr

/-- Agreement čl. 9. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 9"
  scope s := s.onProbation = true ∧ s.agreementApplied = true ∧ 0 < s.sickDays
  deontic := .duty fun s extra => extra = s.sickDays

/-- Law čl. 69 st. 1: twelve months in all. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 69 st. 1"
  scope s := s.onProbation = true
  deontic := .duty fun _ extra => extra = 0

/-- An officer ill for thirty days of the probation: thirty days more under the agreement, none under the law. -/
theorem conflict : GenuineConflict agreement law := by
  refine ⟨⟨true, true, 30⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro c h
  have h₁ : c = 30 := h.1
  have h₂ : c = 0 := h.2
  omega

/-- Control: the twelve months read as time worked, so that days of absence are made up under the law too. -/
def lawTimeWorked : Norm Situation Nat := { law with deontic := .duty fun s extra => extra = s.sickDays }

theorem no_conflict_if_time_worked : ¬ GenuineConflict agreement lawTimeWorked := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  exact h s.sickDays ⟨rfl, rfl⟩

/-- Control: čl. 8 (or čl. 3 st. 2) of the agreement read as giving way to the law on probation. -/
def agreementYielding : Norm Situation Nat := { agreement with yields := fun src => src.act = law.source.act }

theorem settled_if_article_8_yields : Settled law agreementYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1.symm) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1.symm) (by decide)
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih2451CrossCheck
