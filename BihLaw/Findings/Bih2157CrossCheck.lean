import BihLaw.Defeasible

/-!
# BIH-2157, cross-check (MH-1944)

Second formalization, written from čl. 35 and 37 to 40 without the first module.

**The two rules.** Čl. 35 st. 5 says how long the obligation to work for a humanitarian or community purpose (st. 2 tač. d)
can last: six months. Čl. 40 st. 2 says how long the obligations of tač. c to j last beside intensified supervision: as long
as the supervision (six months to two years, čl. 37 st. 4, 38 st. 2, 39 st. 4). The conditions cross: tač. d can be imposed
alone, and čl. 40 st. 2 covers other obligations.

**The court's power.** Čl. 40 st. 2 adds that the court 'može u tom vremenu izmijeniti ili obustaviti' the obligation. Until
it does, the obligation runs; so 'the court has changed or ended it' is a case taken out of the rule. A court that ends
the obligation after six months, though nothing tells it to, breaks neither article (`both_met_by_ending`); but čl. 40 st. 2
lets it leave the obligation running, which čl. 35 st. 5 does not (`conflict_as_permission`).
-/

namespace BihLaw.Findings.Bih2157CrossCheck

open BihLaw

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20",
    article := article }

/-- The special obligations of čl. 35 st. 2, by point. -/
inductive Obligation where
  | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq

/-- "iz člana 35. stav (2) tač. od c) do j)" (čl. 40 st. 2). -/
def Obligation.FromCToJ (o : Obligation) : Prop := o ≠ .a ∧ o ≠ .b

/-- A special obligation imposed on a juvenile. -/
structure Case where
  obligation : Obligation
  /-- months the intensified supervision imposed with it lasts (none: imposed without supervision) -/
  supervision : Option Nat
  /-- the court changed or ended the obligation meanwhile (čl. 35 st. 7, čl. 40 st. 2) -/
  changed : Bool

/-- Beside a measure of intensified supervision of lawful length: "najkraće šest mjeseci a najduže dvije godine". -/
def Beside (s : Case) : Prop := ∃ m, s.supervision = some m ∧ 6 ≤ m ∧ m ≤ 24

/-- Čl. 35 st. 5: "U okviru obaveze iz stava (2) tačka d) ovog člana maloljetnik može raditi najviše 120 sati u periodu
šest mjeseci koliko može trajati ova posebna obaveza". The conduct is the months the obligation lasts. -/
def sixMonths : Norm Case Nat :=
  { source := source "čl. 35 st. 5"
    scope := fun s => s.obligation = .d
    deontic := .duty fun _ months => months ≤ 6 }

/-- "s tim da sud može u tom vremenu izmijeniti ili obustaviti obaveze koje je izrekao". -/
def changedByCourt : Exception Case := ⟨source "čl. 40 st. 2", fun s => s.changed = true⟩

/-- Čl. 40 st. 2: "Posebne obaveze iz člana 35. stav (2) tač. od c) do j) ovog zakona traju koliko i izrečena mjera
pojačanog nadzora". -/
def asLongAsSupervision : Norm Case Nat :=
  { source := source "čl. 40 st. 2"
    scope := fun s => s.obligation.FromCToJ ∧ Beside s
    exceptions := [changedByCourt]
    deontic := .duty fun s months => s.supervision = some months }

/-- Community work beside a year of supervision by the guardianship authority; the court has changed nothing. -/
def witness : Case := ⟨.d, some 12, false⟩

theorem incomparable : ¬ MoreSpecific sixMonths asLongAsSupervision ∧ ¬ MoreSpecific asLongAsSupervision sixMonths :=
  ⟨not_moreSpecific_of (t := ⟨.d, none, false⟩) (by simp [sixMonths]) (by simp [asLongAsSupervision, Beside]),
   not_moreSpecific_of (t := ⟨.g, some 12, false⟩)
     (by simp [asLongAsSupervision, Beside, Obligation.FromCToJ]) (by simp [sixMonths])⟩

theorem conflict : GenuineConflict sixMonths asLongAsSupervision := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [Norm.applies, sixMonths, witness]
  · simp [Norm.applies, asLongAsSupervision, changedByCourt, Beside, Obligation.FromCToJ, witness]
  · intro months ⟨h6, h12⟩
    simp [witness] at h12
    omega

/-! ## The court's power as conduct -/

/-- Čl. 40 st. 2 with the power read into the conduct: the obligation lasts as long as the supervision or, if the court
ends it, shorter. -/
def atMostSupervision (s : Case) (months : Nat) : Prop := ∃ m, s.supervision = some m ∧ months ≤ m

/-- An obligation ended after six months meets both. -/
theorem both_met_by_ending : (6 : Nat) ≤ 6 ∧ atMostSupervision witness 6 :=
  ⟨Nat.le_refl 6, 12, rfl, by decide⟩

/-- So read, čl. 40 st. 2 still lets the obligation run for the whole year. -/
theorem conflict_as_permission :
    GenuineConflict { asLongAsSupervision with exceptions := [], deontic := .permission atMostSupervision } sixMonths := by
  refine ⟨witness, ⟨?_, ?_, 12, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl incomparable.2 incomparable.1
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [Norm.applies, asLongAsSupervision, Beside, Obligation.FromCToJ, witness]
  · simp [Norm.applies, sixMonths, witness]
  · exact ⟨12, rfl, Nat.le_refl 12⟩
  · decide

end BihLaw.Findings.Bih2157CrossCheck
