import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2791: a pregnant employee dismissed for an unsatisfactory probation, two negative ratings or a failed exam (state labour law čl. 71 st. 1 f) vs the revised European Social Charter čl. 8 st. 2

Decided in MH-1996: **rejected** (`not_genuine`).

* Zakon o radu u institucijama BiH čl. 71 st. 1 f: employment ends 'otkazom ugovora o radu od poslodavca, ako za to postoje opravdani razlozi …',
  among them no satisfactory results on probation, two negative ratings and a professional exam not passed in time. St. 2: the employer first
  warns her in writing and leaves at least five working days for an answer. Čl. 34: no dismissal because of the pregnancy ('zbog toga stanja').

**Why nothing collides.** Charter čl. 8 begins 'Zemlje potpisnice preuzimaju obavezu da:'; st. 2 goes on 'smatra nezakonitim da poslodavac da
ženi otkaz …'. The one bound is the contracting state, and what it owes is how its law treats the notice (čl. I st. 1: implemented by 'zakona i
propisa', agreements or other suitable means). The Dodatak, part of the Charter by čl. N, says of Dio III: 'Podrazumijeva se da Povelja sadrži
pravne obaveze međunarodnog karaktera, čija je primjena podložna isključivo nadzoru predviđenom u njenom Dijelu IV.' So st. 2 is no ban
addressed to an employer, and the two norms judge the conduct of different persons (`not_genuine`). That the law may fall short of what BiH
undertook is a matter for that supervision, not a collision of two norms. Rule: docs/method/conflicts.md, "A treaty that binds only the state".

**The reading not taken.** `directBan` reads čl. 8 st. 2 as if it forbade the notice to the employer itself.
Even so the pair would be settled: neither norm is the narrower, both stand as laws of the state, and čl. 71 was written anew by 60/10 čl. 24,
after the Charter came into force for BiH (`settled_if_direct`). It would be genuine only if the treaty also stood above the law
(`conflict_if_direct_and_above_law`); no provision read says so for state laws (BiH Constitution čl. II st. 2 gives priority to the European Convention and its
protocols only, and Aneks I does not list the Charter; FBiH Constitution čl. VII.3 ranks treaties above the legislation of the Federation, not of
the state).

Modelling choices.
* 60/10 appeared on 26 July 2010 and came into force on the eighth day (its čl. 43): 3 August 2010.
* The misconduct grounds of f and her refusal of an offer are `other`: the finding does not claim them.
-/

namespace BihLaw.Findings.Bih2791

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

/-- The grounds of čl. 71 st. 1 f the finding names. -/
inductive Ground where
  /-- 'ne pokaže odgovarajuće rezultate na probnom radu'; 'ne zadovolji na probnom radu' -/
  | probation
  /-- 'dobije dvije negativne ocjene o radu' -/
  | twoNegativeRatings
  /-- 'ne položi stručni, odnosno stručni upravni ispit, u utvrđenom roku' -/
  | examNotPassed
  | other
  deriving Repr, DecidableEq

/-- One notice to a woman employed by an institution of BiH. -/
structure Case where
  actor : Actor
  ground : Ground
  /-- Given between the day she told the employer of the pregnancy and the end of the maternity leave. -/
  givenInPeriod : Bool
  /-- The notice period runs out in that time. -/
  expiresInPeriod : Bool
  /-- Given because of the pregnancy (čl. 34). -/
  becauseOfPregnancy : Bool
  /-- Warned in writing, with at least five working days to answer (čl. 71 st. 2). -/
  warned : Bool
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

/-- Čl. 71 st. 1 f with st. 2 (quoted above). Conditions encoded: the employer, one of the three grounds, the warning. Exception: čl. 34.
Allowed: the notice. -/
def dismissal : Norm Case Act :=
  { source := lawSrc "čl. 71 st. 1"
    enacted := 20100803
    scope := fun s => s.actor = .employer ∧ s.ground ≠ .other ∧ s.warned = true
    exceptions := [{ source := lawSrc "čl. 34", holds := fun s => s.becauseOfPregnancy = true }]
    deontic := .permission fun _ c => c = .givesNotice }

/-- An employee who told her employer that she is pregnant gets two negative ratings; she is warned, answers, and is given notice. -/
def witness : Case :=
  { actor := .employer, ground := .twoNegativeRatings, givenInPeriod := true, expiresInPeriod := true, becauseOfPregnancy := false,
    warned := true }

/-- The same facts for an employee outside the protected time. -/
def unprotected : Case := { witness with givenInPeriod := false, expiresInPeriod := false }

/-- The permission speaks to the employer, čl. 8 st. 2 to the contracting state: no situation falls under both. The finding is rejected on
this theorem. -/
theorem not_genuine : ¬ GenuineConflict dismissal charterDuty := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  have h : Actor.employer = Actor.contractingState := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

/-- Čl. 8 st. 2 also covers notices the permission does not, and the permission also covers workers čl. 8 st. 2 does not. -/
theorem neither_more_specific : ¬ MoreSpecific dismissal directBan ∧ ¬ MoreSpecific directBan dismissal := by
  constructor
  · exact not_moreSpecific_of (t := unprotected) (by simp [dismissal, unprotected, witness])
      (by simp [directBan, Protected, unprotected, witness])
  · exact not_moreSpecific_of (t := { witness with ground := .other }) (by simp [directBan, Protected, witness])
      (by simp [dismissal, witness])

/-- On the direct reading the later law, čl. 71 as 60/10 wrote it, prevails: the finding would be rejected too. -/
theorem settled_if_direct : Settled dismissal directBan := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact neither_more_specific.2 hp.2.2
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
theorem collision_if_direct (h : ¬ furtherException.Holds witness) : Collide dismissal directBan witness := by
  refine ⟨⟨by simp [dismissal, witness], ?_⟩, ⟨by simp [directBan, Protected, witness], ?_⟩, .givesNotice, rfl, fun h => h rfl⟩
  · simp [dismissal, witness]
  · intro e he
    simp only [directBan, charterDuty, List.mem_singleton] at he
    subst he
    exact h

/-- The direct reading, with the treaty also placed above the laws. No provision read says this. -/
def supremeBan : Norm Case Act :=
  { directBan with outranks := fun src => src.act = "Zakon o radu u institucijama Bosne i Hercegovine" }

/-- Only on both assumptions together, and if poor ratings are no further exception, would the conflict be genuine. -/
theorem conflict_if_direct_and_above_law (h : ¬ furtherException.Holds witness) : GenuineConflict dismissal supremeBan := by
  refine ⟨witness, collision_if_direct h, fun hs => hs.2 .superior ⟨Or.inr (Or.inr rfl), fun h => h⟩, ?_⟩
  intro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis => exact neither_more_specific.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => cases hr
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih2791
