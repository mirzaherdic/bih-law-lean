import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1687: public road not kept safe, responsible person fined 500–1.000 KM (čl. 232 st. 1 tač. 1, st. 2) vs 100–300 KM (čl. 233 st. 1 tač. 1, st. 2)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1248.

Modelling choices.
* Čl. 4 st. 1: 'preduzeća i javne službe koje održavaju javne puteve, ili im je povjereno održavanje javnih puteva, moraju ih održavati tako da se na
  njima u svim uvjetima može odvijati siguran i nesmetan saobraćaj.' Čl. 11 st. 1: 'Putevi … moraju se projektirati, izgrađivati, opremati i održavati
  tako da odgovaraju svojoj namjeni i zahtjevima sigurnosti saobraćaja.' For a public road left unsafe by the company that maintains it the act
  states one duty twice; one omission, one misdemeanour (on two: `no_collision_if_two`).
* The fine is that of the responsible person: st. 2 of each article punishes 'odgovorno lice u preduzeću, drugom pravnom licu ili drugom organu' for
  the offence of st. 1. The company's own ranges (2.000 to 10.000 and 1.000 to 8.000 KM) overlap and are not modelled.
* 'Ne projektuje, ne izgrađuje, ne oprema i ne održava' is read as four breaches, each enough: čl. 11 st. 1 imposes four duties, which as a rule fall
  on different companies. Read as asking for all four together, the point would reach only a company that designed, built, equipped and maintains
  the road, and failed in each.
* **The conditions cross.** Čl. 232 tač. 1 covers public roads, also when traffic is only obstructed ('nesmetan') or when maintenance is not organised
  and checked; čl. 233 tač. 1 covers all roads, uncategorised ones too (čl. 9 tač. 10), and their design, building and equipment.
* With only the rules on maintenance compared, the conditions still cross if a road on which traffic is obstructed but safe can answer its
  purpose (`conflict_maintenance_only`); if 'namjena' takes in the free flow of traffic, čl. 232 is narrower by the kind of road and prevails
  (`settled_if_purpose_includes_flow`). The text does not say which; this is the finding's main doubt.
* A range bounds the court or the officer who issues the order, and leaves the amount within it to them. As in BIH-0096 the higher fine is
  the permission, the lower the duty; the amount used lies above the lower ceiling, so a rule on mitigation (left to the entity or Brčko
  law of the court, state Zakon o prekršajima čl. 8 st. 2) does not reach it.
-/

namespace BihLaw.Findings.Bih1687

open BihLaw

/-- The state of a road and the work of the company in charge of it. -/
structure Case where
  /-- A public road (čl. 9 tač. 13); otherwise an uncategorised one. -/
  publicRoad : Bool
  /-- Badly maintained: not safe for traffic. -/
  unsafeUpkeep : Bool
  /-- Badly maintained: traffic is obstructed. -/
  obstructedUpkeep : Bool
  /-- Badly maintained: the road does not answer its purpose ('namjena'). -/
  unfitUpkeep : Bool
  /-- Maintenance and the state of the road, its signs and equipment are not organised and permanently checked (čl. 4 st. 2). -/
  noControl : Bool
  /-- Designed, built or equipped contrary to its purpose or to safety. -/
  badlyBuilt : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 232 st. 1 tač. 1 with st. 2: 'ne održava javne puteve za siguran i nesmetan saobraćaj ili ne organizira i trajno kontrolira stanje i
održavanje javnih puteva, objekata, saobraćajne signalizacije i opreme na putevima (član 4.);', 'Za prekršaj iz stava (1) kaznit će se novčanom kaznom
u iznosu od 500,00 KM do 1.000,00 KM odgovorno lice …'. Conditions encoded: a public road, not kept safe or free for traffic, or not checked.
Allowed: 500 to 1.000 KM. -/
def publicRoads : Norm Case Nat :=
  { source := src "čl. 232 st. 1 tač. 1, st. 2"
    scope := fun s => s.publicRoad = true ∧ (s.unsafeUpkeep = true ∨ s.obstructedUpkeep = true ∨ s.noControl = true)
    deontic := .permission fun _ c => 500 ≤ c ∧ c ≤ 1000 }

/-- Čl. 233 st. 1 tač. 1 with st. 2: 'ne projektuje, ne izgrađuje, ne oprema i ne održava puteve tako da odgovaraju svojoj namjeni i sigurnosti
saobraćaja (član 11. stav (1));', 'Za prekršaj iz stava (1) kaznit će se novčanom kaznom u iznosu od 100,00 KM do 300,00 KM i odgovorno lice …'.
Conditions encoded: any road, designed, built, equipped or maintained contrary to its purpose or to safety. Compliant: 100 to 300 KM. -/
def allRoads : Norm Case Nat :=
  { source := src "čl. 233 st. 1 tač. 1, st. 2"
    scope := fun s => s.badlyBuilt = true ∨ s.unsafeUpkeep = true ∨ s.unfitUpkeep = true
    deontic := .duty fun _ c => 100 ≤ c ∧ c ≤ 300 }

