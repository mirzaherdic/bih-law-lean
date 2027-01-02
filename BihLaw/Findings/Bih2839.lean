import BihLaw.Defeasible

/-!
# BIH-2839 (rejected): a person who hunts game with snares or poison, 1.000–1.500 KM (FBiH Zakon o lovstvu čl. 57 st. 1 al. 2, čl. 84 st. 1 tač. 8) vs 2.000–5.000 KM (FBiH Zakon o zaštiti prirode čl. 119 st. 2, čl. 232 st. 1)

Formalized in MH-2008 from Službene novine Federacije BiH 4/06, 8/10, 81/14 and 66/13, 10/25 (amendments applied in corpus/).

Modelling choices.
* **One rule stated twice**, by two laws of one Parliament: no snares or poison for catching animals. For protected game the ranges have no common amount (`collide`).
* **The conditions cross.** Compared are the rules that fine, not the bans (`docs/method/conflicts.md`, "Two fine ranges for one act"). The hunting law
  fines snares for 'divljač', every kind of game. Čl. 232 fines less than čl. 119 st. 2 bans: 'neselektivna sredstva hvatanja i ubijanja **zaštićenih**
  životinja', and means that **can** cause local disappearance or serious disturbance. Both laws know game that is not protected (hunting law čl. 15
  'Za zaštićenu određuje se sljedeća divljač', without the fox or the jackal; nature law čl. 119 st. 1 'zaštićenih lovnih … vrsta'). So a single snare for an unprotected
  animal falls under the hunting law alone, and a snare for a protected animal that is not game under čl. 232 alone. A class ('divljač') is compared whole.
  The law on hunting is the earlier one and the fine of čl. 232 is from 10/25, so *lex posterior* decides. This is an inference, no clause.
* **Dates.** The amounts of čl. 84 are from 8/10 čl. 3 (issue of 24. 2. 2010, in force the day after); the amounts of čl. 232 are from 10/25 čl. 75 (issue of 12. 2. 2025, in force on the
  eighth day, 20. 2. 2025).
* **Mitigation** (FBiH Zakon o prekršajima 63/14, 19/25, čl. 19) lifts the lowest amounts: `mitigated`.
* **The reading not taken** (`genuine_if_list_decides`): čl. 119 st. 2 names snares and poison among the banned means, and if that list alone decided, every
  snare would fall under čl. 232, the hunting law would be special and earlier, and the conflict genuine. The word 'zaštićenih' in čl. 232 would then do nothing for the listed means.
-/

namespace BihLaw.Findings.Bih2839

open BihLaw

/-- What the animal is hunted with. -/
inductive Means where
  | snare
  | poison
  /-- 'Gvožđe', 'klopke'. -/
  | trap
  | stunning
  /-- A hunting rifle, a selective means. -/
  | rifle
  deriving DecidableEq, Repr

/-- A natural person who hunts a wild animal. -/
structure Case where
  /-- 'Divljač': a species on the list of čl. 13 of the hunting law. -/
  game : Bool
  /-- 'Zaštićena' under the nature law (čl. 8, 109, 117): declared so by the minister, or by a treaty. -/
  protectedSpecies : Bool
  means : Means
  /-- The federal minister approved the means (hunting law čl. 29 st. 2 for poison, čl. 59 for traps and stunning means). -/
  approved : Bool
  /-- It averts an immediate danger to life, health or property (nature law čl. 7). -/
  danger : Bool
  /-- The conditions of čl. 19 of the FBiH Zakon o prekršajima for a fine below the lowest amount are met. -/
  mitigated : Bool
  deriving Repr

def huntingSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu"
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article := "čl. 57 st. 1 al. 2, čl. 84 st. 1 tač. 8" }

def natureSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article := "čl. 119 st. 2, čl. 232 st. 1" }

/-- The effect čl. 232 asks for, a matter of degree: čl. 119 st. 2 gives no measure for 'ozbiljno'. -/
def serious : OpenTerm Case :=
  { term := "mogu prouzročiti lokalno nestajanje ili ozbiljno uznemiravanje populacije vrsta"
    source := natureSrc
    decidedBy := "the misdemeanour court, or the inspector who issues the misdemeanour order"
    why := "the law gives no measure for when a means can seriously disturb a population; it depends on the means, the place and the species" }

/-- Čl. 84 st. 1: 'Novčanom kaznom u iznosu od 1.000 KM do 1.500 KM kaznit će se za prekršaj fizičko lice ako. … 8. lovi divljač u slučajevima navedenim
u članu 57. stav 1. al. 1. do 12., …'. Čl. 57 st. 1: 'Divljač je zabranjeno uznemiravati i loviti: … otrovom, zamkama, gvožđama, klopkama i
omamljujućim sredstvima'.

Conditions encoded: game, and a means of al. 2. The other indents (dogs, vehicles, floods) are different facts. Exception: the minister's approval. -/
def hunting : Norm Case Nat :=
  { source := huntingSrc
    enacted := 20100225
    scope := fun s => s.game = true ∧ s.means ≠ .rifle
    exceptions := [{ source := { huntingSrc with article := "čl. 29 st. 2, čl. 59 st. 1" }, holds := fun s => s.approved = true }]
    deontic := .duty fun s c => (s.mitigated = true ∨ 1000 ≤ c) ∧ c ≤ 1500 }

