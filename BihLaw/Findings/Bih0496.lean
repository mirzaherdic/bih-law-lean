import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0496: goods sold to an unrelated customer below their market value for a commercial reason, the price not given as an invoice discount: the base is the market value (Zakon o porezu na dodatu vrijednost čl. 20 st. 8) vs the consideration, čl. 20 st. 8 reaching only related-party supplies (Pravilnik o primjeni Zakona o PDV čl. 22 st. 3, with Zakon čl. 20 st. 1)

Bosnia and Herzegovina: Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23,
80/23, 20/25; the Parliamentary Assembly's consolidation) and the Indirect Taxation Authority Governing Board's
Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 and thirteen amending rulebooks to
45/26; 93/05 with the amendments applied by `scripts/corpus/tax_bylaws.py`), adopted under čl. 70 of the law.
Formalized in MH-604.

Dates. Rulebook čl. 22 was replaced whole by 35/08 čl. 7, which wrote st. 3 and st. 4 as they stand; 47/22 inserted
st. 7–8, 25/25 replaced st. 2 and added st. 9, and no amending act touched st. 3 or 4 since (the edit list
`scripts/corpus/amendments/state-pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost.json`). The witness is in
2026, when both govern.

The texts.
* Law čl. 20 st. 1: 'Poreska osnovica … prometa dobara i usluga jeste oporezivi iznos naknade … koju obveznik primi ili
  treba da primi za isporučena dobra ili pružene usluge, …, u koju nije uključen PDV, ako ovim zakonom nije drukčije
  propisano.' St. 8: 'Ako je naknada za promet dobara ili usluga manja od tržišne vrijednosti ili ako je promet izvršen
  bez naknade, osnovica je tržišna vrijednost dobara, odnosno usluga u momentu njihovog prometa, bez PDV-a.' St. 10
  tač. 1: discounts and other price reductions given to the recipient on the invoice at the latest at the time of the
  supply are not included in the base. St. 16: the Authority may set norms and standard values only for goods taken for
  private use. Čl. 70 st. 2: 'UIO donosi propise za provođenje ovog zakona, uključujući i kriterije u vezi s
  oslobađanjima, te način na koji se mogu ostvariti.' Nothing in čl. 20 limits st. 8 to related parties.
* Rulebook čl. 22 st. 3: 'Član 20. stav (8) Zakona odnosi se samo na promet dobara ili usluga koji uključuje postojanje
  porodičnih ili drugih bliskih ličnih veza, te odnosa upravljanja, vlasništva, članstva, finansijskih ili pravnih
  odnosa između dobavljača i kupca i to samo kada je ta veza ili odnos, a ne neki dokazivi komercijalni razlozi, dovela
  do vrijednosti niže od one tržišne. …' St. 4: 'Tržišna vrijednost se definira kao ukupan iznos koji bi kupac, da bi
  stekao predmetna dobra ili usluge u tom trenutku, morao, u istoj fazi trgovanja u kojoj dolazi do prometa dobara ili
  usluga i u uvjetima lojalne konkurencije, platiti isporučiocu dobara/pružaocu usluga s kojim je u poslovnom odnosu na
  teritoriji BiH. …' (and, where no similar supply can be found, for goods not less than the purchase price).

Readings the proof rests on.
* Rulebook čl. 22 st. 3 says what it says ('samo'): outside a relationship that caused the low price, law čl. 20 st. 8
  does not apply, and the base is the consideration under law čl. 20 st. 1. Both fix one base; no return can state
  both.
* Market value is taken as rulebook čl. 22 st. 4 defines it, so the witness's price is below market value on the
  rulebook's own definition: the supplier's and its competitors' price to other customers at the same stage, under
  fair competition, is 1.000 KM, and the price is below the supplier's own purchase price.
* Law čl. 20 st. 10 tač. 1 is read as the special rule for discounts given on the invoice: such a discount stays out of
  the base even where it takes the price below market value. It is an `Exception` of st. 8 (the cautious reading: it
  only removes cases), and the witness's price is a contract price, not a discount on the invoice.
