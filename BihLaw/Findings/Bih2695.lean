import BihLaw.Patterns.Numeric

/-!
# BIH-2695 (rejected): both parents of an unmarried killed veteran who each have other income: 50 % of the base (čl. 22 st. 2) vs 15 % (čl. 22 st. 4)

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26, consolidated by the project). Decided in MH-3076.

* St. 1: 'Porodična invalidnina za jednog roditelja neženjenog poginulog branioca iznosi 43% od osnovice.' St. 2: 'Ukoliko porodičnu invalidninu koriste oba roditelja neženjenog poginulog branioca,
  porodična invalidnina iznosi 50% od osnovice.'
* St. 3: 'Za jednog roditelja ženjenog poginulog branioca koji ostvaruje druge mjesečne prihode, porodična invalidnina iznosi 10% od osnovice.' St. 4: 'Ukoliko porodičnu invalidninu koriste oba
  roditelja koji imaju druge mjesečne prihode, porodična invalidnina iznosi 15% od osnovice.'
* St. 5 and 6: one parent of a married veteran without income 43 %, both 'pod uslovima iz stava (5)' 50 %.
* St. 7: 'Izuzetno, roditeljima ženjenog poginulog … iza kojeg nije ostalo potomstvo pripada pravo na porodičnu invalidninu iz člana 22. stav 1. odnosno stav 2. …'

**St. 4 goes on from st. 3 and speaks of the parents of a married veteran** (`not_genuine`). The article is built in pairs, one parent and then both: st. 1 and 2, 3 and 4, 5 and 6. Income is asked about
only in the pairs on the married veteran, and st. 7 sends some of his parents, as an exception, to st. 1 and 2, the rules for the unmarried one's. Read on its own words st. 4 would give two
parents of an unmarried veteran 15 % together, where one of them alone, with the same income, has 43 % under st. 1 (`two_would_get_less_than_one`). This is an inference: st. 4 does not repeat
'ženjenog', as st. 3 and 5 do, nor refer back, as st. 6 does. `conflict_if_any_veteran` proves the reading not taken.
-/

namespace BihLaw.Findings.Bih2695

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article }

/-- A family benefit used by parents of a killed veteran. The cases of st. 7 are left out for every rule alike. -/
structure Claim where
  married : Bool
  /-- both parents use the benefit, not one alone -/
  both : Bool
  /-- each parent who uses it has other monthly income -/
  income : Bool
  deriving Repr

/-- Čl. 22 st. 1. Conduct: the benefit in per cent of the base. -/
def oneOfUnmarried : Norm Claim Nat :=
  { source := law "čl. 22 st. 1", scope := fun s => s.married = false ∧ s.both = false, deontic := .duty fun _ c => c = 43 }

/-- Čl. 22 st. 2: both parents, unmarried veteran; nothing on income. -/
def bothOfUnmarried : Norm Claim Nat :=
  { source := law "čl. 22 st. 2", scope := fun s => s.married = false ∧ s.both = true, deontic := .duty fun _ c => c = 50 }

/-- Čl. 22 st. 4 read with st. 3: both parents of a married veteran, each with other income. -/
def bothWithIncome : Norm Claim Nat :=
  { source := law "čl. 22 st. 4", scope := fun s => s.married = true ∧ s.both = true ∧ s.income = true, deontic := .duty fun _ c => c = 15 }

/-- **BIH-2695 is no genuine conflict**: no parents are under both. -/
theorem not_genuine : ¬ GenuineConflict bothOfUnmarried bothWithIncome :=
  fun ⟨_, h⟩ => Bool.noConfusion (h.1.1.1.1.symm.trans h.1.2.1.1.1)

/-- Čl. 22 st. 4 on its own words: any killed veteran. -/
def bothWithIncomeAny : Norm Claim Nat :=
  { bothWithIncome with scope := fun s => s.both = true ∧ s.income = true }

/-- Father and mother with pensions whose unmarried son was killed. -/
def parents : Claim := { married := false, both := true, income := true }

/-- Control, the reading not taken: the two would collide and their conditions cross (parents without income; parents of a married veteran). -/
theorem conflict_if_any_veteran : GenuineConflict bothOfUnmarried bothWithIncomeAny :=
  genuine_of_one_act (s := parents)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun (c : Nat) ⟨h1, h2⟩ => absurd ((show c = 50 from h1).symm.trans (show c = 15 from h2)) (by decide)⟩ rfl
    (t₁ := { parents with income := false }) (t₂ := { parents with married := true })
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- What that reading would mean: two parents with income get less together than one of them alone. -/
theorem two_would_get_less_than_one :
    bothWithIncomeAny.applies parents ∧ oneOfUnmarried.applies { parents with both := false } ∧ (15 : Nat) < 43 :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, by decide⟩

end BihLaw.Findings.Bih2695
