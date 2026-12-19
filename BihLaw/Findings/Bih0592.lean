import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0592: sale of medical devices by wholesalers to end users such as health institutions: allowed by the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (71/12, čl. 11 st. 1 tač. a), forbidden by the later Pravilnik o dobroj distributivnoj praksi (GDP) medicinskih sredstava (75/18, čl. 27 st. 1) unless the buyer holds an authorisation for wholesale or retail trade in devices

Formalized in MH-678. Two state bylaws under the Zakon o lijekovima i medicinskim sredstvima (58/08):
* Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (Službeni glasnik BiH 71/12, ispravka 64/13; the
  Ispravka touches only čl. 3 and 7), adopted by the Minister of Civil Affairs under law čl. 106 st. 5 and čl. 112
  st. 3; in force from 19. 9. 2012 (čl. 18); not repealed (its `meta.json` validity).
* Pravilnik o dobroj distributivnoj praksi (GDP) medicinskih sredstava (Službeni glasnik BiH 75/18), adopted by the
  Agency's Expert Council "Na osnovu člana 16. stav (1) tačka e) i f)" of the law (bylaws under the law; good
  practices); "stupa na snagu i primjenjivaće se osmog dana od dana objave" (čl. 38): from 3. 11. 2018. It repeals
  nothing expressly.

71/12 čl. 11 st. 1: "Veletrgovci i proizvođači medicinskih sredstava mogu medicinska sredstva prodavati: a) krajnjim
korisnicima (zdravstvenim ustanovama, zavodima i sl.); b) apotekama; c) specijalizovanim prodavnicama za promet
medicinskih sredstava na malo." čl. 8 st. 1 tač. a: wholesale trade by "pravne osobe koje imaju rješenje koje je
izdala Agencija o upisu u Registar veletrgovaca medicinskih sredstava".
75/18 čl. 1 st. 1: it sets the conditions "koje moraju ispunjavati veleprometnici medicinskih sredstava … prilikom
nabavke, prijema, skladištenja, transporta i prodaje medicinskih sredstava". čl. 3 st. 1: wholesale only by "pravna
lica koja su upisana u Registar veleprometnika medicinskih sredstava koji vodi Agencija". čl. 27 st. 1:
"Veleprometnici smiju prodavati medicinska sredstva samo pravnim i fizičkim licima koja posjeduju odobrenje za promet
medicinskim sredstvima na veliko ili malo." St. 15: "U slučaju hitnosti, veleprometnik mora omogućiti hitnu dostavu
medicinskih sredstava u skladu sa ugovorom sklopljenim sa zdravstvenom ustanovom."

Priority (the question the issue sets). The two rulebooks are of one legal order and, for this framework, one rank
(bylaws of state bodies under the same law; the law ranks neither author over the other: the minister's delegations,
čl. 106 st. 5 and čl. 112 st. 3, and the Expert Council's general power, čl. 16 st. 1 tač. e and f, stand side by
side). *Lex posterior* is applied across the two authors, as `PrevailsBy .posterior` applies it to any two acts of one
order and rank: 75/18 is the later. It does not settle, because *lex specialis* points the other way: on the sale by a
wholesaler, 71/12 čl. 11 st. 1 tač. a names the buyers (end users, health institutions), 75/18 čl. 27 st. 1 governs
every sale: *lex posterior generalis* against *lex prior specialis* (`unsettled_specialis_posterior`). A reading that
denied *lex posterior* across authors would have to deny *lex specialis* too (both presume one norm-giver whose rules
are read together); then no rule orders the two and the collision is genuine as well. Only applying specialis but not
posterior would settle it (for 71/12), and nothing supports that split.

Modelling choices.
* Situation: a sale of a registered medical device (71/12 čl. 12 tač. a; 75/18 čl. 3 st. 2) by a legal person entered
  in the Agency's register of wholesalers (71/12 "veletrgovac", čl. 8 st. 1 tač. a; 75/18 "veleprometnik", čl. 3
  st. 1: the one register of law čl. 112 st. 1). The seller is fixed in the situation type, for both norms alike. 71/12
  čl. 11 st. 1 gives one permission to each of its addressees; manufacturers selling their own devices, whom 75/18
  čl. 27 st. 1 does not address, are its other permission and outside this model. Fields: the buyer is an end user
  (health institution, zavod or similar); the buyer holds an authorisation for wholesale or retail trade in devices;
  the sale is an urgent delivery under a contract with a health institution. Conduct: whether the sale is made.
* 75/18 čl. 27 st. 15 is written as an exception to st. 1, to stay on the safe side (an urgent delivery under a
  contract with a health institution); the witness is no urgent delivery.
* `enacted`: 71/12 from 19. 9. 2012, 75/18 from 3. 11. 2018.
-/

namespace BihLaw.Findings.Bih0592

open BihLaw

/-- A sale of a registered medical device by a wholesaler entered in the Agency's register. -/
structure Sale where
  /-- The buyer is an end user: a health institution, a zavod or similar (71/12 čl. 11 st. 1 tač. a). -/
  buyerEndUser : Bool
  /-- The buyer holds an authorisation for wholesale or retail trade in medical devices (75/18 čl. 27 st. 1). -/
  buyerTradeAuthorisation : Bool
  /-- The sale is an urgent delivery under a contract with a health institution (75/18 čl. 27 st. 15). -/
  urgentContractDelivery : Bool
  deriving Repr

