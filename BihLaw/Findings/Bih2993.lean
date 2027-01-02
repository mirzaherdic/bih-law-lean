import BihLaw.Findings.Bih2991

/-!
# BIH-2993: who pays a member's fee in the Srednjobosanski kanton Commission for appeals: the body that proposed the member (decree 4/26 čl. 11 st. 1 b) against the body the member comes from (decision 7/26 čl. 8 st. 4)

The acts, the decree's exceptions and the priority between the two bylaws are those of `BihLaw/Findings/Bih2991.lean`.

**The decree.**
* čl. 4 st. 4: the Government appoints the members 'iz reda članova Vlade ili iz reda izabranih nosilaca funkcija, savjetnika, rukovodećih i drugih državnih službenika, koje, u skladu sa
  odlukom o osnivanju radnog tijela, predlažu premijer … ili rukovodioci kantonalnih organa državne službe i službi'. It does not say that a head proposes only the body's own staff.
* čl. 11 st. 1: "Naknade za rad iz člana 10. ove Uredbe isplaćuju se: a) za članove … osnovana Poslovnikom o radu Vlade …; b) za članove stalnih i povremenih radnih tijela Vlade
  … osnovana odlukom Vlade …, na prijedlog premijera … ili na prijedlog rukovodioca resornog kantonalnog organa državne službe ili službe - iz sredstava organa
  državne službe ili službe na čiji je prijedlog lice imenovano za člana radnog tijela".

**The decision**, čl. 8 st. 4: "Naknade članovima Komisije isplaćivat će se iz sredstava kantonalnog organa državne službe iz kojeg je član Komisije."

**Choices.**
* The conduct is the body from whose funds the fee is paid. The fee is owed once, so one body pays it; bodies are numbered.
* 'na prijedlog premijera … ili … rukovodioca' in item b) is kept as a condition (`onProposal`). The decision does not say on whose proposal it was made; the witness assumes one of the two.
* Where the prime minister proposed the member, no body did: `proposedBy` is then `none` and item b) is not applied. So with a member who comes from no cantonal body (`comesFrom`).
* The pay law (12/25) čl. 38 st. 2 gives 'način ostvarivanja naknade' to a regulation of the Government and the amount to the act on each commission. The payer is not the amount, so
  the reading that settles BIH-2991 and 2992 for the decision is not available here.
-/

namespace BihLaw.Findings.Bih2993

open BihLaw BihLaw.Findings.Bih2991

/-- One member whose fee is to be paid. -/
structure Member where
  body : Body
  /-- The body was founded by a decision of the Government, not by its rules of procedure (item a). -/
  byDecision : Bool
  /-- On the proposal of the prime minister or of the head of the competent body. -/
  onProposal : Bool
  /-- The cantonal body whose head proposed the member. -/
  proposedBy : Option Nat
  /-- The cantonal body the member comes from. -/
  comesFrom : Option Nat

/-- Decree čl. 11 st. 1 item b (quoted above). Conditions encoded: a body of the Government, permanent or occasional, founded by its decision on such a proposal; a member
proposed by a cantonal body. Exceptions: čl. 13 st. 2 and 15. Compliant: paid from the funds of the proposing body. -/
def proposerPays : Norm Member Nat :=
  decreeNorm "čl. 11 st. 1 tač. b"
    (fun s => s.body.ofGovernment = true ∧ s.byDecision = true ∧ s.onProposal = true ∧ s.proposedBy.isSome = true)
    (decreeExceptions Member.body) (.duty fun s payer => s.proposedBy = some payer)

/-- Decision čl. 8 st. 4 (quoted above). Conditions encoded: a member of the Commission who comes from a cantonal body. Compliant: paid from the funds of that body. -/
def homePays : Norm Member Nat :=
  decisionNorm "čl. 8 st. 4" (fun s => s.body.isCommission = true ∧ s.comesFrom.isSome = true) (.duty fun s payer => s.comesFrom = some payer)

/-- A member of the Commission proposed by body `p` who comes from body `h`. -/
def member (p h : Nat) : Member := ⟨commission, true, true, some p, some h⟩

theorem proposer_not_narrower : ¬ MoreSpecific proposerPays homePays :=
  not_moreSpecific_of (t := { member 1 2 with body := otherBody }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion (show false = true from h.1))

/-- Wherever the two bodies differ, the two rules collide. -/
theorem collide_if_bodies_differ (p h : Nat) (hne : p ≠ h) : Collide homePays proposerPays (member p h) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, not_excepted rfl⟩, ?_⟩
  rintro c ⟨h1, h2⟩
  have h1' : some h = some c := h1
  have h2' : some p = some c := h2
  exact hne (Option.some.inj (h2'.trans h1'.symm))

/-- The witness: a civil servant of ministry 2 is appointed to the Commission on the proposal of the head of ministry 1. The Commission is a body of the Government founded by its decision, so
the decree has ministry 1 pay; the member comes from ministry 2, so the decision has ministry 2 pay. One fee is paid once. The decision is later, but issued under the
decree: no reconciling rule decides. -/
theorem conflict : GenuineConflict homePays proposerPays :=
  ⟨member 1 2, collide_if_bodies_differ 1 2 (by decide), unsettled_shared proposer_not_narrower⟩

/-! ## Limits and the reading that removes the conflict -/

/-- A member proposed by the head of the member's own body: one payer under both, no collision. -/
theorem no_collision_if_own_body_proposes (s : Member) (h : s.proposedBy = s.comesFrom) : ¬ Collide homePays proposerPays s := by
  rintro ⟨hp, _, hc⟩
  obtain ⟨b, hb⟩ := Option.isSome_iff_exists.1 hp.1.2
  exact hc b ⟨hb, h.trans hb⟩

/-- Decree and decision as equals: the later decision prevails. -/
theorem settled_without_hierarchy : Settled homePays (equalRank proposerPays) := settled_equalRank proposer_not_narrower

end BihLaw.Findings.Bih2993
