import BihLaw.Defects

/-!
# BIH-1580, cross-check (MH-1447)

Zakon o proračunima u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25,
8/26). Written from the claim and the corpus text, before the first module was opened.

* čl. 30 st. 3: 'Vlada dostavlja Nacrt Programa javnih investicija do 01. lipnja Federalnom ministarstvu financija, a
  Program javnih investicija do 05. listopada tekuće godine.'
* čl. 30 st. 1 g: 'do 10. listopada Ministarstvo financija dostavlja Vladi Prijedlog programa javnih investicija'.
* čl. 30 st. 1 h: 'do 25. listopada - Vlada donosi Program javnih investicija.'
* čl. 29 st. 1: 'Vlada, na prijedlog Ministarstva financija, donosi Program javnih investicija Županije
  Zapadnohercegovačke'.

What must be sent by 5 October is the 'Program', which st. 1 keeps apart from the 'Nacrt' and the 'Prijedlog': the
document the Government has adopted. It adopts it 'na prijedlog Ministarstva financija', so not before the proposal
arrives.
-/

namespace BihLaw.Findings.Bih1580CrossCheck

open BihLaw

/-- One year's programme. Days are days of October of the current year ('tekuće godine'); 0 is any day before. -/
structure Year where
  /-- The day the Ministry of Finance delivers the proposal to the Government. -/
  proposalDelivered : Nat
  deriving DecidableEq, Repr

/-- What the Government does, in days of October. -/
structure Conduct where
  adopted : Nat
  sent : Nat
  deriving DecidableEq, Repr

/-- The duty of čl. 30 st. 3, second limb. Condition: a year in which the Ministry kept its own time limit (st. 1 g, 'do
10. listopada'). Compliant: the programme is sent by 5 October (st. 3), after its adoption (what is sent is the 'Program'),
which follows the Ministry's proposal (čl. 29 st. 1). The Government's own limit of 25 October (st. 1 h) is kept as well. -/
def sendProgramme : Norm Year Conduct :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law
        act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
        gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26"
        article := "čl. 30 st. 3" }
    enacted := 20201231
    scope := fun y => y.proposalDelivered ≤ 10
    deontic := .duty fun y c =>
      y.proposalDelivered ≤ c.adopted ∧ c.adopted ≤ 25 ∧ c.adopted ≤ c.sent ∧ c.sent ≤ 5 }

/-- The duty is impossible in every year in which the proposal comes, in time, after 5 October. -/
theorem impossible_of_late (y : Year) (h : 5 < y.proposalDelivered) (h' : y.proposalDelivered ≤ 10) :
    ImpossibleDutyAt sendProgramme y := by
  refine ⟨Norm.applies_of_no_exceptions rfl h', ?_⟩
  intro c ⟨h1, _, h3, h4⟩
  omega

/-- Witness: the Ministry delivers the proposal on 10 October, as čl. 30 st. 1 g allows. The Government can adopt the
programme that day at the earliest, and it was due at the Federal Ministry of Finance on 5 October. -/
theorem defect : ImpossibleDuty sendProgramme :=
  ⟨⟨10⟩, impossible_of_late ⟨10⟩ (by decide) (by decide)⟩

/-- Control: where the proposal comes by 5 October the duty can be met. -/
theorem meetable_if_early (y : Year) (h : y.proposalDelivered ≤ 5) : ¬ ImpossibleDutyAt sendProgramme y := by
  intro ⟨_, hu⟩
  exact hu ⟨5, 5⟩ ⟨h, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih1580CrossCheck
