import BihLaw.Defeasible

/-!
# BIH-3352: a participant with a weapon at a public event in Kanton 10, 300–1.500 KM (Zakon o javnim priredbama čl. 15 st. 1, čl. 20 tač. b) vs 1.000–1.500 KM (Zakon o oružju i streljivu čl. 34 st. 6, čl. 75 st. 1 tač. p)

Formalized in MH-2852 from Narodne novine Hercegbosanske županije 5/24 and 7/26, by the rule of MH-2368 for a weapon at a gathering
(`docs/method/conflicts--fines-and-penalties.md`, "Two fine ranges for one act").

Modelling choices.
* **One misdemeanour.** Both laws are of one Assembly and forbid the same act of the same person with the same thing: one rule stated twice.
  `no_collision_if_two` shows what the other view gives.
* **A permission against a duty.** The ranges overlap (1.000 to 1.500 KM), so two duties would not collide (`ranges_overlap`). The law on events lets the court
  fine 500 KM; the weapons law forbids a fine that low.
* **A public event is a public gathering.** Čl. 4 st. 1 of the law on events calls it an 'okupljanje osoba', and čl. 5 st. 1 its place a 'javno mjesto'.
* **What is compared is the rule that fines.** Čl. 15 st. 1 bans the weapon also for people on the way, but čl. 20 tač. b fines who acts 'kao sudionik javne
  priredbe'. `settled_if_bans_compared` shows what comparing the bans gives. Pyrotechnics and other objects are different facts and left out. A steward with a
  weapon has an item of their own (čl. 19 tač. c, 150 to 1.500 KM) and is left out.
* **Weapon.** The law on events does not define 'oružje'. It is read as in the canton's weapons law (čl. 3 tač. ff); čl. 34 st. 6 bans 'oružja' without naming
  kinds, so the class is the same in both. 'Nošenje' has its ordinary sense, with or without papers (čl. 34 st. 1, čl. 75 st. 1 tač. o).
* **Priority.** The rule on events is strictly narrower and earlier; the weapons law is general and later. The two rules of order point opposite ways. Čl. 4 st. 1 of
  the weapons law ('samo po odredbama ovog zakona') says when a weapon may be carried; it is no clause on contrary laws.
* **Mitigation.** FBiH Zakon o prekršajima čl. 19 allows a fine below the lowest amount in mitigating circumstances: `mitigated` lifts both floors, and then
  nothing collides (`no_collision_if_mitigated`). The least fine of that law (30 KM, čl. 22 st. 4) binds both alike and is left out.
-/

namespace BihLaw.Findings.Bih3352

open BihLaw

/-- Where the person is. -/
inductive Place where
  /-- At a public event ('javna priredba'), which is a public gathering. -/
  | event
  /-- At another public, religious or sports gathering. -/
  | otherGathering
  /-- In a school, health or public institution, a restaurant, or a place with the ban displayed (čl. 34 st. 6). -/
  | listedPlace
  /-- On the way to a public event. -/
  | onTheWay
  deriving DecidableEq, Repr

/-- A natural person. -/
structure Case where
  place : Place
  /-- A 'sudionik javne priredbe' who is no steward. -/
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

def eventSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnim priredbama"
    gazette := "Narodne novine Hercegbosanske županije 5/24", article := "čl. 15 st. 1, čl. 20 tač. b" }

def weaponsSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 7/26", article := "čl. 34 st. 6, čl. 75 st. 1 tač. p" }

/-- Čl. 20: 'Novčanom kaznom od 300,00 KM do 1.500,00 KM kaznit će se za prekršaj fizička osoba ako: … b) kao sudionik javne priredbe postupi suprotno
odredbama članka 15. ovog Zakona.' Čl. 15 st. 1: 'Sudionicima javne priredbe, kao i osobama koje se kreću prema mjestu održavanja javne priredbe, zabranjeno je
nositi oružje, …'.

Conditions encoded: at a public event, a participant, with a weapon. In force 17. 7. 2024 (čl. 22; 5/24 of 9. 7. 2024). -/
def event : Norm Case Nat :=
  { source := eventSrc
    enacted := 20240717
    scope := fun s => s.place = .event ∧ s.participant = true ∧ s.weapon = true
    deontic := .permission fun s c => (s.mitigated = true ∨ 300 ≤ c) ∧ c ≤ 1500 }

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

/-- A visitor with a pistol at a concert for profit in Livno, no mitigating circumstances. -/
def visitor : Case :=
  { place := .event, participant := true, weapon := true, competition := false, service := false, mitigated := false }

