import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3320: a pregnant employee of the Indirect Taxation Authority with poor results or probation (law on the Authority čl. 51, 52) vs the revised European Social Charter čl. 8 st. 2

Decided in MH-2364: **rejected** (`not_genuine`).

* Zakon o Upravi za indirektno oporezivanje čl. 51 st. 3: 'Ako i nakon obuke iz stava (1) ovog člana u narednom periodu ocjenjivanja ne postigne
  zadovoljavajuće rezultate, zaposlenom prestaje radni odnos.'
* Čl. 52 st. 8: 'Ako ocjena o radu zaposlenog ne zadovoljava, neposredni rukovodilac predalaže prestanak radnog odnosa.'
* Čl. 34 st. 3 and 4: the civil service law and the labour law of the institutions apply unless this law or the system law says otherwise; čl. 34 of
  the labour law forbids only a dismissal because of the pregnancy ('zbog toga stanja').

**Why nothing collides.** Charter čl. 8 begins 'Zemlje potpisnice preuzimaju obavezu da:'; st. 2 goes on 'smatra nezakonitim da poslodavac da
ženi otkaz …'. The one bound is the contracting state, and what it owes is how its law treats the notice. The Dodatak, part of the Charter by
čl. N, says of Dio III: 'Podrazumijeva se da Povelja sadrži pravne obaveze međunarodnog karaktera, čija je primjena podložna isključivo nadzoru
predviđenom u njenom Dijelu IV.' So st. 2 is no ban addressed to an employer, also not to an institution of BiH, and the norms judge the conduct of
different persons (`not_genuine`). That the law may fall short of what BiH undertook is a matter for that supervision, not a collision of two
norms. Rule: docs/method/conflicts.md, "A treaty that binds only the state" (MH-1996, BIH-2791, BIH-2792).

**The reading not taken.** `directBan` reads čl. 8 st. 2 as if it forbade the notice to the employer itself. Even so the
pair of čl. 51 would be settled, for the Charter: the scopes cross, both are laws of the state, and the Charter is later than this law of 2005,
which no later act changes (`results_settled_if_direct`). Čl. 52 st. 8 has the superior propose the end and gives no notice, so nothing would collide
at all (`proposal_no_collision_if_direct`); the decision after probation rests on the civil service law čl. 29 st. 3 (BIH-3316) or the labour law
čl. 71 st. 1 f (BIH-2791), both rejected.

Modelling choices.
* 'Prestaje radni odnos' is read in the finding's favour as a notice by the employer. If the employment ends by force of the law, čl. 8 st. 2 has no
  notice to speak of and nothing collides either.
* 89/05 appeared on 23 December 2005 and came into force the next day (čl. 70 st. 1): 24 December 2005.
-/

namespace BihLaw.Findings.Bih3320

/-- Whose conduct is judged. -/
inductive Actor where
  /-- 'poslodavac': the institution or body that ends the employment -/
  | employer
  /-- 'neposredni rukovodilac' -/
  | superior
  /-- 'Zemlje potpisnice' -/
  | contractingState
  deriving Repr, DecidableEq

/-- What each of them may do about one ending of employment. -/
inductive Act where
  /-- Dismisses her, or relieves her of duty so that the employment ends; read in the finding's favour as an 'otkaz'. -/
  | givesNotice
  | givesNoNotice
  /-- 'predlaže prestanak radnog odnosa' -/
  | proposesEnd
  | lawTreatsNoticeAsUnlawful
  | lawTreatsNoticeAsLawful
  deriving Repr, DecidableEq

/-- The grounds the finding names. -/
inductive Ground where
  /-- No satisfactory results in the next rating period after the extra training. -/
  | results
  /-- The work on probation was rated unsatisfactory. -/
  | probation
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
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article }

/-- Čl. 51 st. 3 (quoted above). Conditions encoded: the Authority, poor results again after the training. Exception: čl. 34. Allowed: ending the
employment. -/
def results : Norm Case Act :=
  { source := lawSrc "čl. 51 st. 3"
    enacted := 20051224
    scope := fun s => s.actor = .employer ∧ s.ground = .results
    exceptions := [labourLawBan]
    deontic := .permission fun _ c => c = .givesNotice }

/-- Čl. 52 st. 8 (quoted above). Conditions encoded: the direct superior, an unsatisfactory probation. Exception: čl. 34. Allowed: the proposal. -/
def proposal : Norm Case Act :=
  { source := lawSrc "čl. 52 st. 8"
    enacted := 20051224
    scope := fun s => s.actor = .superior ∧ s.ground = .probation
    exceptions := [labourLawBan]
    deontic := .permission fun _ c => c = .proposesEnd }

theorem results_not_genuine : ¬ GenuineConflict results charterDuty := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  have h : Actor.employer = Actor.contractingState := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

theorem proposal_not_genuine : ¬ GenuineConflict proposal charterDuty := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  have h : Actor.superior = Actor.contractingState := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

/-- No situation falls under one of the law's norms and under čl. 8 st. 2. The finding is rejected on this theorem. -/
theorem not_genuine : ¬ GenuineConflict results charterDuty ∧ ¬ GenuineConflict proposal charterDuty :=
  ⟨results_not_genuine, proposal_not_genuine⟩

/-- An employee told the Authority that she is pregnant; after a negative rating and extra training her results are again poor. -/
def resultsCase : Case :=
  { actor := .employer, ground := .results, givenInPeriod := true, expiresInPeriod := true, becauseOfPregnancy := false }

/-- Čl. 8 st. 2 also covers notices this norm does not, and the norm also covers women čl. 8 st. 2 does not. -/
theorem results_crosses : ¬ MoreSpecific results directBan ∧ ¬ MoreSpecific directBan results := by
  constructor
  · exact not_moreSpecific_of (t := { resultsCase with givenInPeriod := false, expiresInPeriod := false })
      (by simp [results, resultsCase]) (by simp [directBan, Protected, resultsCase])
  · exact not_moreSpecific_of (t := { resultsCase with ground := .other }) (by simp [directBan, Protected, resultsCase])
      (by simp [results, resultsCase])

/-- On the direct reading the literal collision is there, if the ground is no further exception. -/
theorem results_collision_if_direct (h : ¬ furtherException.Holds resultsCase) : Collide results directBan resultsCase := by
  refine ⟨⟨by simp [results, resultsCase], ?_⟩, ⟨by simp [directBan, Protected, resultsCase], ?_⟩, .givesNotice, rfl, fun h => h rfl⟩
  · simp [results, labourLawBan, resultsCase]
  · intro e he
    simp only [directBan, charterDuty, List.mem_singleton] at he
    subst he
    exact h

/-- On the direct reading the later Charter prevails over čl. 51 of 2005. -/
theorem results_settled_if_direct : Settled directBan results := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact results_crosses.1 hp.2.2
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

/-- Even as a ban on the employer čl. 8 st. 2 does not meet the superior's proposal, which is no notice. -/
theorem proposal_no_collision_if_direct (s : Case) : ¬ Collide proposal directBan s := by
  intro ⟨hp, hd, _⟩
  have h : Actor.superior = Actor.employer := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

end BihLaw.Findings.Bih3320
