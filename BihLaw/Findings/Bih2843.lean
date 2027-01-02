import BihLaw.Defeasible

/-!
# BIH-2843 (rejected): a person who fishes with explosives or poison, 200–1.000 KM (FBiH Zakon o slatkovodnom ribarstvu čl. 46 st. 1 tač. 1 and 3, čl. 55 st. 1) vs 2.000–5.000 KM (FBiH Zakon o zaštiti prirode čl. 119 st. 2, čl. 232 st. 1)

Formalized in MH-2008 from Službene novine Federacije BiH 64/04, 10/25 and 66/13, 10/25 (amendments applied in corpus/).

Modelling choices.
* **One rule stated twice**, by two laws of one Parliament: no explosives or poison for catching animals. For a protected fish the ranges have no common amount (`collide`).
* **The conditions cross**, as in BIH-2839. The fishing law fines explosives 'i drugim rasprskavajućim sredstvima' for every fish in a fishing water. Čl. 232
  fines means that do not choose when used on 'zaštićenih životinja', and means that **can** cause local disappearance or serious disturbance. Not
  every fish is protected (čl. 119 st. 1 'zaštićenih … ribolovnih vrsta'), so a small charge thrown at unprotected fish in a large lake falls under the fishing law
  alone; explosives in a water that is no fishing water (a fishpond, čl. 3), or for another protected animal, under čl. 232 alone. A class ('riba') is compared whole.
  The law on fishing is the earlier one and the fine of čl. 232 is from 10/25, so *lex posterior* decides. This is an inference, no clause.
* **Dates.** The fishing law is of 64/04 (20. 11. 2004, in force on the eighth day, 28. 11. 2004); 10/25 left čl. 46 and 55 alone; the amounts of čl. 232 are from 10/25 čl. 75 (issue of 12. 2. 2025, in force on the
  eighth day, 20. 2. 2025).
* **Mitigation** (FBiH Zakon o prekršajima 63/14, 19/25, čl. 19) lifts the lowest amounts: `mitigated`.
* **The reading not taken** (`genuine_if_list_decides`): čl. 119 st. 2 names explosives and poison; if that list alone decided, or if every charge could seriously
  disturb a population, the fishing law would be special and earlier, and the conflict genuine.
* **The crime.** KZ FBiH čl. 320 st. 1 punishes fishing with explosives or poison as a crime. After a conviction for it the misdemeanour proceedings end (Zakon o
  prekršajima čl. 76 tač. 5). The fines compared here are those of misdemeanour proceedings.
-/

namespace BihLaw.Findings.Bih2843

open BihLaw

/-- What is used to catch the animal. -/
inductive Means where
  /-- 'Eksploziv' and other bursting means (čl. 46 st. 1 tač. 1). -/
  | explosive
  /-- Chemical and other means that kill, poison or stun (čl. 46 st. 1 tač. 3). -/
  | poison
  /-- A rod, a selective means. -/
  | rod
  deriving DecidableEq, Repr

/-- A natural person ('građanin i ribič') who catches an animal living in water. -/
structure Case where
  fish : Bool
  /-- A fishing water (čl. 2, 3): not a fishpond, a protected part of nature or a drinking-water reservoir. -/
  fishingWater : Bool
  /-- 'Zaštićena' under the nature law (čl. 8, 109, 117): declared so by the minister, or by a treaty. -/
  protectedSpecies : Bool
  means : Means
  /-- It averts an immediate danger to life, health or property (nature law čl. 7). -/
  danger : Bool
  /-- The conditions of čl. 19 of the FBiH Zakon o prekršajima for a fine below the lowest amount are met. -/
  mitigated : Bool
  deriving Repr

def fishingSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu"
    gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article := "čl. 46 st. 1 tač. 1 and 3, čl. 55 st. 1" }

def natureSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article := "čl. 119 st. 2, čl. 232 st. 1" }

/-- The effect čl. 232 asks for, a matter of degree: čl. 119 st. 2 gives no measure for 'ozbiljno'. -/
def serious : OpenTerm Case :=
  { term := "mogu prouzročiti lokalno nestajanje ili ozbiljno uznemiravanje populacije vrsta"
    source := natureSrc
    decidedBy := "the misdemeanour court, or the inspector who issues the misdemeanour order"
    why := "the law gives no measure for when a means can seriously disturb a population; it depends on the means, the place and the species" }

/-- Čl. 55 st. 1: 'Novčanom kaznom od 200,00 KM do 1.000,00 KM kazniće se za prekršaj građanin i ribič, ako: … ako postupi suprotno članu 46. tač. 1, 2,
3, …'. Čl. 46 st. 1: 'Na ribolovnom području i drugoj ribolovnoj vodi zabranjeno je: loviti ribu eksplozivom i drugim rasprskavajućim sredstvima; …
hemijskim i drugim sredstvima koja ubijaju i truju ili omamljuju ribu'.

Conditions encoded: fish, a fishing water, explosives or poison. -/
def fishing : Norm Case Nat :=
  { source := fishingSrc
    enacted := 20041128
    scope := fun s => s.fish = true ∧ s.fishingWater = true ∧ s.means ≠ .rod
    deontic := .duty fun s c => (s.mitigated = true ∨ 200 ≤ c) ∧ c ≤ 1000 }