/-- Whether the sale is made. -/
structure Conduct where
  sold : Bool
  deriving DecidableEq, Repr

def src71 (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava",
    gazette := "Službeni glasnik BiH 71/12, ispravka 64/13", article }

def src75 (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o dobroj distributivnoj praksi (GDP) medicinskih sredstava",
    gazette := "Službeni glasnik BiH 75/18", article }

/-- 75/18 čl. 27 st. 15 (quoted in the module header). Safe side. -/
def urgentDelivery : Exception Sale :=
  { source := src75 "čl. 27 st. 15", holds := fun s => s.urgentContractDelivery = true }

/-- 71/12 čl. 11 st. 1 tač. a (quoted in the module header).

Conditions encoded: a sale by a registered wholesaler (the situation type); the buyer an end user (health institution,
zavod or similar). Allowed: the sale. -/
def maySellToEndUsers : Norm Sale Conduct :=
  { source := src71 "čl. 11 st. 1 tač. a"
    enacted := 20120919
    scope := fun s => s.buyerEndUser = true
    deontic := .permission fun _ c => c.sold = true }

/-- 75/18 čl. 27 st. 1 (quoted in the module header).

Conditions encoded: a sale by a veleprometnik (the situation type). Exception (safe side): an urgent delivery under a
contract with a health institution (st. 15). Compliant: the sale is made only to a buyer holding an authorisation for
wholesale or retail trade in devices. -/
def sellOnlyToAuthorised : Norm Sale Conduct :=
  { source := src75 "čl. 27 st. 1"
    enacted := 20181103
    scope := fun _ => True
    exceptions := [urgentDelivery]
    deontic := .duty fun s c => c.sold = true → s.buyerTradeAuthorisation = true }

/-- Witness: a wholesaler entered in the Agency's register sells surgical gloves and infusion sets to a public general
hospital, a health institution that holds no authorisation for wholesale or retail trade in medical devices; an
ordinary order, not an urgent delivery. -/
def witness : Sale :=
  { buyerEndUser := true, buyerTradeAuthorisation := false, urgentContractDelivery := false }

theorem permission_applies : maySellToEndUsers.applies witness := Norm.applies_of_no_exceptions rfl rfl

theorem duty_applies : sellOnlyToAuthorised.applies witness := by
  refine ⟨trivial, ?_⟩
  intro x hx
  simp only [sellOnlyToAuthorised, List.mem_cons, List.not_mem_nil, or_false] at hx
  subst hx
  exact fun h => Bool.noConfusion h

theorem collide : Collide maySellToEndUsers sellOnlyToAuthorised witness :=
  ⟨permission_applies, duty_applies, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩⟩

/-- A sale to a pharmacy (71/12 tač. b, not tač. a): under 75/18 čl. 27 st. 1, not under tač. a. -/
def saleToPharmacy : Sale := { witness with buyerEndUser := false, buyerTradeAuthorisation := true }

/-- 71/12 tač. a is the special rule: every sale it governs is a sale 75/18 čl. 27 st. 1 governs, not conversely. -/
theorem specialis_71 : PrevailsBy .specialis maySellToEndUsers sellOnlyToAuthorised :=
  ⟨rfl, rfl, fun _ _ => trivial, ⟨saleToPharmacy, trivial, fun h => Bool.noConfusion h⟩⟩

/-- 75/18 is the later act of the same legal order and rank. -/
theorem posterior_75 : PrevailsBy .posterior sellOnlyToAuthorised maySellToEndUsers :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: a registered wholesaler sells gloves and infusion sets to a general hospital that holds no
trade authorisation. 71/12 čl. 11 st. 1 tač. a lets wholesalers sell to end users such as health institutions; 75/18
čl. 27 st. 1 lets them sell only to buyers holding an authorisation for wholesale or retail trade in devices. One
bylaw allows the sale and the other forbids it. The later 75/18 is the general rule and the earlier 71/12 the special
one (*lex posterior generalis* against *lex prior specialis*): the rules point opposite ways and no clause orders the
two, so no reconciling rule decides. -/
theorem conflict : GenuineConflict maySellToEndUsers sellOnlyToAuthorised :=
  ⟨witness, collide, unsettled_specialis_posterior specialis_71 posterior_75⟩

/-- Control: a buyer holding a trade authorisation (a pharmacy, a specialised shop): both rules allow the sale, nothing
collides. -/
theorem no_collision_authorised (s : Sale) (h : s.buyerTradeAuthorisation = true) :
    ¬ Collide maySellToEndUsers sellOnlyToAuthorised s := by
  intro ⟨_, _, ⟨c, _, hc⟩⟩
  exact hc fun _ => h

/-- Control: an urgent delivery under a contract with a health institution (st. 15, kept as an exception): nothing
collides. -/
theorem no_collision_urgent (s : Sale) (h : s.urgentContractDelivery = true) :
    ¬ Collide maySellToEndUsers sellOnlyToAuthorised s :=
  not_collide_of_defeated_right ⟨urgentDelivery, by simp [sellOnlyToAuthorised], h⟩

end BihLaw.Findings.Bih0592
