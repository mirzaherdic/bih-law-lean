import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2966: a fight with brass knuckles in a public place (Kanton 10 Zakon o javnom redu i miru): at most 500 KM under čl. 5 st. 2 vs up to 600 KM under čl. 6 st. 1 with čl. 2 st. 1 tač. d

Formalized in MH-2847. BIH-2894, 2895, 2912, 2961 and 2966 ask one question and get one answer.

**The law**: Zakon o javnom redu i miru, Narodne novine Hercegbosanske županije 6/23, 7/23 (text in `corpus/`).
* Insolence: 'Tko se na javnom mjestu ponaša na naročito drzak način kaznit će se novčanom kaznom u iznosu od 400,00 KM do 600,00 KM'.
* What that is (čl. 2 st. 1 tač. d): 'grubo vrijeđanje druge osobe ili drugo bezobzirno [ponašanje] kojim se na naročito drzak ili nasilan ili nepristojan način ugrožava sigurnost građana ili kojim se može izazvati osjećanje tjelesne ugroženosti, uznemirenosti ili negodovanje građana, te bezobzirno ponašanje gdje prekršitelj u vršenju prekršaja koristi i sredstva koja predstavljaju posebnu opasnost za napadnutu osobu, objekt ili okolinu (uporaba boksera u tučnjavi, kratkih palica od raznih materijala, željeznih lanaca, razbijanje čaša, boca i drugih rasprskavajućih sredstava) kao i svaka namjerna radnja koja uzrokuje oštećenje tuđe stvari …'. The last limb (damage to things) is not modelled: it is another fact.
* Fights: 'Tko na javnom mjestu drugog udari ili vrši nasilje nad drugim ili sudjeluje u tučnjavi, kaznit će se novčanom kaznom u iznosu od 300,00 KM do 500,00 KM'.
* čl. 5 st. 4 and čl. 6 st. 2 have higher ranges for the same graver forms (in a group of three or more, masked, because of a disability or sex, against a child and so on). Neither names weapons.
  Those cases are left out of both items (`ordinary`).
* čl. 2 st. 1 tač. r, s: 'Tučnjava' is 'uzajamno vršenje nasilja između dvije ili više osoba', 'vršenje nasilja' the use of 'tjelesne ili druge sile'. Tač. b: what counts as a public place.
* Neither item asks by its words that public order be disturbed.

**The federal law**: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25 ("ZP").
* čl. 2 st. 1, 2: a misdemeanour is the breach of a regulation; liability supposes an act ('radnja') a regulation lays down as one.
* čl. 12 st. 3: each body fines breaches of its own regulations; both items are of one canton, so this does not separate them.
* čl. 19: in mitigating circumstances the fine may go below the least one laid down, to 30 KM (čl. 22 st. 4). It never lifts a ceiling.
* čl. 24 st. 1: where one act is several misdemeanours, a fine is fixed for each.

**One misdemeanour, described twice.** The same person, the same blows, the same disturbance; the definition names the fight itself and has the means used
'u vršenju prekršaja', so the weapon is a way of doing it and no second act. Both ranges then bound the one fine. An inference: `no_collision_if_two`.

**Specialis.** The definition of insolence lists different facts: gross insult and other reckless behaviour that endangers or upsets people (first limb), and
reckless behaviour with means of special danger (second limb). Different facts are compared one by one, a class whole (`docs/method`, 'Two fine ranges for one act').
The second limb is a class: brass knuckles in a fight is one of its examples, breaking glasses needs no fight. Compared so, it crosses with the item on fights
(`conflict`). Two other comparisons are open to a court, and no words decide:
* the whole item, with every fight counted as reckless behaviour that endangers or upsets people: the item on fights is then the narrower and prevails
  (`settled_if_every_fight_insolent`). If some fights are not, the conflict stays (`conflict_compared_whole`).
