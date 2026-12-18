import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0502: VAT refund to a taxable person not established in BiH: a right whenever the law's conditions are met (Zakon o PDV čl. 53 st. 1–2) vs refused unless the person is also VAT-registered in, and has a right to deduct under, its home country (Pravilnik o primjeni Zakona o PDV čl. 93 st. 1 tač. a and h, since 44/20)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025, corrected in `corpus/` against 46/23, 80/23 and
20/25, none of which touches čl. 12 or 53). The Indirect Taxation Authority Governing Board's Pravilnik o primjeni Zakona
o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in
`corpus/`). Formalized in MH-588.

Delegation. Law čl. 53 st. 4: 'Propise kojima će se bliže regulirati uslovi i način povrata ulaznog poreza donosi
UIO.' čl. 70 st. 2: 'UIO donosi propise za provođenje ovog zakona, uključujući i kriterije u vezi s oslobađanjima, te
način na koji se mogu ostvariti.' Rulebook čl. 1: 'Ovim pravilnikom bliže se propisuje način primjene Zakona o porezu na
dodatu vrijednost'.

Dates. Rulebook čl. 93 is the text of the Pravilnik o izmjenama i dopunama Pravilnika o primjeni Zakona o porezu na
dodatu vrijednost, Službeni glasnik BiH 44/20, čl. 1 (it replaces the whole article; the edit list in
`scripts/corpus/amendments/` has no later edit of it, and 47/22 to 45/26 leave it as it is). 44/20 is the issue of
24.7.2020 (act list of Službeni glasnik BiH on sluzbenilist.ba, `gazette_toc.py`, read in MH-588); its own clause on
entry into force was not read. Law čl. 53 is read in the current consolidation; none of 46/23, 80/23, 20/25 touches it
(the amending acts before 46/23 were not compared with the consolidation). Both govern together from the second half of
2020 to this day; the witness is a request of 2026.

Law čl. 53 st. 1: 'Svaki obveznik koji nema uspostavljeno poslovanje u Bosni i Hercegovini ima pravo na povrat ulaznog
poreza koji mu je obračunat na promet dobara i usluga izvršenih od strane obveznika iz Bosne i Hercegovine ili koji je
obračunat na uvezenu robu u Bosnu i Hercegovinu, pod uslovima i na način propisan ovim zakonom.' St. 2: 'Obveznik iz
stava 1. ovog člana ima pravo na povrat ulaznog poreza ako: 1. dobra kupi ili uveze, odnosno primi usluge u svrhu
obavljanja djelatnosti koju strani obveznik obavlja u inozemstvu, pod uslovom da bi strani obveznik imao pravo na
odbitak ulaznog poreza na tu djelatnost da je obavlja u Bosni i Hercegovini; 2. u toku perioda u kojem se priznaje pravo
na povrat ulaznog poreza, ne vrši promet dobara i usluga koji bi se smatrao prometom izvršenim u Bosni i Hercegovini,
osim: a) … b) … c) …'. St. 3: 'Obveznici imaju pravo na povrat ulaznog poreza u određenom periodu na osnovu zahtjeva koji
podnesu UIO.' čl. 12 st. 1: 'Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost.'
Rulebook čl. 93 st. 1: 'Strani porezni obveznik ima pravo na povrat PDV iz člana 53. Zakona, pod uvjetom da: a) je
porezni obveznik u smislu člana 12. Zakona, ali u zemlji u kojoj ima uspostavljeno poslovanje, kao i da je registriran
za plaćanje PDV u toj zemlji, b) nije registriran ili nema obavezu da se registrira za plaćanje PDV u Bosni i
Hercegovini, c) nema sjedište, prebivalište, poslovnu jedinicu ili drugi oblik stalnog poslovanja u Bosni i
Hercegovini, d) ne vrši promet dobara i pružanje usluga u Bosni i Hercegovini, izuzev usluga iz člana 53. stav (2) tačka
2. od a) do c) Zakona, e) je imenovao zastupnika, … f) je upisan u evidencije UIO …, g) povrat PDV traži za nabavke za
koje bi postojalo pravo na odbitak ulaznog poreza, kada bi tu djelatnost obavljao u BiH, h) povrat PDV traži za nabavke
za koje postoji pravo na odbitak u zemlji u kojoj obavlja djelatnost i ima uspostavljeno poslovanje, i) posjeduje
originale poreznih faktura …'.

Modelling choices.
* Situation: a request (law čl. 53 st. 3) for a refund of BiH input VAT by a person not established in BiH; the law's
  conditions (taxable person in the sense of čl. 12, not established in BiH, purchases for its business abroad, a right
  to deduct had it done that business in BiH, no supplies in BiH other than the services of st. 2 tač. 2 a–c) and each
  condition of rulebook čl. 93 st. 1 a–i. Rulebook c, d and g repeat the law's conditions and share their fields.
  Conduct: whether the UIO grants the refund.
