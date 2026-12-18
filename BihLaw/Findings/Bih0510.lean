import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0510: a request for deferred payment lodged in the enforcement period after the taking of property was served: timely until the sale order (UIO, Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 25 st. 1 tač. b) vs "UIO će odbiti u pisanoj formi" (Zakon o postupku indirektnog oporezivanja čl. 35 st. 5)

Zakon o postupku indirektnog oporezivanja (Službeni glasnik BiH 89/05, 100/13; the UIO's copy of 89/05 with 100/13
applied in `corpus/`; 100/13 changed only čl. 10, 11 and 52, so čl. 35 is the 89/05 text, in force since 2005). The
Director's Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20, issue of
19.6.2020, in force on the eighth day, čl. 95; no amending act), adopted under the Zakon o postupku prinudne naplate
indirektnih poreza (Službeni glasnik BiH 89/05, 62/11) čl. 23 st. 3 ('UIO je ovlašten da donosi propise za daljnje
provođenje prinudne naplate indirektnih poreza'). The law itself leaves deferral to bylaws, čl. 35 st. 1: 'Plaćanje
iznosa duga po osnovu indirektnog poreza u redovnom ili u periodu prinudne naplate može se odgoditi ili vršiti u ratama,
u skladu s odredbama propisanim podzakonskim aktima.' Both texts govern together from 27.6.2020 to this day. Formalized
in MH-583.

Law čl. 35 st. 5: 'UIO će odbiti u pisanoj formi bilo koji zahtjev za odgođeno plaćanje koji podnese obveznik
indirektnog poreza u periodu prinudne naplate kada je rješenje o oduzimanju imovine uručeno dužniku.' St. 7: 'UIO je
dužan donijeti rješenje o odobravanju ili odbijanju zahtjeva za odgođeno plaćanje u roku od mjesec dana.'
Rulebook čl. 23 st. 1: 'Plaćanje duga tokom redovnog ili perioda prinudne naplate, po zahtjevu dužnika, može se odgoditi
ili platiti u ratama, uz ispunjenje propisanih uvjeta.' čl. 25 st. 1: 'Zahtjev za odgođeno plaćanje podnosi se nadležnoj
organizacionoj jedinici za prinudnu naplatu, u roku: … b) za dug u periodu prinudne naplate - najkasnije do izdavanja
naloga za prodaju zaplijenjene imovine.' St. 2–4: the contents of the request and the documents; čl. 27: 'Dužnici čiji
je glavni dug manji od 5.000 KM, izuzimaju se od obaveze dostavljanja sredstva obezbjeđenja za odgođeno plaćanje.'
čl. 28 st. 1: 'Rješenjem kojim se odobrava odgođeno plaćanje utvrđuju se uvjeti plaćanja …'; st. 5 tač. c: a refusal
warns 'da se postupak prinudne naplate nastavlja, ako je zahtjev za odgodu plaćanja podnesen u toku postupka prinudne
naplate'. Nothing in the rulebook refuses a request because property was seized or taken.

Modelling choices.
* Situation: a request for deferred payment or instalments lodged by the debtor of an indirect-tax debt; whether it was
  lodged in the period of enforced collection; whether, when it was lodged, the act by which property was taken from the
  debtor had been served on him; whether a sale order for the seized property had been issued; whether the request is
  formally complete (rulebook čl. 25 st. 2–3) and the debtor offers a security or is exempt from one (čl. 26–27).
  Conduct: whether the UIO grants the request.
