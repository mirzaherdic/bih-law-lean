import BihLaw.Defeasible

/-!
# BIH-2841 (rejected): a legal person that brings in a new fish species without approval, 1.000–5.000 KM (FBiH Zakon o slatkovodnom ribarstvu čl. 34 st. 3, čl. 53 st. 1) vs 10.000–70.000 KM (FBiH Zakon o zaštiti prirode čl. 77 st. 2, čl. 232 st. 1)

Formalized in MH-2008 from Službene novine Federacije BiH 64/04, 10/25 and 66/13, 10/25 (amendments applied in corpus/).

Modelling choices.
* **The two rules meet** where a company releases a foreign fish into a fishing water without asking: no amount lies in both ranges (`collide`).
* **The conditions cross.** The fishing law fines the lack of the federal minister's approval for a species 'nova' to the water. That may be a native one (a species
  of the region put into a new reservoir; čl. 2 counts artificial lakes as fishing waters), which čl. 77 does not ban. The nature law fines bringing in a **foreign** species ('alohtona', čl. 8, 77 st. 2), also with
  that approval and also in waters that are no fishing waters. 'Nova vrsta ribe' is a class, compared whole (`docs/method/conflicts.md`, "Two fine ranges for one act").
  The law on fishing is the earlier one and the fine of čl. 232 is from 10/25, so *lex posterior* decides. This is an inference, no clause.
* **Dates.** The fishing law is of 64/04 (20. 11. 2004, in force on the eighth day, 28. 11. 2004); 10/25 left čl. 34 and 53 alone; the amounts of čl. 232 are from 10/25 čl. 75 (issue of 12. 2. 2025, in force on the
  eighth day, 20. 2. 2025).
* **Mitigation** (FBiH Zakon o prekršajima 63/14, 19/25, čl. 19) lifts the lowest amounts: `mitigated`.
* **The readings not taken.** Compared for foreign fish alone the fishing law is special and earlier, and the conflict genuine (`genuine_if_foreign_alone`).
  If the lack of approval and the banned introduction are two misdemeanours, nothing collides (`no_collision_if_two`): no defect on that reading either.
* **Who.** A legal person other than an anglers' association, for which čl. 54 has a range of its own (1.000–3.000 KM). The second range of the fishing law
  for the same act (čl. 52, 2.000–8.000 KM) is BIH-2771.
-/

namespace BihLaw.Findings.Bih2841

open BihLaw

/-- A legal person, not an anglers' association, releases fish into a water. -/
structure Case where
  /-- The species does not yet live in that water ('nova vrsta'). -/
  newToWater : Bool
  /-- The water lies outside the species' natural range ('alohtona (strana) vrsta', nature law čl. 8). -/
  foreign : Bool
  /-- A fishing water (fishing law čl. 2, 3). -/
  fishingWater : Bool
  /-- The federal minister approved it (fishing law čl. 34 st. 3). -/
  approved : Bool
  /-- Kept in controlled conditions that prevent release into nature (nature law čl. 77 st. 7). -/
  controlled : Bool
  /-- The conditions of čl. 19 of the FBiH Zakon o prekršajima for a fine below the lowest amount are met. -/
  mitigated : Bool
  deriving Repr

def fishingSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu"
    gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article := "čl. 34 st. 3, čl. 53 st. 1" }

def natureSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article := "čl. 77 st. 2, čl. 232 st. 1" }

/-- Čl. 53 st. 1: 'Novčanom kaznom od 1.000,00 KM do 5.000,00 KM kazniće se za prekršaj pravno lice, ako: … unese novu vrstu ribe u ribolovne vode bez
odobrenja federalnog ministra (član 34. stav 3.);'.

Conditions encoded: a species new to the water, a fishing water, no approval. -/
def fishing : Norm Case Nat :=
  { source := fishingSrc
    enacted := 20041128
    scope := fun s => s.newToWater = true ∧ s.fishingWater = true ∧ s.approved = false
    deontic := .duty fun s c => (s.mitigated = true ∨ 1000 ≤ c) ∧ c ≤ 5000 }

