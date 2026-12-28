import BihLaw.Defeasible

/-!
# BIH-3651, blind cross-check (MH-2720)

Independent second formalization, from the claim and the corpus text only. Čl. 271 st. 2 and čl. 272 st. 2 both punish the
person who by an attack that slightly injures a tax officer keeps them from their duty.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days (čl. 43 st. 1);
sentences are counted in full months and 30 days are written as one month. Mitigation (čl. 50, 51) lowers a minimum or gives a milder
kind of penalty; it never lifts a maximum.
-/

namespace BihLaw.Findings.Bih3651CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The sentence for the act: a fine, or prison in months. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison from `lo` to `hi` months, and a fine instead where `fineToo`. -/
def InRange (fineToo : Prop) (lo hi : Nat) : Sentence → Prop
  | .fine => fineToo
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- One person against a tax officer, or a person who helps one, on duty. -/
structure Situation where
  /-- the victim is 'porezni službenik', not only a helper -/
  victimIsOfficer : Bool
  /-- the victim is 'lice koje poreznome službeniku pomaže u otkrivanju i istrazi povrede poreznih propisa' -/
  victimIsHelper : Bool
  /-- the officer's task at that moment is 'otkrivanje i istraga povrede poreznih propisa', not another duty -/
  detecting : Bool
  /-- 'silom' or 'prijetnjom upotrebe sile' -/
  forceOrThreatOfForce : Bool
  /-- 'sprečava ili nastoji spriječiti … u obavljanju njegove službene dužnosti', or forces or tries to force the officer not to do it -/
  obstructsDuty : Bool
  /-- 'napadne ili ozbiljno prijeti da će napasti' -/
  attacksOrThreatensAttack : Bool
  /-- 'uvrijedi ili zlostavi' -/
  insultsOrMaltreats : Bool
  /-- 'lako tjelesno ozlijedi' -/
  lightInjury : Bool
  /-- 'prijeti upotrebom oružja' -/
  threatensWithWeapon : Bool
  /-- 'teško tjelesno ozlijedio' (čl. 272 st. 3) -/
  grievousInjury : Bool

/-- Čl. 271 st. 2 with st. 1: 'Ko silom ili prijetnjom upotrebe sile sprečava ili nastoji spriječiti poreznog službenika u obavljanju njegove
službene dužnosti, ili ko ga na isti način prisili …'; st. 2: 'Ako pri počinjenju … učinilac poreznog službenika uvrijedi ili zlostavi, ili ga
lako tjelesno ozlijedi, ili prijeti upotrebom oružja, kaznit će se kaznom zatvora od šest mjeseci do tri godine.' -/
def obstruction : Norm Situation Sentence where
  source := kz "čl. 271 st. 2, čl. 271 st. 1, čl. 49 st. 1"
  scope s := s.victimIsOfficer = true ∧ s.forceOrThreatOfForce = true ∧ s.obstructsDuty = true ∧
    (s.insultsOrMaltreats = true ∨ s.lightInjury = true ∨ s.threatensWithWeapon = true)
  deontic := .duty fun _ c => InRange False 6 36 c

/-- Čl. 272 st. 2 with st. 1: 'Ko napadne ili ozbiljno prijeti da će napasti poreznog službenika ili lice koje poreznome službeniku pomaže u
otkrivanju i istrazi povrede poreznih propisa'; st. 2: 'Ako pri učinjenju … učinilac poreznog službenika ili lice koje poreznome službeniku
pomaže lako tjelesno ozlijedi, ili prijeti upotrebom oružja, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' St. 3 takes grievous
injury. The officer is protected in any duty (heading: 'u obavljanju službene dužnosti'). -/
def attack : Norm Situation Sentence where
  source := kz "čl. 272 st. 2, čl. 272 st. 1, čl. 49 st. 1"
  scope s := (s.victimIsOfficer = true ∨ s.victimIsHelper = true) ∧ s.attacksOrThreatensAttack = true ∧
    (s.lightInjury = true ∨ s.threatensWithWeapon = true)
  exceptions := [{ source := kz "čl. 272 st. 3", holds := fun s => s.grievousInjury = true }]
  deontic := .permission fun _ c => InRange False 6 60 c

