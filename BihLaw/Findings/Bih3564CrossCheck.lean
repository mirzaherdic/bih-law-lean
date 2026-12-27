import BihLaw.Defeasible

/-!
# BIH-3564, blind cross-check (MH-2534)

Second formalization, from the claim and the corpus text only. Čl. 246p of the state Krivični zakon replaces the penalties of the
offences against the Armed Forces when they are committed in war, in an emergency or after an order to engage the forces. It
sorts those offences into three groups. Čl. 246b, an article of one unnumbered paragraph, stands in two of them: st. 1 names 'člana
246 b. (Odbijanje primanja i upotrebe oružja)', st. 3 names 'člana 246 b. stava (1)'. Both can only mean the one offence of
čl. 246b, so the two paragraphs have the same conditions.

The two ranges overlap (five to ten years), so a court can find a sentence that offends neither. What collides is the choice čl. 48
st. 1 gives the court within each range: a sentence one paragraph allows, the other forbids. The witness sentence lies above
the ceiling of st. 1, where mitigation (čl. 49, 50) changes nothing, since it only lowers floors.
-/

namespace BihLaw.Findings.Bih3564CrossCheck

/-- The main punishment (čl. 40, 41). -/
inductive Penalty where
  | fine
  /-- 'kazna zatvora', in months; at most twenty years (čl. 42 st. 1) -/
  | prison (months : Nat)
  /-- 'kazna dugotrajnog zatvora', in full years, 21 to 45 (čl. 42b st. 1, 4) -/
  | longTerm (years : Nat)
  deriving DecidableEq, Repr

/-- When the act is committed. -/
inductive Time where
  | peace
  /-- 'za vrijeme ratnog stanja' -/
  | war
  /-- 'vanrednog stanja' -/
  | emergency
  /-- 'kad je izdato naređenje za angažiranje i upotrebu Oružanih snaga Bosne i Hercegovine' -/
  | forcesEngaged
  deriving DecidableEq, Repr

/-- One person's refusal, for which the court fixes the sentence. -/
structure Situation where
  /-- 'vojno lice' (čl. 1 st. 11): a professional soldier or reservist while serving in the Armed Forces -/
  soldier : Bool
  /-- 'protivno propisima' -/
  againstRules : Bool
  /-- 'odbije primiti oružje' -/
  refusesToTake : Bool
  /-- 'ili ga upotrijebiti po naređenju ili po pravilima službe' -/
  refusesToUseAsOrdered : Bool
  /-- with intent (čl. 33 st. 1; čl. 246b does not punish negligence, čl. 33 st. 2) -/
  intent : Bool
  /-- čl. 246ww: there is no offence because a superior ordered the act -/
  excusedByOrder : Bool
  time : Time
  /-- the offender was 21 or older at the time (čl. 42b st. 3) -/
  over21 : Bool
  deriving DecidableEq, Repr

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- 'bez opravdanog razloga' (čl. 246b): whether the soldier had a good reason. -/
def goodReason : OpenTerm Situation :=
  { term := "opravdanog razloga", source := kz "čl. 246b"
    decidedBy := "the court that tries the offence"
    why := "the code does not say which reasons justify refusing a weapon" }

/-- Čl. 246b: 'Vojno lice koje protivno propisima i bez opravdanog razloga odbije primiti oružje ili ga upotrijebiti po naređenju
ili po pravilima službe'. -/
def WeaponRefusal (s : Situation) : Prop :=
  s.soldier = true ∧ s.againstRules = true ∧ ¬ goodReason.Holds s ∧
    (s.refusesToTake = true ∨ s.refusesToUseAsOrdered = true) ∧ s.intent = true ∧ s.excusedByOrder = false

/-- Čl. 246p st. 1 and 3, in the same words: 'za vrijeme ratnog stanja ili vanrednog stanja ili kad je izdato naređenje za
angažiranje i upotrebu Oružanih snaga Bosne i Hercegovine'. -/
def ExtraordinaryTime (s : Situation) : Prop :=
  s.time = .war ∨ s.time = .emergency ∨ s.time = .forcesEngaged

