import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2600: income of the farms and workshops of a federal institution of social protection free of tax (FBiH 64/22 čl. 18 st. 4) vs VAT on their sales (state VAT law čl. 3, 12, 13)

Proved in MH-2667 on the wide reading of čl. 18 st. 4; the narrow reading, on which nothing collides, is a control. The text does not decide between them.

Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine (Službene novine Federacije BiH 64/22), čl. 18:
* st. 2: 'Federalne ustanove socijalne zaštite se mogu, u skladu sa zakonom, pored osnovne djelatnosti, baviti dopunskom privrednom i drugim djelatnostima
  (proizvodnja i prodaja hrane na vlastitim farmama, proizvodnja i prodaja određenih proizvoda u vlastitim radionicama i drugo).'
* st. 4: 'Imajući u vidu osnovnu svrhu bavljenja dopunskom djelatnošću, prihodi iz stava (3) ovoga člana izuzimaju se od obaveze plaćanja poreza kao i
  drugih obaveza koje nastanu obavljanjem ove djelatnosti.'

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05 to 20/25; unofficial consolidated text of the Parliamentary Assembly):
* čl. 3 tač. 1: PDV is paid on 'promet dobara i usluga … koje poreski obveznik, u okviru obavljanja svojih djelatnosti, izvrši na teritoriji Bosne i
  Hercegovine uz naknadu'; čl. 13 st. 1 tač. 1: those who pay are 'obveznici koji vrše promet dobrima ili uslugama na koje se obračunava PDV'.
* čl. 12 st. 1: 'Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost', agriculture and production included (st. 2).
* čl. 12 st. 6, 7: authorities, and legal persons founded for the tasks of administrative bodies, are not taxable for what they do as authorities, but are
  where they compete with private firms.
* čl. 44 st. 1, 2 and čl. 57 st. 1: not taxable below 100.000 KM of turnover, unless registered before.
* čl. 23: 17 %. Čl. 24 to 30: exemptions.

**The two readings.** Wide: 'poreza', without naming one, and 'drugih obaveza koje nastanu obavljanjem ove djelatnosti' take in VAT, whose liability arises
on delivery (čl. 17, 18). Narrow: what is freed is 'prihodi', and VAT is charged on supplies, not on income (state law on the system of indirect taxation
čl. 1 st. 2: 'poreze zaračunate na robu i usluge'); the FBiH profit tax law čl. 4 st. 2 taxes just these institutions for 'druge prihode sa tržišta', so
st. 4 has a field of its own without VAT.
-/

namespace BihLaw.Findings.Bih2600

open BihLaw

/-- One sale by a seller, with what the two laws ask about it. -/
structure Sale where
  /-- the seller is one of the five institutions of 64/22 čl. 4 -/
  federalInstitution : Bool
  /-- from the supplementary activity of čl. 18 st. 2 (own farm, own workshop), carried on in accordance with the law -/
  supplementaryActivity : Bool
  /-- VAT law čl. 12 st. 1 to 3: carried on independently, to earn income -/
  independentEconomicActivity : Bool
  /-- čl. 12 st. 6: a transaction the seller enters into as an authority -/
  asAuthority : Bool
  /-- čl. 12 st. 7: it competes with private firms -/
  competes : Bool
  /-- čl. 3 tač. 1 -/
  forConsideration : Bool
  inBiH : Bool
  /-- one of the exemptions of čl. 24 to 30 fits the supply -/
  exemptSupply : Bool
  /-- čl. 44 st. 2: registered for VAT before -/
  registeredBefore : Bool
  /-- čl. 57 st. 1: taxable turnover of the last year, and the turnover likely this year, in KM -/
  turnoverLastYear : Nat
  turnoverLikely : Nat
  /-- price without VAT, in fening -/
  price : Nat
  deriving DecidableEq, Repr

/-- What the seller pays because of the sale, in fening. -/
structure Payment where
  taxOnIncome : Nat
  vat : Nat
  deriving DecidableEq, Repr

inductive Reading where
  /-- every tax and every other obligation the activity gives rise to -/
  | everyTax
  /-- taxes on the income only -/
  | incomeTaxes
  deriving DecidableEq, Repr

/-- Čl. 23: 17 %. -/
def vatDue (s : Sale) : Nat := s.price * 17 / 100

