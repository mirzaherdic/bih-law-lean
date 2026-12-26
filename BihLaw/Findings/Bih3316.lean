import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3316: a pregnant civil servant with an unsatisfactory probation or two negative ratings (state civil service law čl. 29, 30, 50) vs the revised European Social Charter čl. 8 st. 2

Decided in MH-2364: **rejected** (`not_genuine`).

* Zakon o državnoj službi u institucijama BiH čl. 29 st. 3 b: after an unsatisfactory probation 'institucija razrješava dužnosti državnog
  službenika, kojem prestaje radni odnos bez prava na otpremninu'; čl. 50 st. 1 i.
* Čl. 30 st. 10: 'Ako su dvije uzastopne ocjene rada negativne, Agencija … razrješava dužnosti državnog službenika'; čl. 50 st. 1 j.
* Čl. 45: the labour law of the institutions applies 'osim ako ovim zakonom nije drugačije utvrđeno'; its čl. 34 forbids only a dismissal
  because of the pregnancy ('zbog toga stanja').

**Why nothing collides.** Charter čl. 8 begins 'Zemlje potpisnice preuzimaju obavezu da:'; st. 2 goes on 'smatra nezakonitim da poslodavac da
ženi otkaz …'. The one bound is the contracting state, and what it owes is how its law treats the notice. The Dodatak, part of the Charter by
čl. N, says of Dio III: 'Podrazumijeva se da Povelja sadrži pravne obaveze međunarodnog karaktera, čija je primjena podložna isključivo nadzoru
predviđenom u njenom Dijelu IV.' So st. 2 is no ban addressed to an employer, also not to an institution of BiH, and the norms judge the conduct of
different persons (`not_genuine`). That the law may fall short of what BiH undertook is a matter for that supervision, not a collision of two
norms. Rule: docs/method/conflicts.md, "A treaty that binds only the state" (MH-1996, BIH-2791, BIH-2792).

**The reading not taken.** `directBan` reads čl. 8 st. 2 as if it forbade the notice to the employer itself. Even so each
pair would be settled, but not the same way: the scopes cross and all are laws of the state, so the later provision prevails. That is the law for
probation, since 43/09 čl. 13 wrote čl. 29 st. 3 b anew after the Charter (`probation_settled_if_direct`), and the Charter for the ratings, whose
words are those of 19/02 (`ratings_settled_if_direct`). The probation pair would be genuine only if the treaty also stood above the law
(`probation_conflict_if_direct_and_above_law`); no provision read says so for state laws (Bih2791).

Modelling choices.
* Where the law orders the dismissal and does not only allow it, the permission is the weaker claim and enough for the literal collision.
* 43/09 appeared on 2 June 2009 and came into force on the eighth day (its čl. 36): 10 June 2009. 19/02 appeared on 25 July 2002, in force
  on the eighth day (čl. 70): 2 August 2002. 18/24 only renumbered čl. 30 st. 9 as st. 10; čl. 50 st. 1 i and j are as in 19/02.
* The body that relieves her (the institution, the Agency, or for managers the institution) is `employer`.
-/

namespace BihLaw.Findings.Bih3316

/-- Whose conduct is judged. -/
inductive Actor where
  /-- 'poslodavac': the institution or body that ends the employment -/
  | employer
  /-- 'Zemlje potpisnice' -/
  | contractingState
  deriving Repr, DecidableEq

/-- What each of them may do about one ending of employment. -/
inductive Act where
  /-- Dismisses her, or relieves her of duty so that the employment ends; read in the finding's favour as an 'otkaz'. -/
  | givesNotice
  | givesNoNotice
  | lawTreatsNoticeAsUnlawful
  | lawTreatsNoticeAsLawful
  deriving Repr, DecidableEq

/-- The grounds the finding names. -/
inductive Ground where
  /-- The work on probation was rated unsatisfactory. -/
  | probation
  /-- Two negative ratings in a row. -/
  | ratings
  | other
  deriving Repr, DecidableEq

/-- The end of one woman's employment. -/
structure Case where
  actor : Actor
  ground : Ground
  /-- Given between the day she told the employer of the pregnancy and the end of the maternity leave. -/
  givenInPeriod : Bool
  /-- A notice period runs out in that time. -/
  expiresInPeriod : Bool
  /-- Because of the pregnancy (labour law čl. 34). -/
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

/-- The labour law of the institutions, čl. 34: 'Poslodavac ne može odbiti zaposliti ženu zbog njene trudnoće ili joj zbog toga stanja otkazati
ugovor o radu …'. It applies through the special law's own clause (quoted above) and reaches only a dismissal because of the pregnancy. -/
def labourLawBan : Exception Case :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 34" }
    holds := fun s => s.becauseOfPregnancy = true }

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article }

/-- Čl. 29 st. 3 b with čl. 50 st. 1 i (quoted above). Conditions encoded: the institution, an unsatisfactory probation. Exception: čl. 34.
Allowed: relieving her of duty, which ends the employment. -/
def probation : Norm Case Act :=
  { source := lawSrc "čl. 29 st. 3"
    enacted := 20090610
    scope := fun s => s.actor = .employer ∧ s.ground = .probation
    exceptions := [labourLawBan]
    deontic := .permission fun _ c => c = .givesNotice }