/-- Čl. 232 st. 1: 'Novčanom kaznom u iznosu od 2000 KM do 5000 KM kaznit će se fizičko lice, …, ako: … upotrebljava neselektivna sredstva hvatanja i
ubijanja zaštićenih životinja te sredstva koja mogu prouzročiti lokalno nestajanje ili ozbiljno uznemiravanje populacije vrsta (čl. 119.)'.

Conditions encoded: a means that does not choose (explosives, poison) used on a protected animal, or a means with the effect named. Exception: čl. 7. -/
def nature : Norm Case Nat :=
  { source := natureSrc
    enacted := 20250220
    scope := fun s => (s.means ≠ .rod ∧ s.protectedSpecies = true) ∨ serious.Holds s
    exceptions := [{ source := { natureSrc with article := "čl. 7" }, holds := fun s => s.danger = true }]
    deontic := .duty fun s c => (s.mitigated = true ∨ 2000 ≤ c) ∧ c ≤ 5000 }

/-- A person throws explosives into a river to catch fish of a protected species; nothing mitigates. -/
def dynamite : Case :=
  { fish := true, fishingWater := true, protectedSpecies := true, means := .explosive, danger := false, mitigated := false }

theorem no_common_fine (c : Nat) : ¬ (((dynamite.mitigated = true ∨ 200 ≤ c) ∧ c ≤ 1000) ∧ (dynamite.mitigated = true ∨ 2000 ≤ c) ∧ c ≤ 5000) := by
  intro ⟨⟨_, h1⟩, h2, _⟩
  rcases h2 with h2 | h2
  · exact Bool.noConfusion h2
  · omega

theorem fishing_applies : fishing.applies dynamite := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩

/-- The collision exists: no fine is at most 1.000 KM and at least 2.000 KM. -/
theorem collide : Collide fishing nature dynamite :=
  ⟨fishing_applies, ⟨Or.inl ⟨by decide, rfl⟩, fun e he => by
    simp only [nature, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion⟩, no_common_fine⟩

/-- The fishing law is not the narrower one, as soon as some use of its means on unprotected fish cannot seriously disturb a population. -/
theorem not_narrower (h : ∃ s, fishing.scope s ∧ s.protectedSpecies = false ∧ ¬ serious.Holds s) : ¬ MoreSpecific fishing nature := by
  obtain ⟨s, hs, hp, hn⟩ := h
  refine not_moreSpecific_of hs fun hx => ?_
  rcases hx with ⟨_, hx⟩ | hx
  · rw [hp] at hx; exact Bool.noConfusion hx
  · exact hn hx

/-- Nor is the nature law: explosives for protected fish in a water that is no fishing water. -/
theorem nature_not_narrower : ¬ MoreSpecific nature fishing :=
  not_moreSpecific_of (t := { dynamite with fishingWater := false }) (Or.inl ⟨by decide, rfl⟩) fun h => Bool.noConfusion h.2.1

/-- *Lex posterior*: the later fine of the nature law applies. -/
theorem settled (h : ∃ s, fishing.scope s ∧ s.protectedSpecies = false ∧ ¬ serious.Holds s) : Settled nature fishing := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β p => ?_⟩
  cases β with
  | specialis => exact not_narrower h p.2.2
  | posterior => exact absurd p.2.2.2.2 (by decide)
  | superior =>
    rcases p.1 with ⟨_, p⟩ | ⟨p, _⟩ | p
    · exact absurd p (by decide)
    · exact absurd p (by decide)
    · exact p
  | express =>
    rcases p with p | p
    · exact p
    · exact p.1

/-- The rejection. -/
theorem not_genuine (h : ∃ s, fishing.scope s ∧ s.protectedSpecies = false ∧ ¬ serious.Holds s) : ¬ GenuineConflict fishing nature :=
  fun ⟨_, g⟩ => not_genuine_of_settled (Or.inr (settled h)) g

/-- Čl. 232 read as fining every use of a means čl. 119 st. 2 names, on any wild animal. -/
def natureByList : Norm Case Nat := { nature with scope := fun s => s.means ≠ .rod }

/-- Control, the reading not taken: if the list of čl. 119 st. 2 alone decides, the fishing law is special and earlier, and the conflict is genuine. -/
theorem genuine_if_list_decides : GenuineConflict fishing natureByList :=
  ⟨dynamite, ⟨fishing_applies, ⟨(by decide : Means.explosive ≠ .rod), collide.2.1.2⟩, no_common_fine⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2.2, { dynamite with fish := false }, (by decide : Means.explosive ≠ .rod), fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- If the breaches were two misdemeanours, čl. 24 of the FBiH Zakon o prekršajima has a fine fixed for each, and each range bounds its own. -/
structure Fines where
  fishing : Nat
  nature : Nat

def fishingTwo : Norm Case Fines :=
  { source := fishing.source, enacted := fishing.enacted, scope := fishing.scope, exceptions := fishing.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 200 ≤ f.fishing) ∧ f.fishing ≤ 1000 }

def natureTwo : Norm Case Fines :=
  { source := nature.source, enacted := nature.enacted, scope := nature.scope, exceptions := nature.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 2000 ≤ f.nature) ∧ f.nature ≤ 5000 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Case) : ¬ Collide fishingTwo natureTwo s :=
  fun h => h.2.2 ⟨1000, 5000⟩ ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩

end BihLaw.Findings.Bih2843