/-- 64/22 čl. 18 st. 4 with st. 2 (quoted above). Conditions encoded: a federal institution of social protection; its supplementary activity. On the narrow
reading the article says nothing of VAT, so what it allows leaves the VAT as it is due. -/
def exemption (r : Reading) : Norm Sale Payment :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 64/22", article := "čl. 18 st. 4" }
    enacted := 20220820
    scope := fun s => s.federalInstitution = true ∧ s.supplementaryActivity = true
    deontic := .permission fun s c => c.taxOnIncome = 0 ∧
      match r with
      | .everyTax => c.vat = 0
      | .incomeTaxes => c.vat = vatDue s }

def vatLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

/-- VAT law čl. 3 tač. 1, čl. 12, čl. 13 st. 1 tač. 1 with čl. 44 and 57 (quoted above). Conditions encoded: an independent economic activity, not one of an
authority acting as such (unless it competes); a supply for consideration in BiH; turnover over 100.000 KM or an earlier registration. The exemptions of
čl. 24 to 30 are its exception. -/
def vatOnSupply : Norm Sale Payment :=
  { source := vatLaw "čl. 3 st. 1 tač. 1, čl. 12 st. 1, čl. 13 st. 1 tač. 1"
    scope := fun s => s.independentEconomicActivity = true ∧ (s.asAuthority = false ∨ s.competes = true) ∧
      s.forConsideration = true ∧ s.inBiH = true ∧
      (100000 < s.turnoverLastYear ∨ 100000 < s.turnoverLikely ∨ s.registeredBefore = true)
    exceptions := [{ source := vatLaw "čl. 24 do 30", holds := fun s => s.exemptSupply = true }]
    deontic := .duty fun s c => c.vat = vatDue s }

/-- An institution sells vegetables from its farm to a shop for 1.000 KM; its farm sold for 150.000 KM last year and will again. -/
def farmSale : Sale :=
  { federalInstitution := true, supplementaryActivity := true, independentEconomicActivity := true, asAuthority := false, competes := true,
    forConsideration := true, inBiH := true, exemptSupply := false, registeredBefore := false, turnoverLastYear := 150000,
    turnoverLikely := 150000, price := 100000 }

/-- Neither law yields to the other, and they are of two legal orders. -/
theorem unsettled (r : Reading) : ¬ Settled (exemption r) vatOnSupply ∧ ¬ Settled vatOnSupply (exemption r) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The witness: the farm's income comes from the supplementary activity, so čl. 18 st. 4, read widely, lets the institution pay no VAT; the same sale is a
supply for consideration by a person above the threshold, not exempt (food sold to a shop is not supplied within the institution's social services), so 170 KM
of VAT are due. -/
theorem conflict : GenuineConflict (exemption .everyTax) vatOnSupply := by
  refine ⟨farmSale, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, Or.inl rfl, rfl, rfl, Or.inl (by decide)⟩, ?_⟩, ?_⟩, unsettled _⟩
  · intro e he h
    cases he with
    | head => exact Bool.noConfusion h
    | tail _ h' => cases h'
  · exact ⟨⟨0, 0⟩, ⟨rfl, rfl⟩, fun h => absurd (show (0 : Nat) = vatDue farmSale from h) (by decide)⟩

/-! ## Controls -/

/-- If čl. 18 st. 4 frees only from taxes on income, nothing collides in any sale. -/
theorem no_collision_if_income_taxes_only (s : Sale) : ¬ Collide (exemption .incomeTaxes) vatOnSupply s := by
  rintro ⟨_, _, c, ⟨_, h⟩, hn⟩
  exact hn h

/-- At or below the threshold, and never registered, the institution owes no VAT, whatever the reading. -/
theorem no_collision_below_threshold (r : Reading) (s : Sale) (h₁ : s.turnoverLastYear ≤ 100000) (h₂ : s.turnoverLikely ≤ 100000)
    (h₃ : s.registeredBefore = false) : ¬ Collide (exemption r) vatOnSupply s := by
  rintro ⟨_, ⟨⟨_, _, _, _, h⟩, _⟩, _⟩
  rcases h with h | h | h
  · omega
  · omega
  · rw [h₃] at h; exact Bool.noConfusion h

end BihLaw.Findings.Bih2600
