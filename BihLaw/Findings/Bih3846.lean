import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3846: rent dispute on the occasion of enforcement: exclusively the court of the premises (Brčko čl. 34 st. 1) vs exclusively the court of the enforcement (čl. 37)

Formalized in MH-90. Act: Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 28/18, 6/21; the
corpus's consolidation, not an official one; both articles are of 28/18, whose day of publication was not found, so `enacted` is left out).
Enforcement: Zakon o izvršnom postupku of the District ("ZIP").

* Čl. 34 st. 1: 'Za suđenje u sporu o pravu svojine i o drugim stvarnim pravima na nepokretnosti, u sporu zbog smetanja posjeda na nepokretnosti, kao i
  u sporu iz zakupnog ili najamnog odnosa na nepokretnosti ili iz ugovora o korištenju stana ili poslovne prostorije, isključivo je nadležan sud na
  čijem se području nalazi nepokretnost.' St. 2: where it lies in the area of several courts, each of them.
* Čl. 37: 'Za suđenje u sporu koji nastane u toku i povodom sudskog ili administrativnog izvršnog postupka … mjesno je isključivo nadležan sud na čijem
  se području nalazi sud koji sprovodi izvršni … postupak, odnosno sud na čijem se području sprovodi administrativno izvršenje.'

**What the articles ask of the Basic Court.** The District has one court of first instance, and its law does not bind the courts of the entities. So the
conduct is that of the Basic Court with a claim filed there.
* Where the exclusive venue is its own, it tries the case: 'Sud ne može odbiti da odlučuje o zahtjevu za koji je nadležan' (čl. 2 st. 2).
* Where it is another court's, it passes the case on: 'Osnovni sud donosi rješenje kojim se oglašava nenadležnim i predmet ustupa drugom sudu, ako utvrdi
  da nije mjesno nadležan' (čl. 190 st. 2). Of its own motion it may do so 'samo kad postoji isključiva mjesna nadležnost nekog drugog suda, ali najkasnije
  do podnošenja odgovora na tužbu' (čl. 18 st. 2). So the law reckons with the exclusive venue of courts outside the District (also čl. 22 st. 3, 39 st. 2).
  'Može' names the case and the time in which the court may act unasked; čl. 190 st. 2 orders the ruling. An inference: where the defendant objects in the
  reply (čl. 18 st. 1), the same two articles meet.

**'U toku i povodom izvršnog postupka'** asks when and why the dispute arose, not what it is about. A suit for a claim the enforcing court transferred to the
creditor (ZIP čl. 168, 173 st. 1, 176) exists only because of the enforcement and runs while it does: what it brings in is deposited with the enforcing court
(ZIP čl. 172 st. 2). The tenant may raise only the objections he had against the landlord (ZIP čl. 173 st. 3), so for rent the dispute stays one from the
lease. The Basic Court enforces on a money claim where the debtor lives in the District (ZIP čl. 5 st. 1 tač. 2), wherever the premises lie.

**Priority.** One act, no clause between the two articles. Čl. 1 gives way to special laws, and the ZIP sets no venue for this suit. The conditions cross:
čl. 34 covers leases without enforcement, čl. 37 disputes not on immovable property. Čl. 39 st. 1 bars agreements against an exclusive venue; it does not
order two of them. Čl. 19 says how a conflict of competence between courts is brought to the court that decides it, not by which article.

Modelling choices.
* All courts are in Bosnia and Herzegovina; for property abroad čl. 16 st. 3 and 21 come first.
* A decision of the court that settles a conflict of competence binds (čl. 19 st. 2): an exception of both norms.
* The bankruptcy arm of čl. 37 is outside the situations: the bankruptcy law has its own rule (čl. 16 st. 4).
-/

namespace BihLaw.Findings.Bih3846

open BihLaw

