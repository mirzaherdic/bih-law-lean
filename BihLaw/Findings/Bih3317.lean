import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3317: a pregnant civil servant declared surplus (state civil service law čl. 33 st. 3 b) vs the revised European Social Charter čl. 8 st. 2

Decided in MH-2364: **rejected** (`not_genuine`).

* Zakon o državnoj službi u institucijama BiH čl. 33 st. 1: 'Prekobrojnost nastaje isključivo kao posljedica reorganizacije ili smanjenja obima
  poslova institucije.' St. 3: she is placed in a similar vacant post elsewhere; a) if that is impossible, early retirement is offered; 'b) ukoliko
  je prijevremeno penzionisanje nemoguće, organ nadležan za postavljenje razrješava dužnosti prekobrojnog državnog službenika'. Čl. 50 st. 1 f.
* Čl. 45: the labour law of the institutions applies 'osim ako ovim zakonom nije drugačije utvrđeno'; its čl. 34 forbids only a dismissal
  because of the pregnancy ('zbog toga stanja').

**Why nothing collides.** Charter čl. 8 begins 'Zemlje potpisnice preuzimaju obavezu da:'; st. 2 goes on 'smatra nezakonitim da poslodavac da
ženi otkaz …'. The one bound is the contracting state, and what it owes is how its law treats the notice. The Dodatak, part of the Charter by
čl. N, says of Dio III: 'Podrazumijeva se da Povelja sadrži pravne obaveze međunarodnog karaktera, čija je primjena podložna isključivo nadzoru
predviđenom u njenom Dijelu IV.' So st. 2 is no ban addressed to an employer, also not to an institution of BiH, and the norms judge the conduct of
different persons (`not_genuine`). That the law may fall short of what BiH undertook is a matter for that supervision, not a collision of two
norms. Rule: docs/method/conflicts.md, "A treaty that binds only the state" (MH-1996, BIH-2791, BIH-2792).

**The reading not taken.** `directBan` reads čl. 8 st. 2 as if it forbade the notice to the employer itself. Even so the
pair would be settled, for the Charter: the scopes cross, both are laws of the state, and the Charter is later than čl. 33 st. 3 b, whose words are
those of 19/02 (`surplus_settled_if_direct`).

Modelling choices.
* Where the law orders the dismissal and does not only allow it, the permission is the weaker claim and enough for the literal collision.
* 19/02 appeared on 25 July 2002, in force on the eighth day (čl. 70): 2 August 2002. Of the later laws 43/09 čl. 19 deleted st. 3 d and 18/24
  čl. 13 cut a reference in st. 3 c; neither touches st. 3 b.
* The abolition of the whole institution is left out: the Dodatak names it (b).
-/

namespace BihLaw.Findings.Bih3317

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
  /-- Surplus after a reorganisation or less work. -/
  | surplus
  | other
  deriving Repr, DecidableEq

/-- The end of one woman's employment. -/
structure Case where
  actor : Actor
  ground : Ground
  /-- A similar vacant post in another institution can be found (čl. 33 st. 3). -/
  placeable : Bool
  /-- Early retirement under the law is possible (čl. 33 st. 3 a). -/
  canRetire : Bool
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

/-- Čl. 33 st. 3 b with st. 1 and čl. 50 st. 1 f (quoted above). Conditions encoded: the appointing body, surplus, no similar post, no early
retirement. Exception: čl. 34. Allowed: relieving her of duty, which ends the employment. -/
def surplus : Norm Case Act :=
  { source := lawSrc "čl. 33 st. 3"
    enacted := 20020802
    scope := fun s => s.actor = .employer ∧ s.ground = .surplus ∧ s.placeable = false ∧ s.canRetire = false
    exceptions := [labourLawBan]
    deontic := .permission fun _ c => c = .givesNotice }

theorem surplus_not_genuine : ¬ GenuineConflict surplus charterDuty := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  have h : Actor.employer = Actor.contractingState := hp.1.1.symm.trans hd.1.1
  exact Actor.noConfusion h

/-- No situation falls under the law's norm and under čl. 8 st. 2. The finding is rejected on this theorem. -/
theorem not_genuine : ¬ GenuineConflict surplus charterDuty := surplus_not_genuine

/-- A civil servant told the institution that she is pregnant; a reorganisation makes her surplus, no post is found and she is too young to retire. -/
def surplusCase : Case :=
  { actor := .employer, ground := .surplus, placeable := false, canRetire := false, givenInPeriod := true,
    expiresInPeriod := true, becauseOfPregnancy := false }

/-- Čl. 8 st. 2 also covers notices this norm does not, and the norm also covers women čl. 8 st. 2 does not. -/
theorem surplus_crosses : ¬ MoreSpecific surplus directBan ∧ ¬ MoreSpecific directBan surplus := by
  constructor
  · exact not_moreSpecific_of (t := { surplusCase with givenInPeriod := false, expiresInPeriod := false })
      (by simp [surplus, surplusCase]) (by simp [directBan, Protected, surplusCase])
  · exact not_moreSpecific_of (t := { surplusCase with ground := .other }) (by simp [directBan, Protected, surplusCase])
      (by simp [surplus, surplusCase])

/-- On the direct reading the literal collision is there, if the ground is no further exception. -/
theorem surplus_collision_if_direct (h : ¬ furtherException.Holds surplusCase) : Collide surplus directBan surplusCase := by
  refine ⟨⟨by simp [surplus, surplusCase], ?_⟩, ⟨by simp [directBan, Protected, surplusCase], ?_⟩, .givesNotice, rfl, fun h => h rfl⟩
  · simp [surplus, labourLawBan, surplusCase]
  · intro e he
    simp only [directBan, charterDuty, List.mem_singleton] at he
    subst he
    exact h

/-- On the direct reading the later Charter prevails over the words of 2002: the finding would be rejected too. -/
theorem surplus_settled_if_direct : Settled directBan surplus := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact surplus_crosses.1 hp.2.2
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

end BihLaw.Findings.Bih3317
