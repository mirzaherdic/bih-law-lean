import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0507, cross-check (MH-609)

Second formalization, written without reading `BihLaw.Findings.Bih0507` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22):

* čl. 4 st. 1, 2 tač. a: the object of the tax is the first sale by a BiH producer and the import of excise
  products; petroleum products ("naftni derivati") are excise products.
* čl. 5 tač. a: petroleum products include "motorni benzini, uključujući i bezolovni, nezavisno od oktanske
  vrijednosti i komercijalnog naziva".
* čl. 12 st. 1: the taxpayer is "pravno lice ili preduzetnik koji akcizne proizvode iz člana 4. stav (2) tač.
  a) … uvozi i/ili proizvodi na teritoriji BiH".
* čl. 22, čl. 23 st. 1: the duty to calculate the excise arises on the first sale or on import, and the
  taxpayer "dužan je uplatiti" it.
* čl. 30 st. 1 tač. f: "Od plaćanja akciza oslobođeni su sljedeći akcizni proizvodi: … f) gorivo za avione i
  brodove u međunarodnom saobraćaju". No condition on the kind of aircraft engine.
* čl. 30 st. 2: the Upravni odbor "propisat će pravilnikom postupak po kojem se ostvaruju prava na
  oslobađanja" (a procedure, not the scope of the exemption).

**Bylaw.** Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 50/09, 80/11,
48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22):

* čl. 3 st. 1: "Motornim benzinom, u smislu člana 5. tačka a) Zakona smatra se: … b) goriva za mlazne motore
  benzinskog tipa …, c) motorni benzin za avione koji se svrstava u okviru tarifne oznake 2710 12 31 00 CT
  BiH". Aviation petrol (for piston-engined aircraft) is an excise product, motor petrol.
* čl. 44 st. 1: "Oslobađanje od plaćanja akcize iz člana 30. stav (1) tačka f) Zakona, odnosi se na gorivo
  za avione na mlazne motore koje porezni obveznik prodaje neposredno krajnjem korisniku (vlasniku) za avio
  svrhe u međunarodnom saobraćaju, odnosno uvoznik uvozi za sebe radi neposrednog korištenja u avio svrhe ili
  za korisnika (vlasnika) koji to gorivo neposredno koristi u avio svrhe u međunarodnom saobraćaju, kao i
  snabdijevanjem brodova …". Read as the exhaustive statement of what the exemption covers ('odnosi se na'):
  aircraft fuel outside it (not for jet engines) stays under the duty to pay of the law (čl. 23 st. 1).
* čl. 44 st. 2: the documents (a document of the sale; the owner-user's statement that the fuel will be used
  in international traffic). The witness has them, so the only point on which the two texts part is the
  engine type.

**The conduct.** Whether the taxpayer pays the excise on the delivery.
-/

namespace BihLaw.Findings.Bih0507CrossCheck

open BihLaw

/-- An importer's delivery of aircraft fuel. -/
structure Situation where
  /-- a legal person or entrepreneur that imports or produces petroleum products in BiH (law čl. 12 st. 1) -/
  taxpayer : Bool
  /-- the fuel is a petroleum product of law čl. 5 (aviation petrol: bylaw čl. 3 st. 1 tač. c) -/
  petroleumProduct : Bool
  /-- the fuel is fuel for aircraft ('gorivo za avione', law čl. 30 st. 1 tač. f) -/
  aircraftFuel : Bool
  /-- used in international traffic ('u međunarodnom saobraćaju', law čl. 30 st. 1 tač. f; bylaw čl. 44 st. 1) -/
  internationalTraffic : Bool
  /-- imported for, or sold directly to, the end user (owner) who uses it directly for aviation (bylaw
  čl. 44 st. 1) -/
  directToOwnerUser : Bool
  /-- the fuel is for aircraft with jet engines ('avione na mlazne motore', bylaw čl. 44 st. 1) -/
  jetEngine : Bool
  /-- the taxpayer holds the sale document and the owner-user's statement (bylaw čl. 44 st. 2) -/
  documents : Bool
  deriving Repr, DecidableEq

/-- Whether the taxpayer pays the excise. -/
structure Conduct where
  paysExcise : Bool
  deriving Repr, DecidableEq

def zoa (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

/-- Law čl. 30 st. 1 tač. f: "Od plaćanja akciza oslobođeni su sljedeći akcizni proizvodi: … gorivo za avione
i brodove u međunarodnom saobraćaju". Conditions: a taxpayer (čl. 12 st. 1), an excise product (čl. 4, 5),
fuel for aircraft, in international traffic. Allows: not paying the excise. -/
def lawExempt : Norm Situation Conduct :=
  { source := zoa "čl. 30 st. 1 tač. f",
    scope := fun s => s.taxpayer = true ∧ s.petroleumProduct = true ∧ s.aircraftFuel = true ∧
      s.internationalTraffic = true,
    deontic := .permission fun _ c => c.paysExcise = false }

/-- Bylaw čl. 44 st. 1 (read with law čl. 23 st. 1): the exemption "odnosi se na gorivo za avione na mlazne
motore koje porezni obveznik prodaje neposredno krajnjem korisniku … za avio svrhe u međunarodnom
saobraćaju, odnosno uvoznik uvozi …". Aircraft fuel that is not fuel for jet engines is outside the exemption,
so the taxpayer must pay the excise on it. Conditions: a taxpayer, an excise product, aircraft fuel, not for
jet engines. Compliant: paying. -/
def bylawNotExempt : Norm Situation Conduct :=
  { source := pravilnik "čl. 44 st. 1",
    scope := fun s => s.taxpayer = true ∧ s.petroleumProduct = true ∧ s.aircraftFuel = true ∧
      s.jetEngine = false,
    deontic := .duty fun _ c => c.paysExcise = true }

/-- The witness: an importer registered in BiH imports aviation petrol (tariff 2710 12 31 00) for a flying
club that owns piston-engined aircraft and uses the fuel directly on its flights to Croatia; the importer
holds the invoice and the club's statement that the fuel is for international traffic. -/
def witness : Situation :=
  { taxpayer := true, petroleumProduct := true, aircraftFuel := true, internationalTraffic := true,
    directToOwnerUser := true, jetEngine := false, documents := true }

theorem law_applies : lawExempt.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem bylaw_applies : bylawNotExempt.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem clash : Deontic.Clash lawExempt.deontic bylawNotExempt.deontic witness :=
  ⟨⟨false⟩, rfl, by decide⟩

/-- Aviation petrol imported for direct use on international flights of piston-engined aircraft: the law
exempts all fuel for aircraft in international traffic; the bylaw confines the exemption to fuel for
jet-engined aircraft, so the excise is due. A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawExempt bylawNotExempt :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0507CrossCheck
