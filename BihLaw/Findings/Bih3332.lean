import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3332: rent dispute on the occasion of enforcement: exclusively the court of the premises (FBiH ZPP čl. 42 st. 1) vs exclusively the court of the enforcement (čl. 45)

Formalized in MH-2365. Act: Zakon o parničnom postupku (Službene novine Federacije BiH 53/03, 73/05, 19/06, 98/15; "ZPP"; the corpus's
consolidation, not an official one). Enforcement: Zakon o izvršnom postupku (32/03 to 19/25; "ZIP").

* Čl. 42 st. 1: 'Za suđenje u sporovima o pravu vlasništva i o drugim stvarnim pravima na nekretninama, u sporovima zbog smetanja posjeda na
  nekretnini, te u sporovima iz zakupnih ili najamnih odnosa na nekretnini, ili iz ugovora o korištenju stana ili poslovnih prostorija, isključivo je
  nadležan sud na čijem se području nalazi nekretnina.' St. 2: where it lies in the area of several courts, each of them.
* Čl. 45: 'Za suđenje u sporovima koji nastaju u toku i u povodu sudskog ili administrativnog izvršnog postupka … mjesno je isključivo nadležan sud na
  čijem se području nalazi sud koji provodi izvršni … postupak, odnosno sud na čijem se području provodi administrativno izvršenje.'

**What 'u toku i u povodu izvršnog postupka' covers.** The article asks when and why the dispute arose, not what it is about.
* A suit for a claim the enforcing court has transferred to the creditor (ZIP čl. 146, 151 st. 1, 154) exists only because of the enforcement and
  runs while it does: what it brings in is deposited with the enforcing court (ZIP čl. 150 st. 2). The debtor's debtor may raise only the objections
  he has against the debtor (ZIP čl. 151 st. 3), so for a rent claim the dispute stays one from the lease. This is the witness.
* A proposal for enforcement on a trustworthy document that becomes a claim (ZIP čl. 50 st. 4) is less certain: the creditor's claim was there before.
  The theorem does not need it (`conflict_without_documents`).
* Only if the words meant nothing but suits on whether the enforcement is allowed would both suits fall outside (`no_collision_if_admissibility_only`).
  Čl. 45 does not say so, and čl. 383 st. 1 uses 'u toku ili u povodu postupka' as widely.

**Priority.** One act, both articles of 53/03, no clause between them. The conditions cross: čl. 42 covers leases without enforcement, čl. 45 disputes
not on immovable property. Čl. 28 st. 1 and 52 put exclusive venue before other venue, not one exclusive venue before another. Čl. 21, 22 and 51 say
who settles a doubt on venue, not by which article.

Modelling choices.
* Courts are numbered; one who 'tries' the dispute is the conduct. Čl. 49 and 50 (another court designated in the single case) are exceptions of both.
* The bankruptcy arm of čl. 45 is outside the situations: the later bankruptcy law has its own rule.
-/

namespace BihLaw.Findings.Bih3332

open BihLaw

/-- What the dispute is about. -/
inductive Subject where
  /-- ownership or another real right on immovable property, or disturbance of its possession -/
  | realRight
  /-- 'iz zakupnih ili najamnih odnosa na nekretnini' -/
  | lease
  /-- 'iz ugovora o korištenju stana ili poslovnih prostorija' -/
  | useOfPremises
  /-- not on immovable property -/
  | other
  deriving DecidableEq, Repr

/-- How the dispute is tied to an enforcement. -/
inductive Origin where
  /-- it has nothing to do with an enforcement -/
  | none
  /-- a suit to have the enforcement declared inadmissible (ZIP čl. 51 to 53) -/
  | admissibility
  /-- the creditor sues for a claim the enforcing court transferred to him (ZIP čl. 151, 154) -/
  | transferredClaim
  /-- a proposal on a trustworthy document, deemed a claim after the objection (ZIP čl. 50 st. 4) -/
  | trustworthyDocument
  deriving DecidableEq, Repr

structure Dispute where
  subject : Subject
  origin : Origin
  /-- The courts in whose areas the immovable property lies. -/
  property : List Nat
  /-- The court in whose area the enforcing court lies or the administrative enforcement is carried out. -/
  enforcement : Nat
  /-- A higher court designated another court for this case (čl. 49, 50). -/
  designated : Bool
  deriving Repr

def zpp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o parničnom postupku",
    gazette := "Službene novine Federacije BiH 53/03, 73/05, 19/06, 98/15", article }

/-- Čl. 49 and 50: a higher court designates another court for the single case. -/
def designation : Exception Dispute := { source := zpp "čl. 49, 50", holds := fun d => d.designated = true }

