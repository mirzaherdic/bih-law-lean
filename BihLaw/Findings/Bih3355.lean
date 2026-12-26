import BihLaw.Defeasible

/-!
# BIH-3355 (rejected): a participant with a firearm at a public gathering in Bosansko-podrinjski kanton, 100–300 KM (Zakon o javnom okupljanju čl. 19 st. 1, čl. 33 tač. b) vs 1.000–3.000 KM (weapons law čl. 35 st. 1, čl. 74 st. 1 tač. j)

Formalized in MH-2368 from Službene novine Bosansko-podrinjskog kantona Goražde 11/15 and 10/17, 13/19, 11/21, 16/23 (amendments applied in corpus/).

Modelling choices.
* **One rule stated twice**, by two laws of one Assembly: the ranges do collide for a participant with a firearm (`collide`).
* **The conditions cross.** The law on gatherings bans 'oružje', a class, without naming kinds. The weapons law bans at gatherings only
  'ватреног, ваздушног и хладног оружја' (čl. 35 st. 1). Its own definitions keep gas weapons (čl. 5 tač. 10 'Гасно оружје', čl. 6 category Ц) apart from these, so a gas pistol at a gathering falls under
  the law on gatherings alone; a firearm at a gathering outside that law, or in a school, falls under the weapons law alone. Neither rule is
  narrower, and the later weapons law prevails (`settled`). A class is compared whole (`docs/method/conflicts.md`, "Two fine ranges for one act").
* **The reading not taken**: compared for firearms, air and cold weapons alone, the rule on gatherings is narrower and earlier, and the conflict is genuine
  (`genuine_if_kinds_divided`).
* **Mitigation** (FBiH Zakon o prekršajima čl. 19) lifts both floors: `mitigated`.
-/

namespace BihLaw.Findings.Bih3355

open BihLaw

/-- Where the person is. -/
inductive Place where
  /-- At a public gathering in the sense of the law on gatherings. -/
  | gathering
  /-- At another public, religious or sports gathering. -/
  | otherGathering
  /-- In a school or another place the weapons law lists beside the gatherings. -/
  | listedPlace
  /-- In the immediate vicinity of the gathering (čl. 19 st. 1, čl. 33 tač. b). -/
  | near
  deriving DecidableEq, Repr

/-- Kinds of weapon the weapons law tells apart. -/
inductive Kind where
  | firearm
  | air
  | cold
  /-- A gas pistol or the like. -/
  | gas
  deriving DecidableEq, Repr

/-- A natural person who carries a weapon. -/
structure Case where
  place : Place
  /-- Takes part in the gathering. -/
  participant : Bool
  kind : Kind
  /-- A sports weapon carried for a shooting competition. -/
  competition : Bool
  /-- A person whom the weapons law exempts (čl. 2 st. 3). -/
  service : Bool
  /-- The conditions of čl. 19 of the FBiH Zakon o prekršajima for a fine below the lowest amount are met. -/
  mitigated : Bool
  deriving Repr

def gatheringSrc : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о јавном окупљању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/15", article := "čl. 19 st. 1, čl. 33 tač. b" }

def weaponsSrc : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article := "čl. 35 st. 1, čl. 74 st. 1 tač. j" }

/-- Čl. 33: 'Новчаном казном од 100 КМ до 300 КМ ће се казнити за прекршај физичко лице ако: … б) као учесник јавног окупљања као и лице које се
налази у непосредној близини одржавања јавног окупљања, носи оружје, … (члан 19. став (1))'. The participant and the person near the place are
different facts; the rule compared is the first. In force 18. 12. 2015 (11/15 of 10. 12. 2015). -/
def gathering : Norm Case Nat :=
  { source := gatheringSrc
    enacted := 20151218
    scope := fun s => s.place = .gathering ∧ s.participant = true
    deontic := .duty fun s c => (s.mitigated = true ∨ 100 ≤ c) ∧ c ≤ 300 }

