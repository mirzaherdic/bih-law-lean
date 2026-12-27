import BihLaw.Defeasible

/-!
# BIH-3580, blind cross-check (MH-2534)

Second formalization, from the claim and the corpus text only. Three articles of the state Krivični zakon reach the soldier who
runs away in combat and so weakens the unit:

* čl. 246q st. 1: whoever weakens the unit's combat readiness or harms the combat situation, among other ways 'bježanjem';
* čl. 246t st. 1: the soldier who leaves their duty without permission;
* čl. 246s st. 1: the soldier who does not carry out their duty and so causes harmful consequences.

**One offence described several times.** One person, one flight, one protected interest (the unit's ability to fight). Čl. 246t names
no harm at all, so it takes in none that čl. 246q leaves out; čl. 246s asks for the same harm in other words. Čl. 53 (several
offences) then has nothing to join. This is an inference; `no_collision_if_several` shows what follows if it is wrong.

**Specialis.** The conditions cross. Čl. 246q reaches everyone ('Ko') and other ways, such as spreading fear; čl. 246t reaches a
departure that weakens nothing; čl. 246s reaches harm to a security operation alone. The list of ways in čl. 246q is one rule and is
compared whole; `flight_alone_is_narrower` is the comparison not taken.

**Particularly grave consequences** ('naročito teške posljedice') have ranges of their own: čl. 246q st. 3, čl. 246t st. 2, čl. 246s
st. 2. Whether they occurred is for the court. Each norm below carries both of its ranges, and the articles collide on either answer:
eleven years if they did not occur, sixteen if they did. So the theorem needs no hypothesis.

Čl. 246p names none of the three articles, so a state of war changes no range. Mitigation (čl. 49, 50) lowers floors only, and
both witness sentences lie above a ceiling.
-/

namespace BihLaw.Findings.Bih3580CrossCheck

/-- The main punishment (čl. 40, 41). None of the paragraphs lays down a fine or long-term prison. -/
inductive Penalty where
  | fine
  /-- 'kazna zatvora', in months; at most twenty years (čl. 42 st. 1) -/
  | prison (months : Nat)
  | longTerm (years : Nat)
  deriving DecidableEq, Repr

/-- One person's conduct, for which the court fixes the sentence. -/
structure Situation where
  /-- 'vojno lice' (čl. 1 st. 11) -/
  soldier : Bool
  /-- 'za vrijeme borbe' / 'u toku borbe' -/
  duringCombat : Bool
  /-- 'neposredno pred borbu' -/
  justBeforeCombat : Bool
  /-- 'napusti svoju dužnost' -/
  leavesDuty : Bool
  /-- with permission; čl. 246t asks for 'bez dopuštenja' -/
  permitted : Bool
  /-- 'ne izvrši svoju dužnost' -/
  dutyNotDone : Bool
  /-- 'bježanjem' -/
  flees : Bool
  /-- another way of čl. 246q: stirring discontent, alarming news, throwing away weapons, spreading fear, or 'na drugi način' -/
  otherWay : Bool
  /-- 'oslabi borbenu gotovost u jedinici' -/
  readinessWeakened : Bool
  /-- 'nanese štetu borbenoj situaciji'; 'štetne posljedice … za borbenu situaciju' -/
  combatSituationHarmed : Bool
  /-- 'štetne posljedice za vojnu jedinicu' -/
  unitHarmed : Bool
  /-- 'štetne posljedice za … sigurnosnu operaciju' -/
  operationHarmed : Bool
  /-- with intent (čl. 33; none of the three articles punishes negligence) -/
  intent : Bool
  /-- čl. 246ww: there is no offence because a superior ordered the act -/
  excusedByOrder : Bool
  deriving DecidableEq, Repr

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- The same words in all three articles, so one term. -/
def particularlyGrave : OpenTerm Situation :=
  { term := "naročito teške posljedice", source := kz "čl. 246q st. 3, čl. 246t st. 2, čl. 246s st. 2"
    decidedBy := "the court that tries the offence"
    why := "the code does not say which consequences are particularly grave" }

def Combat (s : Situation) : Prop := s.duringCombat = true ∨ s.justBeforeCombat = true

def Punishable (s : Situation) : Prop := s.intent = true ∧ s.excusedByOrder = false

/-- A range in months for the ordinary form and one for the form with particularly grave consequences. -/
def Band (low high graveLow graveHigh : Nat) (s : Situation) : Penalty → Prop
  | .prison m => (¬ particularlyGrave.Holds s → low ≤ m ∧ m ≤ high) ∧
      (particularlyGrave.Holds s → graveLow ≤ m ∧ m ≤ graveHigh)
  | _ => False

/-- Čl. 246q st. 1: 'Ko u toku borbe ili neposredno pred borbu oslabi borbenu gotovost u jedinici ili nanese štetu borbenoj situaciji,
izazivanjem nezadovoljstva među vojnicima, širenjem uznemirujućih vijesti, bježanjem, bacanjem oružja ili municije ili širenjem
straha ili na drugi način, kaznit će se kaznom zatvora od dvije do dvanaest godina.' St. 3: 'naročito teške posljedice … najmanje pet
godina', so up to the twenty of čl. 42 st. 1. As the court's choice within the range (čl. 48 st. 1). -/
def weakening : Norm Situation Penalty :=
  { source := kz "čl. 246q st. 1 (i st. 3), čl. 48 st. 1"
    scope := fun s => Combat s ∧ (s.flees = true ∨ s.otherWay = true) ∧
      (s.readinessWeakened = true ∨ s.combatSituationHarmed = true) ∧ Punishable s
    deontic := .permission (Band 24 144 60 240) }

/-- Čl. 246t st. 1: 'Vojno lice koje za vrijeme borbe ili neposredno pred borbu bez dopuštenja napusti svoju dužnost, kaznit će se
kaznom zatvora od jedne do deset godina.' St. 2: 'od pet do petnaest godina'. -/
def leaving : Norm Situation Penalty :=
  { source := kz "čl. 246t st. 1 (i st. 2), čl. 48 st. 1"
    scope := fun s => s.soldier = true ∧ Combat s ∧ s.leavesDuty = true ∧ s.permitted = false ∧ Punishable s
    deontic := .duty (Band 12 120 60 180) }

/-- Čl. 246s st. 1: 'Vojno lice koje za vrijeme borbe ili neposredno pred borbu ne izvrši svoju dužnost, pa time prouzrokuje štetne
posljedice za vojnu jedinicu, sigurnosnu operaciju ili za borbenu situaciju, kaznit će se kaznom zatvora od jedne do deset
godina.' St. 2: 'od pet do petnaest godina'. -/
def notDoing : Norm Situation Penalty :=
  { source := kz "čl. 246s st. 1 (i st. 2), čl. 48 st. 1"
    scope := fun s => s.soldier = true ∧ Combat s ∧ s.dutyNotDone = true ∧
      (s.unitHarmed = true ∨ s.operationHarmed = true ∨ s.combatSituationHarmed = true) ∧ Punishable s
    deontic := .duty (Band 12 120 60 180) }

/-- During combat a soldier who holds a machine-gun position runs away without permission. The position is not held, the unit is
weaker and has to give up ground. -/
def witness : Situation :=
  { soldier := true, duringCombat := true, justBeforeCombat := false, leavesDuty := true, permitted := false
    dutyNotDone := true, flees := true, otherWay := false, readinessWeakened := true, combatSituationHarmed := true
    unitHarmed := true, operationHarmed := false, intent := true, excusedByOrder := false }

theorem weakening_applies : weakening.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inl rfl, Or.inl rfl, rfl, rfl⟩

theorem leaving_applies : leaving.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl, rfl, rfl⟩

theorem notDoing_applies : notDoing.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, Or.inl rfl, rfl, rfl⟩

/-- Someone who is not a soldier spreads fear in the unit: only čl. 246q. -/
def spreadsFear : Situation :=
  { witness with soldier := false, leavesDuty := false, dutyNotDone := false, flees := false, otherWay := true }

/-- A soldier leaves their duty and another at once takes the place; nothing is weakened: only čl. 246t. -/
def leavesWithoutHarm : Situation :=
  { witness with readinessWeakened := false, combatSituationHarmed := false, unitHarmed := false }

/-- A duty left undone harms only a security operation: only čl. 246s. -/
def harmsOperation : Situation := { leavesWithoutHarm with flees := false, leavesDuty := false, operationHarmed := true }

theorem not_weakening {s : Situation} (h₁ : s.readinessWeakened = false) (h₂ : s.combatSituationHarmed = false) :
    ¬ weakening.scope s := by
  intro h
  rcases h.2.2.1 with h | h
  · rw [h₁] at h; cases h
  · rw [h₂] at h; cases h

theorem weakening_spreadsFear : weakening.scope spreadsFear :=
  ⟨Or.inl rfl, Or.inr rfl, Or.inl rfl, rfl, rfl⟩

theorem unsettled_leaving : ¬ Settled weakening leaving ∧ ¬ Settled leaving weakening :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := spreadsFear) weakening_spreadsFear (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := leavesWithoutHarm) ⟨rfl, Or.inl rfl, rfl, rfl, rfl, rfl⟩ (not_weakening rfl rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_notDoing : ¬ Settled weakening notDoing ∧ ¬ Settled notDoing weakening :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := spreadsFear) weakening_spreadsFear (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := harmsOperation) ⟨rfl, Or.inl rfl, rfl, Or.inr (Or.inl rfl), rfl, rfl⟩
      (not_weakening rfl rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The clash of the ordinary forms (st. 1 against st. 1): eleven years. -/
theorem clash_ordinary (s : Situation) (h : ¬ particularlyGrave.Holds s) :
    Band 24 144 60 240 s (.prison 132) ∧ ¬ Band 12 120 60 180 s (.prison 132) :=
  ⟨⟨fun _ => ⟨by omega, by omega⟩, fun hg => absurd hg h⟩, fun hb => absurd (hb.1 h).2 (by omega)⟩

/-- The clash of the graver forms: sixteen years. -/
theorem clash_grave (s : Situation) (h : particularlyGrave.Holds s) :
    Band 24 144 60 240 s (.prison 192) ∧ ¬ Band 12 120 60 180 s (.prison 192) :=
  ⟨⟨fun hn => absurd h hn, fun _ => ⟨by omega, by omega⟩⟩, fun hb => absurd (hb.2 h).2 (by omega)⟩

theorem clash (s : Situation) : ∃ p, Band 24 144 60 240 s p ∧ ¬ Band 12 120 60 180 s p :=
  (Classical.em (particularlyGrave.Holds s)).elim (fun h => ⟨_, clash_grave s h⟩) (fun h => ⟨_, clash_ordinary s h⟩)

/-- **BIH-3580**, čl. 246q against čl. 246t. The soldier of `witness` leaves their duty in combat without permission, by running away,
and that weakens the unit. A sentence čl. 246q allows (eleven years; sixteen if the consequences are particularly grave) is above the
ceiling of čl. 246t. -/
theorem conflict : GenuineConflict weakening leaving :=
  ⟨witness, ⟨weakening_applies, leaving_applies, clash witness⟩, unsettled_leaving⟩

/-- The same soldier and the same sentences, čl. 246q against čl. 246s. -/
theorem conflict_notDoing : GenuineConflict weakening notDoing :=
  ⟨witness, ⟨weakening_applies, notDoing_applies, clash witness⟩, unsettled_notDoing⟩

/-- Čl. 246q cut down to one of its ways and one kind of offender: a soldier who weakens the unit by fleeing, where fleeing is
leaving one's duty without permission. -/
def flightAlone : Norm Situation Penalty :=
  { weakening with scope := fun s => weakening.scope s ∧ s.soldier = true ∧ s.flees = true ∧ s.leavesDuty = true ∧
      s.permitted = false }

/-- Control: that part alone is narrower than čl. 246t (it adds the harm) and would prevail, with two to twelve years. The finding
rests on comparing čl. 246q st. 1 as the one rule it is. -/
theorem flight_alone_is_narrower : Settled flightAlone leaving :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, h.1.1, h.2.2.2.1, h.2.2.2.2, h.1.2.2.2⟩,
      leavesWithoutHarm, ⟨rfl, Or.inl rfl, rfl, rfl, rfl, rfl⟩, fun h => not_weakening rfl rfl h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the flight several offences (čl. 53 st. 1), the court would fix a sentence for each in its own range, and one
sentence for each article honours them all. -/
theorem no_collision_if_several (s : Situation) : ∃ a b : Penalty, Band 24 144 60 240 s a ∧ Band 12 120 60 180 s b :=
  ⟨.prison 96, .prison 96, ⟨fun _ => ⟨by omega, by omega⟩, fun _ => ⟨by omega, by omega⟩⟩,
    ⟨fun _ => ⟨by omega, by omega⟩, fun _ => ⟨by omega, by omega⟩⟩⟩

end BihLaw.Findings.Bih3580CrossCheck
