import BihLaw.Patterns.Numeric

/-!
# BIH-4221 (rejected): time in the open air in solitary confinement: 'najmanje jedan čas' and 'najmanje dva sata' are two floors, and two hours keep both (RS house rules for prison sentences 58/20 čl. 32 st. 2; RS law on the execution of sanctions čl. 137 st. 5, 164 st. 2)

Decided in MH-3680. Texts: the house rules as the prison in Banja Luka reprints them (the gazette page was not read); the law is 63/18 with 55/23 and 29/26 applied in this project.

* House rules čl. 32 st. 2: 'Затвореницима који издржавају дисциплинску казну упућивања у самицу или мјеру усамљења омогућује се шетња и боравак на свјежем ваздуху … и траје најмање један час дневно.'
* Law čl. 137 st. 5: 'Zatvorenicima koji borave ili rade u zatvorenom prostoru omogućava se boravak na otvorenom prostoru u trajanju od najmanje dva sata dnevno.'
* Law čl. 164 st. 2 (solitary confinement): '… obezbjeđuje boravak na svježem vazduhu van zatvorenih prostorija, u trajanju najmanje do dva sata dnevno.'

Why nothing collides. Čl. 32 st. 2 orders the prison to give at least one hour. It does not say that the prison may stop there, and has no word of a maximum. A prison that gives two hours keeps the house rules and the law, on either reading of 'najmanje do dva
sata' (a floor of two hours, or a ceiling of two). The same article sets a floor above the law's for other prisoners (st. 1, three hours), so its figures are minimums of its own and no statement of what the law asks.

**Not cured, only no collision**: a prison that reads čl. 32 st. 2 as enough and gives one hour breaks čl. 137 st. 5. The reading of čl. 32 st. 2 as leave to stop at one hour is the control `conflict_if_one_hour_is_enough`.
-/

namespace BihLaw.Findings.Bih4221

open BihLaw BihLaw.Patterns

inductive Regime where
  /-- 'disciplinska kazna upućivanja u samicu' -/
  | solitary
  /-- 'mjera usamljenja' -/
  | isolation
  | ordinary
  deriving DecidableEq, Repr

/-- A day of a prisoner who lives or works indoors. -/
structure Day where
  regime : Regime
  deriving Repr

/-- Minutes in the open air on that day. -/
abbrev Outside := Nat

def houseSource : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article := "čl. 32 st. 2" }

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske", gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- House rules čl. 32 st. 2: solitary confinement or isolation; at least 60 minutes. -/
def oneHour : Norm Day Outside :=
  { source := houseSource, scope := fun d => d.regime ≠ .ordinary, deontic := .duty fun _ m => 60 ≤ m }

/-- Law čl. 137 st. 5: everyone kept indoors; at least 120 minutes. -/
def twoHours : Norm Day Outside :=
  { source := lawSource "čl. 137 st. 5", scope := fun _ => True, deontic := .duty fun _ m => 120 ≤ m }

/-- Law čl. 164 st. 2 as a floor of 120 minutes. -/
def solitaryFloor : Norm Day Outside :=
  { source := lawSource "čl. 164 st. 2", scope := fun d => d.regime = .solitary, deontic := .duty fun _ m => 120 ≤ m }

/-- Law čl. 164 st. 2 as a ceiling of 120 minutes ('do dva sata'). -/
def solitaryCeiling : Norm Day Outside :=
  { solitaryFloor with deontic := .duty fun _ m => m ≤ 120 }

/-- Two hours keep all the rules together, on either reading of čl. 164 st. 2. -/
theorem two_hours_keep_all : 60 ≤ 120 ∧ 120 ≤ 120 ∧ (120 : Outside) ≤ 120 := by decide

/-- The finding fails: two floors never collide. -/
theorem not_genuine : ¬ GenuineConflict oneHour twoHours :=
  not_genuine_of_no_clash fun _ h => h 120 ⟨(by decide : 60 ≤ 120), Nat.le_refl 120⟩

/-- Nor with čl. 164 st. 2 as a floor … -/
theorem not_genuine_solitary_floor : ¬ GenuineConflict oneHour solitaryFloor :=
  not_genuine_of_no_clash fun _ h => h 120 ⟨(by decide : 60 ≤ 120), Nat.le_refl 120⟩

/-- … or as a ceiling. -/
theorem not_genuine_solitary_ceiling : ¬ GenuineConflict oneHour solitaryCeiling :=
  not_genuine_of_no_clash fun _ h => h 120 ⟨(by decide : 60 ≤ 120), Nat.le_refl 120⟩

/-! ## Control: the reading not taken -/

/-- Čl. 32 st. 2 as leave for the prison to stop once one hour is given. -/
def oneHourIsEnough : Norm Day Outside :=
  { oneHour with deontic := .permission fun _ m => 60 ≤ m }

/-- On that reading a prisoner in isolation taken out for one hour would show a conflict with čl. 137 st. 5. -/
theorem conflict_if_one_hour_is_enough : GenuineConflict oneHourIsEnough twoHours :=
  ⟨⟨.isolation⟩, ⟨Norm.applies_of_no_exceptions rfl Regime.noConfusion, Norm.applies_of_no_exceptions rfl trivial, 60, Nat.le_refl _, (by decide : ¬ 120 ≤ 60)⟩,
    unsettled_of_rank_ne Rank.noConfusion (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4221
