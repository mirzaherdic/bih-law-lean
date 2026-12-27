import BihLaw.Defeasible

/-!
# BIH-3565, blind cross-check (MH-2534)

Second formalization, from the claim and the corpus text only. Čl. 246d of the state Krivični zakon punishes the breach of the rules
on guard duty. St. 3 and 4 give a graver range where the offence of st. 1 or 2 gravely injures or kills someone. St. 5 lowers the
ranges for negligence, for each of st. 1 to 4: tač. c) for 'krivično djelo iz stava (3)', tač. d) for 'krivično djelo iz stava (4)'.
St. 6 then gives one more range where 'krivičnim djelom iz stava (5)' a consequence of st. 3 or 4 is caused.

**The same cases.** A negligent breach with a consequence of st. 3 or 4 is what tač. c) and d) describe, and it is what st. 6
describes. Each side is the whole rule for these cases: tač. c) and d) together have exactly the conditions of st. 6
(`same_conditions`). If either side gave way to the other, the losing words would have no case left.

**Two comparisons not taken**, kept as controls. Tač. c) alone is narrower than st. 6 (`settled_if_point_c_alone`), and st. 6 is
narrower than st. 5 as a whole with tač. a) and b) (`settled_if_whole_paragraph_five`). They point opposite ways, and each would leave
a provision of the same article empty, so neither is a reason to let one side prevail.

**Mitigation** (čl. 49, 50) lowers floors only. The witness sentence lies above a ceiling.
-/

namespace BihLaw.Findings.Bih3565CrossCheck

/-- The main punishment (čl. 40, 41). No paragraph used here lays down a fine or long-term prison. -/
inductive Penalty where
  | fine
  /-- 'kazna zatvora', in months; the shortest is 30 days, counted here as one month (čl. 42 st. 1) -/
  | prison (months : Nat)
  | longTerm (years : Nat)
  deriving DecidableEq, Repr

inductive Fault where
  | intent
  /-- 'iz nehata' (čl. 36) -/
  | negligence
  | none
  deriving DecidableEq, Repr

/-- One soldier's breach on guard, for which the court fixes the sentence. -/
structure Situation where
  /-- 'vojno lice' (čl. 1 st. 11) -/
  soldier : Bool
  /-- 'postupi protivno propisima o stražarskoj, čuvarskoj, patrolnoj ili drugoj sličnoj službi' -/
  breachOfGuardRules : Bool
  fault : Fault
  /-- 'blizu skladišta oružja ili vojne opreme … ili blizu drugog važnog objekta' (st. 2) -/
  nearDepot : Bool
  /-- 'neko lice teško tjelesno povrijeđeno' (st. 3) -/
  gravelyInjured : Bool
  /-- 'prouzrokovana imovinska šteta velikih razmjera' (st. 3) -/
  largeDamage : Bool
  /-- 'neko lice usmrćeno' (st. 4) -/
  killed : Bool
  /-- čl. 246ww: there is no offence because a superior ordered the act -/
  excusedByOrder : Bool
  /-- 'za vrijeme ratnog stanja ili vanrednog stanja ili kad je izdato naređenje za angažiranje i upotrebu Oružanih snaga' -/
  extraordinaryTime : Bool
  deriving DecidableEq, Repr

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- St. 1, on which every later paragraph builds. -/
def serviceHarm : OpenTerm Situation :=
  { term := "prouzrokuje teške posljedice za službu ili službu teško ugrozi", source := kz "čl. 246d st. 1"
    decidedBy := "the court that tries the offence"
    why := "the code does not say which consequences or dangers for the service are grave" }

/-- The last alternative of st. 3. The witness does not use it. -/
def otherGrave : OpenTerm Situation :=
  { term := "druge teške posljedice", source := kz "čl. 246d st. 3"
    decidedBy := "the court that tries the offence"
    why := "the code does not say which other consequences are grave" }

/-- St. 1 committed 'iz nehata': 'Vojno lice koje postupi protivno propisima o stražarskoj, čuvarskoj, patrolnoj ili drugoj sličnoj
službi, i time prouzrokuje teške posljedice za službu ili službu teško ugrozi'. St. 2 only adds a place, so every offence of st. 2
is one of st. 1 too. -/
def NegligentBreach (s : Situation) : Prop :=
  s.soldier = true ∧ s.breachOfGuardRules = true ∧ s.fault = .negligence ∧ serviceHarm.Holds s ∧ s.excusedByOrder = false

/-- St. 3: 'neko lice teško tjelesno povrijeđeno ili je prouzrokovana imovinska šteta velikih razmjera ili su nastupile druge
teške posljedice'. -/
def ConsequenceSt3 (s : Situation) : Prop :=
  s.gravelyInjured = true ∨ s.largeDamage = true ∨ otherGrave.Holds s

/-- St. 5 tač. c) and d): up to three years, and up to five where someone was killed. The code writes no floor, so prison
starts at 30 days (čl. 42 st. 1). -/
def BandPoints (s : Situation) : Penalty → Prop
  | .prison m => 1 ≤ m ∧ m ≤ (if s.killed = true then 60 else 36)
  | _ => False

/-- St. 6: 'kaznom zatvora od tri mjeseca do pet godina'. -/
def BandSt6 : Penalty → Prop
  | .prison m => 3 ≤ m ∧ m ≤ 60
  | _ => False

/-- In an extraordinary time čl. 246p has its own ranges, st. 1 for the offences of čl. 246d st. 5 and st. 2 for those of st. 6. -/
def wartime (article : String) : Exception Situation :=
  { source := kz article, holds := fun s => s.extraordinaryTime = true }

