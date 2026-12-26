import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2445: paid leave of a BPK police officer on a death in the immediate family: up to seven working days in a year, and seven more (KU čl. 24 st. 1, 5) vs up to five (ZPS čl. 113 st. 1)

Formalized in MH-1839.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"), in force from 4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days more (čl. 71, 73), čl. 24:
* st. 1: 'Policijski službenik ima pravo plaćeno odsustvo u trajanju do sedam radnih dana u jednoj kalendarskoj godini u sljedećim slučajevima: a) smrt člana uže porodice - do
  sedam radnih dana …'
* st. 2: 'Odsustva iz stava (1) ovog člana kao i broj radnih dana odobrava policijski komesar …'
* st. 3: 'Ukupan broj radnih dana plaćenog odsustva u toku jedne kalendarske godine ne može biti veći od sedam dana.'
* st. 5: 'U slučaju da je policijski službenik iskoristio plaćeno odsustvo u trajanju od sedam dana može mu se odobriti dodatnih sedam dana plaćenog odsustva u slučaju smrti člana
  uže porodice.'

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka,
2/21 – ispravka, 11/21; amendments applied in `corpus/`, not an official consolidation; "ZPS"), čl. 113:
* st. 1: 'Policijski službenik ima pravo na plaćeno odsustvo do pet radnih dana u jednoj kalendarskoj godini u sljedećim slučajevima: smrt člana uže porodice: do pet radna dana …'
* st. 3: 'Plaćeno odsustvo iz stavova (1) i (2) ovog člana odobrava policijski komesar.'

Reading the proof rests on: 'do pet radnih dana u jednoj kalendarskoj godini' limits what the commissioner may approve on the grounds of st. 1, and not only what the officer can demand.
* For it: the figure is an upper one ('do'), for the whole year; st. 3 gives the commissioner the power to approve 'odsustvo iz stavova (1) i (2)', no other; st. 2 gives two more
  days as a separate reward. The Zakon o radu needed an express clause to let an agreement give more than that law (čl. 19 st. 2); ZPS has none.
* Against it: the sentence begins 'ima pravo'. As a mere entitlement it forbids nothing (`no_collision_if_entitlement_only`).

Modelling choices.
* Situation: an officer of the canton, while KU applies, with a death in the immediate family (a parent, spouse or child), by the paid leave already used in the calendar year on the
  grounds of KU čl. 24 st. 1 and ZPS čl. 113 st. 1. Leave under KU čl. 24 st. 4, 25 and ZPS čl. 113 st. 2 is counted apart and left out for both.
* Conduct: the working days the commissioner approves now.
* The death is a field: it is a condition of every norm here.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law").
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law.
* ZPS čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori … primjenjuju se na policijskog službenika ukoliko nije drugačije
  određeno ovim Zakonom.' It names the law's rule as the one to apply and leaves the lower rule in the text as one that collides. Read as an exception that takes the
  case out of the agreement, nothing collides (`not_genuine_if_excluded`).
* KU čl. 3 st. 2 (the most favourable right) stands in the lower act and settles nothing against a law.
-/

namespace BihLaw.Findings.Bih2445

open BihLaw BihLaw.Patterns

/-- A police officer who asks for paid leave. -/
structure Request where
  /-- 'smrt člana uže porodice' -/
  familyDeath : Bool
  /-- paid leave already used this calendar year on the grounds of st. 1 -/
  used : Nat
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- KU čl. 24 st. 1 tač. a, with st. 2 and 3 (quoted above).

Condition: a death in the immediate family. Allowed: approving days as long as the year's total does not pass seven. -/
def agreement : Norm Request (Qty .workingDay) :=
  { source := kuSource "čl. 24 st. 1"
    enacted := 20260204
    scope := fun r => r.familyDeath = true
    deontic := .permission fun r c => r.used + c.val ≤ 7 }

/-- KU čl. 24 st. 5 (quoted above).

Conditions: a death in the immediate family; the seven days are used. Allowed: approving up to seven more. -/
def agreementMore : Norm Request (Qty .workingDay) :=
  { source := kuSource "čl. 24 st. 5"
    enacted := 20260204
    scope := fun r => r.familyDeath = true ∧ r.used = 7
    deontic := mayUpTo fun _ => workingDays 7 }

/-- ZPS čl. 113 st. 1 with st. 3 (quoted above).

Condition: a death in the immediate family. Compliant: the year's total does not pass five; no day may be approved when five are used. -/
def law : Norm Request (Qty .workingDay) :=
  { source := zpsSource "čl. 113 st. 1"
    enacted := 20191113
    scope := fun r => r.familyDeath = true
    deontic := .duty fun r c => c.val = 0 ∨ r.used + c.val ≤ 5 }

/-- A parent has died; no paid leave used this year. -/
def witness : Request := { familyDeath := true, used := 0 }

/-- An officer whose parent has died, with no paid leave used in the year, asks for seven working days: the agreement lets the commissioner approve them, the law at most five.
The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    workingDays 7, by show 0 + 7 ≤ 7; omega, by show ¬ (7 = 0 ∨ 0 + 7 ≤ 5); omega⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same as long as the seven days of the agreement are not used up. -/
theorem collide_of_used (n : Nat) (h : n ≤ 6) : Collide agreement law ⟨true, n⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, workingDays (7 - n),
    by show n + (7 - n) ≤ 7; omega, by show ¬ (7 - n = 0 ∨ n + (7 - n) ≤ 5); omega⟩

/-- When seven days are used, the agreement allows seven more on such a death and the law none. -/
theorem conflict_more : GenuineConflict agreementMore law :=
  ⟨⟨true, 7⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    workingDays 7, Nat.le_refl _, by show ¬ (7 = 0 ∨ 7 + 7 ≤ 5); omega⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a request that keeps the year's total within five is approved under both. -/
theorem both_allow_five (r : Request) (c : Qty .workingDay) (h : r.used + c.val ≤ 5) :
    r.used + c.val ≤ 7 ∧ (c.val = 0 ∨ r.used + c.val ≤ 5) :=
  ⟨by omega, Or.inr h⟩

/-- Control, the other reading of ZPS čl. 113 st. 1: only what the officer may demand. -/
def lawEntitlement : Norm Request (Qty .workingDay) :=
  { law with deontic := .permission fun r c => r.used + c.val ≤ 5 }

theorem no_collision_if_entitlement_only (r : Request) : ¬ Collide agreement lawEntitlement r := fun h => h.2.2

/-- Control, the other reading of ZPS čl. 108: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Request (Qty .workingDay) :=
  { agreement with exceptions := [{ source := zpsSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2445
