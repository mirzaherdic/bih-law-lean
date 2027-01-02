import BihLaw.Defeasible

/-!
# BIH-4226: benefits outside the prison of a prisoner for whom the prison has no suitable work: those of a lower group (RS house rules 58/20 čl. 58, unnumbered paragraph after st. 2) vs those of the prisoner's own group (RS law on the execution of sanctions čl. 141 st. 3)

Formalized in MH-3681. Texts: the house rules from the page of the prison in Banja Luka, not the gazette page; the law is 63/18 with 55/23 and 29/26 applied in this project.

**The house rules**: 'Погодности које се користе ван круга установе додјељују се радно способним затвореницима који за вријеме издржавања казне затвора нису радно ангажовани због немогућности установе да затворенику обезбиједи адекватно радно ангажовање,
и то погодности које су предвиђене за нижу класификациону групу од оне у коју је то лице класификовано.'

**The law**, čl. 141 st. 3: 'Broj i intenzitet korišćenja pogodnosti van Ustanove, osim pogodnosti iz stava 1. tačka 4) ovog člana dodjeljuju se u skladu sa klasifikaciono-stimulativnom grupom u koju je klasifikovan i raspoređen zatvorenik.'

**Readings.**
* Benefits are never owed ('mogu se odobravati', čl. 140 st. 1, 141 st. 1). Both paragraphs say how benefits are given once they are given ('dodjeljuju se'), so the situation is one in which the director grants a regular benefit. Where nothing is granted
  neither is broken (`no_clash_if_nothing_granted`). Put as a power, the law lets the director give what belongs to the own group and the house rules forbid it: `conflict_as_power`, which does not need that condition.
* 'U skladu sa … grupom' is read as the benefits laid down for that group. If the group only set the most that may be given, a lower group's benefits would be in accordance with it: `no_collision_if_group_is_ceiling`. Even then the power of the director collides.
* What each group gets stands in the rulebook on classification (59/19, čl. 141 st. 4), of which no text was found. It may have a rule of its own for prisoners without work; then the benefits 'in accordance with the group' could themselves be lower. Not checked.
* The lowest group has no lower one, so the witness is in a better group.

**Priority.** A bylaw against the law it was made under (čl. 17 st. 2): the law prevails, and that does not cure the bylaw.
-/

namespace BihLaw.Findings.Bih4226

open BihLaw

/-- A prisoner to whom a benefit outside the prison is being granted. -/
structure Grant where
  /-- the group in which the prisoner was classified; a higher number is a better group, 0 the lowest -/
  group : Nat
  /-- a benefit other than the extraordinary leave of čl. 141 st. 1 tač. 4 -/
  regular : Bool
  fitForWork : Bool
  /-- without work because the prison cannot provide suitable work -/
  noSuitableWork : Bool
  deriving Repr

def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article }

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske", gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- Čl. 141 st. 3 (quoted above). Conduct: the group whose number and intensity of benefits is given. -/
def ownGroup : Norm Grant Nat :=
  { source := law "čl. 141 st. 3"
    scope := fun s => s.regular = true
    deontic := .duty fun s c => c = s.group }

/-- House rules čl. 58, unnumbered paragraph (quoted above): any lower group is enough. Condition added: there is a lower group. -/
def lowerGroup : Norm Grant Nat :=
  { source := rules "čl. 58"
    scope := fun s => s.fitForWork = true ∧ s.noSuitableWork = true ∧ 0 < s.group
    deontic := .duty fun s c => c < s.group }

def witness : Grant := { group := 2, regular := true, fitForWork := true, noSuitableWork := true }

/-- The witness in words: a prisoner of a better group is fit for work, the prison has no suitable job, and the director grants days outside. By the law in the number and intensity of the prisoner's own group, by the house rules in those of a lower one. -/
theorem conflict : GenuineConflict ownGroup lowerGroup := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  rintro c ⟨h₁, h₂⟩
  have h₁ : c = witness.group := h₁
  have h₂ : c < witness.group := h₂
  omega

/-- The law as a power: the director may give up to what belongs to the own group. -/
def ownGroupPower : Norm Grant Nat := { ownGroup with deontic := .permission fun s c => c ≤ s.group }

/-- The same conflict where the law only allows the benefits of the own group. -/
theorem conflict_as_power : GenuineConflict ownGroupPower lowerGroup :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, 2, Nat.le_refl 2, Nat.lt_irrefl 2⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The reading not taken: the group sets only the most that may be given, and nothing is said of the director's power. -/
def groupCeiling : Norm Grant Nat := { ownGroup with deontic := .duty fun s c => c ≤ s.group }

/-- On that reading a lower group's benefits keep both. -/
theorem no_collision_if_group_is_ceiling (s : Grant) : ¬ Collide groupCeiling lowerGroup s := by
  intro hc
  have h0 : 0 < s.group := hc.2.1.1.2.2
  exact hc.2.2 0 ⟨Nat.zero_le _, h0⟩

/-- If granting nothing (`none`) is counted as conduct, it breaks neither rule. -/
theorem no_clash_if_nothing_granted (s : Grant) :
    ¬ Deontic.Clash (.duty fun (s : Grant) (c : Option Nat) => ∀ g, c = some g → g = s.group) (.duty fun s c => ∀ g, c = some g → g < s.group) s :=
  fun h => h none ⟨fun _ e => Option.noConfusion e, fun _ e => Option.noConfusion e⟩

end BihLaw.Findings.Bih4226
