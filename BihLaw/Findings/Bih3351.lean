import BihLaw.Defeasible

/-!
# BIH-3351: a participant with a weapon at a peaceful assembly in Kanton 10, 100–300 KM (Zakon o mirnom okupljanju čl. 25, 31) vs 1.000–1.500 KM (Zakon o oružju i streljivu čl. 34 st. 6, čl. 75 st. 1 tač. p)

Formalized in MH-2368 from Narodne novine Hercegbosanske županije 5/24 and 7/26.

Modelling choices.
* **One misdemeanour.** Both laws are of one Assembly and forbid the same act of the same person with the same thing: one rule stated twice
  (`docs/method/conflicts.md`, "Two fine ranges for one act"). `no_collision_if_two` shows what the other view gives.
* **What is compared is the rule that fines.** Čl. 25 bans the weapon also for observers, the media and people on the way, but čl. 31 fines only
  the 'sudionik mirnog okupljanja'. `settled_if_bans_compared` shows what comparing the bans gives: the conditions cross and the later law prevails.
* **Weapon.** The law on assemblies does not define 'oružje'. It is read as the canton's weapons law defines it (čl. 3 tač. ff, every firearm and
  other weapon). Čl. 34 st. 6 bans 'oružja' without naming kinds, so the class is the same in both. The situation type carries it as `weapon`.
* **Priority.** The rule on assemblies is strictly narrower and earlier; the weapons law is general and later. The two rules of order point
  opposite ways. Čl. 4 st. 1 of the weapons law ('samo po odredbama ovog zakona') says when a weapon may be carried; it is no clause on contrary laws.
* **Mitigation.** FBiH Zakon o prekršajima čl. 19 allows a fine below the lowest amount in mitigating circumstances: `mitigated` lifts both floors.
-/

namespace BihLaw.Findings.Bih3351

open BihLaw

/-- Where the person is. -/
inductive Place where
  /-- At a peaceful assembly ('mirno okupljanje'), which is a public gathering. -/
  | assembly
  /-- At another public, religious or sports gathering. -/
  | otherGathering
  /-- In a school, health or public institution, a restaurant, or a place with the ban displayed (čl. 34 st. 6). -/
  | listedPlace
  /-- On the way to a peaceful assembly. -/
  | onTheWay
  deriving DecidableEq, Repr

/-- A natural person. -/
structure Case where
  place : Place
  /-- A 'sudionik': organiser, leader, steward or person attending (čl. 2 tač. f, čl. 21 st. 1). -/
  participant : Bool
  /-- Carries a weapon (weapons law čl. 3 tač. ff). -/
  weapon : Bool
  /-- Carries it for a sports shooting competition. -/
  competition : Bool
  /-- A soldier, police officer or other person of čl. 5 of the weapons law who carries it under special rules. -/
  service : Bool
  /-- The conditions of čl. 19 of the FBiH Zakon o prekršajima for a fine below the lowest amount are met. -/
  mitigated : Bool
  deriving Repr

def gatheringSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o mirnom okupljanju"
    gazette := "Narodne novine Hercegbosanske županije 5/24", article := "čl. 25, čl. 31" }

def weaponsSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 7/26", article := "čl. 34 st. 6, čl. 75 st. 1 tač. p" }

/-- Čl. 31: 'Novčanom kaznom od 100,00 KM do 300,00 KM kaznit će se za prekršaj fizička osoba sudionik mirnog okupljanja ako postupi suprotno
… članku 25. ovog Zakona.' Čl. 25: 'Sudionicima mirnog okupljanja, … zabranjeno je nošenje oružja'.

Conditions encoded: at a peaceful assembly, a participant, with a weapon. The other objects of čl. 25 (dangerous objects, alcohol) are different
facts and no part of this rule. In force 17. 7. 2024 (čl. 34; 5/24 of 9. 7. 2024). -/
def gathering : Norm Case Nat :=
  { source := gatheringSrc
    enacted := 20240717
    scope := fun s => s.place = .assembly ∧ s.participant = true ∧ s.weapon = true
    deontic := .duty fun s c => (s.mitigated = true ∨ 100 ≤ c) ∧ c ≤ 300 }