* Law čl. 53 st. 1–2 is read as a permission: where its conditions are met, granting the refund is lawful ('ima pravo
  na povrat'). Whether the law also obliges the UIO to grant it is left open; the claim needs only the permission.
* Rulebook čl. 93 st. 1 is read *a contrario* as a duty: the right exists 'pod uvjetom da' a–i, so where one of them
  fails the refund is refused. The witness fails a (no VAT registration at home: its country has no VAT) and h (no right
  to deduct at home); it meets b–g and i.
* Neither law čl. 53 st. 4 ('bliže regulirati uslovi i način povrata') nor čl. 70 st. 2 is read as letting the UIO add
  substantive conditions to the right the law grants 'pod uslovima i na način propisan ovim zakonom'; neither is a clause
  the law's right yields to, so `yields` stays unset. The other conditions of čl. 93 (a representative, entry in the
  UIO's records, original invoices) are procedure, and the witness meets them.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0502

open BihLaw

/-- A request for a refund of BiH input VAT by a person not established in BiH. -/
structure Request where
  /-- The person independently carries on an economic activity: a taxable person (law čl. 12 st. 1). -/
  taxablePerson : Bool
  /-- It has established business in BiH: a seat, residence, branch or other permanent business (law čl. 53 st. 1;
  rulebook čl. 93 st. 1 tač. c). -/
  establishedInBiH : Bool
  /-- The goods were bought or imported, or the services received, for the business it carries on abroad (law čl. 53
  st. 2 tač. 1). -/
  forBusinessAbroad : Bool
  /-- It would have a right to deduct the input VAT had it carried on that business in BiH (law čl. 53 st. 2 tač. 1;
  rulebook čl. 93 st. 1 tač. g). -/
  deductibleInBiH : Bool
  /-- In the refund period it makes supplies deemed made in BiH, other than the services of law čl. 53 st. 2 tač. 2
  a–c (law čl. 53 st. 2 tač. 2; rulebook čl. 93 st. 1 tač. d). -/
  suppliesInBiH : Bool
  /-- It has filed a request for the refund with the UIO (law čl. 53 st. 3). -/
  requested : Bool
  /-- It is registered for VAT in the country where it has established business (rulebook čl. 93 st. 1 tač. a). -/
  vatRegisteredAtHome : Bool
  /-- It is registered, or obliged to register, for VAT in BiH (rulebook čl. 93 st. 1 tač. b, negated there). -/
  vatRegisteredInBiH : Bool
  /-- It has appointed a representative registered for VAT with the UIO (rulebook čl. 93 st. 1 tač. e). -/
  representative : Bool
  /-- It is entered in the UIO's records with a number for VAT refunds (rulebook čl. 93 st. 1 tač. f). -/
  inUioRecords : Bool
  /-- It has a right to deduct for these purchases in the country where it carries on its business and has
  established business (rulebook čl. 93 st. 1 tač. h). -/
  deductibleAtHome : Bool
  /-- It holds the original tax invoices of the purchases in BiH (rulebook čl. 93 st. 1 tač. i). -/
  originalInvoices : Bool
  deriving Repr

/-- What the UIO does with the request. -/
structure Decision where
  /-- The refund is granted. -/
  granted : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The law's conditions (čl. 12 st. 1, čl. 53 st. 1–3). -/
def lawConditions (r : Request) : Bool :=
  r.taxablePerson && !r.establishedInBiH && r.forBusinessAbroad && r.deductibleInBiH && !r.suppliesInBiH && r.requested

/-- Rulebook čl. 93 st. 1 a–i, all together. -/
def rulebookConditions (r : Request) : Bool :=
  (r.taxablePerson && r.vatRegisteredAtHome) && !r.vatRegisteredInBiH && !r.establishedInBiH && !r.suppliesInBiH &&
    r.representative && r.inUioRecords && r.deductibleInBiH && r.deductibleAtHome && r.originalInvoices

/-- Law čl. 53 st. 1–2: "Svaki obveznik koji nema uspostavljeno poslovanje u Bosni i Hercegovini ima pravo na povrat
ulaznog poreza … Obveznik iz stava 1. ovog člana ima pravo na povrat ulaznog poreza ako: 1. dobra kupi ili uveze, odnosno
primi usluge u svrhu obavljanja djelatnosti koju strani obveznik obavlja u inozemstvu, pod uslovom da bi strani obveznik
imao pravo na odbitak ulaznog poreza na tu djelatnost da je obavlja u Bosni i Hercegovini; 2. … ne vrši promet dobara i
usluga koji bi se smatrao prometom izvršenim u Bosni i Hercegovini, osim: …", with st. 3 ("na osnovu zahtjeva koji
podnesu UIO") and čl. 12 st. 1 ("svako lice koje samostalno obavlja privrednu djelatnost").

Conditions encoded: `lawConditions`. Allowed: the refund is granted. -/
def refund : Norm Request Decision :=
  { source := lawSrc "čl. 53 st. 1-2"
    scope := fun r => lawConditions r = true
    deontic := .permission fun _ d => d.granted = true }

/-- Rulebook čl. 93 st. 1 (a contrario): "Strani porezni obveznik ima pravo na povrat PDV iz člana 53. Zakona, pod
uvjetom da: a) je porezni obveznik u smislu člana 12. Zakona, ali u zemlji u kojoj ima uspostavljeno poslovanje, kao i
da je registriran za plaćanje PDV u toj zemlji, … h) povrat PDV traži za nabavke za koje postoji pravo na odbitak u
zemlji u kojoj obavlja djelatnost i ima uspostavljeno poslovanje, …".

