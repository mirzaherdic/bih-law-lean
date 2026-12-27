import BihLaw.Defeasible

/-!
# BIH-3574, blind cross-check (MH-2535)

Independent second formalization, from the claim and the corpus text only. The organiser of a group for drug trafficking (čl. 195 st. 2,
at least five years) or for customs smuggling (čl. 215 st. 1, at least three years) is also the organiser of a group for organised
crime (čl. 250 st. 3, at least ten years or long-term imprisonment) once the group meets čl. 1 st. 22 and commits or attempts an offence.
-/

namespace BihLaw.Findings.Bih3574CrossCheck

/-- The state Krivični zakon, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- What the group is organised for. -/
inductive Aim where
  /-- the offence of čl. 195 st. 1 -/
  | drugs
  /-- 'organizirano krijumčarenje' (čl. 215) -/
  | customsSmuggling
  /-- 'mreža preprodavača ili posrednika' for uncleared goods (čl. 215) -/
  | unclearedGoods
  | otherOffences
  deriving DecidableEq

/-- What one person did about one group. -/
structure Situation where
  aim : Aim
  organises : Bool
  /-- 'bilo kako rukovodi' (čl. 250 st. 3) -/
  leads : Bool
  /-- 'postane članom' (čl. 195 st. 2) -/
  joins : Bool
  /-- the parts of čl. 1 st. 20 and 22 -/
  persons : Nat
  lasting : Bool
  byAgreement : Bool
  /-- the highest sentence for the offences aimed at, in months -/
  aimMax : Nat
  aimsAtGain : Bool
  /-- the group 'zajedničkim djelovanjem učini ili pokuša krivično djelo propisano zakonom Bosne i Hercegovine' -/
  groupActed : Bool
  offenderAge : Nat
  /-- 'osobito olakšavajuće okolnosti' (čl. 49 tač. b) -/
  specialMitigation : Bool

/-- The sentence for the one offence. -/
inductive Penalty where
  /-- 'kazna zatvora', in months: at most twenty years (čl. 42 st. 1) -/
  | prison (months : Nat)
  /-- 'kazna dugotrajnog zatvora', in years: 21 to 45 (čl. 42b st. 1) -/
  | longTerm (years : Nat)

/-- Čl. 1 st. 22 (quoted parts as the fields say). -/
def CrimeGroup (s : Situation) : Prop :=
  3 ≤ s.persons ∧ s.lasting = true ∧ s.byAgreement = true ∧ 36 < s.aimMax ∧ s.aimsAtGain = true

/-- Čl. 250 st. 3: 'najmanje deset godina ili dugotrajnim zatvorom'; long-term imprisonment not for an offender under 21 (čl. 42b
st. 3); down to five years with specially mitigating circumstances (čl. 50 st. 1 tač. a). -/
def LeaderBand (s : Situation) : Penalty → Prop
  | .prison m => (if s.specialMitigation then 60 else 120) ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ s.offenderAge ∧ 21 ≤ y ∧ y ≤ 45

/-- 'najmanje pet godina' (čl. 195 st. 2, `floor` 60) or 'najmanje tri godine' (čl. 215 st. 1, `floor` 36), prison only; down to one
year with specially mitigating circumstances (čl. 50 st. 1 tač. b). -/
def OrganiserBand (floor : Nat) (s : Situation) : Penalty → Prop
  | .prison m => (if s.specialMitigation then 12 else floor) ≤ m ∧ m ≤ 240
  | .longTerm _ => False

/-- Čl. 250 st. 3: 'Ko organizira ili bilo kako rukovodi grupom za organizirani kriminal koja zajedničkim djelovanjem učini ili pokuša
krivično djelo propisano zakonom Bosne i Hercegovine'. Unlike st. 1, 2 and 4 it has no clause on a heavier penalty elsewhere. -/
def leader : Norm Situation Penalty where
  source := kz "čl. 250 st. 3, čl. 48 st. 1"
  scope s := (s.organises = true ∨ s.leads = true) ∧ CrimeGroup s ∧ s.groupActed = true
  deontic := .permission LeaderBand

/-- Čl. 195 st. 2: 'Ko organizira grupu ljudi radi učinjenja krivičnog djela iz stava 1. ovog člana, ili ko postane članom takve
organizirane grupe ljudi'. Three persons (čl. 1 st. 20) are enough and nothing need have been done yet. -/
def drugGroup : Norm Situation Penalty where
  source := kz "čl. 195 st. 2, čl. 48 st. 1"
  scope s := (s.organises = true ∨ s.joins = true) ∧ s.aim = .drugs ∧ 3 ≤ s.persons
  deontic := .duty (OrganiserBand 60)

