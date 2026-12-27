import BihLaw.Defeasible

/-!
# BIH-3945, cross-check (MH-2639)

Second formalization, written from the claim and the articles in `corpus/` only.

The Court of BiH orders the forfeiture of an object as a security measure and the object is sold in Brčko District. Under the District's law the money is
revenue of the District's budget (čl. 66 with čl. 1 st. 4); under the state law it is revenue of the budget of BiH (čl. 245 with čl. 1 st. 1).

* `conflict`: the same money cannot be revenue of both budgets.
* `no_collision_without_money`: where the sale brings nothing, nothing collides.
* `no_collision_if_own_courts_only`: if čl. 66 spoke only of forfeitures by the District's own courts, no case would fall under both laws.
-/

namespace BihLaw.Findings.Bih3945CrossCheck

def brckoLaw (article : String) : Source :=
  { jurisdiction := .brcko
    rank := .law
    act := "Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 31/11"
    article := article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera"
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)"
    article := article }

inductive Court where
  | bih
  /-- 'Osnovni sud' and 'Apelacioni sud Brčko distrikta BiH' -/
  | brcko
  | entity
  deriving DecidableEq

structure Situation where
  /-- The court that ordered the forfeiture. -/
  orderedBy : Court
  /-- The decision is final (čl. 4 st. 1 of both laws). -/
  final : Bool
  /-- It is the security measure 'oduzimanje predmeta', a criminal sanction; not the confiscation of gain, which has its own articles. -/
  securityMeasure : Bool
  /-- The offence is one of the criminal legislation in Bosnia and Herzegovina (Brčko čl. 1 st. 4). -/
  offenceUnderBiHLegislation : Bool
  /-- The measure is carried out in the District. Čl. 1 st. 4 does not say so; a law of the District is taken to reach no further. -/
  carriedOutInDistrict : Bool
  /-- The object was sold, not destroyed or handed over (Brčko čl. 65 st. 2, state čl. 244 st. 2). -/
  sold : Bool
  /-- What the sale brought, in fening. -/
  proceeds : Nat

/-- What is entered as revenue of each budget, in fening. -/
structure Conduct where
  toDistrict : Nat
  toBiH : Nat

/-- No more than the proceeds can be entered as revenue. -/
def withinProceeds (s : Situation) (c : Conduct) : Prop := c.toDistrict + c.toBiH ≤ s.proceeds

/-- Brčko čl. 66: 'Sredstva dobijena prodajom oduzetih predmeta prihodi su Budžeta Brčko distrikta BiH.' Čl. 1 st. 1 names the District's own courts; st. 4: 'Prema odredbama
ovog zakona izvršit će se i sankcije izrečene od Suda BiH i sudova entiteta za djela predviđena krivičnim zakonodavstvom u Bosni i Hercegovini.' For parole of
persons convicted by the Court of BiH the law sends to the state law (čl. 48); for forfeited objects it does not. -/
def revenueOfDistrict : Norm Situation Conduct :=
  { source := brckoLaw "čl. 66; čl. 1 st. 4"
    scope := fun s => s.final = true ∧ s.securityMeasure = true ∧ s.carriedOutInDistrict = true ∧ s.sold = true ∧
      (s.orderedBy = .brcko ∨ s.offenceUnderBiHLegislation = true)
    deontic := .duty fun s c => withinProceeds s c ∧ c.toDistrict = s.proceeds }

/-- State čl. 245: 'Sredstva dobivena prodajom oduzetih predmeta prihodi su Budžeta Bosne i Hercegovine.' Čl. 1 st. 1: the law governs 'izvršenje krivičnih sankcija, pritvora i
drugih mjera koje izrekne Sud Bosne i Hercegovine', wherever they are carried out. -/
def revenueOfBiH : Norm Situation Conduct :=
  { source := stateLaw "čl. 245; čl. 1 st. 1"
    scope := fun s => s.final = true ∧ s.securityMeasure = true ∧ s.sold = true ∧ s.orderedBy = .bih
    deontic := .duty fun s c => withinProceeds s c ∧ c.toBiH = s.proceeds }

/-- The Court of BiH ordered the forfeiture of a car used for an offence; it was sold in the District for 5.000 KM. -/
def witness : Situation :=
  { orderedBy := .bih, final := true, securityMeasure := true, offenceUnderBiHLegislation := true, carriedOutInDistrict := true, sold := true,
    proceeds := 500000 }

/-- The sanction was imposed by the Court of BiH (state čl. 1 st. 1) for an offence of the criminal legislation in Bosnia and Herzegovina and is carried out in the
District (Brčko čl. 1 st. 4). Each law gives the whole sum to its own budget. Two legal orders, neither text gives way. -/
theorem conflict : GenuineConflict revenueOfDistrict revenueOfBiH := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [revenueOfDistrict, revenueOfBiH, brckoLaw, stateLaw]) (fun h => h) (fun h => h)⟩
  rintro ⟨d, b⟩ ⟨⟨h, h1⟩, _, h2⟩
  simp only [withinProceeds, witness] at h h1 h2
  omega

/-- Control: a sale that brings nothing leaves nothing to divide. -/
theorem no_collision_without_money (s : Situation) (h : s.proceeds = 0) : ¬ Collide revenueOfDistrict revenueOfBiH s :=
  fun hc => hc.2.2 ⟨0, 0⟩ ⟨⟨Nat.zero_le _, h.symm⟩, Nat.zero_le _, h.symm⟩

/-- Čl. 66 read without čl. 1 st. 4, for the District's own courts ('Sud' in čl. 65 st. 1 is the Osnovni sud, čl. 2 i). -/
def revenueOfDistrictOwnCourts : Norm Situation Conduct :=
  { revenueOfDistrict with scope := fun s => revenueOfDistrict.scope s ∧ s.orderedBy = .brcko }

/-- Control: then no forfeiture falls under both laws. Not the reading taken: čl. 1 st. 4 puts sanctions of the Court of BiH under all of the law, and čl. 65 st. 1
also names the body that made the decision. -/
theorem no_collision_if_own_courts_only (s : Situation) : ¬ Collide revenueOfDistrictOwnCourts revenueOfBiH s := by
  rintro ⟨ha, hb, _⟩
  have h1 := ha.1.2
  have h2 := hb.1.2.2.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3945CrossCheck
