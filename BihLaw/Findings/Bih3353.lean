import BihLaw.Defeasible

/-!
# BIH-3353 (rejected): a person with a firearm at a public gathering in Hercegovačko-neretvanski kanton, 20–100 KM (Zakon o javnom okupljanju čl. 14, 18) vs 500–5.000 KM or prison (Zakon o oružju i municiji čl. 31 st. 5, čl. 65 st. 1 tač. c)

Formalized in MH-2368 from Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08 and 5/17, 5/20 (amendments applied in corpus/).

Modelling choices.
* **One rule stated twice**, by two laws of one Assembly: the ranges do collide for a participant with a firearm (`collide`).
* **The conditions cross.** The law on gatherings bans 'oružje', a class, without naming kinds. The weapons law bans at gatherings only
  'vatrenog, vazdušnog i hladnog oružja' (čl. 31 st. 5; čl. 65 st. 1 tač. c fines the breach of that paragraph). Its own definitions keep gas weapons (čl. 4 'gasno oružje', čl. 6 st. 4 tač. a) apart from these, so a gas pistol at a gathering falls under
  the law on gatherings alone; a firearm at a gathering outside that law, or in a school, falls under the weapons law alone. Neither rule is
  narrower, and the later weapons law prevails (`settled`). A class is compared whole (`docs/method/conflicts.md`, "Two fine ranges for one act").
* **The reading not taken**: compared for firearms, air and cold weapons alone, the rule on gatherings is narrower and earlier, and the conflict is genuine
  (`genuine_if_kinds_divided`).
* **Mitigation** (FBiH Zakon o prekršajima čl. 19) lifts both floors: `mitigated`.
* **'Krivično djelo'.** Čl. 65 stands under 'Krivično djelo' and allows prison up to one year. A prison sentence is outside the range of čl. 18 too;
  the model keeps to fines. If the act is a crime beside the misdemeanour, each has its own sanction (`no_collision_if_two`), and a final conviction
  that covers the misdemeanour ends the misdemeanour proceedings (FBiH Zakon o prekršajima čl. 76 tač. 5). So no reading of that word makes a collision
  that `settled` does not reach. Whether a canton may lay down crimes is not decided here.
-/

namespace BihLaw.Findings.Bih3353

open BihLaw

/-- Where the person is. -/
inductive Place where
  /-- At a public gathering in the sense of the law on gatherings. -/
  | gathering
  /-- At another public, religious or sports gathering. -/
  | otherGathering
  /-- In a school or another place the weapons law lists beside the gatherings. -/
  | listedPlace
  /-- On the way to the public gathering (čl. 14, čl. 18 tač. 3). -/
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
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08", article := "čl. 14, čl. 18 st. 1 tač. 3" }

def weaponsSrc : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20", article := "čl. 31 st. 5, čl. 65 st. 1 tač. c" }

/-- Čl. 18 st. 1: 'Novčanom kaznom od 20 KM do 100 KM kaznit će se za prekršaj: … 3. Ko na javnom okupljanju ili na putu prema mjestu održavanja
javnog okupljanja nosi oružje …(član 14.)'. The person at the gathering and the one on the way are different facts; the rule compared is the first.
Čl. 18 says 'ko', so taking part is no condition. In force 1. 8. 2000 (4/00 of 24. 7. 2000); 13/08 did not touch čl. 14 and 18. -/
def gathering : Norm Case Nat :=
  { source := gatheringSrc
    enacted := 20000801
    scope := fun s => s.place = .gathering
    deontic := .duty fun s c => (s.mitigated = true ∨ 20 ≤ c) ∧ c ≤ 100 }

/-- Čl. 65 st. 1: 'Novčanom kaznom u iznosu od 500,00 do 5000,00 KM ili kaznom zatvora do jedne godine, kaznit će se fizička osoba ako: … c) nosi
oružje na javnim, vjerskim i sportskim okupljanjima, u školama, …(član 31. stav (5))'. Čl. 31 st. 5: 'Zabranjeno je nošenje vatrenog, vazdušnog i
hladnog oružja na javnim, vjerskim i sportskim okupljanjima, …'. Exceptions: a sports weapon for a competition (čl. 31 st. 8), members of agencies
and bodies under their own rules (čl. 2 st. 3). In force 15. 6. 2017 (5/17 of 7. 6. 2017). -/
def weapons : Norm Case Nat :=
  { source := weaponsSrc
    enacted := 20170615
    scope := fun s => s.place ≠ .near ∧ s.kind ≠ .gas
    exceptions :=
      [{ source := { weaponsSrc with article := "čl. 31 st. 8" }, holds := fun s => s.competition = true },
       { source := { weaponsSrc with article := "čl. 2 st. 3" }, holds := fun s => s.service = true }]
    deontic := .duty fun s c => (s.mitigated = true ∨ 500 ≤ c) ∧ c ≤ 5000 }

/-- A participant with a pistol, no mitigating circumstances. -/
def participant : Case :=
  { place := .gathering, participant := true, kind := .firearm, competition := false, service := false, mitigated := false }

/-- The collision exists: no fine is at least 500 KM and at most 100 KM. -/
theorem collide : Collide gathering weapons participant := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨by decide, by decide⟩, ?_⟩, ?_⟩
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
  ⟨not_moreSpecific_of (t := { participant with kind := .gas }) rfl (fun h => h.2 rfl),
    not_moreSpecific_of (t := { participant with place := .listedPlace }) ⟨by decide, by decide⟩ (fun h => Place.noConfusion h)⟩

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
  refine ⟨participant, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, collide.2.1, collide.2.2⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun s h => ⟨?_, h.2⟩, { participant with place := .listedPlace }, ⟨by decide, by decide⟩, fun h => Place.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩
  have hp : s.place = .gathering := h.1
  rw [hp]
  decide

/-- One act breaches one rule: one fine, bounded by both ranges. If the two were separate misdemeanours, čl. 24 of the FBiH Zakon o
prekršajima has a fine fixed for each, and each range bounds its own: `Fines` has one amount for each law. -/
structure Fines where
  gathering : Nat
  weapons : Nat

def gatheringTwo : Norm Case Fines :=
  { source := gathering.source, enacted := gathering.enacted, scope := gathering.scope
    deontic := .duty fun s f => (s.mitigated = true ∨ 20 ≤ f.gathering) ∧ f.gathering ≤ 100 }

def weaponsTwo : Norm Case Fines :=
  { source := weapons.source, enacted := weapons.enacted, scope := weapons.scope, exceptions := weapons.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 500 ≤ f.weapons) ∧ f.weapons ≤ 5000 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Case) : ¬ Collide weaponsTwo gatheringTwo s :=
  fun h => h.2.2 ⟨100, 5000⟩ ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩

end BihLaw.Findings.Bih3353