/-- Čl. 232 st. 1: 'Novčanom kaznom u iznosu od 2000 KM do 5000 KM kaznit će se fizičko lice, …, ako: … upotrebljava neselektivna sredstva hvatanja i
ubijanja zaštićenih životinja te sredstva koja mogu prouzročiti lokalno nestajanje ili ozbiljno uznemiravanje populacije vrsta (čl. 119.)'.

Conditions encoded: a means that does not choose (all of `Means` but the rifle) used on a protected animal, or a means with the effect named. 'Te' joins
two kinds of means, each fined by itself. Exception: čl. 7. -/
def nature : Norm Case Nat :=
  { source := natureSrc
    enacted := 20250220
    scope := fun s => (s.means ≠ .rifle ∧ s.protectedSpecies = true) ∨ serious.Holds s
    exceptions := [{ source := { natureSrc with article := "čl. 7" }, holds := fun s => s.danger = true }]
    deontic := .duty fun s c => (s.mitigated = true ∨ 2000 ≤ c) ∧ c ≤ 5000 }

/-- A poacher sets a snare for a roe deer of a protected species, with no approval and nothing mitigating. -/
def deer : Case :=
  { game := true, protectedSpecies := true, means := .snare, approved := false, danger := false, mitigated := false }

theorem no_common_fine (c : Nat) : ¬ (((deer.mitigated = true ∨ 1000 ≤ c) ∧ c ≤ 1500) ∧ (deer.mitigated = true ∨ 2000 ≤ c) ∧ c ≤ 5000) := by
  intro ⟨⟨_, h1⟩, h2, _⟩
  rcases h2 with h2 | h2
  · exact Bool.noConfusion h2
  · omega

theorem hunting_applies : hunting.applies deer :=
  ⟨⟨rfl, by decide⟩, fun e he => by
    simp only [hunting, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion⟩

/-- The collision exists: no fine is at most 1.500 KM and at least 2.000 KM. -/
theorem collide : Collide hunting nature deer :=
  ⟨hunting_applies, ⟨Or.inl ⟨by decide, rfl⟩, fun e he => by
    simp only [nature, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion⟩, no_common_fine⟩

/-- The hunting law is not the narrower one, as soon as some use of its means on unprotected game cannot seriously disturb a population (one snare for a fox). -/
theorem not_narrower (h : ∃ s, hunting.scope s ∧ s.protectedSpecies = false ∧ ¬ serious.Holds s) : ¬ MoreSpecific hunting nature := by
  obtain ⟨s, hs, hp, hn⟩ := h
  refine not_moreSpecific_of hs fun hx => ?_
  rcases hx with ⟨_, hx⟩ | hx
  · rw [hp] at hx; exact Bool.noConfusion hx
  · exact hn hx

/-- Nor is the nature law: a snare for a protected animal that is not game. -/
theorem nature_not_narrower : ¬ MoreSpecific nature hunting :=
  not_moreSpecific_of (t := { deer with game := false }) (Or.inl ⟨by decide, rfl⟩) fun h => Bool.noConfusion h.1

/-- *Lex posterior*: the later fine of the nature law applies. -/
theorem settled (h : ∃ s, hunting.scope s ∧ s.protectedSpecies = false ∧ ¬ serious.Holds s) : Settled nature hunting := by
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
theorem not_genuine (h : ∃ s, hunting.scope s ∧ s.protectedSpecies = false ∧ ¬ serious.Holds s) : ¬ GenuineConflict hunting nature :=
  fun ⟨_, g⟩ => not_genuine_of_settled (Or.inr (settled h)) g

/-- Čl. 232 read as fining every use of a means čl. 119 st. 2 names, on any wild animal. -/
def natureByList : Norm Case Nat := { nature with scope := fun s => s.means ≠ .rifle }

/-- Control, the reading not taken: if the list of čl. 119 st. 2 alone decides, the hunting law is special and earlier, and the conflict is genuine. -/
theorem genuine_if_list_decides : GenuineConflict hunting natureByList :=
  ⟨deer, ⟨hunting_applies, ⟨(by decide : Means.snare ≠ .rifle), collide.2.1.2⟩, no_common_fine⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, { deer with game := false }, (by decide : Means.snare ≠ .rifle), fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- If the breaches were two misdemeanours, čl. 24 of the FBiH Zakon o prekršajima has a fine fixed for each, and each range bounds its own. -/
structure Fines where
  hunting : Nat
  nature : Nat

def huntingTwo : Norm Case Fines :=
  { source := hunting.source, enacted := hunting.enacted, scope := hunting.scope, exceptions := hunting.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 1000 ≤ f.hunting) ∧ f.hunting ≤ 1500 }

def natureTwo : Norm Case Fines :=
  { source := nature.source, enacted := nature.enacted, scope := nature.scope, exceptions := nature.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 2000 ≤ f.nature) ∧ f.nature ≤ 5000 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Case) : ¬ Collide huntingTwo natureTwo s :=
  fun h => h.2.2 ⟨1500, 5000⟩ ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩

end BihLaw.Findings.Bih2839