/-- St. 5: 'Vojno lice koje počini krivično djelo iz st. (1) do (4) ovog člana iz nehata, kaznit će se: … c) za krivično djelo iz
stava (3) ovog člana, kaznom zatvora do tri godine; d) za krivično djelo iz stava (4) ovog člana, kaznom zatvora do pet godina.'
The two points as one rule for the negligent breach with a graver consequence; the sentence must lie within the range (čl. 48 st. 1). -/
def points : Norm Situation Penalty :=
  { source := kz "čl. 246d st. 5 tač. c i d, st. 3, čl. 48 st. 1"
    scope := fun s => NegligentBreach s ∧ (ConsequenceSt3 s ∨ s.killed = true)
    exceptions := [wartime "čl. 246p st. 1"]
    deontic := .duty BandPoints }

/-- St. 6: 'Ako je krivičnim djelom iz stava (5) ovog člana prouzrokovana posljedica iz st. (3) ili (4) ovog člana, počinilac će se
kazniti kaznom zatvora od tri mjeseca do pet godina.' As the court's choice within the range (čl. 48 st. 1). -/
def st6 : Norm Situation Penalty :=
  { source := kz "čl. 246d st. 6, čl. 48 st. 1"
    scope := fun s => NegligentBreach s ∧ (ConsequenceSt3 s ∨ s.killed = true)
    exceptions := [wartime "čl. 246p st. 2"]
    deontic := .permission fun _ p => BandSt6 p }

/-- In peacetime a soldier on guard carelessly leaves the post unlocked and a loaded weapon lying there; someone is gravely
injured with it, nobody dies. -/
def witness : Situation :=
  { soldier := true, breachOfGuardRules := true, fault := .negligence, nearDepot := false, gravelyInjured := true
    largeDamage := false, killed := false, excusedByOrder := false, extraordinaryTime := false }

theorem same_conditions (s : Situation) : st6.scope s ↔ points.scope s := Iff.rfl

theorem unsettled : ¬ Settled st6 points ∧ ¬ Settled points st6 :=
  unsettled_within_act rfl rfl same_conditions (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem no_wartime {article : String} : ∀ e ∈ [wartime article], ¬ e.holds witness := by
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-- **BIH-3565.** The guard of `witness` acted negligently, and the breach gravely endangered the service (the hypothesis: the court
decides it). The grave injury makes it the negligent offence of st. 3 (st. 5 tač. c) and a consequence of st. 3 caused by an offence
of st. 5 (st. 6). Four years of prison are within st. 6 and above the ceiling of tač. c). -/
theorem conflict (h : serviceHarm.Holds witness) : GenuineConflict st6 points :=
  have hs : NegligentBreach witness ∧ (ConsequenceSt3 witness ∨ witness.killed = true) :=
    ⟨⟨rfl, rfl, rfl, h, rfl⟩, Or.inl (Or.inl rfl)⟩
  ⟨witness,
    ⟨⟨hs, no_wartime⟩, ⟨hs, no_wartime⟩, .prison 48, ⟨by omega, by omega⟩, fun hb => absurd hb.2 (by decide)⟩,
    unsettled⟩

/-- With a death the ceilings agree and the floors differ: two months are within tač. d) and below st. 6 (without mitigation). -/
theorem death_only_floor (s : Situation) (h : s.killed = true) :
    BandPoints s (.prison 2) ∧ ¬ BandSt6 (.prison 2) ∧ ∀ p, BandSt6 p → BandPoints s p := by
  refine ⟨⟨by omega, by rw [if_pos h]; omega⟩, fun hb => absurd hb.1 (by omega), ?_⟩
  intro p hp
  cases p with
  | prison m => exact ⟨Nat.le_trans (by omega) hp.1, by rw [if_pos h]; exact hp.2⟩
  | fine => exact hp
  | longTerm _ => exact hp

/-- Tač. c) by itself: the consequences of st. 3 without a death. -/
def pointCAlone : Norm Situation Penalty :=
  { points with scope := fun s => NegligentBreach s ∧ ConsequenceSt3 s ∧ s.killed = false }

/-- Control: compared alone, tač. c) is narrower than st. 6 and would prevail. The same holds of tač. d), and then st. 6 would
govern no case. -/
theorem settled_if_point_c_alone (h : serviceHarm.Holds { witness with killed := true }) : Settled pointCAlone st6 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ht => ⟨ht.1, Or.inl ht.2.1⟩, { witness with killed := true },
      ⟨⟨rfl, rfl, rfl, h, rfl⟩, Or.inr rfl⟩, fun ht => Bool.noConfusion ht.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 5 with all its points: every negligent breach. -/
def wholeParagraphFive : Norm Situation Penalty :=
  { points with scope := NegligentBreach }

/-- A negligent breach with no graver consequence (st. 5 tač. a). -/
def noConsequence : Situation := { witness with gravelyInjured := false }

/-- Control: compared with st. 5 as a whole, st. 6 is narrower and would prevail; then tač. c) and d) would govern no case. -/
theorem settled_if_whole_paragraph_five (h : serviceHarm.Holds noConsequence) (hn : ¬ otherGrave.Holds noConsequence) :
    Settled st6 wholeParagraphFive :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ht => ht.1, noConsequence, ⟨rfl, rfl, rfl, h, rfl⟩, by
      intro ht
      rcases ht.2 with (hc | hc | hc) | hc
      · cases hc
      · cases hc
      · exact hn hc
      · cases hc⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: in war, in an emergency or after an order to engage the forces neither range applies (čl. 246p). -/
theorem not_in_extraordinary_time (s : Situation) (h : s.extraordinaryTime = true) : ¬ GenuineConflictAt st6 points s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih3565CrossCheck
