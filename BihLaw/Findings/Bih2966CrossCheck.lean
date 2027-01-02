import BihLaw.Defeasible

/-!
# BIH-2966, cross-check (MH-3658)

Second formalization, made from the claim and the articles alone.

Kanton 10: one person fights another in the street and uses brass knuckles. The public order law fines especially
insolent behaviour, whose definition names brass knuckles used in a fight, with 400 to 600 KM, and taking part in a
fight with 300 to 500 KM.
-/

namespace BihLaw.Findings.Bih2966CrossCheck

open BihLaw

/-- Čl. 2 st. 1 tač. b: a public place, a place in view or hearing of one or an act whose consequence comes about in one, or
neither. -/
inductive Place where
  | publicPlace
  | deemed
  | elsewhere
  deriving DecidableEq, Repr

/-- One adult and one event in the canton under the law in force; the act is a misdemeanour and no crime (Zakon o
prekršajima čl. 2 st. 1). -/
structure Case where
  place : Place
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
  /-- Hits another or uses violence on them, without a fight. -/
  attacks : Bool
  /-- Čl. 5 st. 4, čl. 6 st. 2: in a group of three or more, masked, or because of or against the persons named there. -/
  aggravated : Bool

/-- Čl. 2 st. 1 tač. d, ”Naročito drsko ponašanje”: "grubo vrijeđanje druge osobe ili drugo bezobzirno nponašanje kojim se na
naročito drzak ili nasilan ili nepristojan način ugrožava sigurnost građana ili kojim se može izazvati osjećanje tjelesne
ugroženosti, uznemirenosti ili negodovanje građana, te bezobzirno ponašanje gdje prekršitelj u vršenju prekršaja koristi i
sredstva koja predstavljaju posebnu opasnost za napadnutu osobu, objekt ili okolinu (uporaba boksera u tučnjavi, kratkih palica
od raznih materijala, željeznih lanaca, razbijanje čaša, boca i drugih rasprskavajućih sredstava) kao i svaka namjerna radnja
koja uzrokuje oštećenje tuđe stvari s manjom ili neznatnom materijalnom štetom …".
The uses it names are taken as reckless and of special danger, since the law says so; unnamed means ('i slično') are not
modelled. -/
def EspeciallyInsolent (c : Case) : Prop :=
  ((c.grossInsult = true ∨ c.reckless = true) ∧ (c.endangers = true ∨ c.couldAlarm = true)) ∨
    (c.inFight = true ∧ c.dangerousWeapon = true) ∨ c.breaksGlass = true ∨
    c.damages = true

def insolentSource : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article := "čl. 2 st. 1 tač. d; čl. 6 st. 1" }

def fightSource : Source :=
  { insolentSource with article := "čl. 2 st. 1 tač. s; čl. 5 st. 2" }

/-- Čl. 6 st. 1: "Tko se na javnom mjestu ponaša na naročito drzak način kaznit će se novčanom kaznom u iznosu od 400,00 KM
do 600,00 KM." The graver forms (in a group, masked, for or against the persons of čl. 5 st. 4 and čl. 6 st. 2) have ranges of
their own and are exceptions.
Conduct is the fine in KM. The range lets the court fine any amount in it. -/
def insolent : Norm Case Nat where
  source := insolentSource
  scope c := c.place ≠ .elsewhere ∧ EspeciallyInsolent c
  exceptions := [{ source := { insolentSource with article := "čl. 6 st. 2" }, holds := fun c => c.aggravated = true }]
  deontic := .permission fun _ km => 400 ≤ km ∧ km ≤ 600

