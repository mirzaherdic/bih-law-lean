import BihLaw.Defeasible

/-!
# BIH-0592, cross-check (MH-681)

Second, blind formalization of BIH-0592: the sale of medical devices by wholesalers to end users such as
health institutions is allowed by the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava
(Službeni glasnik BiH 71/12, ispravka 64/13), čl. 11 st. 1 tač. a, and forbidden by the later Pravilnik o
dobroj distributivnoj praksi (GDP) medicinskih sredstava (Službeni glasnik BiH 75/18), čl. 27 st. 1, unless
the buyer holds an authorisation for wholesale or retail trade in devices. Written from the claim and the
articles in `corpus/` only, before opening the first module or the finding's explanation.

## The texts

**71/12** (the Minister of Civil Affairs, under čl. 106 st. 5 and čl. 112 st. 3 of the Zakon o lijekovima i
medicinskim sredstvima 58/08; in force 19. 9. 2012, čl. 18; the Ispravka 64/13 touches čl. 3 and 7 only; no
amendment, not repealed):

* čl. 11 st. 1: "Veletrgovci i proizvođači medicinskih sredstava mogu medicinska sredstva prodavati:
  a) krajnjim korisnicima (zdravstvenim ustanovama, zavodima i sl.); b) apotekama; c) specijalizovanim
  prodavnicama za promet medicinskih sredstava na malo."
* čl. 8 st. 1 tač. a: wholesale trade by "pravne osobe koje imaju rješenje koje je izdala Agencija o upisu
  u Registar veletrgovaca medicinskih sredstava".
* čl. 7 st. 1 tač. b: the wholesaler "obavlja djelatnost uz poštivanje dobrih praksi i zaštite zdravlja
  stanovništva u skladu s Pravilnikom o dobroj distributivnoj-veledrogerijskoj praksi".

**75/18** (the Agency's Expert Council, under čl. 16 st. 1 tač. e and f of the law; in force and applied
from 3. 11. 2018, čl. 38; repeals nothing expressly):

* čl. 1 st. 1: it sets the conditions "koje moraju ispunjavati veleprometnici medicinskih sredstava …
  prilikom nabavke, prijema, skladištenja, transporta i prodaje medicinskih sredstava".
* čl. 3 st. 1: wholesale trade only by "pravna lica koja su upisana u Registar veleprometnika medicinskih
  sredstava koji vodi Agencija" (the register of čl. 8 st. 1 tač. a of 71/12, named differently).
* čl. 27 st. 1: "Veleprometnici smiju prodavati medicinska sredstva samo pravnim i fizičkim licima koja
  posjeduju odobrenje za promet medicinskim sredstvima na veliko ili malo. …"
* čl. 27 st. 15: "U slučaju hitnosti, veleprometnik mora omogućiti hitnu dostavu medicinskih sredstava u
  skladu sa ugovorom sklopljenim sa zdravstvenom ustanovom."
* čl. 31 st. 5 tač. c: returned devices may go back on sale only if "vraćena od kupca unutar 10 dana nakon
  prvobitne otpreme, a koji ne posjeduje odobrenje za promet na veliko medicinskim sredstvima
  (specijalizovana prodavnica, apoteka, zdravstvena ustanova)".
* čl. 2 tač. i: "Snabdijevanje su sve aktivnosti pružanja, prodaje, doniranja medicinskih sredstava
  veleprometnicima, apotekama, zdravstvenim ustanovama, specijalizovanim prodavnicama ili drugim
  pravnim/fizičkim licima koja su ovlaštena za prodaju medicinskih sredstava".

**Conditions, as encoded.**

* 71/12 čl. 11 st. 1 tač. a, the wholesalers' permission: the seller is a wholesaler entered in the
  Agency's register; the buyer is an end user (a health institution, an institute or the like); the
  conduct is the sale of a medical device. No condition on the buyer's authorisations. The sentence
  grants the permission to two addressees ("Veletrgovci i proizvođači"); the manufacturers' permission is
  a norm of its own, which 75/18 (addressed to "veleprometnici") does not touch and the claim does not
  concern, so it is not modelled. Allowed: the sale.