/-- Čl. 30 st. 10 with čl. 50 st. 1 j (quoted above). Conditions encoded: the body that relieves her, two negative ratings in a row.
Exception: čl. 34. Allowed: relieving her of duty, which ends the employment. -/
def ratings : Norm Case Act :=
  { source := lawSrc "čl. 30 st. 10"
    enacted := 20020802
    scope := fun s => s.actor = .employer ∧ s.ground = .ratings
    exceptions := [labourLawBan]
    deontic := .permission fun _ c => c = .givesNotice }

theorem probation_not_genuine : ¬ GenuineConflict probation charterDuty := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  have h : Actor.employer = Actor.contractingState := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

theorem ratings_not_genuine : ¬ GenuineConflict ratings charterDuty := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  have h : Actor.employer = Actor.contractingState := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

/-- No situation falls under one of the law's norms and under čl. 8 st. 2. The finding is rejected on this theorem. -/
theorem not_genuine : ¬ GenuineConflict probation charterDuty ∧ ¬ GenuineConflict ratings charterDuty :=
  ⟨probation_not_genuine, ratings_not_genuine⟩

/-- A civil servant told the institution that she is pregnant; her twelve months of probation are rated unsatisfactory. -/
def probationCase : Case :=
  { actor := .employer, ground := .probation, givenInPeriod := true, expiresInPeriod := true, becauseOfPregnancy := false }

/-- A civil servant told the institution that she is pregnant; her second rating in a row is negative. -/
def ratingsCase : Case :=
  { actor := .employer, ground := .ratings, givenInPeriod := true, expiresInPeriod := true, becauseOfPregnancy := false }

/-- Čl. 8 st. 2 also covers notices this norm does not, and the norm also covers women čl. 8 st. 2 does not. -/
theorem probation_crosses : ¬ MoreSpecific probation directBan ∧ ¬ MoreSpecific directBan probation := by
  constructor
  · exact not_moreSpecific_of (t := { probationCase with givenInPeriod := false, expiresInPeriod := false })
      (by simp [probation, probationCase]) (by simp [directBan, Protected, probationCase])
  · exact not_moreSpecific_of (t := { probationCase with ground := .other }) (by simp [directBan, Protected, probationCase])
      (by simp [probation, probationCase])

/-- On the direct reading the literal collision is there, if the ground is no further exception. -/
theorem probation_collision_if_direct (h : ¬ furtherException.Holds probationCase) : Collide probation directBan probationCase := by
  refine ⟨⟨by simp [probation, probationCase], ?_⟩, ⟨by simp [directBan, Protected, probationCase], ?_⟩, .givesNotice, rfl, fun h => h rfl⟩
  · simp [probation, labourLawBan, probationCase]
  · intro e he
    simp only [directBan, charterDuty, List.mem_singleton] at he
    subst he
    exact h

/-- Čl. 8 st. 2 also covers notices this norm does not, and the norm also covers women čl. 8 st. 2 does not. -/
theorem ratings_crosses : ¬ MoreSpecific ratings directBan ∧ ¬ MoreSpecific directBan ratings := by
  constructor
  · exact not_moreSpecific_of (t := { ratingsCase with givenInPeriod := false, expiresInPeriod := false })
      (by simp [ratings, ratingsCase]) (by simp [directBan, Protected, ratingsCase])
  · exact not_moreSpecific_of (t := { ratingsCase with ground := .other }) (by simp [directBan, Protected, ratingsCase])
      (by simp [ratings, ratingsCase])

/-- On the direct reading the literal collision is there, if the ground is no further exception. -/
theorem ratings_collision_if_direct (h : ¬ furtherException.Holds ratingsCase) : Collide ratings directBan ratingsCase := by
  refine ⟨⟨by simp [ratings, ratingsCase], ?_⟩, ⟨by simp [directBan, Protected, ratingsCase], ?_⟩, .givesNotice, rfl, fun h => h rfl⟩
  · simp [ratings, labourLawBan, ratingsCase]
  · intro e he
    simp only [directBan, charterDuty, List.mem_singleton] at he
    subst he
    exact h

/-- On the direct reading the later law, čl. 29 st. 3 b as 43/09 wrote it, prevails. -/
theorem probation_settled_if_direct : Settled probation directBan := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact probation_crosses.2 hp.2.2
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

/-- On the direct reading the later Charter prevails over the words of 2002. -/
theorem ratings_settled_if_direct : Settled directBan ratings := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact ratings_crosses.1 hp.2.2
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

/-- The direct reading, with the treaty also placed above the law. No provision read says this. -/
def supremeBan : Norm Case Act :=
  { directBan with outranks := fun src => src.act = "Zakon o državnoj službi u institucijama Bosne i Hercegovine" }

/-- Only on both assumptions together, and if a poor probation is no further exception, would the probation pair be genuine. -/
theorem probation_conflict_if_direct_and_above_law (h : ¬ furtherException.Holds probationCase) : GenuineConflict probation supremeBan := by
  refine ⟨probationCase, probation_collision_if_direct h, fun hs => hs.2 .superior ⟨Or.inr (Or.inr rfl), fun h => h⟩, ?_⟩
  intro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis => exact probation_crosses.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => cases hr
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih3316