/-- Čl. 75 st. 1 tač. p: 'Novčanom kaznom od 1000,00 KM do 1.500,00 KM kaznit će se fizička osoba za prekršaj, ako: … nosi oružje na javnim,
vjerskim i športskim okupljanjima, te u odgojno - obrazovnim ustanovama, …'. Čl. 34 st. 6: 'Zabranjeno je nošenje oružja na javnim, vjerskim i
športskim okupljanjima, osim u svrhu športskog streljačkog natjecanja, …'.

Conditions encoded: a weapon at any gathering or listed place. Exceptions: the shooting competition (čl. 34 st. 6) and those who carry weapons
under special rules (čl. 5). In force 19. 5. 2026 (čl. 93; 7/26 of 11. 5. 2026). -/
def weapons : Norm Case Nat :=
  { source := weaponsSrc
    enacted := 20260519
    scope := fun s => s.place ≠ .onTheWay ∧ s.weapon = true
    exceptions :=
      [{ source := { weaponsSrc with article := "čl. 34 st. 6" }, holds := fun s => s.competition = true },
       { source := { weaponsSrc with article := "čl. 5" }, holds := fun s => s.service = true }]
    deontic := .duty fun s c => (s.mitigated = true ∨ 1000 ≤ c) ∧ c ≤ 1500 }

/-- A protester with a pistol at an assembly in Livno, no mitigating circumstances. -/
def protester : Case :=
  { place := .assembly, participant := true, weapon := true, competition := false, service := false, mitigated := false }

theorem weapons_applies {s : Case} (h : weapons.scope s) (hc : s.competition = false) (hs : s.service = false) : weapons.applies s := by
  refine ⟨h, fun e he => ?_⟩
  simp only [weapons, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [hc]
  · simp [hs]

/-- No fine is at least 1.000 KM and at most 300 KM. -/
theorem collide : Collide gathering weapons protester :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    weapons_applies ⟨by decide, rfl⟩ rfl rfl,
    fun c ⟨⟨_, h1⟩, h2, _⟩ => by
      rcases h2 with h2 | h2
      · exact Bool.noConfusion h2
      · omega⟩

/-- The rule on assemblies is strictly narrower: a weapon at a football match falls under the weapons law alone. -/
theorem more_specific : MoreSpecific gathering weapons :=
  ⟨fun s ⟨hp, _, hw⟩ => ⟨by rw [hp]; decide, hw⟩,
    { protester with place := .otherGathering }, ⟨by decide, rfl⟩, fun h => Place.noConfusion h.1⟩

theorem unsettled : ¬ Settled gathering weapons ∧ ¬ Settled weapons gathering :=
  unsettled_specialis_posterior ⟨rfl, rfl, more_specific⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Witness: a person takes part in a peaceful assembly with a pistol, not for a competition and not on duty, and nothing mitigates. Čl. 31 of
the law on assemblies caps the fine at 300 KM, čl. 75 of the weapons law starts it at 1.000 KM. The earlier law is the special one, the general
one the later, so no rule of order decides. -/
theorem conflict : GenuineConflict gathering weapons := ⟨protester, collide, unsettled⟩

/-- The ban of čl. 25 as a whole, as if it carried the fine for everyone it names: also people on the way. -/
def gatheringBan : Norm Case Nat :=
  { gathering with scope := fun s => ((s.place = .assembly ∧ s.participant = true) ∨ s.place = .onTheWay) ∧ s.weapon = true }

/-- Control: if the bans are compared whole instead of the rules that fine, the conditions cross and the later weapons law prevails. -/
theorem settled_if_bans_compared : Settled weapons gatheringBan := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact (h.2.2.1 { protester with place := .onTheWay } ⟨Or.inr rfl, rfl⟩).1 rfl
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
    deontic := .duty fun s f => (s.mitigated = true ∨ 1000 ≤ f.weapons) ∧ f.weapons ≤ 1500 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Case) : ¬ Collide weaponsTwo gatheringTwo s :=
  fun h => h.2.2 ⟨300, 1500⟩ ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩

end BihLaw.Findings.Bih3351
