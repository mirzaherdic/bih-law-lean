import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-2518: institutions of BiH not financed from the budget must align their pay acts by 31 December 2009 (pay law čl. 61), but an institution of BiH is by definition financed from the budget (čl. 2 tač. a)

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine, the Parliamentary Assembly's unofficial consolidation to
30/25 with 41/26 applied in `corpus/`. Formalized in MH-1878.

The provisions.
* Čl. 61: 'Institucije Bosne i Hercegovine koje se ne finansiraju iz budžeta dužne su uskladiti akte o plaćama i naknadama s
  odgovarajućim odredbama ovog zakona najkasnije do 31. decembra 2009., poštujući principe … i kriterije …'.
* Čl. 2 tač. a: 'Institucija Bosne i Hercegovine, u smislu ovog zakona, predstavlja budžetskog korisnika koji se finansira iz
  budžeta institucija Bosne i Hercegovine i međunarodnih obaveza Bosne i Hercegovine u skladu sa Zakonom o finansiranju
  institucija Bosne i Hercegovine'. Tač. b: 'Budžet je budžet institucija Bosne i Hercegovine i međunarodnih obaveza …'.

Reading. Čl. 2 opens 'Pojmovi korišteni u ovom zakonu imaju sljedeće značenje' and tač. a adds 'u smislu ovog zakona', so both
defined terms of čl. 61 have the meaning of čl. 2, and the relative clause 'koje se ne finansiraju iz budžeta' denies what
the definition requires. Nothing in čl. 61 departs from čl. 2. Reading not taken: 'institucije' in čl. 61 has its ordinary
sense, any body of the state, as its purpose suggests; the rule then has cases (`live_in_ordinary_sense`).
-/

namespace BihLaw.Findings.Bih2518

open BihLaw

/-- A body of the state and how it is financed. -/
structure Body where
  /-- A body of the state in the ordinary sense of the word. -/
  stateBody : Bool
  /-- A budget user (čl. 2 tač. a). -/
  budgetUser : Bool
  /-- Financed from the budget of the institutions and international obligations of BiH (čl. 2 tač. a, b). -/
  financedFromBudget : Bool
  deriving Repr

/-- When the body aligned its pay acts, as YYYYMMDD; `none`: never. -/
abbrev Alignment := Option Nat

/-- 'Institucija Bosne i Hercegovine, u smislu ovog zakona': čl. 2 tač. a. -/
def Institution (b : Body) : Prop :=
  b.stateBody = true ∧ b.budgetUser = true ∧ b.financedFromBudget = true

/-- Čl. 61. Conditions: an institution of BiH (čl. 2 tač. a) 'koje se ne finansiraju iz budžeta' (čl. 2 tač. b). Compliant:
the pay acts aligned by 31 December 2009. -/
def art61 : Norm Body Alignment :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine", gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article := "čl. 61" }
    enacted := 20080701
    scope := fun b => Institution b ∧ b.financedFromBudget = false
    deontic := .duty fun _ a => ∃ d, a = some d ∧ d ≤ 20091231 }

/-- The rule is dead: a body would have to be financed from the budget, to be an institution of BiH, and not financed from it.
A regulator that lives on its own fees, the body čl. 61 seems written for, is no institution of BiH under čl. 2 tač. a. -/
theorem defect : DeadRule art61 := by
  intro b ⟨⟨_, _, hf⟩, hn⟩
  rw [hf] at hn
  exact Bool.noConfusion hn

/-- Control: with the word in its ordinary sense the rule has a case, a state body financed from fees. -/
theorem live_in_ordinary_sense :
    ¬ DeadRule { art61 with scope := fun b => b.stateBody = true ∧ b.financedFromBudget = false } :=
  not_deadRule_of_scope (s := { stateBody := true, budgetUser := false, financedFromBudget := false }) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2518
