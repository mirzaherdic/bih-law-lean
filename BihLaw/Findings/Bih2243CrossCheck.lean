import BihLaw.Defeasible

/-!
# BIH-2243, blind cross-check (MH-1963)

Independent second formalization, from the claim and the corpus text only. Čl. 277 st. 2 (obstructing a tax officer) and čl. 278 st. 2 (attacking one) both
reach the person who keeps a tax officer from an official act by an attack that slightly injures them. Čl. 49 st. 1 binds the court to
'granicama koje su zakonom propisane za to krivično djelo'. The witness sentence breaks a ceiling, so mitigation (čl. 50, 51) plays no part.
-/

namespace BihLaw.Findings.Bih2243CrossCheck

/-- The main punishment for the one offence. -/
inductive Penalty where
  /-- 'novčana kazna' -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

inductive Victim where
  /-- 'porezni službenik' -/
  | taxOfficer
  /-- 'osoba koja poreznom službeniku pomaže u otkrivanju i istrazi povrede poreznih propisa' -/
  | helper
  /-- another official who detects and investigates breaches of tax rules (čl. 278 st. 5) -/
  | otherInvestigator
  | anyoneElse
  deriving DecidableEq

inductive Injury where
  | none
  /-- 'lahko tjelesno ozlijedi' -/
  | light
  /-- 'teško tjelesno ozlijedio' -/
  | grave
  deriving DecidableEq

structure Situation where
  victim : Victim
  /-- 'silom': against the person or against things -/
  usesForce : Bool
  /-- 'prijetnjom upotrebe sile' -/
  threatensForce : Bool
  /-- prevents, or tries to prevent, the officer from performing the official duty, or forces them, or tries to, not to perform it -/
  obstructsDuty : Bool
  /-- 'napadne': an act aimed at the person -/
  attacks : Bool
  /-- 'ozbiljno prijeti da će napasti' -/
  seriouslyThreatensAttack : Bool
  injury : Injury
  /-- 'uvrijedi ili zlostavi' -/
  insultsOrAbuses : Bool
  /-- 'prijeti upotrebom oružja' -/
  threatensWithWeapon : Bool

/-- Which alternatives of each st. 2 are compared for *lex specialis*. -/
inductive Division where
  /-- the paragraph with all its alternatives -/
  | whole
  /-- only 'lahko tjelesno ozlijedi', the fact both paragraphs name -/
  | injuryOnly
  deriving DecidableEq

/-- Čl. 277 st. 1: 'Ko silom ili prijetnjom upotrebe sile sprečava ili nastoji spriječiti poreznog službenika u obavljanju njegove službene
dužnosti, ili ko ga na isti način prisili ili nastoji prisiliti da službenu funkcija ne obavi'; st. 2: 'Ako pri učinjenju krivičnog djela iz
stava 1. … poreznog službenika uvrijedi ili zlostavi, ili ga lahko tjelesno ozlijedi, ili prijeti upotrebom oružja, … od šest mjeseci do tri
godine'. St. 3 (a provoked offender may be released from punishment) changes no band; the witness was not provoked. -/
def obstruction (d : Division) : Norm Situation Penalty where
  source := kz "čl. 277 st. 2, čl. 277 st. 1, čl. 49 st. 1"
  scope s := s.victim = .taxOfficer ∧ (s.usesForce = true ∨ s.threatensForce = true) ∧ s.obstructsDuty = true ∧
    (s.injury = .light ∨ (d = .whole ∧ (s.insultsOrAbuses = true ∨ s.threatensWithWeapon = true)))
  deontic := .duty fun _ p => match p with
    | .fine => False
    | .prison m => 6 ≤ m ∧ m ≤ 36

