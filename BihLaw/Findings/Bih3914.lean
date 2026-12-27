import BihLaw.Defeasible

/-!
# BIH-3914: extraordinary general meeting called by holders of 10 %: it may decide only on the questions in their request (RS Закон о привредним друштвима čl. 268 st. 7) vs other holders of 10 % may demand up to two new questions on its agenda (čl. 275 st. 2, 3)

Formalized in MH-2601.

**The meeting called on request**, čl. 268:
* st. 1 tač. v: a meeting is called 'по писаном захтјеву акционара са најмање 10 % акција са правом гласа о питању предложеном за ванредну скупштину'; tač. a and b: on the request of a third of the board, or of the liquidator.
* st. 7: 'Ванредна скупштина може одлучивати једино о питањима наведеним у захтјеву поднесеним у складу са ставом 1. тачка в) и ст. 2 до 4. овог члана.'

**New questions**, čl. 275:
* st. 1: 'На сједници скупштине акционара може се одлучивати само о тачкама дневног реда које су ваљано објављене и уврштене у дневни ред у складу са овим законом, а може се расправљати и о другим питањима.'
* st. 2: 'Акционар или акционари који имају најмање 10 % акција са правом гласа за избор управног одбора друштва могу предложити и захтијевати да се највише два нова питања укључе у дневни ред скупштине.'
* st. 3: the proposal is made in writing 'у року од седам дана од дана објаве годишњег сазива сједнице скупштине, односно у року од пет дана од дана објаве сазива сједнице ванредне скупштине'.
* st. 4: it contains the reasons and 'приједлог одлуке'. St. 6: a court can order that the demand be met.

Modelling choices.
* **Čl. 268 st. 7 is read for meetings held on the request of shareholders**: a meeting called under tač. a or b has no such request, and taken literally it could decide nothing.
* **The right of čl. 275 aims at a decision**: st. 4 asks for a proposed decision, and st. 1 allows deciding on what is on the agenda. If the question might only be discussed, nothing collides (`no_collision_if_only_discussed`).
* **'Ванредна скупштина' in čl. 275 st. 3** is not limited to one kind. If only meetings called under čl. 268 st. 1 a and b were meant, čl. 268 st. 7 would govern alone (`no_collision_if_other_meetings_only`). The text has no such limit, and čl. 272
  st. 2 đ (17/23) has the notice of a meeting, without an exception, state the right to propose changes of the agenda and its time limits.
* **Priority.** One act. The conditions cross: čl. 268 st. 7 binds on questions from anyone, but only at one kind of meeting; čl. 275 st. 2 covers every meeting, but only questions of holders of 10 %. No clause orders them.
* **Is st. 7 a limit on the right?** The rule on a ban on using a power of the same act (`docs/method/conflicts.md`) asks for four things. Two are missing: čl. 275 st. 2 needs no ground, and without it st. 7 would still have work to do (it keeps out what the
  board or smaller shareholders add); and no other ban of these articles shows how such bans treat the right.
-/

namespace BihLaw.Findings.Bih3914

inductive Meeting where
  | annual
  /-- extraordinary, on another ground (čl. 268 st. 1 a, b) -/
  | extraordinaryOther
  /-- extraordinary, at the written request of holders of at least 10 % (čl. 268 st. 1 v) -/
  | extraordinaryOnRequest
  deriving DecidableEq, Repr

/-- A question before a general meeting of a joint-stock company. -/
structure Question where
  meeting : Meeting
  /-- the question is stated in the request for which the meeting was called -/
  inRequest : Bool
  /-- shares with voting rights held by those who demand the question, in thousandths; 0: nobody demands it -/
  holdersPermille : Nat
  /-- how many new questions they demand -/
  newQuestions : Nat
  /-- in writing and in the time of čl. 275 st. 3 -/
  inTime : Bool
  /-- with reasons, the proposed decision and the other data of čl. 275 st. 4 -/
  complete : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | decided
  | discussedOnly
  | leftOut
  deriving DecidableEq, Repr

def zpdSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

/-- čl. 268 st. 7 (quoted above). Conditions: an extraordinary meeting held at the request of shareholders. Compliant: a decision only on a question of the request. -/
def onlyRequested : Norm Question Conduct :=
  { source := zpdSource "čl. 268 st. 7"
    scope := fun s => s.meeting = .extraordinaryOnRequest
    deontic := .duty fun s c => c = .decided → s.inRequest = true }

/-- čl. 275 st. 1 to 4 (quoted above). Conditions: demanded by holders of at least 10 %, at most two new questions, in time and form; any meeting. Allows: that the meeting decides on it. -/
def newQuestion : Norm Question Conduct :=
  { source := zpdSource "čl. 275 st. 2, 3"
    scope := fun s => 100 ≤ s.holdersPermille ∧ s.newQuestions ≤ 2 ∧ s.inTime = true ∧ s.complete = true
    deontic := .permission fun _ c => c = .decided }

def witness : Question := ⟨.extraordinaryOnRequest, false, 110, 1, true, true⟩

theorem newQuestion_applies : newQuestion.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl⟩

theorem collide : Collide newQuestion onlyRequested witness :=
  ⟨newQuestion_applies, Norm.applies_of_no_exceptions rfl rfl, .decided, rfl, fun h => Bool.noConfusion (h rfl)⟩

/-- The conditions cross, so neither rule is the special one. -/
theorem unsettled : ¬ Settled newQuestion onlyRequested ∧ ¬ Settled onlyRequested newQuestion :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with meeting := .annual }) newQuestion_applies.1 (fun h => Meeting.noConfusion h))
    (not_moreSpecific_of (t := { witness with inTime := false }) rfl (fun h => Bool.noConfusion h.2.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: shareholder A with 12 % asks for an extraordinary meeting on question X, and the notice is published. Within five days shareholder B with 11 % demands in writing that question Y be added, with reasons and a proposed decision.
Čl. 275 gives B that right, and the meeting may then decide on Y; čl. 268 st. 7 lets it decide on X alone. -/
theorem conflict : GenuineConflict newQuestion onlyRequested :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- čl. 275 st. 3 confined to extraordinary meetings called on another ground. -/
def otherMeetingsOnly : Exception Question :=
  { source := zpdSource "čl. 268 st. 7", holds := fun s => s.meeting = .extraordinaryOnRequest }

theorem no_collision_if_other_meetings_only (s : Question) : ¬ Collide { newQuestion with exceptions := [otherMeetingsOnly] } onlyRequested s :=
  fun h => h.1.2 otherMeetingsOnly (List.Mem.head _) h.2.1.1

/-- čl. 275 st. 2 read as giving only a discussion. -/
def discussionOnly : Norm Question Conduct :=
  { newQuestion with deontic := .permission fun _ c => c = .discussedOnly }

theorem no_collision_if_only_discussed (s : Question) : ¬ Collide discussionOnly onlyRequested s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun h => Conduct.noConfusion (hp.symm.trans h)

/-- A question the request already states. -/
theorem no_collision_if_in_request (s : Question) (h : s.inRequest = true) : ¬ Collide newQuestion onlyRequested s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih3914
