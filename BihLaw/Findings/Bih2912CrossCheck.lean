import BihLaw.Defeasible

/-!
# BIH-2912, cross-check (MH-3658)

Second formalization, made from the claim and the articles alone.

Bosansko-podrinjski kanton Goražde: one person fights another in the street and uses brass knuckles. The public order law fines especially
insolent behaviour, whose definition names brass knuckles used in a fight, with 150 to 600 KM, and taking part in a
fight with 300 to 1500 KM.
-/

namespace BihLaw.Findings.Bih2912CrossCheck

open BihLaw

/-- Čl. 3: a public place (st. 1), a place in view of one or an act whose consequence comes about in one (st. 2), or neither. -/
inductive Place where
  | publicPlace
  | deemed
  | elsewhere
  deriving DecidableEq, Repr

/-- One adult and one event in the canton under the law in force; the act is a misdemeanour and no crime (Zakon o
prekršajima čl. 2 st. 1). -/
structure Case where
  place : Place
  /-- The act disturbs public order ('narušava', 'remeti javni red i mir'). -/
  disturbs : Bool
  /-- Grossly insults another. -/
  grossInsult : Bool
  /-- Other reckless behaviour ('drugo bezobzirno ponašanje'), apart from the named uses of dangerous means. -/
  reckless : Bool
  /-- It endangers the safety of people or alarms or outrages them. -/
  endangers : Bool
  /-- It can arouse such a feeling ('može izazvati'). -/
  couldAlarm : Bool
  /-- Takes part in a fight. -/
  inFight : Bool
  /-- Uses a means the definition names for a fight: brass knuckles, a short weighted club, an iron chain. -/
  dangerousWeapon : Bool
  /-- Breaks glasses or bottles in the presence of others while committing a misdemeanour (named in the definition too). -/
  breaksGlass : Bool
  /-- Attacks another physically or abuses them, without a fight. -/
  attacks : Bool
  /-- Provokes a fight, an attack or abuse. -/
  provokes : Bool

/-- Čl. 4 tač. c, ”Нарочито дрско понашање”: "1) грубо вријеђање другог лица или друго безобзирно понашање којим се угрожава
сигурност грађана или којим се може изазвати осјећање физичке угрожености, узнемирености или негодовање грађана, 2) безобзирно
понашање гдје извршилац у вршењу прекршаја користи и средства која представљају посебну опасност за нападнути објекат или
околину, као што је употреба у тучи: боксера, кратке палице са уграђеним оловом или жељезом, жељезног ланца, ломљење излога од
стакла, разбијање чаша, флаша …".
The uses it names are taken as reckless and of special danger, since the law says so; unnamed means ('i slično') are not
modelled. -/
def EspeciallyInsolent (c : Case) : Prop :=
  ((c.grossInsult = true ∨ c.reckless = true) ∧ (c.endangers = true ∨ c.couldAlarm = true)) ∨
    (c.inFight = true ∧ c.dangerousWeapon = true) ∨ c.breaksGlass = true

def insolentSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/14", article := "čl. 4; čl. 7 st. 2" }

def fightSource : Source :=
  { insolentSource with article := "čl. 7 st. 5" }

/-- Čl. 7 st. 2 tač. a: "Новчаном казном од 150,00 до 600,00 КМ ће се казнити за прекршај: а) ко на јавном мјесту нарушава
јавни ред и мир нарочито дрским понашањем, грубим вријеђањем другог лица или другим безобзирним понашањем угрожава сигурност
људи или изазива осјећање физичке угрожености, узнемирености или негодовања лица". Two alternatives: a disturbance by
especially insolent behaviour, or a gross insult or other reckless behaviour that endangers or alarms.
Conduct is the fine in KM. The range binds whoever fines. -/
def insolent : Norm Case Nat where
  source := insolentSource
  scope c := c.place ≠ .elsewhere ∧
    ((c.disturbs = true ∧ EspeciallyInsolent c) ∨ ((c.grossInsult = true ∨ c.reckless = true) ∧ c.endangers = true))
  deontic := .duty fun _ km => 150 ≤ km ∧ km ≤ 600