* 75/18 čl. 27 st. 1: the seller is a wholesaler; the conduct is a sale of a medical device. Compliant: no
  sale, or a sale to a buyer holding an authorisation for wholesale or retail trade in devices. The
  buyer's authorisation is what makes the sale lawful (the content), not a condition of the rule.
* čl. 27 st. 15 is written as an `Exception` to st. 1, the broadest reading (an urgent delivery under a
  contract with a health institution); the witness is not urgent.
* Each norm is governed only from its act's entry into force: written as an `Exception` ("not yet in
  force"), as `Norm.dated` does, so that the time window does not enter the comparison of `scope`s.

**Readings and doubts.**

* *čl. 27 st. 1 means every buyer.* 75/18 itself mentions health institutions as buyers: čl. 2 tač. i
  (supply "zdravstvenim ustanovama"), čl. 27 st. 15 (contracts with health institutions), čl. 31 st. 5
  tač. c (a health institution as a buyer without a wholesale authorisation). Those show the rulebook
  expects sales to health institutions; they do not make st. 1 say anything but what it says ("samo …
  licima koja posjeduju odobrenje za promet … na veliko ili malo"). A health institution may hold a retail
  authorisation (a hospital pharmacy); the witness is one that holds none, so the conflict is real for
  such buyers and not for all health institutions.
* *71/12 čl. 7 st. 1 tač. b* binds wholesalers to "Pravilnik o dobroj distributivnoj-veledrogerijskoj
  praksi". It is a duty to follow good practice, not a clause that čl. 11 yields to a later rulebook, and
  its title is not that of 75/18; `yields` is left unset.
* *Different issuers.* 71/12 is the Minister's, 75/18 the Expert Council's, both bylaws of the state on
  the law's delegation. Whether *lex posterior* orders bylaws of different issuers is itself doubtful; the
  module lets it apply (same order, same rank, different acts), the stronger case for settling, and the
  conflict stays genuine because specialis points the other way.

## Priority

Same legal order and rank, different acts. 75/18 is later (3. 11. 2018 against 19. 9. 2012): *lex
posterior* points to it. 71/12 čl. 11 st. 1 tač. a is narrower (wholesalers' sales to end users only, a
part of all wholesalers' sales that čl. 27 st. 1 governs): *lex specialis* points to it. An earlier special
rule against a later general one is not settled by either (`unsettled_specialis_posterior`), so the
conflict is genuine.
-/

namespace BihLaw.Findings.Bih0592CrossCheck

open BihLaw

/-- Who sells. -/
inductive Seller where
  /-- a legal person entered in the Agency's register of wholesalers (71/12 čl. 8 st. 1 tač. a; 75/18
  čl. 3 st. 1) -/
  | wholesaler
  /-- a manufacturer -/
  | manufacturer
  | other
  deriving DecidableEq, Repr

/-- Who buys. -/
inductive Buyer where
  /-- an end user: a health institution, an institute or the like (71/12 čl. 11 st. 1 tač. a) -/
  | endUser
  | pharmacy
  | specialisedShop
  | wholesaler
  | other
  deriving DecidableEq, Repr

/-- A sale of a medical device. -/
structure Situation where
  /-- the date of the sale, `YYYYMMDD` -/
  date : Nat
  /-- the product is a medical device -/
  medicalDevice : Bool
  seller : Seller
  buyer : Buyer
  /-- the buyer holds an authorisation for wholesale or retail trade in medical devices (75/18 čl. 27
  st. 1) -/
  buyerTradeAuthorisation : Bool
  /-- an urgent delivery under a contract with a health institution (75/18 čl. 27 st. 15) -/
  urgentUnderContract : Bool

/-- What is done: the sale is made or not. -/
structure Conduct where
  sells : Bool

def pravilnik7112 (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava",
    gazette := "Službeni glasnik BiH 71/12, ispravka 64/13", article }

def pravilnikGdp (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o dobroj distributivnoj praksi (GDP) medicinskih sredstava",
    gazette := "Službeni glasnik BiH 75/18", article }

/-- 71/12 čl. 11 st. 1 tač. a: "Veletrgovci … medicinskih sredstava mogu medicinska sredstva prodavati:
a) krajnjim korisnicima (zdravstvenim ustanovama, zavodima i sl.)". Conditions: a wholesaler sells a
medical device to an end user. Governed from 19. 9. 2012 (čl. 18). Allowed: the sale. -/
def salePermission : Norm Situation Conduct :=
  { source := pravilnik7112 "čl. 11 st. 1 tač. a"
    enacted := 20120919
    scope := fun s => s.medicalDevice = true ∧ s.seller = .wholesaler ∧ s.buyer = .endUser
    exceptions := [{ source := pravilnik7112 "čl. 18", holds := fun s => s.date < 20120919 }]
    deontic := .permission fun _ c => c.sells = true }