/-- Čl. 74 st. 1: 'Новчаном казном од 1.000,00 до 3.000,00 КМ казниће се за прекршај: … ј) ко поступи противно одредбама члана 35. овог Закона'.
Čl. 35 st. 1: 'Забрањено је ношење ватреног, ваздушног и хладног оружја на јавним окупљањима, у образовним, здравственим и другим јавним
установама, …'. Exceptions: a sports weapon for a competition (čl. 35 st. 3), those who carry weapons under the rules of their service (čl. 2 st. 3).
In force 26. 10. 2017 (10/17 of 18. 10. 2017). -/
def weapons : Norm Case Nat :=
  { source := weaponsSrc
    enacted := 20171026
    scope := fun s => s.place ≠ .near ∧ s.kind ≠ .gas
    exceptions :=
      [{ source := { weaponsSrc with article := "čl. 35 st. 3" }, holds := fun s => s.competition = true },
       { source := { weaponsSrc with article := "čl. 2 st. 3" }, holds := fun s => s.service = true }]
    deontic := .duty fun s c => (s.mitigated = true ∨ 1000 ≤ c) ∧ c ≤ 3000 }

/-- A participant with a pistol, no mitigating circumstances. -/
def participant : Case :=
  { place := .gathering, participant := true, kind := .firearm, competition := false, service := false, mitigated := false }

/-- The collision exists: no fine is at least 1000 KM and at most 300 KM. -/
theorem collide : Collide gathering weapons participant := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨by decide, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [weapons, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact Bool.noConfusion
    · exact Bool.noConfusion
  · intro c ⟨⟨_, h1⟩, h2, _⟩
    rcases h2 with h2 | h2
    · exact Bool.noConfusion h2
    · omega

/-- The conditions cross: a gas pistol at the gathering is outside the weapons ban, a pistol in a school outside the law on gatherings. -/
theorem conditions_cross : ¬ MoreSpecific gathering weapons ∧ ¬ MoreSpecific weapons gathering :=
  ⟨not_moreSpecific_of (t := { participant with kind := .gas }) ⟨rfl, rfl⟩ (fun h => h.2 rfl),
    not_moreSpecific_of (t := { participant with place := .listedPlace }) ⟨by decide, by decide⟩ (fun h => Place.noConfusion h.1)⟩

/-- *Lex posterior*: the later weapons law fines the participant. -/
theorem settled : Settled weapons gathering := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict gathering weapons :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The rule on gatherings for the kinds the weapons law names only. -/
def gatheringSameKinds : Norm Case Nat :=
  { gathering with scope := fun s => gathering.scope s ∧ s.kind ≠ .gas }

/-- Control, the reading not taken: with the class divided by kinds, the special rule is the earlier and the general one the later. -/
theorem genuine_if_kinds_divided : GenuineConflict gatheringSameKinds weapons := by
  refine ⟨participant, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by decide⟩, collide.2.1, collide.2.2⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun s h => ⟨?_, h.2⟩, { participant with place := .listedPlace }, ⟨by decide, by decide⟩, fun h => Place.noConfusion h.1.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩
  have hp : s.place = .gathering := h.1.1
  rw [hp]
  decide

/-- One act breaches one rule: one fine, bounded by both ranges. If the two were separate misdemeanours, čl. 24 of the FBiH Zakon o
prekršajima has a fine fixed for each, and each range bounds its own: `Fines` has one amount for each law. -/
structure Fines where
  gathering : Nat
  weapons : Nat

def gatheringTwo : Norm Case Fines :=
  { source := gathering.source, enacted := gathering.enacted, scope := gathering.scope
    deontic := .duty fun s f => (s.mitigated = true ∨ 100 ≤ f.gathering) ∧ f.gathering ≤ 300 }

def weaponsTwo : Norm Case Fines :=
  { source := weapons.source, enacted := weapons.enacted, scope := weapons.scope, exceptions := weapons.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 1000 ≤ f.weapons) ∧ f.weapons ≤ 3000 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Case) : ¬ Collide weaponsTwo gatheringTwo s :=
  fun h => h.2.2 ⟨300, 3000⟩ ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩

end BihLaw.Findings.Bih3355
