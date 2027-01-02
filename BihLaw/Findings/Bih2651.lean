import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2651: stiff knee whose extension falls short by exactly 60 degrees: 40 % ('30-60 stepeni') vs 50 % ('60-90 stepeni'), note after point 46

Lista invaliditeta, Službene novine Federacije BiH 63/21 (`corpus/fbih/lista-invaliditeta`), part of the rulebook on medical assessment of the same
issue. Formalized in MH-3074.

**The text.** The 'DODATAK' after point 46: 'Nepovoljan položaj ukočenosti koljena je ako ekstenzija zaostaje 30-60 stepeni kada se utvrđuje procenat od 40% i
kada ekstenzija zaostaje 60-90 stepeni kada se utvrđuje procenat 50% i kada ekstenzija zaostaje više od 90 stepeni utvrđuje se procenat 60%'. Point 42 e):
'Ankiloza – potpuna nemogućnost kretanja u koljenom zglobu u nepovoljnom položaju (ako su promjene obostrane procenat se utvrđuje u visini od 70-100%) |
40-60%'.

**The shared limit.** The same sentence shows that the dash includes its end: the last class is 'više od 90', so 90 degrees belongs to '60-90', or a knee stiff at 90
degrees would be in no class (`ninety_only_in_second`). Read alike, '30-60' includes 60. `apart_if_end_excluded` is the other reading.

Modelling choices.
* **Situation.** The List covers damage that is lasting and cannot be removed by medical rehabilitation (čl. 2) and persons who do not already
  hold rights acquired before it came into force (čl. 1 st. 1, 3). Both conditions are in both norms (`underList`, `lasting`).
* **Conduct.** The percentage the physician fixes for this one damage (rulebook 63/21 čl. 18 st. 1, 2: 'izražava se u procentima prema Listi',
  'pojedinačni procenat za svako oštećenje'). The increase up to 20 of List čl. 6 is for the total of several damages and comes after it.
* **Priority.** One act of one day; the two classes cross and neither contains the other; neither the List nor the rulebook has a clause on a shared limit
  or on the more favourable percentage. Čl. 7 (analogy) is only for damage the List does not name.
* **The angle** is the one missing to full extension ('mjerimo ugao koji nedostaje do pune extenzije', same note), in whole degrees. How exactly a
  physician can measure it is a matter of fact.
* **One knee.** For both knees point 42 e) has its own 70 to 100 %: an exception of both classes. So is čl. 8 (a useless leg, assessed as an
  amputation), although the note itself ties that to the class over 90 degrees.
-/

namespace BihLaw.Findings.Bih2651

open BihLaw.Patterns

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta",
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- A knee that cannot be moved (ankylosis, point 42 e). -/
structure Knee where
  /-- no rights acquired before the List (čl. 1 st. 1, 3) -/
  underList : Bool
  /-- lasting damage that rehabilitation cannot remove (čl. 2) -/
  lasting : Bool
  /-- 'ukočenost', 'potpuna nemogućnost kretanja u koljenom zglobu' -/
  stiff : Bool
  /-- degrees missing to full extension ('ekstenzija zaostaje') -/
  missing : Nat
  /-- 'promjene obostrane' -/
  bothKnees : Bool
  /-- 'funkcionalno neupotrebljiv' (čl. 8) -/
  useless : Bool
  deriving Repr

/-- Point 42 e): "(ako su promjene obostrane procenat se utvrđuje u visini od 70-100%)". -/
def bothSides : Exception Knee := { source := src "Prilog tač. 42 e", holds := fun s => s.bothKnees = true }

/-- Čl. 8: "Ako je do oštećenja dijela tijela ili organa došlo u tolikoj mjeri da je funkcionalno neupotrebljiv, cijeni se kao amputacija". -/
def asAmputation : Exception Knee := { source := src "čl. 8", holds := fun s => s.useless = true }