/-- A trader punches a tax inspector who is about to search the shop for unrecorded goods. The inspector is slightly injured and has to
break off the control. Nobody provoked the trader (čl. 271 st. 3, 272 st. 4). -/
def witness : Situation :=
  { victimIsOfficer := true, victimIsHelper := false, detecting := true, forceOrThreatOfForce := true, obstructsDuty := true
    attacksOrThreatensAttack := true, insultsOrMaltreats := false, lightInjury := true, threatensWithWeapon := false
    grievousInjury := false }

/-- Only čl. 272: a punch in revenge that is not meant to stop the control and does not. -/
def revenge : Situation := { witness with obstructsDuty := false }
/-- Only čl. 271: the trader insults the inspector and bars the door by force. -/
def insult : Situation := { witness with attacksOrThreatensAttack := false, insultsOrMaltreats := true, lightInjury := false }
/-- Only čl. 271: the trader holds the door shut against the inspector, whose hand is bruised in it; nobody is attacked. -/
def heldDoor : Situation := { witness with attacksOrThreatensAttack := false }
/-- An attack on an officer who collects a tax debt and investigates nothing. -/
def collecting : Situation := { witness with detecting := false }

theorem unsettled : ¬ Settled attack obstruction ∧ ¬ Settled obstruction attack :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := revenge) (by simp [attack, revenge, witness]) (by simp [obstruction, revenge]))
    (not_moreSpecific_of (t := insult) (by simp [obstruction, insult, witness]) (by simp [attack, insult]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The trader's punch. One offence is described twice: the same person, blow, officer, injury and disturbed duty. Four years of prison are
within čl. 272 st. 2 and above the maximum of čl. 271 st. 2. The conditions cross, and no clause gives either priority. -/
theorem conflict : GenuineConflict attack obstruction := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled⟩ <;>
    simp [attack, obstruction, witness, InRange]

/-- Čl. 271 st. 2 for its case of a light injury only. -/
def injuringObstruction : Norm Situation Sentence :=
  { obstruction with scope := fun s => obstruction.scope s ∧ s.lightInjury = true }

/-- The conditions also cross when only the injury is compared: force against an officer need not be an attack. -/
theorem conflict_injury_only : GenuineConflict attack injuringObstruction := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := revenge) (by simp [attack, revenge, witness]) (by simp [injuringObstruction, obstruction, revenge]))
      (not_moreSpecific_of (t := heldDoor) (by simp [injuringObstruction, obstruction, heldDoor, witness]) (by simp [attack, heldDoor]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [attack, injuringObstruction, obstruction, witness, InRange]

/-- Čl. 271 st. 2, injury only, if every force that injures an officer is an attack. -/
def injuringAttack : Norm Situation Sentence :=
  { obstruction with scope := fun s => injuringObstruction.scope s ∧ s.attacksOrThreatensAttack = true }

/-- Čl. 272 st. 2 if 'u otkrivanju i istrazi povrede poreznih propisa' also limits the officer's task (compare st. 5). -/
def attackWhileDetecting : Norm Situation Sentence :=
  { attack with scope := fun s => attack.scope s ∧ s.detecting = true }

/-- Even if every such force is an attack, the conditions cross where čl. 272 protects only the detection of tax offences. -/
theorem conflict_if_detection_only : GenuineConflict attackWhileDetecting injuringAttack := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := revenge) (by simp [attackWhileDetecting, attack, revenge, witness])
        (by simp [injuringAttack, injuringObstruction, obstruction, revenge]))
      (not_moreSpecific_of (t := collecting) (by simp [injuringAttack, injuringObstruction, obstruction, collecting, witness])
        (by simp [attackWhileDetecting, collecting]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [attackWhileDetecting, attack, injuringAttack, injuringObstruction, obstruction, witness, InRange]

/-- Control: if only the injury is compared, every such force is an attack and čl. 272 protects the officer in any duty, čl. 271 st. 2 is
the narrower rule and prevails. -/
theorem settled_if_force_is_attack : Settled injuringAttack attack :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.1.1.1, h.2, Or.inl h.1.2⟩, revenge, by simp [attack, revenge, witness],
     by simp [injuringAttack, injuringObstruction, obstruction, revenge]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange False 6 60 a ∧ InRange False 6 36 b := ⟨.prison 48, .prison 24, by simp [InRange]⟩

end BihLaw.Findings.Bih3651CrossCheck