/-- Čl. 232 st. 1: '…, a pravno lice od 10000 KM do 70000 KM, ako: … uvodi (introdukcija) divlju vrstu-svojtu u prirodu na području Federacije BiH, …
suprotno odredbama Zakona i provedbenog propisa (čl. 77.);'. Čl. 77 st. 2: 'Zabranjena je introdukcija alohtonih vrsta riba u prirodne i doprirodne vode, …'.

Conditions encoded: a foreign species. The permit of čl. 77 st. 3 and 4 is for st. 1 only, so none is a condition here. Exception: čl. 77 st. 7. -/
def nature : Norm Case Nat :=
  { source := natureSrc
    enacted := 20250220
    scope := fun s => s.foreign = true
    exceptions := [{ source := { natureSrc with article := "čl. 77 st. 7" }, holds := fun s => s.controlled = true }]
    deontic := .duty fun s c => (s.mitigated = true ∨ 10000 ≤ c) ∧ c ≤ 70000 }

/-- A company releases a foreign fish into a lake without asking anyone; nothing mitigates. -/
def company : Case :=
  { newToWater := true, foreign := true, fishingWater := true, approved := false, controlled := false, mitigated := false }

theorem nature_applies : nature.applies company :=
  ⟨rfl, fun e he => by
    simp only [nature, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion⟩

theorem no_common_fine (c : Nat) : ¬ (((company.mitigated = true ∨ 1000 ≤ c) ∧ c ≤ 5000) ∧ (company.mitigated = true ∨ 10000 ≤ c) ∧ c ≤ 70000) := by
  intro ⟨⟨_, h1⟩, h2, _⟩
  rcases h2 with h2 | h2
  · exact Bool.noConfusion h2
  · omega

/-- The collision exists: no fine is at most 5.000 KM and at least 10.000 KM. -/
theorem collide : Collide fishing nature company :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, nature_applies, no_common_fine⟩

/-- The conditions cross: a native fish new to the lake falls under the fishing law alone, a foreign fish with the minister's approval under the nature law alone. -/
theorem conditions_cross : ¬ MoreSpecific fishing nature ∧ ¬ MoreSpecific nature fishing :=
  ⟨not_moreSpecific_of (t := { company with foreign := false }) ⟨rfl, rfl, rfl⟩ fun h => Bool.noConfusion h,
    not_moreSpecific_of (t := { company with approved := true }) rfl fun h => Bool.noConfusion h.2.2⟩

/-- *Lex posterior*: the later fine of the nature law applies. -/
theorem settled : Settled nature fishing := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β p => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 p.2.2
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
theorem not_genuine : ¬ GenuineConflict fishing nature :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The rule of the fishing law for foreign fish alone. -/
def fishingForeign : Norm Case Nat := { fishing with scope := fun s => fishing.scope s ∧ s.foreign = true }

/-- Control, the reading not taken: with the class divided, the fishing law is special and earlier, and the conflict is genuine. -/
theorem genuine_if_foreign_alone : GenuineConflict fishingForeign nature :=
  ⟨company, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩, nature_applies, no_common_fine⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, { company with approved := true }, rfl, fun h => Bool.noConfusion h.1.2.2⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- If the breaches were two misdemeanours, čl. 24 of the FBiH Zakon o prekršajima has a fine fixed for each, and each range bounds its own. -/
structure Fines where
  fishing : Nat
  nature : Nat

def fishingTwo : Norm Case Fines :=
  { source := fishing.source, enacted := fishing.enacted, scope := fishing.scope, exceptions := fishing.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 1000 ≤ f.fishing) ∧ f.fishing ≤ 5000 }

def natureTwo : Norm Case Fines :=
  { source := nature.source, enacted := nature.enacted, scope := nature.scope, exceptions := nature.exceptions
    deontic := .duty fun s f => (s.mitigated = true ∨ 10000 ≤ f.nature) ∧ f.nature ≤ 70000 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Case) : ¬ Collide fishingTwo natureTwo s :=
  fun h => h.2.2 ⟨5000, 70000⟩ ⟨⟨Or.inr (by decide), by decide⟩, Or.inr (by decide), by decide⟩

end BihLaw.Findings.Bih2841
