import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3217: refund of the excise on alcohol used to make medicines, when the alcohol was bought from a dealer who is not an excise payer: due (Zakon o akcizama u BiH čl. 31 st. 2) vs refused, because the purchase was not made from an excise payer (Pravilnik o primjeni Zakona o akcizama u BiH čl. 50 st. 3 tač. b)

Bosnia and Herzegovina: Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22;
the Parliamentary Assembly's unofficial consolidation of August 2022) and Pravilnik o primjeni Zakona o akcizama u Bosni
i Hercegovini (50/09 with its eight amending rulebooks, the last 85/22). Formalized in MH-2211. Rulebook čl. 50 st. 3 is
the 50/09 text with two edits of 48/12 čl. 13 (in tač. b 'od strane poreznog' became 'od poreznog'; in tač. c the import
declaration was added), so the Board looked at tač. b again in 2012 and kept it.

The texts.
* Law čl. 31 st. 2: 'Preduzetnik i pravna lica koja koriste alkohol za proizvodnju lijekova i/ili u medicinske svrhe, kao
  i etil alkohol koji koriste kao repromaterijal u proizvodnji sredstava za čišćenje i pranje, kozmetičkih proizvoda i
  ostalih proizvoda na koje se ne plaća akciza imaju pravo na povrat uplaćenog iznosa akcize.' St. 4: 'Zahtjev za povrat
  uplaćene akcize podnosi se UIO.' St. 5: the Authority refunds within 30 days of the claim.
* Law čl. 31 st. 6: 'Upravni odbor propisat će uslove i postupak po kojem se ostvaruje pravo na povrat akcize na bazi
  normativa potrošnje po metru kvadratnom površine koja se zagrijava.'
* Rulebook čl. 50 st. 1: the right is to a refund 'u visini iznosa plaćene akcize na nabavljeni alkohol'. St. 3: the
  refund 'vrši se na osnovu pismenog zahtjeva preduzetnika i/ili pravnog lica, i uz isti se prilažu sljedeći dokazi: a)
  [registration for the activity] b) da je nabavka izvršena od poreznog obveznika iz člana 13. Zakona; c) [invoice with the
  clause that the price contains the excise and how much; on import, the import declaration] d) dokaz kupca o izvršenom
  plaćanju.'
* Law čl. 13 st. 1 with čl. 12: the taxpayer is whoever produces or imports excise goods, or buys spirits and wine straight
  from a citizen-producer. A wholesaler who resells alcohol bought from the importer is none of these; rulebook čl. 13
  adds only the person for whom goods are produced and the declarant on import.

Readings the proof rests on.
* **'uplaćenog iznosa akcize' (`LawReading`).** Read as the excise paid on that alcohol, whoever paid it in to the
  Authority (`onTheAlcohol`). The user never pays excise to the Authority itself unless it imports, so the right is about
  excise borne in the price; the rulebook reads it so too (čl. 50 st. 1 'plaćene akcize na nabavljeni alkohol', st. 3
  tač. c 'u vrijednost prodatog alkohola … sadržana pripadajuća akciza'). If the law gave the right only for excise paid
  in by the claimant's own supplier (`bySupplier`), nothing would collide (`no_collision_if_by_supplier`). The law has
  no such words.
* **Rulebook čl. 50 st. 3** is read as listing what a claim needs: the refund 'vrši se' on a claim 'uz' which the proofs
  are attached, so without the proof of tač. b it is refused (a contrario). It is not one way among several of showing that
  excise was paid: that is tač. c. Where the Board wanted to admit a dealer it said so: čl. 62 st. 1 and 2 admit a
  purchase 'od poreznog obveznika … i/ili dobavljača', who 'je izvršilo nabavku … od poreznog obveznika'.
* **No delegation.** Čl. 31 st. 6 leaves conditions ('uslove') to the Board for the refund 'na bazi normativa potrošnje po
  metru kvadratnom površine koja se zagrijava', that is, heating oil (st. 1). For alcohol the Board has only the general
  power of čl. 43 to adopt a rulebook on the application of the law.

Modelling choices. Situation: one purchase of alcohol and the claim made for it. Conduct: whether the excise is refunded.
The other proofs of čl. 50 st. 3 are conditions of the rulebook's refusal here, so that tač. b alone decides.
Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih3217

/-- Whose payment 'uplaćenog iznosa akcize' in law čl. 31 st. 2 means. -/
inductive LawReading where
  /-- The excise paid on that alcohol, whoever paid it in. -/
  | onTheAlcohol
  /-- Only excise paid in by the person who sold it to the claimant (or by the claimant as importer). -/
  | bySupplier
  deriving Repr, DecidableEq

/-- What the alcohol is used for. -/
inductive Use where
  /-- 'za proizvodnju lijekova i/ili u medicinske svrhe'. -/
  | medicine
  /-- Ethyl alcohol as a material for cleaning products, cosmetics and other products free of excise. -/
  | exciseFreeProducts
  /-- Anything else. -/
  | other
  deriving Repr, DecidableEq

