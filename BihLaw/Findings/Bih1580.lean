import BihLaw.Defects

/-!
# BIH-1580: the public investment programme of Zapadnohercegovački kanton, due at the Federal Ministry of Finance on 5 October, before the proposal for it has to exist

Formalized in MH-1109.

Zakon o proračunima u Županiji Zapadnohercegovačkoj (Narodne novine ŽZH 30/20, 41/23, 12/25, 8/26; the amendments applied in `corpus/`):
* čl. 30 st. 3: 'Vlada dostavlja Nacrt Programa javnih investicija do 01. lipnja Federalnom ministarstvu financija, a Program javnih
  investicija do 05. listopada tekuće godine.'
* čl. 29 st. 1: 'Vlada, na prijedlog Ministarstva financija, donosi Program javnih investicija Županije Zapadnohercegovačke'.
* čl. 30 st. 1 tač. g: 'do 10. listopada Ministarstvo financija dostavlja Vladi Prijedlog programa javnih investicija'; tač. h: 'do 25.
  listopada - Vlada donosi Program javnih investicija.'

Modelling choices.
* 'Program javnih investicija' in st. 3 is the adopted programme: st. 3 itself sets it apart from the 'Nacrt', and čl. 29 st. 1 gives the name
  to the act the Government adopts. (The FBiH budget law čl. 30 st. 3 says so for the same delivery: 'nakon što ga donese vlada kantona'.)
* Conduct: the days on which the Government adopts the programme and sends it. The day of the proposal is the Ministry's act and part of the
  situation. That the Government could press the Ministry is not a way to comply: čl. 30 st. 1 g gives the Ministry until 10 October.
* The Government's own last day (tač. h) plays no part in the proof: it may adopt earlier.
* **The reading not taken**: the days of st. 1 as outer limits that shrink so far as st. 3 requires. Then the Ministry would have to deliver by
  5 October and the duty can be met (`met_if_proposal_in_time`), but the '10. listopada' that 41/23 wrote into tač. g would be unusable.
* The draft (1 June) is not part of the finding.
-/

namespace BihLaw.Findings.Bih1580

/-- A day of the current year. -/
structure Day where
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Orders the days of one year. -/
def Day.key (d : Day) : Nat := d.month * 100 + d.day

/-- A year in which the canton makes its public investment programme. -/
structure Year where
  /-- The day the Ministry of Finance delivers the proposal of the programme to the Government. -/
  proposal : Day
  deriving Repr

/-- What the Government does. -/
structure Handling where
  adopted : Day
  sent : Day
  deriving Repr

def lastDayProposal : Day := ⟨10, 10⟩
def lastDaySending : Day := ⟨10, 5⟩

/-- Čl. 30 st. 3, second half, with čl. 29 st. 1 (quoted above).

Conditions: none; the duty is yearly. Compliant: the Government adopts the programme on the Ministry's proposal, so not before it has the
proposal; it sends the adopted programme, so not before adoption; and it does so by 5 October. -/
def sendProgramme : Norm Year Handling :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 30 st. 3" }
    enacted := 20201231
    scope := fun _ => True
    deontic := .duty fun y h =>
      y.proposal.key ≤ h.adopted.key ∧ h.adopted.key ≤ h.sent.key ∧ h.sent.key ≤ lastDaySending.key }

/-- The duty cannot be met exactly when the proposal comes after 5 October. -/
theorem impossible_iff (y : Year) : ImpossibleDutyAt sendProgramme y ↔ lastDaySending.key < y.proposal.key := by
  constructor
  · intro hi
    have hc : ¬ (y.proposal.key ≤ y.proposal.key ∧ y.proposal.key ≤ y.proposal.key ∧ y.proposal.key ≤ lastDaySending.key) :=
      hi.2 ⟨y.proposal, y.proposal⟩
    omega
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl trivial, fun h hd => ?_⟩
    have hd : y.proposal.key ≤ h.adopted.key ∧ h.adopted.key ≤ h.sent.key ∧ h.sent.key ≤ lastDaySending.key := hd
    omega

/-- Witness: the Ministry delivers the proposal on 10 October. -/
def witness : Year := { proposal := ⟨10, 10⟩ }

/-- The Ministry kept its time limit (čl. 30 st. 1 tač. g). -/
theorem witness_lawful : witness.proposal.key ≤ lastDayProposal.key := by decide

/-- The Ministry delivers the proposal on the last day čl. 30 st. 1 tač. g allows, 10 October. The Government can adopt the programme only on
that proposal, and the adopted programme was due at the Federal Ministry of Finance five days earlier. -/
theorem defect : ImpossibleDuty sendProgramme := ⟨witness, (impossible_iff witness).2 (by decide)⟩

/-- Control: a proposal that comes by 5 October leaves the Government a way to comply. -/
theorem met_if_proposal_in_time (y : Year) (h : y.proposal.key ≤ lastDaySending.key) : ¬ ImpossibleDutyAt sendProgramme y := by
  intro hi
  have := (impossible_iff y).1 hi
  omega

end BihLaw.Findings.Bih1580
