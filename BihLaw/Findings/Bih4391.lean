import BihLaw.Defeasible

/-!
# BIH-4391: the aid for an unemployed mother and the liquidity of the budget, Tuzlanski kanton (rejected)

* Tuzlanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ) čl. 109 st. 1: the permanent allowance, foster
  care, placement in an institution, the protection of civilian victims of war and the compensation of pay of an employed parent 'realizovat će se u punom
  obimu, a ostali oblici zaštite utvrđeni zakonom, realizovat će se u skladu sa likvidnošću budžeta Kantona, a u skladu sa posebnom odlukom Vlade Kantona'.
* KZ čl. 79 st. 1: 'Pravo na novčanu pomoć nezaposlenoj porodilji ostvaruje se na način i pod uslovima utvrđenim Zakonom o materijalnoj podršci porodicama s
  djecom u Federaciji Bosne i Hercegovine.' St. 2: a regulation of the Government sets 'visinu, uslove i postupak' of an additional aid.
* FBiH Zakon o materijalnoj podršci porodicama s djecom (FZ2) čl. 19: 'Novčana pomoć nezaposlenoj porodilji isplaćuje se u visini 55% najniže plate u
  Federaciji'; čl. 20 st. 1: from the day of birth; čl. 29 st. 2: the money is provided in the cantons' budgets; čl. 31: paid monthly.

**KZ čl. 79 st. 1 takes the federal aid out of čl. 109.** It sends the whole right to the federal law, which says how much is paid, from when and how often.
By the rule for 'a law that refers a matter to another law' (`docs/method/conflicts.md`) it is written as an exception of čl. 109, which keeps a field of its own
(the additional aid, transport, meals, the aid for a third child: `liquidity_keeps_its_field`). The history supports it: čl. 109 is čl. 127 of the law of
2000 (12/00), when the canton set this aid itself (15 % of the average pay: čl. 92, 93 of 5/12). 5/22 čl. 2 then had it exercised only 'ukoliko su osigurana
sredstva u proračunu Kantona', under a decision of the Government; 19/22 čl. 13 took that condition out and put the reference to FZ2 in its place. The older general clause does not limit what the newer special article hands over to the federal law. This is an inference: čl. 109 names its exceptions one
by one and this aid is not among them, and čl. 79 st. 1 says 'način i uslovi', not 'visina'. Without the reference the two collide
(`conflict_without_reference`).
-/

namespace BihLaw.Findings.Bih4391

open BihLaw

/-- Forms of protection of KZ. -/
inductive Form where
  /-- one of those čl. 109 st. 1 has carried out in full -/
  | inFull
  /-- the aid for an unemployed mother (čl. 79 st. 1) -/
  | motherAid
  /-- the canton's additional aid for her (čl. 79 st. 2) -/
  | additionalMotherAid
  | other
  deriving DecidableEq, Repr

/-- A month's payment to a person entitled to a form of protection. Money in fening. -/
structure Month where
  form : Form
  /-- The mother meets FZ2 čl. 9, 17, 18 and 20, and no ground of čl. 21 ended the right. -/
  federalConditions : Bool
  /-- The lowest pay in the Federation. -/
  lowestPay : Nat
  /-- What the budget's liquidity and the Government's decision provide for the month. -/
  provided : Nat
  deriving Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := article }

/-- KZ čl. 109 st. 1, second half (quoted above), without the reference of čl. 79. Condition: a form not carried out in full. Allowed: to pay what the budget's
liquidity and the Government's decision provide. -/
def liquidityAlone : Norm Month Nat :=
  { source := cantonal "čl. 109 st. 1"
    scope := fun m => m.form ≠ .inFull
    deontic := .permission fun m amount => amount = m.provided }

/-- The same with čl. 79 st. 1 (quoted above) as its exception. -/
def liquidity : Norm Month Nat :=
  { liquidityAlone with exceptions := [{ source := cantonal "čl. 79 st. 1", holds := fun m => m.form = .motherAid }] }

/-- FZ2 čl. 19 with čl. 20 st. 1, 29 st. 2 and 31 (quoted above). Conditions: the aid for an unemployed mother, whose conditions are met. Compliant: 55 % of
the lowest pay is paid. -/
def fullAid : Norm Month Nat :=
  { source := federal "čl. 19"
    scope := fun m => m.form = .motherAid ∧ m.federalConditions = true
    deontic := .duty fun m amount => amount * 100 = 55 * m.lowestPay }

/-- Nothing collides: the federal aid is the very form čl. 79 st. 1 takes out of the clause on liquidity. -/
theorem not_genuine : ¬ GenuineConflict liquidity fullAid :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, hg.1.2.1.1.1⟩) hg

/-- The clause on liquidity is not emptied: it still governs the other forms, such as the canton's additional aid. -/
theorem liquidity_keeps_its_field (m : Month) (h : m.form = .additionalMotherAid) : liquidity.applies m := by
  refine ⟨by show m.form ≠ .inFull; rw [h]; exact Form.noConfusion, ?_⟩
  intro e he
  simp only [liquidity, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  show ¬ m.form = .motherAid
  rw [h]
  exact Form.noConfusion

/-- A month in which the lowest pay is 1.000 KM and the budget provides nothing for the aid. -/
def witness : Month := { form := .motherAid, federalConditions := true, lowestPay := 100000, provided := 0 }

/-- Control, the reading not taken: without the reference the canton may pay nothing where the federal law has 550 KM paid. -/
theorem conflict_without_reference : GenuineConflict liquidityAlone fullAid :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl Form.noConfusion, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      (0 : Nat), rfl, fun h => absurd (h : 0 * 100 = 55 * 100000) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4391