theorem weapons_applies {s : Case} (h : weapons.scope s) (hc : s.competition = false) (hs : s.service = false) : weapons.applies s := by
  refine ⟨h, fun e he => ?_⟩
  simp only [weapons, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [hc]
  · simp [hs]

/-- A fine of 500 KM is allowed by the law on events and below the floor of the weapons law. -/
theorem collide : Collide event weapons visitor :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    weapons_applies ⟨by decide, rfl⟩ rfl rfl,
    500, ⟨Or.inr (by decide), by decide⟩, fun ⟨h, _⟩ => by
      rcases h with h | h
      · exact Bool.noConfusion h
      · exact absurd h (by decide)⟩

/-- The rule on events is strictly narrower: a weapon at a football match falls under the weapons law alone. -/
theorem more_specific : MoreSpecific event weapons :=
  ⟨fun s ⟨hp, _, hw⟩ => ⟨by rw [hp]; decide, hw⟩,
    { visitor with place := .otherGathering }, ⟨by decide, rfl⟩, fun h => Place.noConfusion h.1⟩

theorem unsettled : ¬ Settled event weapons ∧ ¬ Settled weapons event :=
  unsettled_specialis_posterior ⟨rfl, rfl, more_specific⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Witness: a person visits a concert held for profit with a pistol, not for a competition and not on duty, and nothing mitigates. Čl. 20 of the law on events lets
the court fine them 500 KM, čl. 75 of the weapons law starts at 1.000 KM. The earlier law is the special one, the general one the later, so no rule of order
decides. -/
theorem conflict : GenuineConflict event weapons := ⟨visitor, collide, unsettled⟩

/-! ## Controls -/

/-- The ranges overlap: a fine of 1.200 KM keeps both, so the clash is of a permission with a duty and not of two duties. -/
theorem ranges_overlap (s : Case) : ((s.mitigated = true ∨ 300 ≤ 1200) ∧ 1200 ≤ 1500) ∧ ((s.mitigated = true ∨ 1000 ≤ 1200) ∧ 1200 ≤ 1500) :=
  ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩

/-- With mitigating circumstances nothing collides: both floors are lifted and the ceiling is the same. -/
theorem no_collision_if_mitigated {s : Case} (h : s.mitigated = true) : ¬ Collide event weapons s :=
  fun ⟨_, _, _, ⟨_, h1⟩, hn⟩ => hn ⟨Or.inl h, h1⟩

/-- The ban of čl. 15 st. 1 as a whole, as if it carried the fine for everyone it names: also people on the way. -/
def eventBan : Norm Case Nat :=
  { event with scope := fun s => ((s.place = .event ∧ s.participant = true) ∨ s.place = .onTheWay) ∧ s.weapon = true }

/-- If the bans are compared whole instead of the rules that fine, the conditions cross and the later weapons law prevails. -/
theorem settled_if_bans_compared : Settled weapons eventBan := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact (h.2.2.1 { visitor with place := .onTheWay } ⟨Or.inr rfl, rfl⟩).1 rfl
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

/-- If the two were separate misdemeanours, čl. 24 of the FBiH Zakon o prekršajima has a fine fixed for each, and each range bounds its own. -/
structure Fines where
  event : Nat
  weapons : Nat

def eventTwo : Norm Case Fines :=
  { source := event.source, enacted := event.enacted, scope := event.scope
    deontic := .duty fun s f => (s.mitigated = true ∨ 300 ≤ f.event) ∧ f.event ≤ 1500 }

def weaponsTwo : Norm Case Fines :=
  { source := weapons.source, enacted := weapons.enacted, scope := weapons.scope, exceptions := weapons.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 1000 ≤ f.weapons) ∧ f.weapons ≤ 1500 }

/-- The permission to fix the fine for the event misdemeanour at 500 KM leaves the other fine free, so it can be joined with a lawful one. -/
theorem no_collision_if_two (s : Case) :
    ¬ Collide weaponsTwo eventTwo s ∧
      ∃ f : Fines, f.event = 500 ∧ ((s.mitigated = true ∨ 1000 ≤ f.weapons) ∧ f.weapons ≤ 1500) :=
  ⟨fun h => h.2.2 ⟨500, 1200⟩ ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩,
    ⟨500, 1200⟩, rfl, Or.inr (by decide), by decide⟩

end BihLaw.Findings.Bih3352
