import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2824: a pregnant worker dismissed during probation in Republika Srpska (Zakon o radu čl. 37 st. 7) vs the revised European Social Charter čl. 8 st. 2

Decided in MH-1996: **rejected** (`not_genuine`).

* RS Zakon o radu čl. 37 st. 7: 'Poslodavac, kao i radnik, imaju pravo da otkažu ugovor o probnom radu i prije isteka roka na koji je ugovor
  zaključen, uz otkazni rok od sedam dana.' St. 8: the employer gives written reasons.
* Čl. 105: no dismissal because of the pregnancy or because she uses the leave. Čl. 183 st. 2: in pregnancy and leave no dismissal 'u smislu
  člana 179. stav 1. t. 1), 3) i 4)'.

**Why nothing collides.** Charter čl. 8 begins 'Zemlje potpisnice preuzimaju obavezu da:'; st. 2 goes on 'smatra nezakonitim da poslodavac da
ženi otkaz …'. The one bound is the contracting state, and what it owes is how its law treats the notice (čl. I st. 1: implemented by 'zakona i
propisa', agreements or other suitable means). The Dodatak, part of the Charter by čl. N, says of Dio III: 'Podrazumijeva se da Povelja sadrži
pravne obaveze međunarodnog karaktera, čija je primjena podložna isključivo nadzoru predviđenom u njenom Dijelu IV.' So st. 2 is no ban
addressed to an employer, and the two norms judge the conduct of different persons (`not_genuine`). That the law may fall short of what BiH
undertook is a matter for that supervision, not a collision of two norms. Rule: docs/method/conflicts.md, "A treaty that binds only the state".

**The reading not taken.** `directBan` reads čl. 8 st. 2 as if it forbade the notice to the employer itself.
Then the conflict would be genuine (`conflict_if_direct`), if a poor probation is no further exception: the norms stand in different legal
orders and neither gives way. This rejection therefore rests on the addressee alone, unlike BIH-2791 and BIH-2792.

Modelling choices.
* A notice under čl. 37 st. 7 is taken, in the finding's favour, as none under čl. 179 st. 1 t. 1. If it were one, čl. 183 st. 2 would forbid
  it and nothing would be left to collide.
* The law of 2016 appeared on 12 January 2016 and came into force on the eighth day (čl. 273): 20 January 2016.
-/

namespace BihLaw.Findings.Bih2824

/-- Whose conduct is judged. -/
inductive Actor where
  /-- 'poslodavac' -/
  | employer
  /-- 'Zemlje potpisnice' -/
  | contractingState
  deriving Repr, DecidableEq

/-- What either of them may do about one notice. -/
inductive Act where
  | givesNotice
  | givesNoNotice
  | lawTreatsNoticeAsUnlawful
  | lawTreatsNoticeAsLawful
  deriving Repr, DecidableEq

/-- One notice to a woman who works on probation in Republika Srpska. -/
structure Case where
  actor : Actor
  /-- A contract on probation whose term has not run out (čl. 37 st. 7). -/
  probationRunning : Bool
  /-- Written reasons are given (čl. 37 st. 8). -/
  reasonsGiven : Bool
  /-- Given between the day she told the employer of the pregnancy and the end of the maternity leave. -/
  givenInPeriod : Bool
  /-- The seven days run out in that time. -/
  expiresInPeriod : Bool
  /-- Given because of the pregnancy or the use of the leave (čl. 105). -/
  becauseOfPregnancy : Bool
  /-- A dismissal under čl. 179 st. 1 t. 1, 3 or 4 in pregnancy or leave (čl. 183 st. 2). -/
  barredGround : Bool
  deriving Repr


def charterSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Evropska socijalna povelja (revidirana)",
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 8/08", article }

/-- The time of čl. 8 st. 2: the notice is given 'tokom vremena od kada obavijesti poslodavca da je trudna, do kraja porodiljskog odsustva',
or 'otkazni rok ističe tokom tog razdoblja'. -/
def Protected (s : Case) : Prop := s.givenInPeriod = true ∨ s.expiresInPeriod = true

/-- Dodatak to čl. 8 st. 2: 'Mogu se predvidjeti izuzeci, na primjer, u slijedećim slučajevima: …'. The list is open. -/
def furtherException : OpenTerm Case :=
  { term := "Mogu se predvidjeti izuzeci, na primjer, u slijedećim slučajevima",
    source := charterSrc "Dodatak",
    decidedBy := "the bodies of the supervision under Dio IV of the Charter",
    why := "the three cases named are examples; the Charter gives no test for others" }

/-- Čl. 8 st. 2 as written (quoted above). Conditions encoded: the contracting state, a notice in the protected time. Exception: the Dodatak.
Compliant: its law treats the notice as unlawful. In force for BiH since 1 December 2008. -/
def charterDuty : Norm Case Act :=
  { source := charterSrc "čl. 8 st. 2"
    enacted := 20081201
    scope := fun s => s.actor = .contractingState ∧ Protected s
    exceptions := [{ source := charterSrc "Dodatak", holds := furtherException.Holds }]
    deontic := .duty fun _ c => c = .lawTreatsNoticeAsUnlawful }

/-- The reading not taken: the same words as a ban on the employer. -/
def directBan : Norm Case Act :=
  { charterDuty with
    scope := fun s => s.actor = .employer ∧ Protected s
    deontic := .duty fun _ c => c ≠ .givesNotice }

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

/-- Čl. 37 st. 7 with st. 8 (quoted above). Conditions encoded: the employer, a running probation, written reasons. Exceptions: čl. 105 and
183 st. 2. Allowed: the notice of seven days. -/
def probationNotice : Norm Case Act :=
  { source := lawSrc "čl. 37 st. 7"
    enacted := 20160120
    scope := fun s => s.actor = .employer ∧ s.probationRunning = true ∧ s.reasonsGiven = true
    exceptions := [{ source := lawSrc "čl. 105", holds := fun s => s.becauseOfPregnancy = true },
      { source := lawSrc "čl. 183 st. 2", holds := fun s => s.barredGround = true }]
    deontic := .permission fun _ c => c = .givesNotice }

/-- In the second month of probation a worker tells her employer that she is pregnant; the employer ends the contract for poor work, with reasons. -/
def witness : Case :=
  { actor := .employer, probationRunning := true, reasonsGiven := true, givenInPeriod := true, expiresInPeriod := true,
    becauseOfPregnancy := false, barredGround := false }

/-- The permission speaks to the employer, čl. 8 st. 2 to the contracting state: no situation falls under both. The finding is rejected on
this theorem. -/
theorem not_genuine : ¬ GenuineConflict probationNotice charterDuty := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  have h : Actor.employer = Actor.contractingState := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

/-- On the direct reading the literal collision is there, if the ground is no further exception. -/
theorem collision_if_direct (h : ¬ furtherException.Holds witness) : Collide probationNotice directBan witness := by
  refine ⟨⟨by simp [probationNotice, witness], ?_⟩, ⟨by simp [directBan, Protected, witness], ?_⟩, .givesNotice, rfl, fun h => h rfl⟩
  · simp [probationNotice, witness]
  · intro e he
    simp only [directBan, charterDuty, List.mem_singleton] at he
    subst he
    exact h

/-- On the direct reading, and if a poor probation is no further exception, the conflict would be genuine: two legal orders, no clause that
gives way. -/
theorem conflict_if_direct (h : ¬ furtherException.Holds witness) : GenuineConflict probationNotice directBan :=
  ⟨witness, collision_if_direct h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2824