* Reading of 'rješenje o oduzimanju imovine': neither the Zakon o postupku prinudne naplate nor the rulebook has an act
  of that name. Their act by which property is taken from the debtor is the written statement of seizure ('pisana izjava
  o zapljeni', ZPNIP čl. 14 st. 1–2; 'pisana izjava o pljenidbi', rulebook čl. 45 st. 7), served on the debtor, after
  which movable property is taken into deposit (rulebook čl. 56 st. 3, čl. 65 st. 1: 'mjesto za deponovanje oduzete
  imovine do njene prodaje'). The ZPIO and the ZPNIP were adopted together (both 89/05). So the law's condition is read as
  met once a statement of seizure of property taken from the debtor has been served. The witness is the plainest case of
  it: a vehicle taken away to the UIO's premises. Whether a garnishment of a bank account or of wages (rulebook čl. 49,
  54), where nothing is taken away, counts is left open; the witness does not need it.
* Law čl. 35 st. 5 is a duty of the UIO to refuse: compliant only if the request is not granted.
* Rulebook čl. 25 st. 1 tač. b, read with čl. 23 st. 1 and čl. 28 st. 1, is a permission: a request in the enforcement
  period lodged before the sale order is timely, and the UIO may grant it if the prescribed conditions are met. The
  conditions are encoded (formal completeness; security or the čl. 27 exemption); the witness's principal debt is under
  5.000 KM, so no security has to be assessed (čl. 26 st. 6).
* The rulebook's general clauses (čl. 5: the procedure is conducted 'na način i pod uvjetima propisanim odredbama Zakona
  o postupku indirektnog oporezivanja …') are not a clause that makes čl. 25 give way to law čl. 35 st. 5; `yields` stays
  unset.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0510

open BihLaw

/-- A request for deferred payment (or payment in instalments) of an indirect-tax debt. -/
structure Request where
  /-- Lodged by the debtor in the period of enforced collection (law čl. 35 st. 5; rulebook čl. 25 st. 1 tač. b). -/
  enforcementPeriod : Bool
  /-- When it was lodged, the act taking property from the debtor (read: the written statement of seizure of property
  taken from him) had been served on the debtor (law čl. 35 st. 5). -/
  takingServed : Bool
  /-- When it was lodged, the sale order for the seized property had been issued (rulebook čl. 25 st. 1 tač. b, čl. 69). -/
  saleOrderIssued : Bool
  /-- The request has the contents and documents of rulebook čl. 25 st. 2–3. -/
  formallyComplete : Bool
  /-- A security of rulebook čl. 26 is offered, or the debtor is exempt from it (čl. 27: principal debt under
  5.000 KM). -/
  securityOrExempt : Bool
  deriving Repr

/-- What the UIO decides. -/
structure Decision where
  /-- The UIO grants the deferral or the instalments. -/
  grants : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- Law čl. 35 st. 5: "UIO će odbiti u pisanoj formi bilo koji zahtjev za odgođeno plaćanje koji podnese obveznik
indirektnog poreza u periodu prinudne naplate kada je rješenje o oduzimanju imovine uručeno dužniku."

Conditions encoded: a request lodged in the enforcement period, after the act taking property from the debtor was
served on him. Compliant: the request is not granted. -/
def mustRefuse : Norm Request Decision :=
  { source := lawSrc "čl. 35 st. 5"
    scope := fun r => r.enforcementPeriod = true ∧ r.takingServed = true
    deontic := .duty fun _ d => d.grants = false }

/-- Rulebook čl. 25 st. 1 tač. b: "Zahtjev za odgođeno plaćanje podnosi se … u roku: … b) za dug u periodu prinudne
naplate - najkasnije do izdavanja naloga za prodaju zaplijenjene imovine.", with čl. 23 st. 1 ("… može se odgoditi ili
platiti u ratama, uz ispunjenje propisanih uvjeta.") and čl. 28 st. 1.

Conditions encoded: a request in the enforcement period, lodged before the sale order was issued, formally complete,
with a security or exempt from one. Allowed: granting it. -/
def mayGrant : Norm Request Decision :=
  { source := rulebookSrc "čl. 25 st. 1 tač. b"
    scope := fun r => r.enforcementPeriod = true ∧ r.saleOrderIssued = false ∧ r.formallyComplete = true ∧
      r.securityOrExempt = true
    deontic := .permission fun _ d => d.grants = true }

/-- Witness: a request for instalments lodged after a delivery van was seized and taken away, before any sale order. -/
def witness : Request :=
  { enforcementPeriod := true, takingServed := true, saleOrderIssued := false, formallyComplete := true,
    securityOrExempt := true }

theorem collide : Collide mayGrant mustRefuse witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: in 2026 a trading company owes 3.000 KM of VAT (principal) in enforced collection. On 2 March
the UIO's Grupa za prinudnu naplatu seizes its delivery van, takes it to the UIO's premises and serves the written
statement of seizure on the company (rulebook čl. 45 st. 7, čl. 65). On 10 March, before any sale order, the company
lodges a complete request to pay the debt in twelve monthly instalments; with a principal under 5.000 KM it owes no
security (čl. 27). Under rulebook čl. 25 st. 1 tač. b the request is in time, and čl. 23 st. 1 and čl. 28 st. 1 let the
UIO grant it. Under law čl. 35 st. 5 the UIO must refuse it in writing, because it was lodged in the enforcement period
after the taking of the property was served. The rulebook allows what the law forbids. It is a bylaw of the state
level and neither text yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict mayGrant mustRefuse :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the two rules collide exactly for a complete request (with a security or exempt) lodged in the enforcement
period after the taking was served and before the sale order. -/
theorem collide_iff (r : Request) :
    Collide mayGrant mustRefuse r ↔
      r.enforcementPeriod = true ∧ r.takingServed = true ∧ r.saleOrderIssued = false ∧
        r.formallyComplete = true ∧ r.securityOrExempt = true := by
  constructor
  · intro ⟨⟨⟨he, hs, hf, hc⟩, _⟩, ⟨⟨_, ht⟩, _⟩, _⟩
    exact ⟨he, ht, hs, hf, hc⟩
  · intro ⟨he, ht, hs, hf, hc⟩
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨he, hs, hf, hc⟩, Norm.applies_of_no_exceptions rfl ⟨he, ht⟩,
      ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- Control: a request lodged before the taking of property was served is under the rulebook alone; nothing collides. -/
theorem no_collision_before_taking (r : Request) (h : r.takingServed = false) : ¬ Collide mayGrant mustRefuse r := by
  intro hc
  have := ((collide_iff r).1 hc).2.1
  rw [h] at this
  exact Bool.noConfusion this

/-- Control: a request lodged after the sale order is late under the rulebook too; nothing collides. -/
theorem no_collision_after_sale_order (r : Request) (h : r.saleOrderIssued = true) :
    ¬ Collide mayGrant mustRefuse r := by
  intro hc
  have := ((collide_iff r).1 hc).2.2.1
  rw [h] at this
  exact Bool.noConfusion this

end BihLaw.Findings.Bih0510
