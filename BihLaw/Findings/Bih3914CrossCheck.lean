import BihLaw.Defeasible

/-!
# BIH-3914, blind cross-check (MH-2605)

Independent second formalization, from the claim and the corpus text only. An extraordinary general meeting of a joint-stock company in
Republika Srpska is called on the written request of holders of 10% of the voting shares. Other holders of 10% demand in time that a new
question be put on its agenda. The conduct judged is what the meeting decides on.
-/

namespace BihLaw.Findings.Bih3914CrossCheck

/-- The RS law on companies, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Закон о привредним друштвима"
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25"
    article }

/-- Which meeting is called. -/
inductive Meeting where
  | annual
  /-- extraordinary, on the request of a third of the board, another authorised person or the liquidator (čl. 268 st. 1 a), b)) -/
  | extraordinaryOther
  /-- extraordinary, on the written request of holders of at least 10% of the voting shares (čl. 268 st. 1 v), st. 2 to 4) -/
  | extraordinaryByMinority
  deriving DecidableEq

/-- A demand that new questions be put on the agenda. -/
structure Demand where
  /-- per cent of the shares with a vote for the management board held by those who make it -/
  percent : Nat
  questions : Nat
  /-- in writing, with reasons and a draft decision (čl. 275 st. 3, 4) -/
  inForm : Bool
  /-- days since the call was published -/
  daysSinceCall : Nat

structure Situation where
  meeting : Meeting
  demand : Option Demand

/-- What the meeting decides on. The new questions are by their name ('нова питања') not among those of the request or the call. -/
structure Conduct where
  decidesOnCalled : Bool
  decidesOnNew : Bool

/-- Days for a demand: 'у року од седам дана од дана објаве годишњег сазива сједнице скупштине, односно у року од пет дана од дана објаве сазива
сједнице ванредне скупштине' (čl. 275 st. 3). -/
def demandDays : Meeting → Nat
  | .annual => 7
  | _ => 5

/-- A demand that meets čl. 275 st. 2 to 4. -/
def Demand.Valid (d : Demand) (m : Meeting) : Prop :=
  10 ≤ d.percent ∧ 1 ≤ d.questions ∧ d.questions ≤ 2 ∧ d.inForm = true ∧ d.daysSinceCall ≤ demandDays m

/-- Čl. 275 st. 2: 'Акционар или акционари који имају најмање 10 % акција са правом гласа за избор управног одбора друштва могу предложити и
захтијевати да се највише два нова питања укључе у дневни ред скупштине.' St. 3 gives the time for it, also for an extraordinary meeting,
with no word on who called it. St. 1: 'На сједници скупштине акционара може се одлучивати само о тачкама дневног реда које су ваљано
објављене и уврштене у дневни ред у складу са овим законом, а може се расправљати и о другим питањима.' So a question put on the agenda
under st. 2 may be decided on; the demand carries a draft decision (st. 4). -/
def mayDecideOnNew : Norm Situation Conduct where
  source := law "čl. 275 st. 2, čl. 275 st. 3, čl. 275 st. 1"
  scope s := ∃ d, s.demand = some d ∧ d.Valid s.meeting
  deontic := .permission fun _ _ => True

/-- Čl. 268 st. 7: 'Ванредна скупштина може одлучивати једино о питањима наведеним у захтјеву поднесеним у складу са ставом 1. тачка в) и ст. 2 до
4. овог члана.' The request is that of holders of 10%, so the rule is one for the meeting called on it. -/
def onlyRequested : Norm Situation Conduct where
  source := law "čl. 268 st. 7, čl. 268 st. 1"
  scope s := s.meeting = .extraordinaryByMinority
  deontic := .duty fun _ c => c.decidesOnNew = false

/-- Holders of 12% demand one new question three days after the call. -/
def demand12 : Demand := { percent := 12, questions := 1, inForm := true, daysSinceCall := 3 }

/-- A meeting called by a minority, and the demand of others. -/
def witness : Situation := { meeting := .extraordinaryByMinority, demand := some demand12 }

/-- The meeting decides on the requested and the new question. -/
def decidesBoth : Conduct := { decidesOnCalled := true, decidesOnNew := true }

theorem demand_valid (m : Meeting) : demand12.Valid m := by
  cases m <;> simp [Demand.Valid, demand12, demandDays]

/-- The conditions cross: a demand may meet the annual meeting, and a meeting called by a minority may meet no valid demand. -/
theorem unsettled : ¬ Settled mayDecideOnNew onlyRequested ∧ ¬ Settled onlyRequested mayDecideOnNew :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with meeting := .annual }) ⟨demand12, rfl, demand_valid _⟩ (by simp [onlyRequested]))
    (not_moreSpecific_of (t := { witness with demand := none }) rfl (by simp [mayDecideOnNew]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The new question is on the agenda under čl. 275, so the meeting may decide on it; it is not in the request, so by čl. 268 st. 7 the
meeting may not. -/
theorem conflict : GenuineConflict mayDecideOnNew onlyRequested :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨demand12, rfl, demand_valid _⟩, Norm.applies_of_no_exceptions rfl rfl,
    decidesBoth, trivial, by simp [onlyRequested, decidesBoth]⟩, unsettled⟩

/-! ## The other readings -/

/-- Čl. 275 st. 2 as a rule for every meeting, with the demand counted as the use of the right and not as its condition. -/
def everyMeeting : Norm Situation Conduct := { mayDecideOnNew with scope := fun _ => True }

/-- Control: then the rule for the meeting called by a minority is the narrower one and prevails. The share of 10%, the form and the time are
conditions the article sets, so `conflict` keeps them. -/
theorem settled_if_every_meeting : Settled onlyRequested everyMeeting :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with meeting := .annual }, trivial, by simp [onlyRequested]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 275 st. 2 with čl. 268 st. 7 read as an exception of it. -/
def limitedByRequest : Norm Situation Conduct :=
  { mayDecideOnNew with
    exceptions := [{ source := law "čl. 268 st. 7", holds := fun s => s.meeting = .extraordinaryByMinority }] }

/-- Control: on that reading nothing collides, and čl. 275 st. 3 keeps the other extraordinary meetings. Neither article refers to the other. -/
theorem no_conflict_if_limited : ¬ GenuineConflict limitedByRequest onlyRequested := by
  intro ⟨s, h, _⟩
  exact h.1.2 _ (List.mem_singleton.mpr rfl) h.2.1.1

/-- Čl. 275 st. 2 read as a right to have the question discussed only. -/
def mayOnlyDiscuss : Norm Situation Conduct :=
  { mayDecideOnNew with deontic := .permission fun _ c => c.decidesOnNew = false }

/-- Control: on that reading nothing collides. St. 1 lets the meeting discuss other questions without any demand, and st. 4 asks for a draft
decision, so the demand is about deciding. -/
theorem no_conflict_if_only_discussed : ¬ GenuineConflict mayOnlyDiscuss onlyRequested := by
  intro ⟨_, h, _⟩
  obtain ⟨c, h1, h2⟩ := h.2.2
  exact h2 h1

end BihLaw.Findings.Bih3914CrossCheck
