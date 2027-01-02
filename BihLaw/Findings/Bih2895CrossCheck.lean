import BihLaw.Defeasible

/-!
# BIH-2895, cross-check (MH-3658)

Second formalization, made from the claim and the articles alone.

Županija Zapadnohercegovačka: one person fights another in the street and uses brass knuckles. The public order law fines especially
insolent behaviour, whose definition names brass knuckles used in a fight, with 300 to 600 KM, and taking part in a
fight with 400 to 800 KM.
-/

namespace BihLaw.Findings.Bih2895CrossCheck

open BihLaw

/-- Čl. 2 tač. a: a public place, a part of a house or flat deemed one because it is exposed to view or hearing, or neither. -/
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
  /-- Intentionally damages another's thing, with little or slight harm. -/
  damages : Bool
  /-- Attacks another physically or abuses them, without a fight. -/
  attacks : Bool
  /-- Provokes a fight, an attack or abuse. -/
  provokes : Bool
  /-- Helps in a fight of others ('pomaganjem'). -/
  helps : Bool

/-- Čl. 2 tač. c, ”Naročito drsko ponašanje”: "grubo vrijeđanje druge osobe ili drugo bezobzirno ponašanje kojim se ugrožava
sigurnost građana, ili kojim se može izazvati osjećaj tjelesne ugroženosti, uznemirenosti ili negodovanje građana, te
bezobzirno ponašanje gdje prekršitelj u vršenju prekršaja koristi i sredstva koja predstavljaju posebnu opasnost za napadnuti
objekt ili okolinu (uporaba boksera u tuči, kratke palice s ugrađenim olovom ili željezom, željeznim lancem, razbijanje čaša,
boca i drugih rasprskavajućih sredstava), kao i svaka namjerna radnja koja uzrokuje oštećenje tuđe stvari s manjom ili
neznatnom materijalnom štetom".
The uses it names are taken as reckless and of special danger, since the law says so; unnamed means ('i slično') are not
modelled. -/
def EspeciallyInsolent (c : Case) : Prop :=
  ((c.grossInsult = true ∨ c.reckless = true) ∧ (c.endangers = true ∨ c.couldAlarm = true)) ∨
    (c.inFight = true ∧ c.dangerousWeapon = true) ∨ c.breaksGlass = true ∨
    c.damages = true

def insolentSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article := "čl. 2 st. 1 tač. c; čl. 10 st. 1 tač. a" }

def fightSource : Source :=
  { insolentSource with article := "čl. 11 st. 1 tač. a" }

/-- Čl. 10 st. 1 tač. a: "Novčanom kaznom u iznosu od 300,00 do 600,00 KM kaznit će se za prekršaj: a) tko na javnom mjestu
remeti javni red i mir naročito drskim ponašanjem".
Conduct is the fine in KM. The range binds whoever fines. -/
def insolent : Norm Case Nat where
  source := insolentSource
  scope c := c.place ≠ .elsewhere ∧ c.disturbs = true ∧ EspeciallyInsolent c
  deontic := .duty fun _ km => 300 ≤ km ∧ km ≤ 600

/-- Čl. 11 st. 1 tač. a: "Novčanom kaznom u iznosu od 400,00 do 800,00 KM kaznit će se za prekršaj: a) tko na javnom mjestu
remeti javni red i mir izazivanjem, sudjelovanjem ili pomaganjem u tuči, zlostavljanjem ili fizičkim napadom na drugog".
Conduct is the fine in KM. The range lets the court fine any amount in it. -/
def fight : Norm Case Nat where
  source := fightSource
  scope c := c.place ≠ .elsewhere ∧ c.disturbs = true ∧ (c.inFight = true ∨ c.attacks = true ∨ c.provokes = true ∨ c.helps = true)
  deontic := .permission fun _ km => 400 ≤ km ∧ km ≤ 800

/-- Two people fight in the street and one uses brass knuckles. -/
def witness : Case :=
  { place := .publicPlace, disturbs := true, grossInsult := false, reckless := false, endangers := false,
    couldAlarm := false, inFight := true, dangerousWeapon := true, breaksGlass := false, damages := false,
    attacks := false, provokes := false, helps := false }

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
part in one. The item on fights lets the court fine 800 KM, the item on insolent behaviour stops at 600 KM. The conditions
cross (glasses smashed without a fight; a fight with bare hands), both stand in one act, and no clause says which prevails. -/
theorem conflict : GenuineConflict insolent fight :=
  ⟨witness, ⟨insolent_applies, fight_applies, 800, by decide, by decide⟩,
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
    ∃ forInsolence forFight : Nat, (300 ≤ forInsolence ∧ forInsolence ≤ 600) ∧ (400 ≤ forFight ∧ forFight ≤ 800) :=
  ⟨300, 400, by decide, by decide⟩

/-- The ranges meet: a fine of 400 KM keeps to both. They collide only through the amounts above 600 KM that one of them
allows. -/
theorem a_fine_within_both : (300 ≤ 400 ∧ 400 ≤ 600) ∧ (400 ≤ 400 ∧ 400 ≤ 800) := by decide

/-- The item on insolence, if every act under the item on fights were reckless behaviour that endangers people. -/
def insolentWide : Norm Case Nat :=
  { insolent with scope := fun c => insolent.scope c ∨ fight.scope c }

/-- On that reading the item on fights is the narrower one and prevails, with its 400 to 800 KM. The law does not say it. -/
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
prevail, with its 300 to 600 KM. The law does not say it either. -/
theorem settled_if_example_alone : Settled weaponInFight fight := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, bareFist, (by simp [fight, bareFist, witness]), ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  simp [weaponInFight, bareFist, witness]

end BihLaw.Findings.Bih2895CrossCheck
