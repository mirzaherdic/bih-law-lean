import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3235: goods handed to a commission agent for sale: the owner's VAT falls in the period of dispatch (Zakon o PDV čl. 4 st. 3 tač. 2, čl. 17 st. 1, čl. 18 st. 1 tač. 1) vs in the period in which it receives the agent's account of the sale (Pravilnik o primjeni Zakona o PDV čl. 6 st. 3)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025 in `corpus/`). Pravilnik o primjeni Zakona o porezu
na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in `corpus/`).
Formalized in MH-2213.

What each text says.
* Law čl. 4 st. 3 tač. 2: 'isporuka dobara po ugovoru na osnovu kojeg se plaća provizija pri prodaji ili kupovini dobara' is
  a supply of goods. Čl. 17 st. 1: the liability arises at the earliest of supply, invoice and payment. Čl. 18 st. 1: for goods, at
  dispatch (tač. 1) or, without transport, at the transfer of the right to dispose of them (tač. 3). Čl. 38 st. 1 and 39 st. 1
  and 2: VAT is calculated for the calendar month and stated in that month's return.
* Rulebook čl. 6 st. 1 takes the handover from the owner to the agent as a supply too; st. 3 lets the owner's obligation to
  calculate and pay arise at the end of the period in which it received the agent's account.

The doubts of the candidate.
* Law čl. 38 st. 2 calculates VAT for a period from the supplies shown in the invoices of that period. The witness's owner
  invoices the agent at dispatch, as law čl. 55 st. 1 requires for every supply, so this paragraph leads to the same month
  (`conflict_by_invoice`). Only if the owner invoices after the account and the invoice alone decides does nothing collide
  (`no_collision_if_invoiced_with_account`).
* Without an agreed price the base is unknown at the handover, which may explain the rulebook's rule. The law has no
  exception for that, and the witness has a price agreed between owner and agent.
* 'Obaveza obračunavanja i plaćanja' (rulebook) is not 'poreska obaveza' (law), but the law leaves no gap between them: what
  arises in a month belongs in that month's return, due by the tenth of the next (čl. 39 st. 1 and 2).

Delegation: law čl. 70 st. 2 lets the Authority issue rules to carry out the law; nothing in čl. 17 or 18 lets it move the
moment of liability. No clause makes either norm yield.
-/

namespace BihLaw.Findings.Bih3235

/-- Goods an owner (komitent) hands to a commission agent for sale. Periods are calendar months, numbered in order. -/
structure Consignment where
  /-- The owner is a VAT taxpayer and hands the goods over in BiH in the course of its business (law čl. 3 tač. 1). -/
  taxpayer : Bool
  /-- The contract is one for sale in the agent's own name for the owner's account, against commission. -/
  commissionSale : Bool
  /-- A supply exempt from VAT. -/
  exempt : Bool
  /-- Used goods, works of art, collectors' items or antiques sold by the agent at a public auction (law čl. 50 and 51). -/
  publicAuction : Bool
  /-- Month of dispatch to the agent or, without transport, of the handover. -/
  dispatch : Nat
  /-- Month in which the owner invoices the agent, if it has done so. -/
  invoice : Option Nat
  /-- Month of the agent's first payment to the owner, if any. -/
  payment : Option Nat
  /-- Month in which the owner receives the agent's account of the sale. -/
  account : Nat
  deriving Repr

/-- The month of the earliest event of law čl. 17 st. 1 tač. 1 to 3. -/
def Consignment.earliest (c : Consignment) : Nat :=
  min c.dispatch (min (c.invoice.getD c.dispatch) (c.payment.getD c.dispatch))

/-- The owner's returns. -/
structure Returns where
  /-- The month in whose return the owner calculates the VAT on the handover. -/
  period : Nat
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 51 st. 9: "Smatra se da je nalogodavac izvršio promet dobara kada aukcionar ta dobra proda na javnoj aukciji."
The law's own later moment for auction goods; added after the cross-check (MH-2406). -/
def auctionRule : Exception Consignment :=
  { source := lawSrc "čl. 51 st. 9", holds := fun c => c.publicAuction = true }

/-- Law čl. 4 st. 3 tač. 2: "Prometom dobara, u smislu ovog zakona, smatra se i: … isporuka dobara po ugovoru na osnovu kojeg
se plaća provizija pri prodaji ili kupovini dobara;" Čl. 17 st. 1: "Poreska obaveza nastaje u momentu kada se izvrši jedna od
sljedećih radnji, koja god bude najranija: 1. isporuka dobara ili vršenje usluga; 2. izdavanje fakture u skladu s ovim
zakonom; 3. plaćanje ili djelimično plaćanje izvršeno prije izdavanja fakture; …" Čl. 18 st. 1 tač. 1: "Poreska obaveza na
promet dobara nastaje u momentu: 1. otpreme ili početka prijevoza dobara primaocu …"

