import BihLaw.Defeasible

/-!
# BIH-3582, blind cross-check (MH-2537)

Independent second formalization, from the claim and the corpus text only. Čl. 219b st. 5 (breach of duty for a bribe) and čl. 220
(abuse of position) both punish the official of BiH who breaks a duty for money. The court must keep to the range of the offence (čl. 48
st. 1). The sentence used lies above a ceiling, so mitigation (čl. 49, 50) does not matter. The fine that čl. 219b st. 5 adds to prison is
a 'sporedna kazna' (čl. 41), which a sentence under čl. 220 can carry too where the offence was for gain (čl. 41 st. 4); it decides nothing
and is left out.

The result depends on how the two articles are compared, and both ways are proved: whole, their conditions cross (`conflict`); with
čl. 219b st. 5 confined to breaches from which someone gained or lost, it is strictly narrower and prevails (`settled_if_result_alone`).
-/

namespace BihLaw.Findings.Bih3582CrossCheck

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- The main punishment for the one offence (čl. 40, čl. 41 st. 3). -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- A range of prison without a fine in its place, in months. Where the article names no maximum it is the general one of čl. 42 st. 1,
twenty years: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

structure Situation where
  /-- acts 'u vršenju službene dužnosti' in a body financed wholly or partly from public funds at the level of BiH; by st. 6 also where
  the office was not taken up or the person was not competent -/
  dutyInPubliclyFundedBody : Bool
  /-- is a 'službena ili odgovorna osoba u institucijama Bosne i Hercegovine' (čl. 1 st. 3, 5) -/
  officialOfBiH : Bool
  /-- does what the duty forbids, or omits what it demands -/
  breach : Bool
  /-- would not have done so but for money or another benefit, for themselves or another, received or promised, whenever -/
  becauseOfBribe : Bool
  /-- 'iskorištavanjem svog službenog položaja ili ovlaštenja, prekoračivši granice svog službenog ovlaštenja ili ne izvršivši svoje
  službene dužnosti' -/
  abusesPosition : Bool
  /-- by it obtains 'sebi ili drugom kakvu korist' -/
  benefitObtained : Bool
  /-- by it does another 'kakvu štetu' or gravely violates another's rights -/
  harmOrGraveViolation : Bool
  /-- the property benefit obtained by the offence, in KM; 0 if none -/
  gain : Nat

/-- Čl. 219b st. 5: 'Ko u vršenju službene dužnosti u zakonodavnom, izvršnom, pravosudnom, upravnom ili bilo kojem organu koji se u cijelosti
ili djelimično finansira iz javnih sredstava na nivou Bosne i Hercegovine, učini nešto što inače ne bi smio učiniti ili propusti da učini
nešto što bi inače bio dužan učiniti, kad ne bi bilo novca … ili bilo kakve vrste poticaja za sebe ili za drugoga, …, bez obzira kada je takav
neprikladan poticaj zaprimljen ili obećan, kaznit će se kaznom zatvora od jedne do deset godina i novčanom kaznom.' -/
def bribedBreach : Norm Situation Penalty where
  source := kz "čl. 219b st. 5 i 6, čl. 48 st. 1"
  scope s := s.dutyInPubliclyFundedBody = true ∧ s.breach = true ∧ s.becauseOfBribe = true
  deontic := .duty fun _ p => Prison 12 120 p

/-- The ranges of čl. 220: st. 3, over 50.000 KM, 'najmanje tri godine'; st. 2, over 10.000 KM, 'od jedne do deset godina'; st. 1 'od šest
mjeseci do pet godina'. -/
def AbuseRange (gain : Nat) : Penalty → Prop :=
  if 50000 < gain then Prison 36 240 else if 10000 < gain then Prison 12 120 else Prison 6 60

/-- Čl. 220 st. 1: 'Službena ili odgovorna osoba u institucijama Bosne i Hercegovine, koja iskorištavanjem svog službenog položaja ili
ovlaštenja, prekoračivši granice svog službenog ovlaštenja ili ne izvršivši svoje službene dužnosti, pribavi sebi ili drugom kakvu korist,
drugom nanese kakvu štetu ili teže povrijedi prava drugog'; st. 2 and 3: 'Ako je krivičnim djelom iz stava 1. ovog člana pribavljena
imovinska korist u iznosu koji prelazi' 10.000 or 50.000 KM. -/
def abuse : Norm Situation Penalty where
  source := kz "čl. 220 st. 1, 2 i 3, čl. 48 st. 1, čl. 42 st. 1"
  scope s := s.officialOfBiH = true ∧ s.abusesPosition = true ∧ (s.benefitObtained = true ∨ s.harmOrGraveViolation = true)
  deontic := .permission fun s p => AbuseRange s.gain p

/-- An inspector of a body of BiH leaves out a check they had to make, because 60.000 KM were promised for it, and is paid afterwards. The
payment is the benefit the omission brought them. -/
def witness : Situation :=
  { dutyInPubliclyFundedBody := true, officialOfBiH := true, breach := true, becauseOfBribe := true, abusesPosition := true
    benefitObtained := true, harmOrGraveViolation := false, gain := 60000 }

/-- Only čl. 219b: the promise is not kept and the breach brings nobody a gain or a loss. -/
def promiseNotKept : Situation := { witness with benefitObtained := false, gain := 0 }

/-- Only čl. 220: the official takes the benefit by the office itself, with nobody bribing. -/
def noBribe : Situation := { witness with becauseOfBribe := false }

/-- Compared whole, the conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled abuse bribedBreach ∧ ¬ Settled bribedBreach abuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noBribe) (by simp [abuse, noBribe, witness]) (by simp [bribedBreach, noBribe, witness]))
    (not_moreSpecific_of (t := promiseNotKept)
      (by simp [bribedBreach, promiseNotKept, witness]) (by simp [abuse, promiseNotKept, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The inspector breaks a duty for money (čl. 219b st. 5) and, by not doing their duty, obtains over 50.000 KM (čl. 220 st. 1 and 3).
Twelve years of prison lie in the range of čl. 220 st. 3 and above that of čl. 219b st. 5. -/
theorem conflict : GenuineConflict abuse bribedBreach := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 144, ?_, ?_⟩, unsettled⟩
  · simp [abuse, witness]
  · simp [bribedBreach, witness]
  · simp [AbuseRange, witness, Prison]
  · simp [Prison]

/-- Čl. 219b st. 5 confined to officials of BiH whose breach brought someone a gain or a loss. -/
def bribedBreachWithResult : Norm Situation Penalty :=
  { bribedBreach with
    scope := fun s => bribedBreach.scope s ∧ s.officialOfBiH = true ∧ s.abusesPosition = true ∧
      (s.benefitObtained = true ∨ s.harmOrGraveViolation = true) }

/-- The other comparison: on those cases čl. 219b st. 5 is čl. 220 st. 1 with one element more, the bribe. St. 3 of čl. 220 grades
'krivično djelo iz stava 1', so the special offence would displace it at every amount and nothing would be left to decide. -/
theorem settled_if_result_alone : Settled bribedBreachWithResult abuse :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, noBribe, by simp [abuse, noBribe, witness], by simp [bribedBreachWithResult, bribedBreach, noBribe, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 53 st. 1), a sentence in each range would honour both. -/
theorem no_collision_if_two : ∃ a b : Penalty, AbuseRange 60000 a ∧ Prison 12 120 b :=
  ⟨.prison 144, .prison 120, by simp [AbuseRange, Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3582CrossCheck