* Čl. 70 st. 2 lets the Authority make rules for carrying out the law; a rule that switches off one of the law's base
  rules for unrelated parties carries out nothing. Whether the delegation could carry it does not matter for the
  conflict: *lex superior* names the law.

Modelling choices.
* Situation: one taxable supply (law čl. 3 tač. 1); its consideration and market value in fening, without VAT; whether
  supplier and customer are in a relationship that rulebook čl. 22 st. 3 lists; whether that relationship, rather than
  a commercial reason, caused the lower value; whether the difference is a discount given on the invoice at the latest
  at the supply. Conduct: the base the supplier reports, in fening.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0496

/-- One supply of goods or services. -/
structure Supply where
  /-- A supply a VAT taxpayer makes in BiH for consideration in the course of its business (law čl. 3 tač. 1). -/
  taxable : Bool
  /-- The consideration, without VAT, in fening (law čl. 20 st. 1). -/
  consideration : Nat
  /-- The market value at the time of the supply, without VAT, in fening (rulebook čl. 22 st. 4). -/
  marketValue : Nat
  /-- Supplier and customer are in a relationship rulebook čl. 22 st. 3 lists (family, management, ownership, …). -/
  related : Bool
  /-- That relationship, and not a provable commercial reason, led to the value below market value. -/
  relationCausedLowPrice : Bool
  /-- The difference is a discount given on the invoice at the latest at the supply (law čl. 20 st. 10 tač. 1). -/
  invoiceDiscount : Bool
  deriving Repr

/-- The supplier's VAT treatment of the supply. -/
structure Return where
  /-- The base it reports, in fening. -/
  base : Nat
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 20 st. 10 tač. 1: "Sljedeće se ne uključuje u osnovicu: 1. popusti i druga umanjenja cijene, koji se
primaocu dobara ili usluga daju na fakturi najkasnije u momentu izvršenja prometa dobara ili usluga;" (read as the
special rule for invoice discounts). -/
def invoiceDiscountRule : Exception Supply :=
  { source := lawSrc "čl. 20 st. 10 tač. 1", holds := fun s => s.invoiceDiscount = true }

/-- Law čl. 20 st. 8: "Ako je naknada za promet dobara ili usluga manja od tržišne vrijednosti ili ako je promet
izvršen bez naknade, osnovica je tržišna vrijednost dobara, odnosno usluga u momentu njihovog prometa, bez PDV-a."

Conditions encoded: a taxable supply whose consideration is below market value. Compliant: the base is the market
value. Exception: an invoice discount (st. 10 tač. 1). -/
def marketValueBase : Norm Supply Return :=
  { source := lawSrc "čl. 20 st. 8"
    scope := fun s => s.taxable = true ∧ s.consideration < s.marketValue
    exceptions := [invoiceDiscountRule]
    deontic := .duty fun s r => r.base = s.marketValue }

/-- Rulebook čl. 22 st. 3, with law čl. 20 st. 1: "Član 20. stav (8) Zakona odnosi se samo na promet dobara ili usluga
koji uključuje postojanje porodičnih ili drugih bliskih ličnih veza, te odnosa upravljanja, vlasništva, članstva,
finansijskih ili pravnih odnosa između dobavljača i kupca i to samo kada je ta veza ili odnos, a ne neki dokazivi
komercijalni razlozi, dovela do vrijednosti niže od one tržišne."

Conditions encoded: a taxable supply below market value where no listed relationship caused the low value. Compliant:
the base is the consideration (law čl. 20 st. 1, st. 8 being excluded). -/
def onlyRelatedParties : Norm Supply Return :=
  { source := rulebookSrc "čl. 22 st. 3"
    scope := fun s => s.taxable = true ∧ s.consideration < s.marketValue ∧
      ¬ (s.related = true ∧ s.relationCausedLowPrice = true)
    deontic := .duty fun s r => r.base = s.consideration }

