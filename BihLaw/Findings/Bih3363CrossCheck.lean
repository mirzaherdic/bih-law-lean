import BihLaw.Defeasible

/-!
# BIH-3363, cross-check (MH-2486)

A second formalization, written from the articles without the first one. Zakon o obligacionim odnosima
(FBiH), contract for work: both parties gave material for one thing, and it perishes by accident before
handover. Who bears the risk?

* čl. 625 st. 1 ("Kad je poslenik dao materijal"): "rizik snosi poslenik".
* čl. 626 st. 1 ("Kad je naručilac dao materijal"): the risk "snosi naručilac ako je on dao materijal za
  izradu".

That both may give material follows from čl. 601 st. 2: where one party makes a thing from its own material
(st. 1), the contract stays a contract for work if the customer undertook to give "bitan deo materijala".
The conduct is how the loss of the thing is divided between the parties.
-/

namespace BihLaw.Findings.Bih3363CrossCheck

/-- A thing made to order that was destroyed or damaged. -/
structure Case where
  /-- The contractor gave material for making the thing. -/
  contractorGave : Bool
  /-- The customer gave material for making it, an essential part ("bitan deo", čl. 601 st. 2). -/
  customerGave : Bool
  /-- The parties had in view especially the contractor's work (čl. 601 st. 3). -/
  mainlyWork : Bool
  /-- The value lost by the destruction or damage, in fening. -/
  loss : Nat
  /-- The destruction or damage was accidental: neither party answers for its cause. -/
  accidental : Bool
  /-- The thing had been handed over to the customer. -/
  handedOver : Bool
  /-- The customer had inspected and approved the work (čl. 625 st. 2). -/
  approved : Bool
  /-- The customer was in delay for not receiving the thing offered (čl. 625 st. 3). -/
  customerInDelay : Bool
  /-- The customer had not answered the contractor's due call to inspect the thing (čl. 626 st. 2). -/
  callUnanswered : Bool

/-- Where the loss falls, in fening, and whether the contractor is paid. -/
structure Outcome where
  onContractor : Nat
  onCustomer : Nat
  paid : Bool

/-- The contract is a contract for work, not a sale: the customer gives an essential part of the material
(čl. 601 st. 2) or the contractor's work was the point (st. 3). Čl. 625 and 626 stand in the chapter on
that contract. -/
def forWork (s : Case) : Prop := s.customerGave = true ∨ s.mainlyWork = true

def zoo (article : String) : Source := {
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o obligacionim odnosima"
  gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
  article := article }

/-- Čl. 625 st. 2: "Ako je naručilac pregledao izvršeni rad i odobrio ga, smatra se da mu je stvar predata". -/
def approval : Exception Case where
  source := zoo "čl. 625 st. 2"
  holds := fun s => s.approved = true

/-- Čl. 625 st. 3: "Ako je naručilac pao u docnju zbog neprimanja ponuđene stvari, rizik slučajne propasti
ili oštećenja stvari prelazi na njega." -/
def delay : Exception Case where
  source := zoo "čl. 625 st. 3"
  holds := fun s => s.customerInDelay = true ∧ s.accidental = true

/-- Čl. 625 st. 1: "U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili
propadne iz ma kog uzroka pre predaje naručiocu, rizik snosi poslenik, te nema pravo na naknadu za dati
materijal, kao ni na naknadu za svoj rad."

Conditions: a contract for work, material from the contractor, loss from any cause, before handover. The
article does not say "sav materijal" or that the customer gave none. The risk is that of the thing. -/
def contractorBears : Norm Case Outcome where
  source := zoo "čl. 625 st. 1"
  scope := fun s => forWork s ∧ s.contractorGave = true ∧ 0 < s.loss ∧ s.handedOver = false
  exceptions := [approval, delay]
  deontic := .duty fun s c => c.onContractor = s.loss ∧ c.onCustomer = 0 ∧ c.paid = false