/-- St. 1: 'kaznom zatvora od jedne do deset godina'. -/
def BandSt1 : Penalty → Prop
  | .prison m => 12 ≤ m ∧ m ≤ 120
  | _ => False

/-- St. 3: 'kaznom zatvora najmanje pet godina ili kaznom dugotrajnog zatvora', with the general limits of čl. 42 st. 1 and 42b. -/
def BandSt3 (s : Situation) : Penalty → Prop
  | .prison m => 60 ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45 ∧ s.over21 = true
  | .fine => False

/-- Čl. 246p st. 1: 'Ko počini krivično djelo iz … člana 246 b. (Odbijanje primanja i upotrebe oružja) … za vrijeme ratnog stanja …,
kaznit će se kaznom zatvora od jedne do deset godina.' As a limit: the sentence must lie 'u granicama koje su zakonom
propisane za to krivično djelo' (čl. 48 st. 1). -/
def st1 : Norm Situation Penalty :=
  { source := kz "čl. 246p st. 1, čl. 246b, čl. 48 st. 1"
    scope := fun s => WeaponRefusal s ∧ ExtraordinaryTime s
    deontic := .duty fun _ p => BandSt1 p }

/-- Čl. 246p st. 3: 'Ko počini krivično djelo iz … člana 246 b. stava (1) … za vrijeme ratnog stanja …, kaznit će se kaznom zatvora
najmanje pet godina ili kaznom dugotrajnog zatvora.' As the court's choice within the range (čl. 48 st. 1). -/
def st3 : Norm Situation Penalty :=
  { source := kz "čl. 246p st. 3, čl. 246b, čl. 48 st. 1"
    scope := fun s => WeaponRefusal s ∧ ExtraordinaryTime s
    deontic := .permission BandSt3 }

/-- A professional soldier aged 30 refuses, in a state of war, to take the rifle the superior orders them to take. -/
def witness : Situation :=
  { soldier := true, againstRules := true, refusesToTake := true, refusesToUseAsOrdered := false, intent := true
    excusedByOrder := false, time := .war, over21 := true }

theorem witness_scope (h : ¬ goodReason.Holds witness) : WeaponRefusal witness ∧ ExtraordinaryTime witness :=
  ⟨⟨rfl, rfl, h, Or.inl rfl, rfl, rfl⟩, Or.inl rfl⟩

/-- One act, the same conditions, no clause on priority. -/
theorem unsettled : ¬ Settled st3 st1 ∧ ¬ Settled st1 st3 :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-3564.** The soldier of `witness` has no good reason (the hypothesis: the court decides it). The refusal is the offence of
čl. 246b in a state of war, named in st. 1 and in st. 3. Fifteen years of prison lie in the range of st. 3 and above the ceiling of
st. 1. -/
theorem conflict (h : ¬ goodReason.Holds witness) : GenuineConflict st3 st1 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (witness_scope h), Norm.applies_of_no_exceptions rfl (witness_scope h),
      .prison 180, ⟨by omega, by omega⟩, fun hb => absurd hb.2 (by omega)⟩,
    unsettled⟩

/-- The other direction: three years are within st. 1 and below the floor of st. 3 (without the mitigation of čl. 49 and 50). -/
theorem below_floor (s : Situation) : BandSt1 (.prison 36) ∧ ¬ BandSt3 s (.prison 36) :=
  ⟨⟨by omega, by omega⟩, fun hb => absurd hb.1 (by omega)⟩

/-- Control: the two ranges share five to ten years, so read only as limits they can be met together. -/
theorem ranges_overlap (s : Situation) : BandSt1 (.prison 84) ∧ BandSt3 s (.prison 84) :=
  ⟨⟨by omega, by omega⟩, ⟨by omega, by omega⟩⟩

/-- Control: in peace neither paragraph governs; čl. 246b has its own range. -/
theorem not_in_peace (s : Situation) (h : s.time = .peace) : ¬ st1.applies s ∧ ¬ st3.applies s := by
  have key : ¬ ExtraordinaryTime s := by
    intro ht
    rcases ht with ht | ht | ht <;> rw [h] at ht <;> cases ht
  exact ⟨fun ha => key ha.1.2, fun ha => key ha.1.2⟩

end BihLaw.Findings.Bih3564CrossCheck
