import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0498, cross-check (MH-587)

Second formalization, written without reading `BihLaw.Findings.Bih0498` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25):

* čl. 3 tač. 1: VAT is paid on supplies of goods and services a taxpayer makes in the course of its
  business in BiH for consideration.
* čl. 4 st. 3 tač. 4: a supply of goods includes "prijenos prava raspolaganja na novosagrađenim građevinskim
  objektima ili ekonomski djeljivim cjelinama u okviru tih objekata".
* čl. 25 tač. 2: "Sljedeće se oslobađa od plaćanja PDV-a: … 2. promet nepokretne imovine, izuzev prvog
  prijenosa prava svojine ili prava raspolaganja novoizgrađenom nepokretnom imovinom;"

The law does not define 'novoizgrađena nepokretna imovina'. Whatever it covers, only the **first** transfer of
such property is left out of the exemption; every later transfer of real property is exempt. The permission
encoded: on a transfer of real property that is not the first transfer of newly built property, the supplier
may charge no VAT.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 … 45/26),
made under the law's čl. 70; čl. 1: it "bliže se propisuje način primjene Zakona" (no clause by which it
yields).

* čl. 8 st. 1: a newly built building of čl. 4 st. 3 tač. 4 of the law is "a) nedovršen građevinski objekat
  i/ili ekonomski djeljiva cjelina u sklopu objekata u bilo kojoj fazi izgradnje, b) završen građevinski
  objekat … koja nije upotrebljavana ili je upotrebljavana kraće od dvije godine od momenta početka upotrebe."
* čl. 33 st. 1: the exemption covers every transfer of real property except the first transfer of a newly
  built building "u smislu člana 4. stav (3) tačka 4. Zakona i člana 8. stav (1) tačka b) ovog pravilnika".
* čl. 33 st. 2: "Oslobađanje iz stava (1) ovog člana ne odnosi se na promet objekta i/ili ekonomski djeljive
  cjeline u sklopu objekata iz člana 8. stav (1) tačka a) ovog pravilnika, neovisno od eventualne upotrebe."

So every transfer of an unfinished building is taxable, the first or a later one; a taxable supply carries VAT
(law čl. 3 tač. 1). The duty encoded: on a transfer of an unfinished building, VAT is charged.

The witness reads 'novoizgrađena' with the Pravilnik's definition (an unfinished building is newly built); the
collision does not depend on it, since a second transfer is not the first under any reading.

**Conduct.** Whether the supplier charges VAT on the transfer.

Ranks differ, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0498CrossCheck

open BihLaw

/-- A transfer of real property by a VAT taxpayer in the course of its business, for consideration. -/
structure Situation where
  /-- a supply by a taxpayer in the course of business in BiH, for consideration (law čl. 3 tač. 1) -/
  taxableSupplier : Bool
  /-- the thing transferred is real property (nepokretna imovina) -/
  realProperty : Bool
  /-- a building, or an economically divisible unit in one, unfinished at any stage of construction
  (Pravilnik čl. 8 st. 1 tač. a) -/
  unfinishedBuilding : Bool
  /-- newly built real property in the law's sense (čl. 25 tač. 2) -/
  newlyBuilt : Bool
  /-- the first transfer of ownership or of the right of disposal of it -/
  firstTransfer : Bool
  deriving Repr, DecidableEq

structure Conduct where
  vatCharged : Bool
  deriving Repr, DecidableEq

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 25 tač. 2: "promet nepokretne imovine, izuzev prvog prijenosa prava svojine ili prava
raspolaganja novoizgrađenom nepokretnom imovinom" is exempt. Conditions: a taxable supplier transfers real
property, and it is not the first transfer of newly built property. Permission: charge no VAT. -/
def lawExemption : Norm Situation Conduct :=
  { source := zpdv "čl. 25 tač. 2",
    scope := fun s => s.taxableSupplier = true ∧ s.realProperty = true ∧
      ¬ (s.newlyBuilt = true ∧ s.firstTransfer = true),
    deontic := .permission fun _ c => c.vatCharged = false }

/-- Pravilnik čl. 33 st. 2 with čl. 8 st. 1 tač. a: the exemption "ne odnosi se na promet objekta i/ili
ekonomski djeljive cjeline u sklopu objekata iz člana 8. stav (1) tačka a) ovog pravilnika, neovisno od
eventualne upotrebe". Conditions: a taxable supplier transfers an unfinished building (real property).
Duty: charge VAT. -/
def bylawDuty : Norm Situation Conduct :=
  { source := pravilnik "čl. 33 st. 2",
    scope := fun s => s.taxableSupplier = true ∧ s.realProperty = true ∧ s.unfinishedBuilding = true,
    deontic := .duty fun _ c => c.vatCharged = true }

/-- A developer sold a building under construction; the buyer, also a taxpayer, sells it on, still
unfinished. -/
def witness : Situation :=
  { taxableSupplier := true, realProperty := true, unfinishedBuilding := true, newlyBuilt := true,
    firstTransfer := false }

theorem law_applies : lawExemption.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun ⟨_, h⟩ => nomatch h⟩

theorem bylaw_applies : bylawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem clash (s : Situation) : Deontic.Clash lawExemption.deontic bylawDuty.deontic s :=
  ⟨⟨false⟩, rfl, fun h => nomatch h⟩

theorem unsettled : ¬ Settled lawExemption bylawDuty ∧ ¬ Settled bylawDuty lawExemption :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the second transfer of an unfinished building between taxpayers. It is not the first
transfer of newly built property, so the law exempts it (čl. 25 tač. 2); the rulebook denies the exemption to
every transfer of an unfinished building (čl. 33 st. 2 with čl. 8 st. 1 tač. a). Bylaw against its law,
neither yielding: genuine. -/
theorem conflict : GenuineConflict lawExemption bylawDuty :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash witness⟩, unsettled⟩

/-- The collision does not depend on reading an unfinished building as newly built in the law's sense. -/
theorem conflict_not_newlyBuilt :
    GenuineConflictAt lawExemption bylawDuty { witness with newlyBuilt := false } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun ⟨h, _⟩ => nomatch h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash _⟩, unsettled⟩

/-- Control: the first transfer of an unfinished (newly built) building is taxable under both; the law's
exemption does not govern it. -/
theorem first_transfer_no_collision :
    ¬ Collide lawExemption bylawDuty { witness with firstTransfer := true } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  exact h ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0498CrossCheck