/-- What the dispute is about. -/
inductive Subject where
  /-- ownership or another real right on immovable property -/
  | realRight
  /-- disturbance of possession of immovable property -/
  | possession
  /-- 'iz zakupnog ili najamnog odnosa na nepokretnosti' -/
  | lease
  /-- 'iz ugovora o korištenju stana ili poslovne prostorije' -/
  | useOfPremises
  /-- not on immovable property -/
  | other
  deriving DecidableEq, Repr

/-- A dispute brought before the Basic Court of Brčko District. -/
structure Dispute where
  subject : Subject
  /-- The immovable property, or a part of it (čl. 34 st. 2), lies in the District. -/
  propertyInDistrict : Bool
  /-- 'u toku': it arose while a judicial or administrative enforcement was running. -/
  during : Bool
  /-- 'povodom': that enforcement gave rise to it. -/
  onOccasion : Bool
  /-- It is a suit on whether the enforcement is allowed, not one for a claim transferred in it. -/
  onAdmissibility : Bool
  /-- The enforcing court lies in the District, or the administrative enforcement is carried out there. -/
  enforcementInDistrict : Bool
  /-- The reply to the claim is not yet filed, or the defendant objected in it: the court can still decline (čl. 18). -/
  canDecline : Bool
  /-- A court that settles conflicts of competence has decided which court is competent (čl. 19 st. 2). -/
  decidedAbove : Bool
  deriving DecidableEq, Repr

/-- What the Basic Court does with the case. -/
inductive Act where
  | tries
  /-- declares itself without competence and passes the case to the other court (čl. 190 st. 2) -/
  | passesOn
  deriving DecidableEq, Repr

/-- What an exclusive venue asks of the Basic Court: try the case where the venue is its own (čl. 2 st. 2), pass it on where it is another court's
(čl. 18 st. 2, 190 st. 2). -/
def Obeys (own : Bool) (a : Act) : Prop := a = if own then .tries else .passesOn

