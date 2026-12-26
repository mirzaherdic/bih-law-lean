import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2792: a pregnant employee whose post was abolished (state labour law čl. 88 st. 4) vs the revised European Social Charter čl. 8 st. 2

Decided in MH-1996: **rejected** (`not_genuine`).

* Zakon o radu u institucijama BiH čl. 87 st. 1: an employee may be put at disposal when the employer is abolished or its rulebook abolishes the
  post. Čl. 88 st. 1: for two, four or six months. St. 4: 'Ako zaposlenik na raspolaganju ne bude preuzet … ili ako ne bude postavljen na
  upražnjeno radno mjesto kod drugog poslodavca … prestaje mu radni odnos, uz otkazni rok od 15 dana.'
* Čl. 34: no dismissal because of the pregnancy ('zbog toga stanja').

**Why nothing collides.** Charter čl. 8 begins 'Zemlje potpisnice preuzimaju obavezu da:'; st. 2 goes on 'smatra nezakonitim da poslodavac da
ženi otkaz …'. The one bound is the contracting state, and what it owes is how its law treats the notice (čl. I st. 1: implemented by 'zakona i
propisa', agreements or other suitable means). The Dodatak, part of the Charter by čl. N, says of Dio III: 'Podrazumijeva se da Povelja sadrži
pravne obaveze međunarodnog karaktera, čija je primjena podložna isključivo nadzoru predviđenom u njenom Dijelu IV.' So st. 2 is no ban
addressed to an employer, and the two norms judge the conduct of different persons (`not_genuine`). That the law may fall short of what BiH
undertook is a matter for that supervision, not a collision of two norms. Rule: docs/method/conflicts.md, "A treaty that binds only the state".

**The reading not taken.** `directBan` reads čl. 8 st. 2 as if it forbade the notice to the employer itself.
Even so the pair would be settled, for the Charter: neither norm is the narrower, both stand as laws of the state, and the Charter is later
than čl. 88 (`settled_if_direct`). 60/10, 32/13, 93/17, 59/22 and 88/23 do not change čl. 88; 7/05 and 48/05, not read on this point, are earlier than
the Charter as well.

Modelling choices.
* St. 4 is read in the finding's favour as a notice by the employer. If the employment ends by force of the law, čl. 8 st. 2 has no notice to
  speak of and nothing collides either.
* The law of 2004 appeared on 7 June 2004 and came into force on the eighth day (čl. 105): 15 June 2004.
* The abolition of the whole institution is left out: the Dodatak names it (b).
-/

namespace BihLaw.Findings.Bih2792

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

/-- The end of one employment with an institution of BiH, by a notice. -/
structure Case where
  actor : Actor
  /-- The rulebook abolished her post; the institution goes on (čl. 87 st. 1). -/
  postAbolished : Bool
  /-- The time at disposal has run out (čl. 88 st. 1). -/
  disposalOver : Bool
  /-- Another employer took her over or gave her a vacant post (čl. 88 st. 4). -/
  placedElsewhere : Bool
  /-- Given between the day she told the employer of the pregnancy and the end of the maternity leave. -/
  givenInPeriod : Bool
  /-- The 15 days run out in that time. -/
  expiresInPeriod : Bool
  /-- Given because of the pregnancy (čl. 34). -/
  becauseOfPregnancy : Bool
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
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- Čl. 88 st. 4 with st. 1 and čl. 87 st. 1 (quoted above). Conditions encoded: the employer, the post abolished, the time at disposal over, no
other post. Exception: čl. 34. Allowed: the notice of 15 days. -/
def endAfterDisposal : Norm Case Act :=
  { source := lawSrc "čl. 88 st. 4"
    enacted := 20040615
    scope := fun s => s.actor = .employer ∧ s.postAbolished = true ∧ s.disposalOver = true ∧ s.placedElsewhere = false
    exceptions := [{ source := lawSrc "čl. 34", holds := fun s => s.becauseOfPregnancy = true }]
    deontic := .permission fun _ c => c = .givesNotice }

/-- An employee with ten years of work told her employer that she is pregnant; her post was abolished, the two months passed and no other
post was found. -/
def witness : Case :=
  { actor := .employer, postAbolished := true, disposalOver := true, placedElsewhere := false, givenInPeriod := true,
    expiresInPeriod := true, becauseOfPregnancy := false }

/-- The same facts for an employee outside the protected time. -/
def unprotected : Case := { witness with givenInPeriod := false, expiresInPeriod := false }

/-- The permission speaks to the employer, čl. 8 st. 2 to the contracting state: no situation falls under both. The finding is rejected on
this theorem. -/
theorem not_genuine : ¬ GenuineConflict endAfterDisposal charterDuty := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  have h : Actor.employer = Actor.contractingState := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

/-- Čl. 8 st. 2 also covers notices the permission does not, and the permission also covers workers čl. 8 st. 2 does not. -/
theorem neither_more_specific : ¬ MoreSpecific endAfterDisposal directBan ∧ ¬ MoreSpecific directBan endAfterDisposal := by
  constructor
  · exact not_moreSpecific_of (t := unprotected) (by simp [endAfterDisposal, unprotected, witness])
      (by simp [directBan, Protected, unprotected, witness])
  · exact not_moreSpecific_of (t := { witness with postAbolished := false }) (by simp [directBan, Protected, witness])
      (by simp [endAfterDisposal, witness])

/-- On the direct reading the later Charter prevails over čl. 88 of 2004: the finding would be rejected too. -/
theorem settled_if_direct : Settled directBan endAfterDisposal := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact neither_more_specific.1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact Rank.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- On the direct reading the literal collision is there, if the ground is no further exception. -/
theorem collision_if_direct (h : ¬ furtherException.Holds witness) : Collide endAfterDisposal directBan witness := by
  refine ⟨⟨by simp [endAfterDisposal, witness], ?_⟩, ⟨by simp [directBan, Protected, witness], ?_⟩, .givesNotice, rfl, fun h => h rfl⟩
  · simp [endAfterDisposal, witness]
  · intro e he
    simp only [directBan, charterDuty, List.mem_singleton] at he
    subst he
    exact h

end BihLaw.Findings.Bih2792
