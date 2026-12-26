import BihLaw.Defeasible

/-!
# BIH-3363: material from both parties: the risk is the contractor's (ZOO čl. 625 st. 1) vs the customer's (čl. 626 st. 1)

Formalized in MH-2370. Act: Zakon o obligacionim odnosima (Službeni list SFRJ 29/78 with later changes, taken over in the Federation; "ZOO"). The corpus has the
ekavian edition of a Serbian Government body, not a gazette page; the quotes are from it.

* Čl. 625 st. 1: 'U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili propadne iz ma kog uzroka pre predaje naručiocu, rizik
  snosi poslenik, te nema pravo na naknadu za dati materijal, kao ni na naknadu za svoj rad.' St. 2: work inspected and approved counts as handed over.
  St. 3: with the customer's delay in taking the thing the risk of chance passes to the customer.
* Čl. 626 st. 1: 'Rizik slučajne propasti ili oštećenja stvari snosi naručilac ako je on dao materijal za izradu.' St. 2: 'U tom slučaju, poslenik ima
  pravo na naknadu samo ako je stvar propala ili bila oštećena posle dolaska naručioca u docnju, ili ako se naručilac nije odazvao njegovom urednom pozivu
  da stvar pregleda.'
* Čl. 601 st. 2: 'ugovor ostaje ugovor o delu ako se naručilac obavezao dati bitan deo materijala potreban za izradu stvari.' The act so knows contracts
  for work in which each party gives a part.

Each article asks only whether that party gave material, so where both did both apply, and each puts the whole risk of the one thing on another party.

**Readings under which the two do not collide.**
* 'Dao materijal' means the whole of it (`no_collision_if_whole`). For it: čl. 601 st. 2 says 'deo materijala' where a part is meant. Against it: the
  contract čl. 601 st. 2 names would then have no rule on risk.
* Each party bears the loss of its own material (`no_collision_if_own_material`). This meets čl. 625 st. 1 and čl. 626 st. 1, since both deny the
  contractor its remuneration as a rule. But the articles speak of the risk 'stvari', not of the material, and the reading does not reach čl. 626
  st. 2: where the customer did not answer a due call to inspect the thing, it gives the contractor remuneration, čl. 625 st. 1 gives none
  (`conflict_remuneration`).
-/

namespace BihLaw.Findings.Bih3363

open BihLaw

/-- How much of the material a party gave. -/
inductive Share where
  | none
  | part
  | whole
  deriving DecidableEq, Repr

/-- A thing made under a contract for work and damaged or destroyed; nothing else is agreed on the risk. -/
structure Loss where
  contractorGave : Share
  customerGave : Share
  /-- Handed over, or counted as handed over or received (čl. 625 st. 2, 614 st. 2: a call to inspect left without a justified reason). -/
  handedOver : Bool
  /-- By chance: neither party is to blame. -/
  byChance : Bool
  /-- The customer was in delay with taking the thing (čl. 625 st. 3, 626 st. 2). -/
  customerInDelay : Bool
  /-- The customer did not answer the contractor's due call to inspect the thing (čl. 626 st. 2). -/
  callUnanswered : Bool
  deriving DecidableEq, Repr

inductive Party where
  | contractor
  | customer
  deriving DecidableEq, Repr

/-- How the loss is settled. -/
structure Settlement where
  /-- Who bears the loss of the thing so far as it is the contractor's material. -/
  contractorsMaterial : Party
  /-- Who bears the loss of the thing so far as it is the customer's material. -/
  customersMaterial : Party
  /-- The contractor is paid for its work. -/
  workPaid : Bool
  deriving DecidableEq, Repr

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- Čl. 625 st. 3. -/
def delay : Exception Loss :=
  { source := zoo "čl. 625 st. 3", holds := fun s => s.customerInDelay = true ∧ s.byChance = true }

/-- Čl. 625 st. 1 (quoted above), with 'dao materijal' read as `gave`. Conditions: the contractor gave material; the thing is lost from any cause before
the handover. Compliant: the contractor bears the loss of the whole thing, with no remuneration for its material or its work. -/
def contractorBearsFor (gave : Share → Prop) : Norm Loss Settlement :=
  { source := zoo "čl. 625 st. 1"
    scope := fun s => gave s.contractorGave ∧ s.handedOver = false
    exceptions := [delay]
    deontic := .duty fun _ c => c.contractorsMaterial = .contractor ∧ c.customersMaterial = .contractor ∧ c.workPaid = false }

/-- Čl. 626 st. 1 (quoted above), with 'dao materijal' read as `gave`. Conditions: the customer gave material; the thing is lost by chance. Compliant: the
customer bears the loss of the whole thing. -/
def customerBearsFor (gave : Share → Prop) : Norm Loss Settlement :=
  { source := zoo "čl. 626 st. 1"
    scope := fun s => gave s.customerGave ∧ s.byChance = true
    deontic := .duty fun _ c => c.contractorsMaterial = .customer ∧ c.customersMaterial = .customer }

