import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0502, cross-check (MH-590)

Second formalization, written without reading `BihLaw.Findings.Bih0502` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25):

* čl. 53 st. 1: "Svaki obveznik koji nema uspostavljeno poslovanje u Bosni i Hercegovini ima pravo na povrat
  ulaznog poreza koji mu je obračunat na promet dobara i usluga izvršenih od strane obveznika iz Bosne i
  Hercegovine ili koji je obračunat na uvezenu robu u Bosnu i Hercegovinu, pod uslovima i na način propisan ovim
  zakonom."
* čl. 53 st. 2: "Obveznik iz stava 1. ovog člana ima pravo na povrat ulaznog poreza ako: 1. dobra kupi ili uveze,
  odnosno primi usluge u svrhu obavljanja djelatnosti koju strani obveznik obavlja u inozemstvu, pod uslovom da bi
  strani obveznik imao pravo na odbitak ulaznog poreza na tu djelatnost da je obavlja u Bosni i Hercegovini; 2. u
  toku perioda u kojem se priznaje pravo na povrat ulaznog poreza, ne vrši promet dobara i usluga koji bi se
  smatrao prometom izvršenim u Bosni i Hercegovini, osim: a) … b) … c) …"
* čl. 53 st. 3: refund "na osnovu zahtjeva koji podnesu UIO"; st. 4: "Propise kojima će se bliže regulirati uslovi
  i način povrata ulaznog poreza donosi UIO."
* čl. 12 st. 1 (definition): "Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost."

*Reading.* St. 1–2 give a right (a permission to obtain the refund) to every taxable person not established in
BiH whose purchases serve its activity abroad, would be deductible in BiH, and who makes no BiH supplies other
than the listed ones, on a claim to the UIO. Nothing in čl. 53 asks about the person's status in its home
country. St. 1's "pod uslovima i na način propisan ovim zakonom" refers to this law's conditions; st. 4 lets the
UIO regulate the conditions and procedure "bliže" (in more detail). Neither is a clause by which čl. 53 gives way
to the bylaw ('ako … nije drugačije određeno'), so `yields` stays at its default.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05, 21/06, 60/06,
6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26), čl. 93 st. 1: "Strani porezni
obveznik ima pravo na povrat PDV iz člana 53. Zakona, pod uvjetom da:"

* "a) je porezni obveznik u smislu člana 12. Zakona, ali u zemlji u kojoj ima uspostavljeno poslovanje, kao i da
  je registriran za plaćanje PDV u toj zemlji,"
* b) not registered and not obliged to register for VAT in BiH; c) no seat, residence, business unit or other
  permanent business in BiH; d) no supplies in BiH other than the services of čl. 53 st. 2 tač. 2 a)–c) Zakona;
  e) has appointed a representative registered for VAT with the UIO; f) is entered in the UIO's records with a
  number for refunds; g) claims for purchases that would be deductible if the activity were carried on in BiH;
* "h) povrat PDV traži za nabavke za koje postoji pravo na odbitak u zemlji u kojoj obavlja djelatnost i ima
  uspostavljeno poslovanje,"
* i) holds the original tax invoices issued under čl. 55 Zakona.

*Reading.* "Ima pravo … pod uvjetom da" lists the conditions of the right; read a contrario (a reading), a
person that fails one of them has no right to the refund, and the UIO may not grant it. The norm is formalized as
that duty: where one of a)–i) fails, no refund. The witness meets every condition but a) (in its part
"registriran za plaćanje PDV u toj zemlji") and h).

**Conduct.** Whether the input VAT of the claim is refunded.
-/

namespace BihLaw.Findings.Bih0502CrossCheck

open BihLaw

structure Situation where
  /-- the person independently carries out an economic activity (Zakon čl. 12 st. 1), here or in its home
  country -/
  taxablePerson : Bool
  /-- it has established business (a seat, residence, business unit or other permanent business) in BiH -/
  establishedInBiH : Bool
  /-- VAT was charged to it on supplies by a BiH taxable person or on goods imported into BiH -/
  inputVatChargedInBiH : Bool
  /-- the purchases serve the activity it carries on abroad (čl. 53 st. 2 tač. 1) -/
  forActivityAbroad : Bool
  /-- it would have the right to deduct for that activity if it carried it on in BiH (čl. 53 st. 2 tač. 1;
  Pravilnik čl. 93 st. 1 tač. g) -/
  deductibleIfInBiH : Bool
  /-- in the refund period it made supplies deemed made in BiH, other than the services of čl. 53 st. 2 tač. 2
  a)–c) (čl. 53 st. 2 tač. 2; Pravilnik tač. d) -/
  otherSuppliesInBiH : Bool
  /-- it has filed a refund claim with the UIO (čl. 53 st. 3) -/
  claimFiled : Bool
  /-- registered for VAT in its home country (Pravilnik tač. a) -/
  registeredForVatAtHome : Bool
  /-- registered, or obliged to register, for VAT in BiH (Pravilnik tač. b) -/
  registeredOrObligedInBiH : Bool
  /-- has appointed a representative registered for VAT with the UIO (tač. e) -/
  representative : Bool
  /-- entered in the UIO's records with a number for refunds (tač. f) -/
  inUioRecords : Bool
  /-- the purchases give a right to deduct in its home country (tač. h) -/
  deductibleAtHome : Bool
  /-- holds the original tax invoices issued under čl. 55 Zakona (tač. i) -/
  originalInvoices : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the input VAT claimed is refunded to the foreign taxable person -/
  refunded : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The conditions of čl. 53 st. 1–3 Zakona: a taxable person (čl. 12 st. 1) without established business in