/-- From whom the alcohol came. -/
inductive Supplier where
  /-- A taxpayer of law čl. 13 (producer, importer). -/
  | taxpayer
  /-- A dealer who is not one. -/
  | dealer
  /-- The claimant imported it. -/
  | ownImport
  deriving Repr, DecidableEq

/-- A purchase of alcohol and the claim for the refund. -/
structure Claim where
  /-- The claimant is an entrepreneur or a legal person ('Preduzetnik i pravna lica'). -/
  undertaking : Bool
  use : Use
  supplier : Supplier
  /-- Excise was paid on this alcohol. -/
  excisePaid : Bool
  /-- The claim was filed with the Authority (law čl. 31 st. 4). -/
  filed : Bool
  /-- Registered for the activity (rulebook čl. 50 st. 3 tač. a). -/
  registeredActivity : Bool
  /-- The invoice states that the price contains the excise, and its amount (tač. c). -/
  invoiceClause : Bool
  /-- The buyer proves that it paid the invoice (tač. d). -/
  invoicePaid : Bool
  deriving Repr

/-- What the Authority does with the claim. -/
structure Decision where
  refunded : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

/-- Law čl. 31 st. 2 and 4: "Preduzetnik i pravna lica koja koriste alkohol za proizvodnju lijekova i/ili u medicinske
svrhe, kao i etil alkohol koji koriste kao repromaterijal u proizvodnji sredstava za čišćenje i pranje, kozmetičkih
proizvoda i ostalih proizvoda na koje se ne plaća akciza imaju pravo na povrat uplaćenog iznosa akcize."

Conditions encoded: an entrepreneur or legal person, one of the two uses, excise paid, claim filed; on
`LawReading.bySupplier` also that the supplier (or the claimant as importer) is the one who paid it in. Allowed: the
refund. -/
def refundDue (r : LawReading) : Norm Claim Decision :=
  { source := lawSrc "čl. 31 st. 2"
    scope := fun s => s.undertaking = true ∧ s.use ≠ .other ∧ s.excisePaid = true ∧ s.filed = true ∧
      (r = .bySupplier → s.supplier ≠ .dealer)
    deontic := .permission fun _ d => d.refunded = true }

/-- Rulebook čl. 50 st. 3 tač. b (a contrario): "Povrat plaćene akcize iz stava (1) i (2) ovog člana vrši se na osnovu
pismenog zahtjeva preduzetnika i/ili pravnog lica, i uz isti se prilažu sljedeći dokazi: … b) da je nabavka izvršena od
poreznog obveznika iz člana 13. Zakona;".

Conditions encoded: a claim of st. 1 or 2 (the same persons and uses, excise paid), filed, with the proofs of tač. a, c
and d, for alcohol bought from someone who is not a taxpayer of čl. 13. Compliant: no refund. -/
def onlyFromTaxpayer : Norm Claim Decision :=
  { source := rulebookSrc "čl. 50 st. 3 tač. b (a contrario)"
    scope := fun s => s.undertaking = true ∧ s.use ≠ .other ∧ s.excisePaid = true ∧ s.filed = true ∧
      s.registeredActivity = true ∧ s.invoiceClause = true ∧ s.invoicePaid = true ∧ s.supplier = .dealer
    deontic := .duty fun _ d => d.refunded = false }

/-- A maker of medicines that bought alcohol from a wholesaler. -/
def witness : Claim :=
  { undertaking := true, use := .medicine, supplier := .dealer, excisePaid := true, filed := true,
    registeredActivity := true, invoiceClause := true, invoicePaid := true }

theorem collide : Collide (refundDue .onTheAlcohol) onlyFromTaxpayer witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, fun h => Use.noConfusion h, rfl, rfl, fun h => LawReading.noConfusion h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Use.noConfusion h, rfl, rfl, rfl, rfl, rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a registered maker of medicines buys 500 litres of alcohol from a wholesaler of chemicals, who
bought it from the importer; the importer paid the excise at import. The wholesaler's invoice says that the price contains
the excise and how much, and the maker has paid it, used the alcohol in medicines and claimed the refund. Law čl. 31
st. 2: it uses alcohol to make medicines and excise was paid on it, so it has the right to the refund. Rulebook čl. 50
st. 3 tač. b: it cannot prove that it bought from a producer or importer, so the refund is refused. The rulebook is a
bylaw of the law and neither yields: no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict (refundDue .onTheAlcohol) onlyFromTaxpayer :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: if the law's right covered only excise paid in by the claimant's own supplier, the two norms
would never meet. -/
theorem no_collision_if_by_supplier (s : Claim) : ¬ Collide (refundDue .bySupplier) onlyFromTaxpayer s := by
  intro ⟨ha, hb, _⟩
  exact ha.1.2.2.2.2 rfl hb.1.2.2.2.2.2.2.2

/-- Control: a purchase from a producer or importer, or the claimant's own import, is outside the refusal. -/
theorem no_collision_from_taxpayer (r : LawReading) (s : Claim) (h : s.supplier ≠ .dealer) :
    ¬ Collide (refundDue r) onlyFromTaxpayer s :=
  fun hc => h hc.2.1.1.2.2.2.2.2.2.2

end BihLaw.Findings.Bih3217