/-- The articles as written: the party gave material, all or a part. -/
def contractorBears : Norm Loss Settlement := contractorBearsFor (· ≠ .none)
def customerBears : Norm Loss Settlement := customerBearsFor (· ≠ .none)

/-- Witness: the customer gave the wood, an essential part, the contractor the rest of the material for a cupboard; a fire nobody caused destroys it before
the handover; the customer is not in delay. Čl. 625 st. 1 puts the risk of the cupboard on the contractor, čl. 626 st. 1 on the customer. -/
theorem conflict : GenuineConflict contractorBears customerBears := by
  refine ⟨⟨.part, .part, false, true, false, false⟩,
    ⟨⟨⟨fun e => Share.noConfusion e, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨fun e => Share.noConfusion e, rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.whole, .none, false, true, false, false⟩) ⟨fun e => Share.noConfusion e, rfl⟩ (fun e => e.1 rfl))
      (not_moreSpecific_of (t := ⟨.none, .whole, false, true, false, false⟩) ⟨fun e => Share.noConfusion e, rfl⟩ (fun e => e.1 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [contractorBears, contractorBearsFor, delay]
  · intro c ⟨h₁, h₂⟩
    exact Party.noConfusion (h₁.1.symm.trans h₂.1)

/-- Control: with the customer in delay čl. 625 st. 3 agrees with čl. 626 st. 1. -/
theorem no_collision_in_delay (s : Loss) (h : s.customerInDelay = true) : ¬ Collide contractorBears customerBears s := by
  intro hc
  exact not_collide_of_defeated_left ⟨delay, List.Mem.head _, h, hc.2.1.1.2⟩ hc

/-- Other reading: 'dao materijal' means the whole. Not both parties gave the whole, so the articles never meet. -/
theorem no_collision_if_whole (s : Loss) (h : ¬ (s.contractorGave = .whole ∧ s.customerGave = .whole)) :
    ¬ Collide (contractorBearsFor (· = .whole)) (customerBearsFor (· = .whole)) s :=
  fun hc => h ⟨hc.1.1.1, hc.2.1.1.1⟩

/-! ### Other reading: each party bears the loss of its own material -/

/-- Čl. 625 st. 1, the risk only for the contractor's own material. -/
def contractorBearsOwn : Norm Loss Settlement :=
  { contractorBears with deontic := .duty fun _ c => c.contractorsMaterial = .contractor ∧ c.workPaid = false }

/-- Čl. 626 st. 1, the risk only for the customer's own material. -/
def customerBearsOwn : Norm Loss Settlement :=
  { customerBears with deontic := .duty fun _ c => c.customersMaterial = .customer }

theorem no_collision_if_own_material (s : Loss) : ¬ Collide contractorBearsOwn customerBearsOwn s :=
  fun hc => hc.2.2 ⟨.contractor, .customer, false⟩ ⟨⟨rfl, rfl⟩, rfl⟩

/-- Čl. 626 st. 2 (quoted above). Conditions: 'u tom slučaju', those of st. 1; the customer was in delay or did not answer a due call to inspect.
Compliant: the work is paid. -/
def workPaid : Norm Loss Settlement :=
  { source := zoo "čl. 626 st. 2"
    scope := fun s => (s.customerGave ≠ .none ∧ s.byChance = true) ∧ (s.customerInDelay = true ∨ s.callUnanswered = true)
    deontic := .duty fun _ c => c.workPaid = true }

/-- Also under that reading: the customer did not answer a due call to inspect, but had a justified reason, so the work does not count as received (čl. 614
st. 2, `handedOver` false), and was not in delay. Čl. 626 st. 2 has the work paid, čl. 625 st. 1 not. -/
theorem conflict_remuneration : GenuineConflict contractorBearsOwn workPaid := by
  refine ⟨⟨.part, .part, false, true, false, true⟩,
    ⟨⟨⟨fun e => Share.noConfusion e, rfl⟩, ?_⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨fun e => Share.noConfusion e, rfl⟩, Or.inr rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.whole, .none, false, true, false, true⟩) ⟨fun e => Share.noConfusion e, rfl⟩ (fun e => e.1.1 rfl))
      (not_moreSpecific_of (t := ⟨.none, .whole, false, true, false, true⟩) ⟨⟨fun e => Share.noConfusion e, rfl⟩, Or.inr rfl⟩
        (fun e => e.1 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [contractorBearsOwn, contractorBears, contractorBearsFor, delay]
  · intro c ⟨h₁, h₂⟩
    exact Bool.noConfusion (h₁.2.symm.trans h₂)

end BihLaw.Findings.Bih3363
