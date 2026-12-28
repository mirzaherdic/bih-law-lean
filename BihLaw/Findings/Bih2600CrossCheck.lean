import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2600, cross-check (MH-2750)

Second formalization, written without reading `BihLaw.Findings.Bih2600` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2750 and the texts in
`corpus/fbih/zakon-o-ustanovama-socijalne-zastite-federacije-bosne-i-hercegovine/` and
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` (the unofficial consolidated text of the Parliamentary
Assembly, April 2025).

**The conflict.** The institution in Pazarić (čl. 4 st. 1 tač. d of the federal law) sells food from its own farm
to buyers in Bosnia and Herzegovina for a price, in competition with private firms, and its taxable supplies
passed 100.000 KM last year. The federal law exempts the income of this activity from "plaćanja poreza kao i drugih
obaveza koje nastanu obavljanjem ove djelatnosti" (čl. 18 st. 4), so it may keep the income and pay no VAT. The
state law makes it a taxable person whose supplies for consideration bear VAT, and has no exemption for them.

**Readings.**

* *"Porez" in čl. 18 st. 4.* The words name no tax and go on to every other obligation that arises from carrying on
  the activity. VAT arises from the supply itself (VAT law čl. 17), so from the activity. The subject of the sentence is
  "prihodi", which could point to taxes on income only; with that reading nothing collides
  (`no_conflict_if_income_taxes_only`). The words on other obligations speak against it.
* *A public body.* Čl. 12 st. 6 leaves out authorities, and legal persons set up to do the work of administrative
  bodies, for what they do as authorities. Selling farm produce is no act of authority, and st. 7 brings competition
  with private firms back in. Both paragraphs are kept (`actsAsAuthority`, `competesWithPrivate`).
* *Exemptions.* Čl. 24 to 30 of the VAT law exempt certain supplies; none is the sale of food or workshop products
  by an institution of social protection. They stay an exception of the duty (`exemptSupply`).
* *Priority.* The two laws are of different legal orders and neither gives way to the other: čl. 18 st. 2 ("u skladu sa
  zakonom") is about carrying on the activity, and čl. 86 of the federal law names no tax law.
-/

namespace BihLaw.Findings.Bih2600CrossCheck

open BihLaw

/-- A supply by a seller, with what both laws ask about. -/
structure Situation where
  /-- the seller is one of the five institutions of čl. 4 st. 1 of the federal law -/
  federalInstitution : Bool
  /-- the supply is made in the supplementary activity of čl. 18 st. 2 (food of its own farms, products of its own
  workshops and other), which brings the income of st. 3 -/
  supplementaryActivity : Bool
  /-- a supply of goods or services ("promet dobara i usluga") -/
  supply : Bool
  /-- "na teritoriji Bosne i Hercegovine" -/
  inBiH : Bool
  /-- "uz naknadu" -/
  forConsideration : Bool
  /-- the seller independently carries on an economic activity to obtain income (čl. 12 st. 1 to 3) -/
  independentEconomicActivity : Bool
  /-- a body or legal person of čl. 12 st. 6 that makes the supply as an authority -/
  actsAsAuthority : Bool
  /-- the supply competes with privately owned firms (čl. 12 st. 7) -/
  competesWithPrivate : Bool
  /-- taxable supplies of the previous year, in KM (čl. 57 st. 1) -/
  turnoverKM : Nat
  /-- the seller is already registered (čl. 44 st. 2) -/
  registered : Bool
  /-- one of the supplies čl. 24 to 30 exempt -/
  exemptSupply : Bool

/-- What the seller does about the supply. -/
structure Conduct where
  /-- accounts for the VAT due on the supply and pays it -/
  paysVat : Bool

def institutionsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 64/22", article }

def vatLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

/-- čl. 18 st. 4: "Imajući u vidu osnovnu svrhu bavljenja dopunskom djelatnošću, prihodi iz stava (3) ovoga člana
izuzimaju se od obaveze plaćanja poreza kao i drugih obaveza koje nastanu obavljanjem ove djelatnosti." The income of
st. 3 is income "ostvareni bavljenjem djelatnošću iz stava (2)", the supplementary activity of a federal
institution. The exemption lets the institution pay no tax on it. -/
def exemption : Norm Situation Conduct :=
  { source := institutionsLaw "čl. 18 st. 4"
    enacted := 20220820
    scope := fun s => s.federalInstitution = true ∧ s.supplementaryActivity = true ∧ s.forConsideration = true
    deontic := .permission fun _ c => c.paysVat = false }

/-- The seller is a taxable person: čl. 12 st. 1 ("svako lice koje samostalno obavlja privrednu djelatnost"), not
taken out by st. 6 unless st. 7 brings it back ("obavljaju se kao konkurencija firmama u privatnom vlasništvu"), and
not a small firm of čl. 44 st. 1 (at or under the threshold of čl. 57 st. 1, "prelazi … prag od 100.000 KM", unless
registered before, st. 2). -/
def TaxablePerson (s : Situation) : Prop :=
  s.independentEconomicActivity = true ∧ (s.actsAsAuthority = true → s.competesWithPrivate = true) ∧
    (100000 < s.turnoverKM ∨ s.registered = true)

/-- čl. 3 st. 1 tač. 1: "PDV se, u skladu s odredbama ovog zakona, plaća na: 1. promet dobara i usluga … koje poreski
obveznik, u okviru obavljanja svojih djelatnosti, izvrši na teritoriji Bosne i Hercegovine uz naknadu"; who pays:
čl. 13 st. 1 tač. 1, "obveznici koji vrše promet dobrima ili uslugama na koje se obračunava PDV". -/
def vatDuty : Norm Situation Conduct :=
  { source := vatLaw "čl. 3 st. 1 tač. 1"
    scope := fun s => s.supply = true ∧ s.inBiH = true ∧ s.forConsideration = true ∧ TaxablePerson s
    exceptions := [{ source := vatLaw "čl. 24 – 30", holds := fun s => s.exemptSupply = true }]
    deontic := .duty fun _ c => c.paysVat = true }

/-- Pazarić sells vegetables of its farm for a price; 150.000 KM of taxable supplies last year. -/
def witness : Situation :=
  { federalInstitution := true, supplementaryActivity := true, supply := true, inBiH := true,
    forConsideration := true, independentEconomicActivity := true, actsAsAuthority := false,
    competesWithPrivate := true, turnoverKM := 150000, registered := true, exemptSupply := false }

theorem duty_applies : vatDuty.applies witness := by
  constructor
  · exact ⟨rfl, rfl, rfl, rfl, fun _ => rfl, Or.inl (by decide)⟩
  · intro e he
    simp only [vatDuty, List.mem_singleton] at he
    subst he
    simp [witness]

/-- The witness falls under čl. 18 st. 4 (income of a federal institution from its supplementary activity) and under
čl. 3 of the VAT law (a taxable person above the threshold supplies goods in the country for a price). The first lets
it pay no VAT, the second orders payment. The laws are of different legal orders, and neither yields. -/
theorem conflict : GenuineConflict exemption vatDuty :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, duty_applies, ⟨false⟩, rfl, by simp⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: at or under the threshold, and not registered, the VAT law asks nothing. -/
theorem no_duty_under_threshold (s : Situation) (ht : s.turnoverKM ≤ 100000) (hr : s.registered = false) :
    ¬ vatDuty.applies s := by
  intro h
  rcases h.1.2.2.2.2.2 with h | h
  · omega
  · simp [hr] at h

/-- The other reading: čl. 18 st. 4 speaks of taxes on income only and says nothing about VAT, so it allows only
what the VAT law allows. -/
def exemptionIncomeTaxesOnly : Norm Situation Conduct :=
  { exemption with deontic := .permission fun _ _ => False }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_income_taxes_only : ¬ GenuineConflict exemptionIncomeTaxesOnly vatDuty :=
  fun ⟨_, ⟨_, _, _, h, _⟩, _⟩ => h

end BihLaw.Findings.Bih2600CrossCheck