Conditions encoded: a taxpayer's taxed handover under a commission contract. Exception: goods sold at a public
auction (čl. 51 st. 9). Compliant: the VAT is calculated for the month
of the earliest event (čl. 38 st. 1, 39 st. 1). -/
def liabilityAtDispatch : Norm Consignment Returns :=
  { source := lawSrc "čl. 4 st. 3 tač. 2, čl. 17 st. 1, čl. 18 st. 1 tač. 1"
    scope := fun c => c.taxpayer = true ∧ c.commissionSale = true ∧ c.exempt = false
    exceptions := [auctionRule]
    deontic := .duty fun c r => r.period = c.earliest }

/-- Rulebook čl. 6 st. 3: "Obaveza obračunavanja i plaćanja PDV-a za komitenta nastaje istekom obračunskog perioda u kojem je
primio obračun komisionara o prodaji dobra." St. 1: "Kod komisione prodaje prometom dobara smatraju se obje transakcije: -
prenos (isporuka) dobara od strane vlasnika (komitenta) komisionaru, …"

Conditions encoded: the same handover. Compliant: the VAT is calculated for the month of the account. -/
def liabilityAtAccount : Norm Consignment Returns :=
  { source := rulebookSrc "čl. 6 st. 3"
    scope := fun c => c.taxpayer = true ∧ c.commissionSale = true ∧ c.exempt = false
    deontic := .duty fun c r => r.period = c.account }

/-- Witness: dispatch and invoice in March, no payment before the account, account in July. -/
def witness : Consignment :=
  { taxpayer := true, commissionSale := true, exempt := false, publicAuction := false, dispatch := 3, invoice := some 3, payment := none,
    account := 7 }

/-- Every taxed handover, public auctions aside, collides when the account does not come in the month of the earliest event. -/
theorem collide_of_other_month (c : Consignment) (ht : c.taxpayer = true) (hk : c.commissionSale = true)
    (he : c.exempt = false) (hp : c.publicAuction = false) (h : c.earliest ≠ c.account) :
    Collide liabilityAtDispatch liabilityAtAccount c :=
  ⟨⟨⟨ht, hk, he⟩, by simp [liabilityAtDispatch, auctionRule, hp]⟩, Norm.applies_of_no_exceptions rfl ⟨ht, hk, he⟩,
    fun _ ⟨h₁, h₂⟩ => h (Eq.trans (Eq.symm h₁) h₂)⟩

theorem collide : Collide liabilityAtDispatch liabilityAtAccount witness :=
  collide_of_other_month witness rfl rfl rfl rfl (by decide)

/-- The witness in words: on 10 March 2026 a furniture maker registered for VAT sends a cupboard to a shop in BiH that will
sell it in its own name for the maker's account against commission. The contract fixes 1.000,00 KM without VAT as the
maker's price, and the maker invoices the shop that day. The shop sells the cupboard in June, pays nothing before, and its
account reaches the maker on 5 July. Law čl. 4, 17 and 18: the handover is a supply and the liability arises on 10 March, so
the 170,00 KM belong in the March return. Rulebook čl. 6 st. 3: the obligation arises at the end of July, so they belong in
the July return. The VAT on one supply is calculated for one month. The rulebook is a bylaw of the law and neither yields,
so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict liabilityAtDispatch liabilityAtAccount :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Law čl. 38 st. 2: "Obveznik je dužan obračunati PDV za odgovarajući poreski period na osnovu ukupnogprometa dobara ili
usluga iskazanih u fakturama u tom poreskom periodu." Read as deciding the month by the invoice alone. -/
def liabilityByInvoice : Norm Consignment Returns :=
  { source := lawSrc "čl. 38 st. 2"
    scope := fun c => c.taxpayer = true ∧ c.commissionSale = true ∧ c.exempt = false ∧ c.invoice.isSome = true
    deontic := .duty fun c r => some r.period = c.invoice }

/-- Control: also on that reading the witness is a genuine conflict. -/
theorem conflict_by_invoice : GenuineConflict liabilityByInvoice liabilityAtAccount := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro r ⟨h₁, h₂⟩
  have h₁' : some r.period = some 3 := h₁
  have h₂' : r.period = 7 := h₂
  rw [h₂'] at h₁'
  exact absurd h₁' (by decide)

/-- Control: on that reading nothing collides when the owner invoices in the month of the account. -/
theorem no_collision_if_invoiced_with_account (c : Consignment) (h : c.invoice = some c.account) :
    ¬ Collide liabilityByInvoice liabilityAtAccount c := by
  intro ⟨_, _, hc⟩
  exact hc ⟨c.account⟩ ⟨Eq.symm h, rfl⟩

/-- Control: goods accounted for in the month of the earliest event fall in one return under both. -/
theorem no_collision_same_month (c : Consignment) (h : c.earliest = c.account) :
    ¬ Collide liabilityAtDispatch liabilityAtAccount c := by
  intro ⟨_, _, hc⟩
  exact hc ⟨c.account⟩ ⟨Eq.symm h, rfl⟩

end BihLaw.Findings.Bih3235