/-- 75/18 čl. 27 st. 1: "Veleprometnici smiju prodavati medicinska sredstva samo pravnim i fizičkim licima
koja posjeduju odobrenje za promet medicinskim sredstvima na veliko ili malo." Conditions: a wholesaler
sells a medical device. Compliant: no sale, or the buyer holds such an authorisation. Exception: st. 15,
an urgent delivery under a contract with a health institution. Governed from 3. 11. 2018 (čl. 38). -/
def buyerRestriction : Norm Situation Conduct :=
  { source := pravilnikGdp "čl. 27 st. 1"
    enacted := 20181103
    scope := fun s => s.medicalDevice = true ∧ s.seller = .wholesaler
    exceptions := [{ source := pravilnikGdp "čl. 38", holds := fun s => s.date < 20181103 },
      { source := pravilnikGdp "čl. 27 st. 15", holds := fun s => s.urgentUnderContract = true }]
    deontic := .duty fun s c => c.sells = false ∨ s.buyerTradeAuthorisation = true }

/-- The witness: on 1. 3. 2019 a wholesaler entered in the Agency's register sells medical devices, not
urgently, to a health institution (a polyclinic) that holds no authorisation for wholesale or retail trade
in medical devices. 71/12 čl. 11 st. 1 tač. a allows the sale to an end user; 75/18 čl. 27 st. 1 allows
wholesalers to sell only to holders of such an authorisation, and its st. 15 (urgent delivery) does not
hold. -/
def witness : Situation :=
  { date := 20190301, medicalDevice := true, seller := .wholesaler, buyer := .endUser,
    buyerTradeAuthorisation := false, urgentUnderContract := false }

theorem collide : Collide salePermission buyerRestriction witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  · intro e he
    simp [salePermission] at he
    subst he
    simp [witness]
  · intro e he
    simp [buyerRestriction] at he
    rcases he with he | he <;> subst he <;> simp [witness]
  · simp [buyerRestriction, witness]

/-- A wholesaler's sale to a pharmacy: under čl. 27 st. 1 of 75/18, not under tač. a of 71/12. -/
def saleToPharmacy : Situation := { witness with buyer := .pharmacy }

/-- *Lex specialis* points to 71/12: same order and rank, and its conditions are strictly narrower. -/
theorem specialis : PrevailsBy .specialis salePermission buyerRestriction := by
  refine ⟨rfl, rfl, ?_, saleToPharmacy, ⟨rfl, rfl⟩, ?_⟩
  · intro t ⟨hm, hs, _⟩
    exact ⟨hm, hs⟩
  · simp [salePermission, saleToPharmacy, witness]

/-- *Lex posterior* points to 75/18: same order and rank, different acts, and it is later. -/
theorem posterior : PrevailsBy .posterior buyerRestriction salePermission := by
  refine ⟨rfl, rfl, ?_, by decide, by decide⟩
  simp [buyerRestriction, salePermission, pravilnikGdp, pravilnik7112]

/-- An earlier special rule against a later general one: neither is settled, and they collide in the
witness. -/
theorem conflict : GenuineConflict salePermission buyerRestriction :=
  ⟨witness, collide, unsettled_specialis_posterior specialis posterior⟩

end BihLaw.Findings.Bih0592CrossCheck