/-- Witness: an unrelated customer buys for 600,00 KM goods whose market value is 1.000,00 KM; no invoice discount. -/
def witness : Supply :=
  { taxable := true, consideration := 60000, marketValue := 100000, related := false,
    relationCausedLowPrice := false, invoiceDiscount := false }

theorem clash (s : Supply) (h : s.consideration < s.marketValue) :
    Deontic.Clash marketValueBase.deontic onlyRelatedParties.deontic s := by
  intro r ⟨h₁, h₂⟩
  have : r.base = s.marketValue := h₁
  have : r.base = s.consideration := h₂
  omega

theorem marketValueBase_applies {s : Supply} (ht : s.taxable = true) (hlt : s.consideration < s.marketValue)
    (hd : s.invoiceDiscount = false) : marketValueBase.applies s := by
  refine ⟨⟨ht, hlt⟩, ?_⟩
  intro e he
  simp only [marketValueBase, List.mem_singleton] at he
  subst he
  show ¬ s.invoiceDiscount = true
  rw [hd]
  exact Bool.noConfusion

theorem collide : Collide marketValueBase onlyRelatedParties witness :=
  ⟨marketValueBase_applies rfl (by decide) rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, fun h => Bool.noConfusion h.1⟩,
    clash witness (by decide)⟩

/-- The witness in words: in March 2026 a VAT-registered dealer in Sarajevo sells a machine to a company it has no
family, management, ownership, membership, financial or legal tie with, for a contract price of 600,00 KM without VAT,
to win the company for a later service contract. The dealer bought the machine for 800,00 KM, and it and its
competitors sell the same machine to other customers at the same stage of trade, under fair competition, for
1.000,00 KM; the invoice states 600,00 KM as the price, with no discount. Law čl. 20 st. 8: the consideration is below
market value, so the base is 1.000,00 KM. Rulebook čl. 22 st. 3: st. 8 applies only where a listed relationship caused
the low price, so the base is the consideration, 600,00 KM. The dealer must report one base. The rulebook is a bylaw of
the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict marketValueBase onlyRelatedParties :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Every taxable supply below market value between unrelated parties, without an invoice discount, collides. -/
theorem collide_of_unrelated (s : Supply) (ht : s.taxable = true) (hlt : s.consideration < s.marketValue)
    (hr : s.related = false) (hd : s.invoiceDiscount = false) :
    Collide marketValueBase onlyRelatedParties s :=
  ⟨marketValueBase_applies ht hlt hd,
    Norm.applies_of_no_exceptions rfl ⟨ht, hlt, fun h => by rw [hr] at h; exact Bool.noConfusion h.1⟩,
    clash s hlt⟩

/-- Control: where a listed relationship caused the low price, the rulebook applies st. 8 too; no collision. -/
theorem no_collision_if_relation_caused (s : Supply) (hr : s.related = true) (hc : s.relationCausedLowPrice = true) :
    ¬ Collide marketValueBase onlyRelatedParties s := by
  intro ⟨_, ⟨⟨_, _, hn⟩, _⟩, _⟩
  exact hn ⟨hr, hc⟩

/-- Control: a consideration at or above market value is under neither. -/
theorem no_collision_at_market_value (s : Supply) (h : s.marketValue ≤ s.consideration) :
    ¬ Collide marketValueBase onlyRelatedParties s := by
  intro ⟨⟨⟨_, hlt⟩, _⟩, _⟩
  omega

/-- Control: a discount given on the invoice stays out of the base under the law too (st. 10 tač. 1). -/
theorem no_collision_invoice_discount (s : Supply) (h : s.invoiceDiscount = true) :
    ¬ Collide marketValueBase onlyRelatedParties s := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall invoiceDiscountRule (List.mem_singleton.mpr rfl) h

end BihLaw.Findings.Bih0496
