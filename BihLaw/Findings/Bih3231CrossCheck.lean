import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3231, cross-check (MH-2410)

Second formalization, written without reading `BihLaw.Findings.Bih3231` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2410 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` ("the law") and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/` ("the rulebook").

**The texts.**

* Law čl. 30 st. 1: "Sljedeće se oslobađa od plaćanja PDV-a: … 2. isporuka dobara, pod uslovom da su: … c) isporučena unutar slobodne zone i slobodnih
  skladišta". St. 2: the places are defined by customs rules (a free zone is a fenced part of the customs territory: Zakon o carinskoj
  politici čl. 183, Zakon o slobodnim zonama u BiH čl. 2 st. 1).
* Law čl. 4 st. 2: "Dobrima se smatraju i voda, električna energija, plin, toplotna energija ili slično."
* Law čl. 30 st. 3: every exemption of the article holds "samo pod uslovom da određena dobra nisu puštena u slobodan promet i da je iznos PDV-a koji
  dospijeva puštanjem robe u slobodni promet jednak iznosu koji bi bio obračunat i naplaćen da su takva dobra oporeziva".
* Law čl. 31: "UIO propisuje uslove za primjenu oslobađanja propisanih čl. 24. - 30. ovog zakona."
* Rulebook čl. 60 st. 1: the exemption is for goods that serve to produce, or trade in, goods meant for export and that are "b) isporučuju u slobodnu zonu i u
  okviru slobodne zone"; st. 4: the documents needed.
* Rulebook čl. 60 st. 3: "Oslobađanje iz stava (1) ovog člana ne odnosi se na dobra čija se isporuka vrši putem prijenosnog i distributivnog sistema
  upotrebom energetskih vodova i cjevovoda (gas, električna energija, energija za grijanje ili hlađenje i voda). Na unos ovih dobara primjenjuju opće
  odredbe o pravu na odbitak PDV."

**Reading.** Electricity, gas and water are goods for the whole law, so also in čl. 30. Podtač. c is about goods delivered inside the zone, so the witness is
a supply whose start and end are both there; whether current from the public grid outside is delivered "unutar" the zone (c) or into it is left
aside. Čl. 31 lets the Authority set conditions for applying the exemption, which the model grants it in full
(`rulebookConditions`, part of the law's own scope); st. 3 is no condition anyone could meet but the exclusion of a kind of goods the law counts in.
Both limbs of čl. 30 st. 3 are conditions of the law's norm.
-/

namespace BihLaw.Findings.Bih3231CrossCheck

open BihLaw

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25"
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article }

/-- One supply. -/
structure Situation where
  /-- a supply of goods, for consideration, by a taxable person in BiH (law čl. 3 tač. 1) -/
  taxableSupplyOfGoods : Bool
  /-- electricity, gas, heat, cooling energy or water (law čl. 4 st. 2) through lines or pipes (rulebook čl. 60 st. 3) -/
  byLinesOrPipes : Bool
  /-- delivered inside a free zone (law čl. 30 st. 1 tač. 2 podtač. c) -/
  withinFreeZone : Bool
  /-- released for free circulation (law čl. 30 st. 3) -/
  releasedToFreeCirculation : Bool
  /-- the VAT due on release would equal that on a taxable import and supply (law čl. 30 st. 3) -/
  vatOnReleaseEqual : Bool
  /-- the goods serve production or trade for export, and the documents are there (rulebook čl. 60 st. 1 and 4, under law čl. 31) -/
  rulebookConditions : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | chargeNoVat
  | chargeVat
  deriving DecidableEq, Repr

/-- Law čl. 30 st. 1 tač. 2 podtač. c with st. 3, čl. 4 st. 2 and the conditions set under čl. 31: exempt, whatever the goods. -/
def lawExempt : Norm Situation Conduct :=
  { source := zpdv "čl. 30 st. 1 tač. 2 podtač. c; čl. 30 st. 3; čl. 4 st. 2"
    scope := fun s => s.taxableSupplyOfGoods = true ∧ s.withinFreeZone = true ∧ s.releasedToFreeCirculation = false ∧
      s.vatOnReleaseEqual = true ∧ s.rulebookConditions = true
    deontic := .permission fun _ c => c = .chargeNoVat }

/-- Rulebook čl. 60 st. 3: no exemption for goods supplied through lines and pipes, so VAT is charged as on any supply. -/
def rulebookTaxes : Norm Situation Conduct :=
  { source := pravilnik "čl. 60 st. 3"
    scope := fun s => s.taxableSupplyOfGoods = true ∧ s.withinFreeZone = true ∧ s.byLinesOrPipes = true
    deontic := .duty fun _ c => c = .chargeVat }

theorem collide_for_lines_and_pipes (s : Situation) (h : lawExempt.applies s) (hl : s.byLinesOrPipes = true) :
    Collide lawExempt rulebookTaxes s :=
  ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.1, hl⟩, .chargeNoVat, rfl, fun hc => nomatch hc⟩

/-- A company with a power plant inside a free zone sells electricity over the zone's network to a factory there that makes goods for export;
the contract, invoice, statement and customs papers are in order, and the current is used up in the zone. -/
def witness : Situation :=
  { taxableSupplyOfGoods := true, byLinesOrPipes := true, withinFreeZone := true, releasedToFreeCirculation := false
    vatOnReleaseEqual := true, rulebookConditions := true }

theorem witness_law : lawExempt.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem unsettled : ¬ Settled lawExempt rulebookTaxes ∧ ¬ Settled rulebookTaxes lawExempt :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3231.** Electricity is goods and is delivered within the zone, so the law exempts the witness's supply; it comes over lines, so the
rulebook taxes it. A bylaw does not displace its law. -/
theorem conflict : GenuineConflict lawExempt rulebookTaxes :=
  ⟨witness, collide_for_lines_and_pipes witness witness_law rfl, unsettled⟩

/-- Control: čl. 31 read as letting the Authority also decide which goods the exemption covers. -/
def ifLawYields : Norm Situation Conduct :=
  { lawExempt with yields := fun src => src.rank = .bylaw }

theorem settled_if_law_yields : Settled rulebookTaxes ifLawYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3231CrossCheck