/-- Čl. 5 st. 2: "Tko na javnom mjestu drugog udari ili vrši nasilje nad drugim ili sudjeluje u tučnjavi, kaznit će se
novčanom kaznom u iznosu od 300,00 KM do 500,00 KM." Čl. 2 st. 1 tač. s: a fight is "uzajamno vršenje nasilja između dvije ili
više osoba", tač. r: violence is the use of bodily "ili druge sile". Unlike the laws of other cantons, neither item names a disturbance of public order as a condition.
Conduct is the fine in KM. The range binds whoever fines. -/
def fight : Norm Case Nat where
  source := fightSource
  scope c := c.place ≠ .elsewhere ∧ (c.inFight = true ∨ c.attacks = true)
  exceptions := [{ source := { fightSource with article := "čl. 5 st. 4" }, holds := fun c => c.aggravated = true }]
  deontic := .duty fun _ km => 300 ≤ km ∧ km ≤ 500

/-- Two people fight in the street and one uses brass knuckles; no group, no mask. -/
def witness : Case :=
  { place := .publicPlace, grossInsult := false, reckless := false, endangers := false, couldAlarm := false,
    inFight := true, dangerousWeapon := true, breaksGlass := false, damages := false, attacks := false,
    aggravated := false }

/-- A fight with bare hands. -/
def bareFist : Case := { witness with dangerousWeapon := false }

/-- No fight and no attack: glasses are smashed in a café before the guests. -/
def glassBreaker : Case := { witness with inFight := false, dangerousWeapon := false, breaksGlass := true }

theorem insolent_applies : insolent.applies witness :=
  ⟨by simp [insolent, EspeciallyInsolent, witness], by simp [insolent, witness]⟩

theorem fight_applies : fight.applies witness :=
  ⟨by simp [fight, witness], by simp [fight, witness]⟩

/-- **The conflict**, where the two items describe one misdemeanour (a reading, see `no_collision_if_two`). The witness
falls under both: the definition of especially insolent behaviour names brass knuckles used in a fight, and the person takes
part in one. The item on insolent behaviour lets the court fine 600 KM, the item on fights stops at 500 KM. The conditions
cross (glasses smashed without a fight; a fight with bare hands), both stand in one act, and no clause says which prevails. -/
theorem conflict : GenuineConflict fight insolent :=
  ⟨witness, ⟨fight_applies, insolent_applies, 600, by decide, by decide⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := bareFist) (by simp [fight, bareFist, witness])
        (by simp [insolent, EspeciallyInsolent, bareFist, witness]))
      (not_moreSpecific_of (t := glassBreaker) (by simp [insolent, EspeciallyInsolent, glassBreaker, witness])
        (by simp [fight, glassBreaker, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- If there are two misdemeanours, each has a fine within its own range (Zakon o prekršajima čl. 24 st. 1: 'novčana kazna
utvrdit će se za svaki pojedini prekršaj') and nothing collides. Not adopted: the definition has the means used 'in
committing a misdemeanour', here the fight itself, so the fight is counted in the insolence. An inference. -/
theorem no_collision_if_two :
    ∃ forInsolence forFight : Nat, (400 ≤ forInsolence ∧ forInsolence ≤ 600) ∧ (300 ≤ forFight ∧ forFight ≤ 500) :=
  ⟨400, 300, by decide, by decide⟩

/-- The ranges meet: a fine of 400 KM keeps to both. They collide only through the amounts above 500 KM that one of them
allows. -/
theorem a_fine_within_both : (400 ≤ 400 ∧ 400 ≤ 600) ∧ (300 ≤ 400 ∧ 400 ≤ 500) := by decide

/-- The item on insolence, if every act under the item on fights were reckless behaviour that endangers people. -/
def insolentWide : Norm Case Nat :=
  { insolent with scope := fun c => insolent.scope c ∨ fight.scope c }

/-- On that reading the item on fights is the narrower one and prevails, with its 300 to 500 KM. The law does not say it. -/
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
prevail, with its 400 to 600 KM. The law does not say it either. -/
theorem settled_if_example_alone : Settled weaponInFight fight := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, bareFist, (by simp [fight, bareFist, witness]), ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  simp [weaponInFight, bareFist, witness]

end BihLaw.Findings.Bih2966CrossCheck
