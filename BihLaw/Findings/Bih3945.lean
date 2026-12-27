import BihLaw.Defeasible

/-!
# BIH-3945: proceeds of objects forfeited by the Court of BiH and sold in the Brčko District: revenue of the District's budget (Brčko law on the execution of sanctions čl. 66 with 1 st. 4) vs revenue of the budget of BiH (state law on the execution of sanctions čl. 245 with 1 st. 1)

Formalized in MH-2636. The candidate compared the two rules on the applicable law; they are compared here on one point on which the laws differ.

**The Brčko law** (Službeni glasnik Brčko distrikta BiH 31/11).
* Čl. 1 st. 4: 'Prema odredbama ovog zakona izvršit će se i sankcije izrečene od Suda BiH i sudova entiteta za djela predviđena krivičnim zakonodavstvom u Bosni i Hercegovini.'
* Čl. 65 st. 1: 'Mjeru sigurnosti oduzimanja predmeta izvršava Sud, odnosno organ koji je donio odluku o primjeni ove mjere.' St. 2: the objects may be sold, destroyed or handed over.
* Čl. 66: 'Sredstva dobijena prodajom oduzetih predmeta prihodi su Budžeta Brčko distrikta BiH.'

**The state law** (Službeni glasnik BiH 22/16, official consolidated text).
* Čl. 1 st. 1: 'Ovim zakonom uređuje se izvršenje krivičnih sankcija, pritvora i drugih mjera koje izrekne Sud Bosne i Hercegovine …'; st. 6: also when they are served in an institution of an entity.
* Čl. 244: the same rule as čl. 65 of the Brčko law. Čl. 245: 'Sredstva dobivena prodajom oduzetih predmeta prihodi su Budžeta Bosne i Hercegovine.'

**Both cover the measure.** Forfeiture of objects is a safety measure (Krivični zakon BiH čl. 74), and safety measures are sanctions (čl. 5 there; Brčko Krivični zakon čl. 6). Forfeiture of proceeds of crime is no sanction in either code and is left out.

**Readings.**
1. *Where the Brčko law applies.* Čl. 1 st. 4 names no place. It is read for sanctions executed in the District, the narrower reading.
2. *Čl. 66 for the District's own courts only.* If the measures of the Court of BiH were left out of it, nothing would collide: `no_collision_if_own_courts_only`. That is the main objection: a law of the District can hardly give itself the revenue of the state. Its words say so all the same: čl. 1 st. 4
  has these sanctions executed under 'this law', and where the District wants the state law for them it says so (čl. 48, conditional release).
3. *Čl. 78 of the Brčko law* sends to the state law only what it does not regulate; čl. 66 regulates the proceeds.
4. *Sanctions of the entity courts* are not claimed.

**Priority.** Laws of two legal orders: neither *specialis* nor *posterior* reaches across them.
-/

namespace BihLaw.Findings.Bih3945

open BihLaw

inductive Court where
  | courtOfBiH
  | entityCourt
  | districtCourt
  deriving Repr, DecidableEq

/-- Objects forfeited as a safety measure in criminal proceedings. -/
structure Forfeiture where
  court : Court
  /-- the measure is executed in the Brčko District -/
  inDistrict : Bool
  /-- the objects are sold (not destroyed or handed over) -/
  sold : Bool
  /-- what the sale brought, KM -/
  proceeds : Nat
  deriving Repr

/-- How the proceeds are booked, KM. -/
structure Booking where
  toState : Nat
  toDistrict : Nat
  deriving Repr

/-- No more is booked than the sale brought. -/
def possible (s : Forfeiture) (b : Booking) : Prop := b.toState + b.toDistrict ≤ s.proceeds

def districtLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 31/11", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

/-- Brčko law čl. 66 with čl. 1 st. 1, 4 (quoted above): forfeited objects sold, the measure executed in the District, whichever court of BiH imposed it. Compliant: the whole proceeds go to the District's budget. -/
def districtRevenue : Norm Forfeiture Booking :=
  { source := districtLaw "čl. 66, čl. 1 st. 4"
    scope := fun s => s.inDistrict = true ∧ s.sold = true
    deontic := .duty fun s b => possible s b ∧ b.toDistrict = s.proceeds }

/-- State law čl. 245 with čl. 1 st. 1 (quoted above): forfeited objects sold, the measure imposed by the Court of BiH. Compliant: the whole proceeds go to the budget of BiH. -/
def stateRevenue : Norm Forfeiture Booking :=
  { source := stateLaw "čl. 245, čl. 1 st. 1"
    scope := fun s => s.court = .courtOfBiH ∧ s.sold = true
    deontic := .duty fun s b => possible s b ∧ b.toState = s.proceeds }

/-- The Court of BiH forfeits a car used for smuggling; it is sold in Brčko for 10,000 KM. -/
def witness : Forfeiture := { court := .courtOfBiH, inDistrict := true, sold := true, proceeds := 10000 }

theorem unsettled : ¬ Settled districtRevenue stateRevenue ∧ ¬ Settled stateRevenue districtRevenue :=
  unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)

/-- The witness in words: the Court of BiH forfeits a car used for smuggling, and it is sold in Brčko for 10,000 KM. The sanction of the Court of BiH is executed in the District, so by the Brčko law the money is revenue of the District's budget; the Court of BiH imposed it, so by the state law the same money is
revenue of the budget of BiH. -/
theorem conflict : GenuineConflict districtRevenue stateRevenue := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  intro b ⟨⟨h1, h2⟩, _, h3⟩
  simp only [possible, witness] at h1 h2 h3
  omega

/-! ## Controls -/

/-- Reading 2: čl. 66 only for measures of the District's own courts. -/
def ownCourtsRevenue : Norm Forfeiture Booking :=
  { districtRevenue with scope := fun s => s.court = .districtCourt ∧ s.sold = true }

theorem no_collision_if_own_courts_only (s : Forfeiture) : ¬ Collide ownCourtsRevenue stateRevenue s :=
  fun hc => Court.noConfusion (hc.1.1.1.symm.trans hc.2.1.1.1)

/-- Where the sale brings nothing, nothing collides. -/
theorem no_collision_without_proceeds (s : Forfeiture) (h : s.proceeds = 0) : ¬ Collide districtRevenue stateRevenue s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨0, 0⟩ ⟨⟨by simp [possible], h.symm⟩, by simp [possible], h.symm⟩

end BihLaw.Findings.Bih3945
