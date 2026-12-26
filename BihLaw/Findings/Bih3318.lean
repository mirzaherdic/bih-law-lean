import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3318: a pregnant police officer rated 'ne zadovoljava' after probation or twice in a row (state police law čl. 63, 82, 119) vs the revised European Social Charter čl. 8 st. 2

Decided in MH-2364: **rejected** (`not_genuine`).

* Zakon o policijskim službenicima BiH čl. 63 st. 3: '"ne zadovoljava" - policijski organ otpušta tog policijskog službenika koji gubi svoj
  status …'; čl. 119 t. 2.
* Čl. 82 st. 1: after a rating 'ne zadovoljava' she is rated again three months later; 'ukoliko nije došlo do zadovoljavajućeg stepena
  poboljšanja u radu, može se poduzeti sljedeće: 1. interni premještaj …; 2. prestanak radnog odnosa'; čl. 119 t. 5.
* Čl. 95: the labour laws apply 'ukoliko nije drugačije određeno ovim zakonom'; čl. 34 of the labour law of the institutions forbids only a
  dismissal because of the pregnancy ('zbog toga stanja'). Čl. 40 of the police law protects sickness and injury only.

**Why nothing collides.** Charter čl. 8 begins 'Zemlje potpisnice preuzimaju obavezu da:'; st. 2 goes on 'smatra nezakonitim da poslodavac da
ženi otkaz …'. The one bound is the contracting state, and what it owes is how its law treats the notice. The Dodatak, part of the Charter by
čl. N, says of Dio III: 'Podrazumijeva se da Povelja sadrži pravne obaveze međunarodnog karaktera, čija je primjena podložna isključivo nadzoru
predviđenom u njenom Dijelu IV.' So st. 2 is no ban addressed to an employer, also not to an institution of BiH, and the norms judge the conduct of
different persons (`not_genuine`). That the law may fall short of what BiH undertook is a matter for that supervision, not a collision of two
norms. Rule: docs/method/conflicts.md, "A treaty that binds only the state" (MH-1996, BIH-2791, BIH-2792).

**The reading not taken.** `directBan` reads čl. 8 st. 2 as if it forbade the notice to the employer itself. Even so both
pairs would be settled, for the Charter: the scopes cross, all are laws of the state, and the Charter is later than the words of čl. 63 (15/08)
and čl. 82 (27/04) (`probation_settled_if_direct`, `ratings_settled_if_direct`). 35/09, after the Charter, only names another appeal board in čl. 63
st. 3 b; if that counted as writing the paragraph anew, the law would prevail (`probation_settled_if_dated_by_35_09`): settled either way.

Modelling choices.
* Where the law orders the dismissal and does not only allow it, the permission is the weaker claim and enough for the literal collision.
* 'Prestanak radnog odnosa' is read in the finding's favour as a notice by the employer. If the employment ends by force of the law, čl. 8 st. 2 has no
  notice to speak of and nothing collides either.
* 15/08 čl. 7 replaced čl. 63; published 25 February 2008, in force on the eighth day (its čl. 13): 4 March 2008. 27/04 appeared on 15 June
  2004, in force on the eighth day (čl. 133): 23 June 2004. 35/09 appeared on 5 May 2009, in force on the eighth day (its čl. 27): 13 May 2009.
* Čl. 63 speaks of a cadet assigned as a police officer in the lowest rank of either level, on probation for 12 months (st. 1): part of `probation`.
-/

namespace BihLaw.Findings.Bih3318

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
  /-- 'zadovoljavajući stepen poboljšanja u radu' within the three months (čl. 82 st. 1). -/
  improved : Bool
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
  { jurisdiction := .state, rank := .law, act := "Zakon o policijskim službenicima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12", article }

/-- Čl. 63 st. 3 b with čl. 119 t. 2 (quoted above). Conditions encoded: the police body, the rating 'ne zadovoljava' after probation.
Exception: čl. 34. Allowed: the dismissal. -/
def probation : Norm Case Act :=
  { source := lawSrc "čl. 63 st. 3"
    enacted := 20080304
    scope := fun s => s.actor = .employer ∧ s.ground = .probation
    exceptions := [labourLawBan]
    deontic := .permission fun _ c => c = .givesNotice }

/-- Čl. 82 st. 1 t. 2 with čl. 119 t. 5 (quoted above). Conditions encoded: the police body, a second negative rating, no sufficient improvement.
Exception: čl. 34. Allowed: ending the employment. -/
def ratings : Norm Case Act :=
  { source := lawSrc "čl. 82 st. 1"
    enacted := 20040623
    scope := fun s => s.actor = .employer ∧ s.ground = .ratings ∧ s.improved = false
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

/-- An officer told the police body that she is pregnant; her probation is rated 'ne zadovoljava'. -/
def probationCase : Case :=
  { actor := .employer, ground := .probation, improved := false, givenInPeriod := true, expiresInPeriod := true, becauseOfPregnancy := false }

/-- An officer told the police body that she is pregnant; three months after a negative rating her work is no better. -/
def ratingsCase : Case :=
  { actor := .employer, ground := .ratings, improved := false, givenInPeriod := true, expiresInPeriod := true, becauseOfPregnancy := false }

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

/-- On the direct reading the later Charter prevails over čl. 63 as 15/08 wrote it. -/
theorem probation_settled_if_direct : Settled directBan probation := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact probation_crosses.1 hp.2.2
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

/-- The other date: if 35/09 čl. 10, which changed only the appeal board, had written st. 3 b anew, the law would prevail. -/
theorem probation_settled_if_dated_by_35_09 : Settled { probation with enacted := 20090513 } directBan := by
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

/-- On the direct reading the later Charter prevails over čl. 82 of 2004. -/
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

end BihLaw.Findings.Bih3318