* the example 'brass knuckles in a fight' alone: it is narrower than the item on fights, and the item on insolence prevails (`settled_if_example_alone`).
Unlike in the other four laws the item on insolence has here the higher range, which speaks for the second: the armed fight as the graver case. Against it, čl. 5 has graver forms of its own
(st. 4) and leaves weapons out. 'Nasilan' in the definition speaks for the first.
So the finding stays a candidate.

**Left out.** The offender is an adult acting for themselves. A reprimand or a conditional sentence is no fine and is not modelled. A rule on the misuse of weapons may be met too
if brass knuckles are a weapon; it says nothing on which of these two items governs the fight. A range leaves the amount to the court: the higher one is written as a permission to fine
within it, the lower one as a duty to stay within it (as in BIH-0096).
-/

namespace BihLaw.Findings.Bih2966

/-- What the person does to others. -/
inductive Violence where
  | none
  /-- Takes part in a fight. -/
  | fight
  /-- The other acts the item on fights names: striking another person, violence against another. -/
  | other
  deriving DecidableEq, Repr

/-- One act of one person. -/
structure Case where
  /-- An adult, at fault, acting for themselves. -/
  adult : Bool
  publicPlace : Bool
  /-- None of the graver forms of čl. 5 st. 4 and čl. 6 st. 2. -/
  ordinary : Bool
  violence : Violence
  /-- Uses means of special danger to the object attacked or the surroundings, recklessly (second limb). -/
  dangerousMeans : Bool
  /-- Gross insult, or other reckless behaviour that endangers people or can upset them (first limb). -/
  reckless : Bool
  /-- Mitigating circumstances and no graver consequences (ZP čl. 19). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-! Conduct (`Nat`): the fine imposed for the act, in KM. -/

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- What both items ask for: an adult, a public place and none of the graver forms. -/
def Common (s : Case) : Prop :=
  s.adult = true ∧ s.publicPlace = true ∧ s.ordinary = true

/-- The fine ordered by a range, with mitigation also below it. -/
def Within (lo hi : Nat) (mitigated : Bool) (fine : Nat) : Prop :=
  (lo ≤ fine ∧ fine ≤ hi) ∨ (mitigated = true ∧ 30 ≤ fine ∧ fine ≤ hi)

/-- The item on insolence, through the second limb of the definition (both quoted above): reckless behaviour with means of special danger, in a fight or not.
Range 400 to 600 KM. -/
def insolenceItem : Norm Case Nat :=
  { source := lawSource "čl. 6 st. 1, čl. 2 st. 1 tač. d"
    scope := fun s => Common s ∧ s.dangerousMeans = true
    deontic := .permission fun _ c => 400 ≤ c ∧ c ≤ 600 }

/-- The item on fights (quoted above), with any means or none. Range 300 to 500 KM. -/
def fightItem : Norm Case Nat :=
  { source := lawSource "čl. 5 st. 2"
    scope := fun s => Common s ∧ s.violence ≠ .none
    deontic := .duty fun s c => Within 300 500 s.mitigated c }

/-- An adult strikes with brass knuckles in a fight in the street, without mitigating circumstances. -/
def witness : Case :=
  { adult := true, publicPlace := true, ordinary := true, violence := .fight, dangerousMeans := true, reckless := true, mitigated := false }

/-- The same fight with bare hands: the second limb does not reach it. -/
def bareHands : Case := { witness with dangerousMeans := false, reckless := false }

/-- Glasses smashed in front of others, nobody fights: the item on fights does not reach it. -/
def glasses : Case := { witness with violence := .none }

theorem collide : Collide insolenceItem fightItem witness :=
  ⟨by simp [Norm.applies, Common, insolenceItem, fightItem, witness], by simp [Norm.applies, Common, insolenceItem, fightItem, witness],
    ⟨580, ⟨by decide, by decide⟩, by simp [Within, witness]⟩⟩

theorem insolence_not_narrower : ¬ MoreSpecific insolenceItem fightItem :=
  not_moreSpecific_of (t := glasses) (by simp [Common, insolenceItem, glasses, witness]) (by simp [fightItem, glasses])