/-- Čl. 278 st. 1: 'Ko napadne ili ozbiljno prijeti da će napasti poreznog službenika ili osobu koja poreznom službeniku pomaže …'; st. 2:
'Ako pri učinjenju krivičnog djela iz stava 1. … lahko tjelesno ozlijedi, ili prijeti upotrebom oružja, … od šest mjeseci do pet godina'. St. 5
extends it to other officials who investigate tax breaches. St. 3 has its own band for a grave injury. -/
def attack (d : Division) : Norm Situation Penalty where
  source := kz "čl. 278 st. 2, čl. 278 st. 1, čl. 278 st. 5, čl. 49 st. 1"
  scope s := s.victim ≠ .anyoneElse ∧ (s.attacks = true ∨ s.seriouslyThreatensAttack = true) ∧
    (s.injury = .light ∨ (d = .whole ∧ s.threatensWithWeapon = true))
  exceptions := [{ source := kz "čl. 278 st. 3", holds := fun s => s.injury = .grave }]
  deontic := .permission fun _ p => match p with
    | .fine => False
    | .prison m => 6 ≤ m ∧ m ≤ 60

/-- A taxpayer, not provoked, hits a tax officer to stop an inspection, and bruises them. -/
def witness : Situation :=
  { victim := .taxOfficer, usesForce := true, threatensForce := false, obstructsDuty := true, attacks := true, seriouslyThreatensAttack := false
    injury := .light, insultsOrAbuses := false, threatensWithWeapon := false }

/-- Only čl. 277: the taxpayer forces the door shut to keep the officer out, and the officer's hand is bruised; no one is attacked. -/
def forcedDoor : Situation := { witness with attacks := false }

/-- Only čl. 278: the officer is hit in revenge after the inspection is over. -/
def revenge : Situation := { witness with obstructsDuty := false }

/-- The conditions cross on both divisions and one act holds both articles, with no clause on priority. -/
theorem unsettled (d : Division) : ¬ Settled (attack d) (obstruction d) ∧ ¬ Settled (obstruction d) (attack d) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := revenge) (by simp [attack, revenge, witness]) (by simp [obstruction, revenge]))
    (not_moreSpecific_of (t := forcedDoor) (by simp [obstruction, forcedDoor, witness]) (by simp [attack, forcedDoor, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem conflict_on_each_division (d : Division) : GenuineConflict (attack d) (obstruction d) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled d⟩
  · simp [attack, witness]
  · simp [attack, witness]
  · simp [obstruction, witness]
  · simp [obstruction]
  · simp
  · simp

/-- A taxpayer hits a tax officer to stop an inspection and bruises them: force that prevents the official duty, with a light injury (čl. 277
st. 2), and an attack with a light injury (čl. 278 st. 2). Four years lie within čl. 278 st. 2 and above the three years of čl. 277 st. 2. -/
theorem conflict : GenuineConflict (attack .whole) (obstruction .whole) := conflict_on_each_division .whole

/-- Čl. 277 st. 2, light injury, if every force that injures the officer were an attack on them. -/
def obstructionByAttackOnly : Norm Situation Penalty :=
  { obstruction .injuryOnly with scope := fun s => (obstruction .injuryOnly).scope s ∧ s.attacks = true }

/-- Control: on that premise, and with the injury compared alone, čl. 277 st. 2 would be the special rule and prevail. Force against things
(`forcedDoor`) keeps the conditions crossing; so do insult and abuse where the paragraphs are compared whole. -/
theorem settled_if_every_injury_is_an_attack : Settled obstructionByAttackOnly (attack .injuryOnly) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t ⟨⟨hv, _, _, hi⟩, ha⟩
      refine ⟨by rw [hv]; decide, Or.inl ha, ?_⟩
      rcases hi with hi | hi
      · exact Or.inl hi
      · exact absurd hi.1 (by decide),
     revenge, by simp [attack, revenge, witness], by simp [obstructionByAttackOnly, obstruction, revenge]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each would get a sentence in its own band. -/
theorem no_collision_if_two : ∃ a b : Nat, (6 ≤ a ∧ a ≤ 60) ∧ (6 ≤ b ∧ b ≤ 36) := ⟨48, 24, by decide⟩

end BihLaw.Findings.Bih2243CrossCheck
