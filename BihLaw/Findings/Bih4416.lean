import BihLaw.Defeasible

/-!
# BIH-4416: price of a place in a home not founded by Kanton 10 for a resident placed by the centre: not above the price of the canton's own homes (Zakon o socijalnoj skrbi čl. 212) vs set by the founder (FBiH Zakon o osnovama socijalne zaštite čl. 45 st. 1)

Formalized in MH-3758 and rejected.

K: Kanton 10, Zakon o socijalnoj skrbi, Narodne novine Hercegbosanske županije 5/98, 6/23 (in force 5. 4. 1998, applied from 1. 6. 1998, čl. 242). F: FBiH Zakon o osnovama socijalne zaštite,
zaštite civilnih žrtava rata i zaštite porodice sa djecom, Službene novine Federacije BiH 36/99 to 16/23.

* K čl. 210: 'Cijenu usluga doma kojeg je osnivač Županija utvrđuje ministarstvo nadležno za poslove socijalne skrbi ovisno o vrsti smještaja, pruženim uslugama te kategoriji doma.'
* K čl. 211: 'Cijenu usluga skrbi izvan vlastite obitelji u domu socijalne skrbi kojeg osnivač nije Županija utvrđuje vlasnik, odnosno osnivač.'
* K čl. 212: 'Cijenu usluga skrbi izvan vlastite obitelji za korisnika koji je rješenjem centra za socijalnu skrb smješten u domu kojeg osnivač nije Županija ne može biti veća od cijene iz
  članka 210. ovoga Zakona.'
* F čl. 45 st. 1: 'Cijenu usluge koju pruža ustanova utvrđuje osnivač ustanove.' F čl. 49 st. 1: 'Osnivanje i rad ustanova … uređuje se propisom kantona.'

**No collision.** F says who sets the price and nothing on its height; K čl. 212 says how high it may be for one group of residents and leaves the setting to the founder. A founder who sets the
ministry's price, or a lower one, honours both (`compatible`, `not_genuine`). K itself uses the verb so: čl. 211 repeats the founder's power in the words of F, and čl. 212 stands beside it as a limit.

An inference: 'utvrđuje' carries no words on a free choice, and a power is used within the laws (as decided for BIH-4456). Read as leave to set any price, F would allow what K forbids: the control
`conflict_if_free_choice`. Where the canton has no home of its own there is no price of čl. 210, and the limit has no content (`no_limit_without_price`).
-/

namespace BihLaw.Findings.Bih4416

open BihLaw

/-- A price to be set in an institution. -/
structure Case where
  /-- the institution is a home ('dom socijalne skrbi') -/
  home : Bool
  foundedByCanton : Bool
  /-- the resident was placed by a decision of the centre, not by a contract -/
  placedByCentre : Bool
  /-- the ministry's price of čl. 210 for the same kind of place, in KM a month, if there is one -/
  ministryPrice : Option Nat

inductive Setter where
  | founder
  | other
  deriving DecidableEq, Repr

structure Price where
  setBy : Setter
  amount : Nat

/-- K čl. 212 with čl. 210. Conditions: a home the canton did not found; a resident placed by the centre's decision; a price of čl. 210. Compliant: not above that price. -/
def ceiling : Norm Case Price :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
                gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := "čl. 212" }
    enacted := 19980405
    scope := fun c => c.home = true ∧ c.foundedByCanton = false ∧ c.placedByCentre = true ∧ ∃ p, c.ministryPrice = some p
    deontic := .duty fun c x => ∀ p, c.ministryPrice = some p → x.amount ≤ p }

/-- F čl. 45 st. 1. Every institution. Compliant: the founder sets the price. The height is left open. -/
def setByFounder : Norm Case Price :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom",
                gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := "čl. 45 st. 1" }
    scope := fun _ => True
    deontic := .duty fun _ x => x.setBy = .founder }

/-- Whatever the ministry's price, the founder can set that very price and honour both. -/
theorem compatible (c : Case) (p : Nat) (h : c.ministryPrice = some p) :
    ∃ x : Price, x.setBy = .founder ∧ x.amount = p ∧ ∀ q, c.ministryPrice = some q → x.amount ≤ q :=
  ⟨⟨.founder, p⟩, rfl, rfl, fun _ hq => Nat.le_of_eq (Option.some.inj (h.symm.trans hq))⟩

/-- The rejection: in no case do the two articles collide. -/
theorem not_genuine : ¬ GenuineConflict ceiling setByFounder := by
  intro ⟨c, ⟨ha, _, h⟩, _⟩
  obtain ⟨p, hp⟩ := ha.1.2.2.2
  obtain ⟨x, h1, _, h2⟩ := compatible c p hp
  exact h x ⟨h2, h1⟩

/-- Without a price of čl. 210 the limit does not apply. -/
theorem no_limit_without_price (c : Case) (h : c.ministryPrice = none) : ¬ ceiling.applies c :=
  fun ha => ha.1.2.2.2.elim fun _ hp => Option.noConfusion (h.symm.trans hp)

/-- The reading not taken: F lets the founder set whatever price it likes. -/
def freeChoice : Norm Case Price :=
  { setByFounder with deontic := .permission fun _ x => x.setBy = .founder }

/-- Control: an association's home costs 1.500 KM, the canton's own homes 1.200 KM; for a resident placed by the centre F would then allow what K forbids. -/
theorem conflict_if_free_choice : GenuineConflict ceiling freeChoice :=
  ⟨⟨true, false, true, some 1200⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, 1200, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      ⟨.founder, 1500⟩, rfl, fun h => absurd (h 1200 rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

end BihLaw.Findings.Bih4416