def zpp (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 28/18, 6/21", article }

/-- Čl. 19 st. 2: 'za tu odluku vezan je u pogledu nadležnosti i sud kome je predmet ustupljen'. -/
def bindingDecision : Exception Dispute := { source := zpp "čl. 19 st. 2", holds := fun d => d.decidedAbove = true }

/-- Čl. 34 st. 1 and 2 (quoted above). Conditions encoded: every kind of dispute it lists; the court can still decline (čl. 18). Compliant: the Basic Court
tries the case if the property lies in the District, and passes it on if not. -/
def propertyCourt : Norm Dispute Act :=
  { source := zpp "čl. 34 st. 1"
    scope := fun d => d.canDecline = true ∧ d.subject ≠ .other
    exceptions := [bindingDecision]
    deontic := .duty fun d a => Obeys d.propertyInDistrict a }

/-- Čl. 37 (quoted above). Conditions encoded: the dispute arose during the enforcement and because of it, both; the court can still decline (čl. 18).
Compliant: the Basic Court tries the case if the enforcement is conducted in the District, and passes it on if not. -/
def enforcementCourt : Norm Dispute Act :=
  { source := zpp "čl. 37"
    scope := fun d => d.canDecline = true ∧ d.during = true ∧ d.onOccasion = true
    exceptions := [bindingDecision]
    deontic := .duty fun d a => Obeys d.enforcementInDistrict a }

/-- A landlord lives in the District and lets premises in the area of an entity court. The Basic Court enforces a debt of his on the rent and transfers the
rent claim to his creditor, who sues the tenant for it before the Basic Court. The tenant has not yet replied. -/
def rentTransferred : Dispute := ⟨.lease, false, true, true, false, true, true, false⟩

/-- The mirror case: premises in the District, enforcement by an entity court. -/
def rentTransferredElsewhere : Dispute := ⟨.lease, true, true, true, false, false, true, false⟩

theorem unsettled : ¬ Settled propertyCourt enforcementCourt ∧ ¬ Settled enforcementCourt propertyCourt :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.lease, false, false, false, false, false, true, false⟩) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.2.1))
    (not_moreSpecific_of (t := ⟨.other, false, true, true, false, true, true, false⟩) ⟨rfl, rfl, rfl⟩ (fun h => h.2 rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The articles collide wherever both apply and the property and the enforcement are not on the same side of the District's border. -/
theorem collide_of (d : Dispute) (hc : d.canDecline = true) (hs : d.subject ≠ .other) (hd : d.during = true) (ho : d.onOccasion = true)
    (ha : d.decidedAbove = false) (hne : d.propertyInDistrict ≠ d.enforcementInDistrict) : Collide propertyCourt enforcementCourt d := by
  have hx : ∀ e ∈ [bindingDecision], ¬ e.holds d := by
    intro e he hh
    cases List.mem_singleton.mp he
    exact Bool.noConfusion (ha.symm.trans hh)
  refine ⟨⟨⟨hc, hs⟩, hx⟩, ⟨⟨hc, hd, ho⟩, hx⟩, ?_⟩
  rintro a ⟨h₁, h₂⟩
  have h : (if d.propertyInDistrict then Act.tries else .passesOn) = if d.enforcementInDistrict then Act.tries else .passesOn := h₁.symm.trans h₂
  revert h hne
  cases d.propertyInDistrict <;> cases d.enforcementInDistrict <;> simp

/-- Witness: `rentTransferred`. The creditor's suit against the tenant is a dispute from a lease of immovable property outside the District, so the Basic
Court must pass it on (čl. 34 st. 1); it arose during the Basic Court's enforcement and because of it, so the Basic Court must try it (čl. 37). -/
theorem conflict : GenuineConflict propertyCourt enforcementCourt :=
  ⟨rentTransferred, collide_of _ rfl (by decide) rfl rfl rfl (by decide), unsettled⟩

/-- The mirror case collides the other way round. -/
theorem conflict_mirror : GenuineConflictAt propertyCourt enforcementCourt rentTransferredElsewhere :=
  ⟨collide_of _ rfl (by decide) rfl rfl rfl (by decide), unsettled⟩

/-- Control: where the property and the enforcement are both in the District, or both outside it, one act meets both articles. -/
theorem no_collision_if_same_side (d : Dispute) (h : d.propertyInDistrict = d.enforcementInDistrict) : ¬ Collide propertyCourt enforcementCourt d :=
  fun hc => hc.2.2 (if d.propertyInDistrict then .tries else .passesOn) ⟨rfl, by rw [h]; rfl⟩

/-- A reading not taken: čl. 37 is only for suits on whether the enforcement is allowed. The article does not say so. -/
def admissibilityOnly : Norm Dispute Act :=
  { enforcementCourt with scope := fun d => enforcementCourt.scope d ∧ d.onAdmissibility = true }

theorem no_collision_if_admissibility_only (d : Dispute) (h : d.onAdmissibility = false) : ¬ Collide propertyCourt admissibilityOnly d :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- Another reading not taken: 'sud' in both articles is only the District's court, so that each gives the Basic Court a venue and never takes one away.
Čl. 18 st. 2 speaks of the exclusive venue 'nekog drugog suda', which this reading would leave without a case. -/
def onlyOwnVenue (n : Norm Dispute Act) (own : Dispute → Bool) : Norm Dispute Act :=
  { n with scope := fun d => n.scope d ∧ own d = true }

theorem no_conflict_if_only_own_venue :
    ¬ GenuineConflict (onlyOwnVenue propertyCourt (·.propertyInDistrict)) (onlyOwnVenue enforcementCourt (·.enforcementInDistrict)) := by
  rintro ⟨d, hc, _⟩
  have h₁ : d.propertyInDistrict = true := hc.1.1.2
  have h₂ : d.enforcementInDistrict = true := hc.2.1.1.2
  refine hc.2.2 .tries ⟨?_, ?_⟩
  · show Act.tries = if d.propertyInDistrict then Act.tries else .passesOn
    rw [h₁]; rfl
  · show Act.tries = if d.enforcementInDistrict then Act.tries else .passesOn
    rw [h₂]; rfl

end BihLaw.Findings.Bih3846