BiH, charged BiH input VAT, for purchases serving its activity abroad that would be deductible in BiH, making
no other BiH supplies in the period, on a claim to the UIO. -/
def lawConditions (s : Situation) : Prop :=
  s.taxablePerson = true ∧ s.establishedInBiH = false ∧ s.inputVatChargedInBiH = true ∧
    s.forActivityAbroad = true ∧ s.deductibleIfInBiH = true ∧ s.otherSuppliesInBiH = false ∧
    s.claimFiled = true

/-- Pravilnik čl. 93 st. 1 tač. a)–i), all together. -/
def bylawConditions (s : Situation) : Prop :=
  (s.taxablePerson = true ∧ s.registeredForVatAtHome = true) ∧   -- a)
    s.registeredOrObligedInBiH = false ∧                           -- b)
    s.establishedInBiH = false ∧                                   -- c)
    s.otherSuppliesInBiH = false ∧                                 -- d)
    s.representative = true ∧                                      -- e)
    s.inUioRecords = true ∧                                        -- f)
    s.deductibleIfInBiH = true ∧                                   -- g)
    s.deductibleAtHome = true ∧                                    -- h)
    s.originalInvoices = true                                      -- i)

/-- Zakon čl. 53 st. 1–2 (with st. 3 and čl. 12 st. 1): "Svaki obveznik koji nema uspostavljeno poslovanje u
Bosni i Hercegovini ima pravo na povrat ulaznog poreza …" if the purchases serve its activity abroad and would be
deductible in BiH, and it makes no other BiH supplies. Permission: the refund. -/
def lawRefund : Norm Situation Conduct :=
  { source := zakon "čl. 53 st. 1; čl. 53 st. 2 tač. 1; čl. 53 st. 2 tač. 2",
    scope := lawConditions,
    deontic := .permission fun _ c => c.refunded = true }

/-- Pravilnik čl. 93 st. 1 (a contrario): "Strani porezni obveznik ima pravo na povrat PDV iz člana 53. Zakona,
pod uvjetom da: a) … registriran za plaćanje PDV u toj zemlji, … h) povrat PDV traži za nabavke za koje postoji
pravo na odbitak u zemlji u kojoj obavlja djelatnost …". Conditions: a refund claim under čl. 53 Zakona by a
person without established business in BiH that fails one of a)–i). Duty: no refund. -/
def bylawNoRefund : Norm Situation Conduct :=
  { source := pravilnik "čl. 93 st. 1 tač. a; čl. 93 st. 1 tač. h (a contrario)",
    scope := fun s => s.establishedInBiH = false ∧ s.inputVatChargedInBiH = true ∧ s.claimFiled = true ∧
      ¬ bylawConditions s,
    deontic := .duty fun _ c => c.refunded = false }

/-- A taxable person established in a country where it is not registered for VAT (below the home registration
threshold, or a country without VAT) and so has no right to deduct there, buys services in BiH for its activity
abroad that would be deductible in BiH, makes no BiH supplies, is not registered in BiH, has a representative and a
UIO refund number and the original invoices, and claims the refund. -/
def witness : Situation :=
  { taxablePerson := true, establishedInBiH := false, inputVatChargedInBiH := true, forActivityAbroad := true,
    deductibleIfInBiH := true, otherSuppliesInBiH := false, claimFiled := true,
    registeredForVatAtHome := false, registeredOrObligedInBiH := false, representative := true,
    inUioRecords := true, deductibleAtHome := false, originalInvoices := true }

theorem law_applies : lawRefund.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem bylaw_applies : bylawNoRefund.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => Bool.noConfusion h.1.2⟩

/-- The law allows the refund the bylaw forbids. -/
theorem clash : Deontic.Clash lawRefund.deontic bylawNoRefund.deontic witness :=
  ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

/-- A law and its bylaw, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled lawRefund bylawNoRefund ∧ ¬ Settled bylawNoRefund lawRefund :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness meets every condition of čl. 53 Zakona, so the law gives it the refund; it fails tač. a)
("registriran za plaćanje PDV u toj zemlji") and h) of Pravilnik čl. 93 st. 1, so the bylaw denies it. The law
allows what the bylaw forbids; a law and its bylaw, neither yielding: genuine (the bylaw is unlawful where it
collides). -/
theorem conflict : GenuineConflict lawRefund bylawNoRefund :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- Failing only tač. a) (registered nowhere, but the purchases deductible at home) already collides: each of
the two added conditions removes the right on its own. -/
theorem collide_only_a : Collide lawRefund bylawNoRefund { witness with deductibleAtHome := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => Bool.noConfusion h.1.2⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Failing only tač. h) collides too. -/
theorem collide_only_h : Collide lawRefund bylawNoRefund { witness with registeredForVatAtHome := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => Bool.noConfusion h.2.2.2.2.2.2.2.1⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- A person registered for VAT at home with a home right to deduct, meeting the rest, falls outside the
bylaw's prohibition: no collision. -/
theorem no_collision_registered_at_home :
    ¬ Collide lawRefund bylawNoRefund
      { witness with registeredForVatAtHome := true, deductibleAtHome := true } := by
  intro ⟨_, ⟨⟨_, _, _, h⟩, _⟩, _⟩
  exact h ⟨⟨rfl, rfl⟩, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0502CrossCheck