/-- Čl. 626 st. 1: "Rizik slučajne propasti ili oštećenja stvari snosi naručilac ako je on dao materijal za
izradu."

Conditions: a contract for work, material from the customer, accidental destruction or damage. Neither
"sav materijal" nor an exception where the contractor gave a part. -/
def customerBears : Norm Case Outcome where
  source := zoo "čl. 626 st. 1"
  scope := fun s => forWork s ∧ s.customerGave = true ∧ 0 < s.loss ∧ s.accidental = true
  deontic := .duty fun s c => c.onContractor = 0 ∧ c.onCustomer = s.loss

/-- A table worth 1.000 KM, the customer's wood and the contractor's metal frame, burnt by lightning in
the workshop before the customer saw it. -/
def witness : Case :=
  { contractorGave := true, customerGave := true, mainlyWork := true, loss := 100000, accidental := true,
    handedOver := false, approved := false, customerInDelay := false, callUnanswered := false }

/-- Both gave material, the thing burnt by accident before handover, approval or any delay. Čl. 625 st. 1
puts the whole loss on the contractor, čl. 626 st. 1 on the customer. The conditions cross: each article
also covers material from one party only. -/
theorem conflict : GenuineConflict contractorBears customerBears := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [contractorBears, forWork, witness]
  · intro e he
    simp [contractorBears] at he
    rcases he with he | he <;> subst he <;> simp [approval, delay, witness]
  · exact Norm.applies_of_no_exceptions rfl (by simp [customerBears, forWork, witness])
  · intro c ⟨h1, h2⟩
    have h1 : c.onContractor = 100000 := h1.1
    have h2 : c.onContractor = 0 := h2.1
    omega
  · exact not_moreSpecific_of (t := { witness with customerGave := false })
      (by simp [contractorBears, forWork, witness]) (by simp [customerBears, witness])
  · exact not_moreSpecific_of (t := { witness with contractorGave := false })
      (by simp [customerBears, forWork, witness]) (by simp [contractorBears, witness])

/-- The two collide only where both gave material. -/
theorem only_mixed {s : Case} (h : Collide contractorBears customerBears s) :
    s.contractorGave = true ∧ s.customerGave = true :=
  ⟨h.1.1.2.1, h.2.1.1.2.1⟩

/-- Čl. 626 st. 2: "U tom slučaju, poslenik ima pravo na naknadu samo ako je stvar propala ili bila oštećena
posle dolaska naručioca u docnju, ili ako se naručilac nije odazvao njegovom urednom pozivu da stvar
pregleda." -/
def paidOnlyIf (s : Case) (c : Outcome) : Prop :=
  c.paid = true → s.customerInDelay = true ∨ s.callUnanswered = true

/-- In the witness the two articles agree on the pay (none): they differ on the loss of the thing, so on
whether the customer's material is made good. -/
theorem pay_agrees (c : Outcome) : paidOnlyIf witness c ↔ c.paid = false := by
  cases h : c.paid <;> simp [paidOnlyIf, h, witness]

/-- Control, reading not taken: if each article spoke only of a thing made wholly from one party's
material, no situation would fall under both (and the law would have no rule for the mixed case). -/
theorem no_overlap_if_whole (s : Case) :
    ¬ ((contractorBears.scope s ∧ s.customerGave = false) ∧
      (customerBears.scope s ∧ s.contractorGave = false)) := by
  intro ⟨⟨_, h⟩, ⟨h', _⟩⟩
  rw [h'.2.1] at h
  cases h

/-- Control, reading not taken: if each party bore only the loss of the share of its own material, one
division of the loss would honour both. The articles speak of the risk "stvari", not of the material. -/
theorem shares_reconcile (loss own : Nat) (h : own ≤ loss) :
    ∃ c : Outcome, c.onContractor = own ∧ c.onCustomer = loss - own ∧
      c.onContractor + c.onCustomer = loss :=
  ⟨⟨own, loss - own, false⟩, rfl, rfl, by simp; omega⟩

end BihLaw.Findings.Bih3363CrossCheck
