import BihLaw.Defeasible

/-!
# BIH-2260, blind cross-check (MH-1968)

Independent second formalization, from the claim and the corpus text only. Čl. 382b st. 5 punishes who in office does or omits, for an
inducement, what they must not; čl. 383 st. 3 punishes the official whose abuse of position brought a gain over 50.000 KM. Čl. 49 st. 1 binds the
court to 'granicama koje su zakonom propisane za to krivično djelo'. Mitigation (čl. 50, 51) lowers floors only and is not needed: the
witness sentence breaks a ceiling.
-/

namespace BihLaw.Findings.Bih2260CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The sentence for the one offence. -/
structure Penalty where
  /-- 'kazna zatvora', in full months -/
  months : Nat
  /-- a 'novčana kazna' beside it -/
  withFine : Bool

/-- What the person did in office. -/
inductive Breach where
  /-- did what they may not, beyond the limits of their powers -/
  | exceedsPowers
  /-- did not do what they had to -/
  | omitsDuty
  /-- did what they may not, within the limits of their powers -/
  | wrongWithinPowers
  | none
  deriving DecidableEq

/-- One act or omission in service. -/
structure Situation where
  /-- 'službena ili odgovorna osoba u Federaciji' (čl. 383; čl. 2 st. 3 and 6) -/
  officialOrResponsible : Bool
  /-- 'u vršenju službene dužnosti u … organu koji se u cijelosti ili djelimično finansira iz javnih sredstava na nivou Federacije' (čl. 382b) -/
  dutyInFederationBody : Bool
  breach : Breach
  /-- 'iskorišćavanjem svog službenog položaja ili ovlašćenja' -/
  exploitsPosition : Bool
  /-- 'kad ne bi bilo novca …': without the inducement the person would not have done it, 'bez obzira kada je … zaprimljen ili obećan' -/
  becauseOfInducement : Bool
  /-- 'imovinska korist' the person got by it for themselves or another, in KM; the bribe received counts -/
  gain : Nat

/-- Čl. 382b st. 5: 'kaznom zatvora od jedne do deset godina i novčanom kaznom'. -/
def BribeBand (p : Penalty) : Prop := 12 ≤ p.months ∧ p.months ≤ 120 ∧ p.withFine = true

/-- Čl. 383 st. 3: 'kaznom zatvora najmanje tri godine', at most 20 years (čl. 43 st. 1). A fine may stand beside it for an offence 'iz
koristoljublja' (čl. 41 st. 2), as one for a bribe is. -/
def AbuseBand (p : Penalty) : Prop := 36 ≤ p.months ∧ p.months ≤ 240

/-- Čl. 382b st. 5: 'Ko u vršenju službene dužnosti u … organu koji se … finansira iz javnih sredstava na nivou Federacije, učini nešto što inače
ne bi smio učiniti ili propusti da učini nešto što bi inače bio dužan učiniti, kad ne bi bilo novca … ili bilo kakve vrste poticaja za sebe
ili za drugoga …, bez obzira kada je takav neprikladan poticaj zaprimljen ili obećan'. A promise is enough, and no amount is named. -/
def bribedBreach : Norm Situation Penalty where
  source := kz "čl. 382b st. 5, čl. 49 st. 1"
  scope s := s.dutyInFederationBody = true ∧ s.breach ≠ .none ∧ s.becauseOfInducement = true
  deontic := .duty fun _ p => BribeBand p

/-- Čl. 383 st. 3: 'Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 50.000 KM', with st. 1: 'Službena ili
odgovorna osoba u Federaciji koja iskorišćavanjem svog službenog položaja ili ovlašćenja, prekoračivši granice svoje službene ovlasti ili ne
obavivši svoje službene dužnosti, pribavi sebi ili drugom kakvu korist'. A gain over 50.000 KM is 'kakva korist', so the other results of
st. 1 need no mention. -/
def abuse : Norm Situation Penalty where
  source := kz "čl. 383 st. 3, čl. 383 st. 1, čl. 49 st. 1"
  scope s := s.officialOrResponsible = true ∧ s.exploitsPosition = true ∧ (s.breach = .exceedsPowers ∨ s.breach = .omitsDuty) ∧
    50000 < s.gain
  deontic := .permission fun _ p => AbuseBand p

/-- A federal tax inspector takes 60.000 KM from a company and in return does not draw up the record that the inspection requires. -/
def witness : Situation :=
  { officialOrResponsible := true, dutyInFederationBody := true, breach := .omitsDuty, exploitsPosition := true
    becauseOfInducement := true, gain := 60000 }

/-- Only čl. 382b st. 5: the money was promised and never came, and nobody gained. This is no case of čl. 383 st. 1 by gain either. -/
def onlyPromised : Situation := { witness with gain := 0 }

/-- Only čl. 383 st. 3: the inspector does it to the gain of a relative, with no inducement. -/
def forRelative : Situation := { witness with becauseOfInducement := false }

/-- The conditions cross and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled abuse bribedBreach ∧ ¬ Settled bribedBreach abuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := forRelative)
      (by simp [abuse, forRelative, witness]) (by simp [bribedBreach, forRelative]))
    (not_moreSpecific_of (t := onlyPromised)
      (by simp [bribedBreach, onlyPromised, witness]) (by simp [abuse, onlyPromised]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A federal official omits a duty because of 60.000 KM (čl. 382b st. 5) and by that abuse of position gets a gain over 50.000 KM (čl. 383 st. 1
and 3). Twelve years of prison with a fine lie in the band of čl. 383 st. 3 and above the ceiling of čl. 382b st. 5. -/
theorem conflict : GenuineConflict abuse bribedBreach := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ⟨144, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [abuse, witness]
  · simp [bribedBreach, witness]
  · simp [AbuseBand]
  · simp [BribeBand]

/-- Čl. 383 st. 1 by gain alone, whatever its amount. -/
def BasicAbuseByGain (s : Situation) : Prop :=
  s.officialOrResponsible = true ∧ s.exploitsPosition = true ∧ (s.breach = .exceedsPowers ∨ s.breach = .omitsDuty) ∧ 0 < s.gain

/-- Control: čl. 382b st. 5 is not a special case of the offence of čl. 383 st. 1, so it does not take the whole of čl. 383 with its graver
paragraphs out of play: a promise that is never kept is enough for it. (`Situation` has no other benefit, damage or grave violation of a
right; in `onlyPromised` there is none.) -/
theorem not_special_case_of_basic_abuse : bribedBreach.scope onlyPromised ∧ ¬ BasicAbuseByGain onlyPromised :=
  ⟨by simp [bribedBreach, onlyPromised, witness], by simp [BasicAbuseByGain, onlyPromised]⟩

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), each sentence would keep to its own band. The finding rests on
one offence described twice: the same person, the same breach of duty, and the bribe as the gain. -/
theorem no_collision_if_two : ∃ a b : Penalty, AbuseBand a ∧ BribeBand b :=
  ⟨⟨144, false⟩, ⟨60, true⟩, by simp [AbuseBand], by simp [BribeBand]⟩

end BihLaw.Findings.Bih2260CrossCheck
