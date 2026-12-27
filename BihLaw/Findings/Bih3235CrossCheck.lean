import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3235, cross-check (MH-2406)

Second formalization, written without reading `BihLaw.Findings.Bih3235` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2406 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/`.

**The texts.**

* Law čl. 4 st. 3 tač. 2: a supply of goods is also "isporuka dobara po ugovoru na osnovu kojeg se plaća provizija pri
  prodaji ili kupovini dobara"; čl. 17 st. 1: "Poreska obaveza nastaje u momentu kada se izvrši jedna od sljedećih
  radnji, koja god bude najranija: 1. isporuka dobara …; 2. izdavanje fakture …; 3. plaćanje ili djelimično plaćanje
  izvršeno prije izdavanja fakture; …"; čl. 18 st. 1 tač. 1: for goods, the moment of "otpreme ili početka prijevoza
  dobara primaocu ili trećem licu"; čl. 38: the tax period is one calendar month, and the VAT for it is computed on the
  supplies "iskazanih u fakturama u tom poreskom periodu"; čl. 55 st. 1: an invoice for every supply.
* Pravilnik čl. 6 st. 1: in a commission sale both the transfer from the owner (komitent) to the agent (komisionar) and
  the one from the agent to the buyer are supplies; st. 3: "Obaveza obračunavanja i plaćanja PDV-a za komitenta nastaje
  istekom obračunskog perioda u kojem je primio obračun komisionara o prodaji dobra."

**Readings.**

* *The recipient of the owner's supply is the agent*: law čl. 4 st. 3 tač. 2 makes the delivery under the commission
  contract a supply, and Pravilnik čl. 6 st. 1 says so in terms. Dispatch to the agent is dispatch "primaocu".
* *The conduct* is the month for which the owner computes the VAT. The law puts it in the month in which the liability
  arose (the earliest of the three events); this joins čl. 17 and 18 to čl. 38 and 39, an inference. Čl. 38 st. 2 speaks of
  the invoices of the month: in the witness the invoice goes out with the goods, so that reading gives the same month
  (`conflict_by_invoice`).
* The law has no exception for commission sales. For goods sold at a public auction čl. 51 st. 9 puts the owner's supply
  at the auction sale: an exception. Goods handed over without transport (čl. 18 st. 1 tač. 3) or built in (tač. 2) have
  their own moment and are not in the scope.
* Čl. 18 and 17 do not yield to a bylaw: no such words.

**The witness.** A manufacturer sends goods to its commission agent in March with an invoice for the agreed price; the
agent sells them in May and its account reaches the manufacturer in May. No payment before.
-/

namespace BihLaw.Findings.Bih3235CrossCheck

open BihLaw

/-- An owner's delivery to a commission agent. Months are numbered in sequence. -/
structure Situation where
  /-- the owner is a registered "obveznik", acting in its business and in BiH (law čl. 3 st. 1) -/
  taxablePerson : Bool
  /-- a contract by which the agent sells in its own name for the owner's account and earns a commission -/
  commissionContract : Bool
  /-- the goods are dispatched or carried to the agent (čl. 18 st. 1 tač. 1) -/
  dispatched : Bool
  /-- the supply is exempt from VAT -/
  exempt : Bool
  /-- used goods, art or antiques sold at a public auction (čl. 50 and 51) -/
  publicAuction : Bool
  dispatchMonth : Nat
  /-- the month of the owner's invoice to the agent, if one was issued -/
  invoiceMonth : Option Nat
  /-- the month of a payment made before the invoice, if any -/
  paymentMonth : Option Nat
  /-- the month in which the owner receives the agent's account of the sale -/
  accountMonth : Nat

/-- The month for which the owner computes and declares the VAT on the delivery. -/
structure Conduct where
  month : Nat

/-- The law read: the Parliamentary Assembly's unofficial consolidated text (April 2025). -/
def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The earlier of a month and one that may not have come. -/
def earlier (m : Nat) : Option Nat → Nat
  | none => m
  | some k => min m k

/-- Čl. 17 st. 1: the earliest of dispatch, invoice and earlier payment. -/
def liabilityMonth (s : Situation) : Nat := earlier (earlier s.dispatchMonth s.invoiceMonth) s.paymentMonth

/-- Law čl. 17 st. 1 and čl. 18 st. 1 tač. 1 with čl. 4 st. 3 tač. 2: the liability on goods delivered under a contract
with a commission arises at the earliest of dispatch, invoice and payment, and belongs to that month (čl. 38 st. 1, 39
st. 1). Conditions: a taxable person, such a contract, goods dispatched, not exempt. Exception: čl. 51 st. 9. -/
def a : Norm Situation Conduct :=
  { source := zpdv "čl. 4 st. 3 tač. 2, čl. 17 st. 1, čl. 18 st. 1 tač. 1"
    scope := fun s => s.taxablePerson = true ∧ s.commissionContract = true ∧ s.dispatched = true ∧ s.exempt = false
    exceptions := [ { source := zpdv "čl. 51 st. 9", holds := fun s => s.publicAuction = true } ]
    deontic := .duty fun s c => c.month = liabilityMonth s }

/-- Pravilnik čl. 6 st. 3: the owner's duty to compute and pay the VAT arises at the end of the period in which it received
the agent's account of the sale. Conditions: a taxable person, a commission sale, not exempt. -/
def b : Norm Situation Conduct :=
  { source := pravilnik "čl. 6 st. 3"
    scope := fun s => s.taxablePerson = true ∧ s.commissionContract = true ∧ s.exempt = false
    deontic := .duty fun s c => c.month = s.accountMonth }

/-- Goods sent and invoiced in March, the agent's account received in May. -/
def witness : Situation :=
  { taxablePerson := true, commissionContract := true, dispatched := true, exempt := false, publicAuction := false,
    dispatchMonth := 3, invoiceMonth := some 3, paymentMonth := none, accountMonth := 5 }

theorem unsettled : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The norms collide wherever both govern and the account comes in a later month than the liability. -/
theorem collide_of (s : Situation) (ha : a.applies s) (hb : b.applies s) (h : liabilityMonth s < s.accountMonth) :
    Collide a b s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.month = liabilityMonth s := h1
  have h2' : c.month = s.accountMonth := h2
  omega

theorem b_witness : b.applies witness := ⟨by simp [b, witness], by simp [b]⟩

/-- Dispatch to the agent in March makes the owner liable for March; the Pravilnik puts the same VAT in May. -/
theorem conflict : GenuineConflict a b :=
  ⟨witness, collide_of witness ⟨by simp [a, witness], by simp [a, witness]⟩ b_witness (by decide), unsettled⟩

/-- The other reading of the law's month (čl. 38 st. 2): that of the invoice for the supply. -/
def aInvoice : Norm Situation Conduct :=
  { a with
    source := zpdv "čl. 38 st. 2"
    scope := fun s => a.scope s ∧ s.invoiceMonth ≠ none
    deontic := .duty fun s c => some c.month = s.invoiceMonth }

/-- Control: on that reading the witness is a conflict too. -/
theorem conflict_by_invoice : GenuineConflict aInvoice b := by
  refine ⟨witness, ⟨⟨by simp [aInvoice, a, witness], by simp [aInvoice, a, witness]⟩, b_witness, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1' : some c.month = some 3 := h1
  have h2' : c.month = 5 := h2
  injection h1' with h
  omega

/-- Control: nothing collides when the account comes in the month of the liability. -/
theorem no_collision_same_month (s : Situation) (h : liabilityMonth s = s.accountMonth) : ¬ Collide a b s :=
  fun hc => hc.2.2 ⟨liabilityMonth s⟩ ⟨rfl, h⟩

end BihLaw.Findings.Bih3235CrossCheck