Conditions encoded: a request for a refund under law čl. 53 by a taxable person not established in BiH, where one of
the conditions a–i fails. Compliant: the refund is not granted. -/
def refusal : Norm Request Decision :=
  { source := rulebookSrc "čl. 93 st. 1"
    scope := fun r => r.taxablePerson = true ∧ r.establishedInBiH = false ∧ r.requested = true ∧
      rulebookConditions r = false
    deontic := .duty fun _ d => d.granted = false }

/-- Witness: a trading company established in a country that has no VAT buys goods in BiH for its trade abroad. -/
def witness : Request :=
  { taxablePerson := true, establishedInBiH := false, forBusinessAbroad := true, deductibleInBiH := true,
    suppliesInBiH := false, requested := true, vatRegisteredAtHome := false, vatRegisteredInBiH := false,
    representative := true, inUioRecords := true, deductibleAtHome := false, originalInvoices := true }

/-- Wherever the law's conditions hold and the rulebook's conditions fail, the two collide. -/
theorem collide_of (r : Request) (hl : lawConditions r = true) (hr : rulebookConditions r = false) :
    Collide refusal refund r := by
  have ht : r.taxablePerson = true := by
    unfold lawConditions at hl; cases h : r.taxablePerson <;> simp_all
  have he : r.establishedInBiH = false := by
    unfold lawConditions at hl; cases h : r.establishedInBiH <;> simp_all
  have hq : r.requested = true := by
    unfold lawConditions at hl; cases h : r.requested <;> simp_all
  exact ⟨Norm.applies_of_no_exceptions rfl ⟨ht, he, hq, hr⟩, Norm.applies_of_no_exceptions rfl hl,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide refusal refund witness := collide_of witness rfl rfl

/-- The witness in words: in 2026 a trading company established in a country that levies no VAT, and so cannot be
VAT-registered there or deduct VAT there, buys goods from a BiH supplier for its trade abroad and pays BiH VAT. It makes
no supplies in BiH, its trade would carry a right to deduct had it been done in BiH, it has appointed a VAT-registered
representative, is entered in the UIO's records, holds the original invoices and files its request. Under law čl. 53
st. 1–2 it has the right to the refund, so granting it is lawful. Under rulebook čl. 93 st. 1 tač. a and h it has no
such right, so the UIO must refuse. The rulebook forbids what the law allows. It is a bylaw of the law and neither yields,
so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict refusal refund :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Either missing home condition alone is enough: a company registered for VAT at home whose purchases carry no right
to deduct there (tač. h only) collides too. -/
theorem collide_without_home_deduction :
    Collide refusal refund { witness with vatRegisteredAtHome := true } :=
  collide_of _ rfl rfl

/-- Control: a company VAT-registered at home with a right to deduct there, meeting every other condition, is refunded
under both texts; nothing collides. -/
theorem no_collision_registered_at_home :
    ¬ Collide refusal refund { witness with vatRegisteredAtHome := true, deductibleAtHome := true } := by
  intro ⟨⟨⟨_, _, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: a company that makes supplies in BiH is outside law čl. 53; nothing collides. -/
theorem no_collision_supplies_in_bih (r : Request) (h : r.suppliesInBiH = true) : ¬ Collide refusal refund r := by
  intro ⟨_, ⟨hl, _⟩, _⟩
  have : lawConditions r = false := by unfold lawConditions; simp [h]
  have hl' : lawConditions r = true := hl
  rw [this] at hl'
  exact Bool.noConfusion hl'

end BihLaw.Findings.Bih0502
