import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1827: number of municipal councillors in Hercegovačko-neretvanski kanton: at most 30 (Ustav HNK čl. 69) vs between 25 and 31 above 20,000 registered voters (Izborni zakon BiH čl. 13.2): no conflict

Formalized in MH-1332: rejected.

* Ustav Hercegovačko-neretvanskog kantona, čl. 69: 'Broj vijećnika se utvrđuje statutom općine s tim da ih ne može biti više od 30.'
* Izborni zakon Bosne i Hercegovine, čl. 13.2: 'Broj članova općinskog vijeća, odnosno skupštine općine je sljedeći: 1) između jedanaest (11)
  i sedamnaest (17) članova, za općine sa brojem registriranih birača manjim od osam hiljada (8.000); 2) između sedamnaest (17) i dvadeset
  pet (25) članova, za općine sa brojem registriranih birača između osam hiljada (8.000) i dvadeset hiljada (20.000); 3) između dvadeset pet
  (25) i trideset jednog (31) člana, za općine sa brojem registriranih birača većim od dvadeset hiljada (20.000).'

The reading that decides it: **does the state range permit every number in it?** No.
* Čl. 13.2 says what the number is ('je sljedeći: između … i …'). It gives nobody a choice ('može', 'ima pravo') and does not say who
  fixes the number inside the range: it is a duty to stay within limits, and leaves the number to the entity's, the canton's and the
  municipality's rules.
* Čl. 13.3 has the same words for cantonal assemblies, where the number is fixed by the canton: čl. 22 of the same cantonal Constitution
  sets 30 deputies. Read as a permission of every number to the body elected, čl. 13.3 would collide with every constitution that sets one.
* The law sets 'principi koji važe za izbore na svim nivoima vlasti' (čl. 1.1), and chapter 13 has no word against a narrower rule.

So both are duties, and 25 to 30 meets both in the largest class; in the smaller two the ceiling of 30 is never reached.
`collides_if_permission` shows what the result rests on. Mostar (35 councillors, čl. 19.2) has its own chapter and is not a case of čl. 13.2.
-/

namespace BihLaw.Findings.Bih1827

/-- A municipality of the canton, by its registered voters. -/
structure Municipality where
  voters : Nat
  deriving Repr, DecidableEq

/-- Izborni zakon čl. 13.2: the lowest and the highest number of councillors. -/
def range (m : Municipality) : Nat × Nat :=
  if m.voters < 8000 then (11, 17) else if m.voters ≤ 20000 then (17, 25) else (25, 31)

def election : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := "čl. 13.2" }

/-- Ustav HNK čl. 69 (quoted above): every municipality of the canton. Compliant: at most 30. -/
def atMostThirty : Norm Municipality Nat :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
        act := "Ustav Hercegovačko-neretvanskog kantona",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
        article := "čl. 69" }
    scope := fun _ => True
    deontic := .duty fun _ n => n ≤ 30 }

/-- Izborni zakon čl. 13.2 (quoted above): every municipality. Compliant: a number inside the range of its class. -/
def withinRange : Norm Municipality Nat :=
  { source := election
    scope := fun _ => True
    deontic := .duty fun m n => (range m).1 ≤ n ∧ n ≤ (range m).2 }

/-- In every municipality some number meets both: the lowest of its range. -/
theorem compatible (m : Municipality) : ∃ n, n ≤ 30 ∧ (range m).1 ≤ n ∧ n ≤ (range m).2 := by
  refine ⟨(range m).1, ?_, Nat.le_refl _, ?_⟩ <;> unfold range <;> split <;> (try split) <;> decide

/-- The rejection: the two never collide. -/
theorem not_genuine : ¬ GenuineConflict atMostThirty withinRange :=
  fun ⟨m, h⟩ =>
    let ⟨n, h30, hr⟩ := compatible m
    h.1.2.2 n ⟨h30, hr⟩

/-- Čl. 13.2 read, against its words, as a permission of every number in the range. -/
def anyInRange : Norm Municipality Nat :=
  { withinRange with deontic := .permission fun m n => (range m).1 ≤ n ∧ n ≤ (range m).2 }

/-- What the result rests on: on that reading 31 councillors in a municipality with 25,000 voters would be allowed and forbidden. -/
theorem collides_if_permission : GenuineConflict anyInRange atMostThirty :=
  ⟨⟨25000⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    ⟨31, by decide, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1827
