import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1306 (rejected): an adviser's pay after the office: excepted from the right (ŽZH pay law čl. 11 st. 2) vs six months after more than two years in office (čl. 19 st. 2)

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke
14/26). Decided in MH-990: the collision is settled by *lex specialis* (`settled`, `not_genuine`).

The texts.
* Čl. 11 st. 2: 'Izabrani dužnosnici, nositelji izvršnih funkcija, pravobranitelji, ravnatelj Županijskog zavoda za pravnu
  pomoć, sa izuzetkom savjetnika i osoba koje ne ostvaruju plaću na osnovu zastupničke dužnosti (neprofesionalci), nakon
  prestanka obavljanja javne funkcije imaju pravo na naknadu plaće u skladu sa člankom 19. ovoga Zakona.'
* Čl. 19 st. 1: the same persons, 'nakon prestanka obnašanja javne funkcije, a do zasnivanja novog radnog odnosa ili do
  ispunjavanja uvjeta za mirovinu, prema općim propisima, imaju pravo na naknadu plaće … u trajanju najduže od dvanaest
  mjeseci'.
* Čl. 19 st. 2: 'Prava iz stavka (1) ovoga članka imaju i savjetnici u trajanju od šest mjeseci, ukoliko su dužnost
  savjetnika obavljali dulje od dvije godine.'
* Čl. 19 st. 3: advisers and the others who return to the same or a similar post 'nemaju pravo na naknadu plaće iz stavka (1)
  ovoga članka'.

The reading least favourable to the rejection is taken: the exception of čl. 11 st. 2 *denies* advisers the compensation.
(It may say less: that they do not have the right its own sentence gives, which is that of čl. 19 st. 1; then nothing
collides at all.) Even so čl. 19 st. 2 is the narrower rule of the same act: advisers only, as in the exception, and of
these only those with more than two years in office, for six months, while they have no new employment and do not meet the
conditions for a pension. Both provisions keep an effect: the denial remains for an adviser with two years or less
(`denial_remains`). Čl. 11 st. 2 has no words that would override čl. 19, and itself sends the matter there ('u skladu sa
člankom 19.').

Modelling choices. Situation: a former office holder's claim to the compensation for one month after the end of the office.
Conduct: whether the compensation is paid for that month.
-/

namespace BihLaw.Findings.Bih1306

open BihLaw

/-- One month after the end of an office for which the compensation is claimed. -/
structure Claim where
  /-- The office was that of an adviser (čl. 2 st. 1 tač. c). -/
  adviser : Bool
  /-- Days served in the office beyond two full years ('dulje od dvije godine' when positive). -/
  daysBeyondTwoYears : Nat
  /-- Which month after the end of the office it is: 1 for the first. -/
  month : Nat
  /-- A new employment has begun (čl. 19 st. 1). -/
  newEmployment : Bool
  /-- The conditions for a pension are met (čl. 19 st. 1). -/
  pensionConditionsMet : Bool
  /-- The adviser returned to the same or a similar post (čl. 19 st. 3). -/
  returnedToPost : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- Čl. 11 st. 2, the words 'sa izuzetkom savjetnika' (quoted above), read as a denial.

Conditions encoded: a former adviser, after the end of the office. Compliant: nothing is paid. -/
def denied : Norm Claim Bool :=
  { source := src "čl. 11 st. 2"
    enacted := 20260618
    scope := fun s => s.adviser = true
    deontic := .duty fun _ paid => paid = false }

/-- Čl. 19 st. 3 (quoted above). -/
def returned : Exception Claim :=
  { source := src "čl. 19 st. 3", holds := fun s => s.returnedToPost = true }

/-- Čl. 19 st. 2 with st. 1 (quoted above).

Conditions encoded: a former adviser; more than two years in office; one of the first six months; no new employment; the
conditions for a pension not met. Exception: `returned`. Compliant: the compensation is paid. -/
def sixMonths : Norm Claim Bool :=
  { source := src "čl. 19 st. 2"
    enacted := 20260618
    scope := fun s => s.adviser = true ∧ 0 < s.daysBeyondTwoYears ∧ s.month ≤ 6 ∧ s.newEmployment = false ∧
      s.pensionConditionsMet = false
    exceptions := [returned]
    deontic := .duty fun _ paid => paid = true }

/-- An adviser who served three years, in the first month after the office, without new employment. -/
def threeYears : Claim :=
  { adviser := true, daysBeyondTwoYears := 365, month := 1, newEmployment := false, pensionConditionsMet := false,
    returnedToPost := false }

/-- An adviser who served exactly two years. -/
def twoYears : Claim := { threeYears with daysBeyondTwoYears := 0 }

/-- On the reading taken the two do collide … -/
theorem collide : Collide sixMonths denied threeYears := by
  refine ⟨⟨⟨rfl, by decide, by decide, rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  · intro e he
    simp only [sixMonths, List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion h
  · intro _ h
    exact Bool.noConfusion (h.1.symm.trans h.2)

/-- … but čl. 19 st. 2 is the special rule of the same act, and prevails. -/
theorem settled : Settled sixMonths denied :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, twoYears, rfl, fun h => absurd h.2.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict sixMonths denied :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The exception of čl. 11 st. 2 keeps its own cases: an adviser with two years in office or less gets nothing. -/
theorem denial_remains : denied.applies twoYears ∧ ¬ sixMonths.applies twoYears :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, fun h => absurd h.1.2.1 (by decide)⟩

end BihLaw.Findings.Bih1306