/-- A public road with deep potholes, otherwise in order. -/
def potholes : Case :=
  { publicRoad := true, unsafeUpkeep := true, obstructedUpkeep := false, unfitUpkeep := false, noControl := false, badlyBuilt := false }

/-- A public road whose maintenance is not checked, though it is safe: čl. 232 only. -/
def unchecked : Case := { potholes with unsafeUpkeep := false, noControl := true }

/-- An uncategorised road with potholes: čl. 233 only. -/
def forestRoad : Case := { potholes with publicRoad := false }

/-- A public road on which traffic is obstructed but safe. -/
def obstructed : Case := { potholes with unsafeUpkeep := false, obstructedUpkeep := true }

theorem collide : Collide publicRoads allRoads potholes :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
    700, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: the company entrusted with a regional road leaves deep potholes in it, so that it is not safe. For its responsible
person čl. 232 st. 2 sets 500 to 1.000 KM and čl. 233 st. 2 100 to 300 KM. 700 KM is allowed by the first and above the ceiling of the second; no
amount lies in both ranges. One act, no clause on priority, and each point has cases the other lacks. -/
theorem conflict : GenuineConflict publicRoads allRoads :=
  ⟨potholes, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unchecked) ⟨rfl, Or.inr (Or.inr rfl)⟩
        (fun h => by rcases h with h | h | h <;> exact Bool.noConfusion h))
      (not_moreSpecific_of (t := forestRoad) (Or.inr (Or.inl rfl)) (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- No amount honours both ranges. -/
theorem ranges_disjoint (c : Nat) : ¬ ((500 ≤ c ∧ c ≤ 1000) ∧ (100 ≤ c ∧ c ≤ 300)) := by omega

/-! ## Only the rules on maintenance compared -/

/-- Čl. 232 st. 1 tač. 1, first limb alone. -/
def publicUpkeep : Norm Case Nat :=
  { publicRoads with scope := fun s => s.publicRoad = true ∧ (s.unsafeUpkeep = true ∨ s.obstructedUpkeep = true) }

/-- Čl. 233 st. 1 tač. 1, 'ne održava' alone. -/
def allUpkeep : Norm Case Nat :=
  { allRoads with scope := fun s => s.unsafeUpkeep = true ∨ s.unfitUpkeep = true }

theorem conflict_maintenance_only : GenuineConflict publicUpkeep allUpkeep :=
  ⟨potholes,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      700, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := obstructed) ⟨rfl, Or.inr rfl⟩
        (fun h => by rcases h with h | h <;> exact Bool.noConfusion h))
      (not_moreSpecific_of (t := forestRoad) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- 'Ne održava' of čl. 233, with a road on which traffic is obstructed counted as not answering its purpose. -/
def allUpkeepFlow : Norm Case Nat :=
  { allRoads with scope := fun s => s.unsafeUpkeep = true ∨ s.unfitUpkeep = true ∨ s.obstructedUpkeep = true }

/-- On that reading, and with only maintenance compared, čl. 232 is narrower by the kind of road and prevails. -/
theorem settled_if_purpose_includes_flow : Settled publicUpkeep allUpkeepFlow :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.elim Or.inl (fun h => Or.inr (Or.inr h)), forestRoad, Or.inl rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With one fact alone on both sides, a road not kept safe, čl. 232 is narrower by the kind of road and prevails whatever 'namjena' means
(added in the cross-check, MH-1509). -/
theorem settled_if_unsafe_alone :
    Settled { publicRoads with scope := fun s => s.publicRoad = true ∧ s.unsafeUpkeep = true }
      { allRoads with scope := fun s => s.unsafeUpkeep = true } :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, forestRoad, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two misdemeanours

State Zakon o prekršajima (41/07 to 65/20) čl. 21 st. 1: 'Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana
kazna bit će utvrđena za svaki pojedini prekršaj …'. It presupposes several misdemeanours. Read as breaches of two
rules, čl. 4 and čl. 11 st. 1, the points would each bound their own fine; the finding rests on reading them as one duty stated twice. -/

/-- A fine fixed for one of two misdemeanours: `underHigher` tells which point it is fixed under. -/
structure Fixing where
  underHigher : Bool
  amount : Nat

/-- The higher fine, bounding only the fine for its own misdemeanour. -/
def higherIfTwo : Norm Case Fixing :=
  { source := publicRoads.source
    scope := publicRoads.scope
    deontic := .permission fun _ f => f.underHigher = true ∧ 500 ≤ f.amount ∧ f.amount ≤ 1000 }

/-- The lower one, bounding only the fine for its own misdemeanour. -/
def lowerIfTwo : Norm Case Fixing :=
  { source := allRoads.source
    scope := allRoads.scope
    deontic := .duty fun _ f => f.underHigher = false → 100 ≤ f.amount ∧ f.amount ≤ 300 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide higherIfTwo lowerIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1687