/-- Čl. 42 st. 1 and 2 (quoted above). Conditions encoded: every kind of dispute it lists. Compliant: a court in whose area the property lies tries it. -/
def propertyCourt : Norm Dispute Nat :=
  { source := zpp "čl. 42 st. 1"
    enacted := 20031105
    scope := fun d => d.subject ≠ .other
    exceptions := [designation]
    deontic := .duty fun d court => court ∈ d.property }

/-- Čl. 45 (quoted above), for the origins read as 'u toku i u povodu izvršnog postupka'. Compliant: the court of the enforcement tries it. -/
def enforcementCourtFor (occasion : Origin → Prop) : Norm Dispute Nat :=
  { source := zpp "čl. 45"
    enacted := 20031105
    scope := fun d => occasion d.origin
    exceptions := [designation]
    deontic := .duty fun d court => court = d.enforcement }

/-- The words as they stand: every dispute that arose in and because of an enforcement. -/
def enforcementCourt : Norm Dispute Nat := enforcementCourtFor (· ≠ .none)

/-- Premises in the area of court 1; the landlord lives in the area of court 2, which enforces against him (ZIP čl. 136 st. 1) and transfers his
rent claim to his creditor; the creditor sues the tenant for the rent. -/
def rentTransferred : Dispute := ⟨.lease, .transferredClaim, [1], 2, false⟩

theorem collide {occasion : Origin → Prop} (h : occasion .transferredClaim) :
    Collide propertyCourt (enforcementCourtFor occasion) rentTransferred := by
  refine ⟨⟨by simp [propertyCourt, rentTransferred], ?_⟩, ⟨h, ?_⟩, ?_⟩
  · simp [propertyCourt, designation, rentTransferred]
  · simp [enforcementCourtFor, designation, rentTransferred]
  · intro court ⟨h₁, h₂⟩
    simp [rentTransferred] at h₁ h₂
    omega

theorem genuine {occasion : Origin → Prop} (h : occasion .transferredClaim) (hn : ¬ occasion .none) :
    GenuineConflict propertyCourt (enforcementCourtFor occasion) :=
  ⟨rentTransferred, collide h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.lease, .none, [1], 2, false⟩) (fun e => Subject.noConfusion e) hn)
      (not_moreSpecific_of (t := ⟨.other, .transferredClaim, [], 2, false⟩) h (fun e => e rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Witness: `rentTransferred`. The creditor's suit against the tenant is a dispute from a lease of immovable property, so only court 1 may try it
(čl. 42 st. 1); it arose during the enforcement and because of it, so only court 2 may (čl. 45). -/
theorem conflict : GenuineConflict propertyCourt enforcementCourt :=
  genuine (fun e => Origin.noConfusion e) (fun e => e rfl)

/-- The conflict does not rest on counting proposals on a trustworthy document that became claims. -/
theorem conflict_without_documents :
    GenuineConflict propertyCourt (enforcementCourtFor fun o => o = .admissibility ∨ o = .transferredClaim) :=
  genuine (Or.inr rfl) (by simp)

/-- If those are counted too, the landlord's own claim collides in the same way. -/
theorem collision_document : Collide propertyCourt enforcementCourt ⟨.lease, .trustworthyDocument, [1], 2, false⟩ := by
  refine ⟨⟨by simp [propertyCourt], by simp [propertyCourt, designation]⟩,
    ⟨by simp [enforcementCourt, enforcementCourtFor], by simp [enforcementCourt, enforcementCourtFor, designation]⟩, ?_⟩
  intro court ⟨h₁, h₂⟩
  simp at h₁ h₂
  omega

/-- The reading not taken: only suits on whether the enforcement is allowed. Then neither rent suit collides. -/
theorem no_collision_if_admissibility_only (d : Dispute) (h : d.origin = .transferredClaim ∨ d.origin = .trustworthyDocument) :
    ¬ Collide propertyCourt (enforcementCourtFor (· = .admissibility)) d := by
  rintro ⟨_, ⟨ho, _⟩, _⟩
  have ho : d.origin = .admissibility := ho
  rcases h with h | h <;> rw [h] at ho <;> cases ho

/-- Control: where the premises lie in the area of the court of the enforcement, that court meets both articles. -/
theorem no_collision_if_same_court (d : Dispute) (h : d.enforcement ∈ d.property) : ¬ Collide propertyCourt enforcementCourt d :=
  fun hc => hc.2.2 d.enforcement ⟨h, rfl⟩

end BihLaw.Findings.Bih3332