/-- Čl. 215 st. 1: 'Ko organizira grupu ljudi ili drugo udruženje za organizirano krijumčarenje, ili mrežu preprodavača ili posrednika za
prodaju ili za rasturanje neocarinjene robe'. An association too has three members (čl. 1 st. 17); a network may have fewer. -/
def customsGroup : Norm Situation Penalty where
  source := kz "čl. 215 st. 1, čl. 48 st. 1"
  scope s := s.organises = true ∧ ((s.aim = .customsSmuggling ∧ 3 ≤ s.persons) ∨ s.aim = .unclearedGoods)
  deontic := .duty (OrganiserBand 36)

/-- A person of forty organises a lasting group of five that by agreement and for money trafficks in drugs across borders; the group has
carried out one delivery. No specially mitigating circumstances. -/
def witness : Situation :=
  { aim := .drugs, organises := true, leads := false, joins := false, persons := 5, lasting := true, byAgreement := true
    aimMax := 240, aimsAtGain := true, groupActed := true, offenderAge := 40, specialMitigation := false }

/-- The same for smuggling goods whose import is forbidden (čl. 214 st. 2, up to five years, so above the three of čl. 1 st. 22). -/
def customsWitness : Situation := { witness with aim := .customsSmuggling, aimMax := 60 }

/-- Only čl. 195 or 215: the group has not yet done anything. -/
def idle (s : Situation) : Situation := { s with groupActed := false }

/-- Only čl. 250: the group commits other offences. -/
def otherGroup : Situation := { witness with aim := .otherOffences }

theorem leader_witness : leader.applies witness := by
  constructor <;> simp [leader, witness, CrimeGroup]

theorem leader_customs : leader.applies customsWitness := by
  constructor <;> simp [leader, customsWitness, witness, CrimeGroup]

theorem leader_other : leader.scope otherGroup := by simp [leader, otherGroup, witness, CrimeGroup]

theorem unsettled_drugs : ¬ Settled leader drugGroup ∧ ¬ Settled drugGroup leader :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of leader_other (by simp [drugGroup, otherGroup]))
    (not_moreSpecific_of (t := idle witness) (by simp [drugGroup, idle, witness]) (by simp [leader, idle]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_customs : ¬ Settled leader customsGroup ∧ ¬ Settled customsGroup leader :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of leader_other (by simp [customsGroup, otherGroup]))
    (not_moreSpecific_of (t := idle customsWitness) (by simp [customsGroup, idle, customsWitness, witness])
      (by simp [leader, idle]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The organiser of the drug group falls under both paragraphs. Čl. 250 st. 3 allows long-term imprisonment of 25 years; čl. 195 st. 2
knows prison only, so at most twenty years. The conditions cross: čl. 195 needs no organised crime group and no act of it, čl. 250
covers every offence. -/
theorem conflict : GenuineConflict leader drugGroup := by
  refine ⟨witness, ⟨leader_witness, ⟨?_, ?_⟩, .longTerm 25, ?_, ?_⟩, unsettled_drugs⟩
  · simp [drugGroup, witness]
  · simp [drugGroup]
  · simp [LeaderBand, witness]
  · simp [OrganiserBand]

/-- The same for the organiser of a group for customs smuggling (čl. 215 st. 1). -/
theorem conflict_customs : GenuineConflict leader customsGroup := by
  refine ⟨customsWitness, ⟨leader_customs, ⟨?_, ?_⟩, .longTerm 25, ?_, ?_⟩, unsettled_customs⟩
  · simp [customsGroup, customsWitness, witness]
  · simp [customsGroup]
  · simp [LeaderBand, customsWitness, witness]
  · simp [OrganiserBand]

/-- At the lower end too: six years are allowed by čl. 195 st. 2 and čl. 215 st. 1 and are below the ten of čl. 250 st. 3. -/
theorem lower_end : OrganiserBand 60 witness (.prison 72) ∧ OrganiserBand 36 customsWitness (.prison 72) ∧
    ¬ LeaderBand witness (.prison 72) ∧ ¬ LeaderBand customsWitness (.prison 72) := by
  simp [OrganiserBand, LeaderBand, witness, customsWitness]

/-- Čl. 250 st. 3 cut down to the organiser of a group for drugs. -/
def leaderDrugsOnly : Norm Situation Penalty :=
  { leader with scope := fun s => leader.scope s ∧ s.organises = true ∧ s.aim = .drugs }

/-- Control: were the offences of the group compared one by one, čl. 250 st. 3 would be the special rule. 'Krivično djelo propisano
zakonom Bosne i Hercegovine' is a class and is compared whole. -/
theorem settled_if_one_by_one : Settled leaderDrugsOnly drugGroup :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.2.1, h.2.2, h.1.2.1.1⟩, idle witness, by simp [drugGroup, idle, witness],
     by simp [leaderDrugsOnly, leader, idle]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were organising the group two offences (čl. 53 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, LeaderBand witness a ∧ OrganiserBand 60 witness b :=
  ⟨.longTerm 25, .prison 60, by simp [LeaderBand, witness], by simp [OrganiserBand, witness]⟩

end BihLaw.Findings.Bih3574CrossCheck