theorem fight_not_narrower : ¬ MoreSpecific fightItem insolenceItem :=
  not_moreSpecific_of (t := bareHands) (by simp [Common, fightItem, bareHands, witness]) (by simp [insolenceItem, bareHands])

/-- The witness in words: an adult strikes with brass knuckles in a street fight, without mitigating circumstances. The court may fine 580 KM under the item on insolence, whose definition names this very act; the item on fights stops at 500 KM.
A fight with bare hands falls under the item on fights only, smashing glasses under the second limb only: the conditions cross. -/
theorem conflict : GenuineConflict insolenceItem fightItem :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl insolence_not_narrower fight_not_narrower
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the other comparisons -/

/-- The item on insolence whole, both limbs; `reckless` says whether the first is met. -/
def insolenceWhole : Norm Case Nat :=
  { insolenceItem with scope := fun s => Common s ∧ (s.dangerousMeans = true ∨ s.reckless = true) }

/-- Compared whole, if some fight does not meet the first limb: the conditions still cross. -/
theorem conflict_compared_whole : GenuineConflict insolenceWhole fightItem :=
  ⟨witness,
    ⟨by simp [Norm.applies, Common, insolenceWhole, insolenceItem, fightItem, witness], by simp [Norm.applies, Common, insolenceWhole, insolenceItem, fightItem, witness],
      ⟨580, ⟨by decide, by decide⟩, by simp [Within, witness]⟩⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := glasses) (by simp [Common, insolenceWhole, fightItem, glasses, bareHands, witness]) (by simp [insolenceWhole, fightItem, glasses, bareHands]))
      (not_moreSpecific_of (t := bareHands) (by simp [Common, insolenceWhole, fightItem, glasses, bareHands, witness]) (by simp [insolenceWhole, fightItem, glasses, bareHands]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The item on insolence whole, if every fight, attack or abuse in public is reckless behaviour that endangers or upsets people. -/
def insolenceWithEveryFight : Norm Case Nat :=
  { insolenceItem with scope := fun s => Common s ∧ (s.dangerousMeans = true ∨ s.reckless = true ∨ s.violence ≠ .none) }

/-- Then the item on fights is strictly narrower and prevails: no defect. -/
theorem settled_if_every_fight_insolent : Settled fightItem insolenceWithEveryFight :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inr (Or.inr h.2)⟩,
      glasses, by simp [Common, insolenceWithEveryFight, glasses, witness], by simp [fightItem, glasses]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The example of the definition as a rule of its own: dangerous means in a fight. -/
def exampleAlone : Norm Case Nat :=
  { insolenceItem with scope := fun s => Common s ∧ s.dangerousMeans = true ∧ s.violence = .fight }

/-- Then the item on insolence is strictly narrower and prevails: no defect. -/
theorem settled_if_example_alone : Settled exampleAlone fightItem :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, fun hn => Violence.noConfusion (h.2.2.symm.trans hn)⟩,
      bareHands, by simp [Common, fightItem, bareHands, witness], by simp [exampleAlone, bareHands]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! Two misdemeanours (ZP čl. 24 st. 1): a fine is fixed for each. -/

structure Fines where
  forInsolence : Nat
  forFight : Nat

def insolenceIfTwo : Norm Case Fines :=
  { source := insolenceItem.source, scope := insolenceItem.scope
    deontic := .duty fun s f => Within 400 600 s.mitigated f.forInsolence }

def fightIfTwo : Norm Case Fines :=
  { source := fightItem.source, scope := fightItem.scope
    deontic := .duty fun s f => Within 300 500 s.mitigated f.forFight }

/-- Each range bounds the fine for its own misdemeanour: nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict insolenceIfTwo fightIfTwo :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨400, 300⟩ ⟨Or.inl (by decide), Or.inl (by decide)⟩

end BihLaw.Findings.Bih2966