/-- Čl. 7 st. 5 tač. a: "Новчаном казном од 300,00 до 1.500,00 КМ ће се казнити за прекршај: а) ко на јавном мјесту нарушава
јавни ред и мир учествовањем у тучи, физичким нападом или злостављањем другог или ко изазове тучу, односно злостављање или
физички напад на другог". The law does not define a fight.
Conduct is the fine in KM. The range lets the court fine any amount in it. -/
def fight : Norm Case Nat where
  source := fightSource
  scope c := c.place ≠ .elsewhere ∧ c.disturbs = true ∧ (c.inFight = true ∨ c.attacks = true ∨ c.provokes = true)
  deontic := .permission fun _ km => 300 ≤ km ∧ km ≤ 1500

/-- Two people fight in the street and one uses brass knuckles. -/
def witness : Case :=
  { place := .publicPlace, disturbs := true, grossInsult := false, reckless := false, endangers := false,
    couldAlarm := false, inFight := true, dangerousWeapon := true, breaksGlass := false, attacks := false,
    provokes := false }

/-- A fight with bare hands. -/
def bareFist : Case := { witness with dangerousWeapon := false }

/-- No fight and no attack: glasses are smashed in a café before the guests. -/
def glassBreaker : Case := { witness with inFight := false, dangerousWeapon := false, breaksGlass := true }

theorem insolent_applies : insolent.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [insolent, EspeciallyInsolent, witness])

theorem fight_applies : fight.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [fight, witness])

/-- **The conflict**, where the two items describe one misdemeanour (a reading, see `no_collision_if_two`). The witness
falls under both: the definition of especially insolent behaviour names brass knuckles used in a fight, and the person takes
part in one. The item on fights lets the court fine 1500 KM, the item on insolent behaviour stops at 600 KM. The conditions
cross (glasses smashed without a fight; a fight with bare hands), both stand in one act, and no clause says which prevails. -/
theorem conflict : GenuineConflict insolent fight :=
  ⟨witness, ⟨insolent_applies, fight_applies, 1500, by decide, by decide⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := glassBreaker) (by simp [insolent, EspeciallyInsolent, glassBreaker, witness])
        (by simp [fight, glassBreaker, witness]))
      (not_moreSpecific_of (t := bareFist) (by simp [fight, bareFist, witness])
        (by simp [insolent, EspeciallyInsolent, bareFist, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- If there are two misdemeanours, each has a fine within its own range (Zakon o prekršajima čl. 24 st. 1: 'novčana kazna
utvrdit će se za svaki pojedini prekršaj') and nothing collides. Not adopted: the definition has the means used 'in
committing a misdemeanour', here the fight itself, so the fight is counted in the insolence. An inference. -/
theorem no_collision_if_two :
    ∃ forInsolence forFight : Nat, (150 ≤ forInsolence ∧ forInsolence ≤ 600) ∧ (300 ≤ forFight ∧ forFight ≤ 1500) :=
  ⟨150, 300, by decide, by decide⟩

/-- The ranges meet: a fine of 300 KM keeps to both. They collide only through the amounts above 600 KM that one of them
allows. -/
theorem a_fine_within_both : (150 ≤ 300 ∧ 300 ≤ 600) ∧ (300 ≤ 300 ∧ 300 ≤ 1500) := by decide

/-- The item on insolence, if every act under the item on fights were reckless behaviour that endangers people. -/
def insolentWide : Norm Case Nat :=
  { insolent with scope := fun c => insolent.scope c ∨ fight.scope c }

/-- On that reading the item on fights is the narrower one and prevails, with its 300 to 1500 KM. The law does not say it. -/
theorem settled_if_every_fight_insolent : Settled fight insolentWide := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h, glassBreaker, Or.inl (by simp [insolent, EspeciallyInsolent, glassBreaker, witness]), (by simp [fight, glassBreaker, witness])⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The item on insolence, with only the named weapons used in a fight under the item on fights. -/
def weaponInFight : Norm Case Nat :=
  { insolent with scope := fun c => fight.scope c ∧ c.inFight = true ∧ c.dangerousWeapon = true }

/-- Those cases all fall under the item on insolence. -/
theorem weaponInFight_insolent (c : Case) (h : weaponInFight.scope c) : insolent.scope c := by
  obtain ⟨hf, h1, h2⟩ := h
  simp [fight] at hf
  simp [insolent, EspeciallyInsolent, h1, h2, hf]

/-- If the example 'brass knuckles in a fight' were compared alone, the item on insolence would be the narrower one and
prevail, with its 150 to 600 KM. The law does not say it either. -/
theorem settled_if_example_alone : Settled weaponInFight fight := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, bareFist, (by simp [fight, bareFist, witness]), ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  simp [weaponInFight, bareFist, witness]

end BihLaw.Findings.Bih2912CrossCheck