/-- The note: "Nepovoljan položaj ukočenosti koljena je ako ekstenzija zaostaje 30-60 stepeni kada se utvrđuje procenat od 40%".
Conditions: čl. 1 and 2; a stiff knee; 30 to 60 degrees, both ends included. -/
def thirtyToSixty : Norm Knee Nat :=
  { source := src "Prilog napomena@8"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ s.stiff = true ∧ 30 ≤ s.missing ∧ s.missing ≤ 60
    exceptions := [bothSides, asAmputation]
    deontic := .duty fun _ p => p = 40 }

/-- The note: "kada ekstenzija zaostaje 60-90 stepeni kada se utvrđuje procenat 50%". Conditions as above; 60 to 90 degrees, both ends included. -/
def sixtyToNinety : Norm Knee Nat :=
  { source := src "Prilog napomena@8"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ s.stiff = true ∧ 60 ≤ s.missing ∧ s.missing ≤ 90
    exceptions := [bothSides, asAmputation]
    deontic := .duty fun _ p => p = 50 }

/-- The note: "kada ekstenzija zaostaje više od 90 stepeni utvrđuje se procenat 60%". Used only in the control. -/
def overNinety : Norm Knee Nat :=
  { source := src "Prilog napomena@8"
    scope := fun s => s.underList = true ∧ s.lasting = true ∧ s.stiff = true ∧ 90 < s.missing
    exceptions := [bothSides, asAmputation]
    deontic := .duty fun _ p => p = 60 }

def knee (deg : Nat) : Knee :=
  { underList := true, lasting := true, stiff := true, missing := deg, bothKnees := false, useless := false }

/-- Witness: one stiff knee, 60 degrees short of full extension. -/
def witness : Knee := knee 60

theorem collide : Collide thirtyToSixty sixtyToNinety witness := by
  refine ⟨⟨by simp [thirtyToSixty, witness, knee], by simp [thirtyToSixty, bothSides, asAmputation, witness, knee]⟩,
    ⟨by simp [sixtyToNinety, witness, knee], by simp [sixtyToNinety, bothSides, asAmputation, witness, knee]⟩, ?_⟩
  rintro p ⟨h1, h2⟩
  have a : p = 40 := h1
  have b : p = 50 := h2
  omega

/-- The witness in words: a first applicant with one knee stiff at 60 degrees short of full extension. The first class fixes 40 %, the second 50 %. At 45
degrees only the first governs, at 75 only the second. -/
theorem conflict : GenuineConflict thirtyToSixty sixtyToNinety :=
  genuine_of_one_act collide rfl (t₁ := knee 45) (t₂ := knee 75)
    (by simp [thirtyToSixty, knee]) (by simp [sixtyToNinety, knee]) (by simp [sixtyToNinety, knee]) (by simp [thirtyToSixty, knee])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the classes meet at 60 degrees and nowhere else. -/
theorem only_at_sixty (s : Knee) (ha : thirtyToSixty.scope s) (hb : sixtyToNinety.scope s) : s.missing = 60 := by
  simp only [thirtyToSixty, sixtyToNinety] at ha hb
  omega

/-- The sign for the end: 90 degrees is not in 'više od 90', so only '60-90' with its end can hold it. -/
theorem ninety_only_in_second : sixtyToNinety.scope (knee 90) ∧ ¬ overNinety.scope (knee 90) := by
  simp [sixtyToNinety, overNinety, knee]

/-- The first class read as 'from 30 to under 60 degrees'. -/
def thirtyToBelowSixty : Norm Knee Nat := { thirtyToSixty with scope := fun s => thirtyToSixty.scope s ∧ s.missing < 60 }

/-- Control: on that reading nothing collides. -/
theorem apart_if_end_excluded : ¬ GenuineConflict thirtyToBelowSixty sixtyToNinety :=
  not_genuine_of_no_collide fun s ⟨ha, hb, _⟩ => by
    have h1 : s.missing < 60 := ha.1.2
    have h2 : 60 ≤ s.missing := hb.1.2.2.2.1
    omega

end BihLaw.Findings.Bih2651
