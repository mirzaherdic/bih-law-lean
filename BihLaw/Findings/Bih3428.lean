import BihLaw.Findings.Bih3302

/-!
# BIH-3428: Candidate for or member of the independent board for the police director in Unsko-sanski kanton charged with an offence punishable by up to five years: not eligible, and dismissed, while criminal proceedings run (Zakon o unutrašnjim poslovima čl. 30 st. 1 tač. g, čl. 34 st. 1 tač. a) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2435. Cantonal act: Zakon o unutrašnjim poslovima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 30 st. 1 tač. g: 'Član Nezavisnog odbora može biti svako lice koje: … da se protiv njega ne vodi krivični postupak;'
* čl. 34 st. 1 tač. a: 'Skupština Kantona će razriješiti člana Nezavisnog odbora ako: a) prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan za člana Nezavisnog odbora;'
* čl. 28 st. 2: the Assembly appoints the board on the proposal of its commission.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`; the rest is here.

This module also holds what BIH-3431, 3433, 3434, 3436, 3444 and 3454 share.

**'Ne vodi se krivični postupak'**: proceedings are started and have not ended. With a confirmed indictment that is so on every reading, and the witness has one.

**Two cases.** A candidate for the board is not eligible. A member in office, against whom proceedings start later, is dismissed: that takes away a post already held, so it does not depend on whether
čl. 19 also covers rights still to be acquired. Both fall if the condition lies outside čl. 19 (`Bih3299.no_conflict_if_outside`).

**No day is named.** Čl. 19 is written for a rule that ties a limitation to the start of the proceedings and says from which day it begins. The condition can be read so that the canton orders the
consequence and čl. 19 gives its first day; then nothing collides (`no_collision_if_zkp_sets_the_day`; so MH-2421 for BIH-3311). The reading taken here is the literal one: the condition is a fact
that must be there when the body decides, 'ne vodi' is untrue for the whole of the proceedings, and the commission acts 'odmah' once it finds a ground for dismissal (čl. 34 st. 5).

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3428

open BihLaw Bih3299 Bih3302

/-! ## Shared with BIH-3431, 3433, 3434, 3436, 3444 and 3454 -/

/-- 'Vodi se krivični postupak': started, and not ended by a final judgment. (Proceedings ended in another way are outside the situations.) For any offence. -/
def Runs (s : Person) : Prop := s.started = true ∧ s.finalJudgment = false

/-- A candidate against whom proceedings run. -/
def CandidateRuns (s : Person) : Prop := s.holds = false ∧ Runs s

/-- A member in office against whom proceedings run ('prestane ispunjavati bilo koji od uslova'). -/
def MemberRuns (s : Person) : Prop := s.holds = true ∧ Runs s

/-- `Bih3302.negligent` (indictment confirmed for a grave bodily injury by negligence, up to three years), already in the post. -/
def member : Person := { negligent with holds := true }

/-- The candidate is not eligible; čl. 19 forbids that before the convicting judgment. -/
theorem conflict_candidate {src : Source} {c : String} (hs : src.jurisdiction = .canton c) : GenuineConflict (bar src CandidateRuns) (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-- The member is dismissed; čl. 19 forbids that before the convicting judgment, on each reading that reaches the member. -/
theorem conflict_member {src : Source} {c : String} {r : Reading} (hs : src.jurisdiction = .canton c) (hl : r.Limits member) :
    GenuineConflict (bar src MemberRuns) (notBefore r) :=
  ⟨member, collision ⟨rfl, rfl, rfl⟩ hl rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-! ### Controls -/

/-- On the reading that čl. 19 covers only rights already held nothing collides for a candidate. -/
theorem no_conflict_candidate_on_narrow_reading (src : Source) : ¬ GenuineConflict (bar src CandidateRuns) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

/-- The reading not taken for a condition that names no day: the canton orders the consequence and čl. 19 gives its first day. Then the two never collide. -/
theorem no_collision_if_zkp_sets_the_day (src : Source) (case : Person → Prop) (r : Reading) (s : Person) :
    ¬ Collide (bar src fun p => case p ∧ begun p = true) (notBefore r) s :=
  fun ⟨ha, hb, _⟩ => Bool.false_ne_true (hb.1.2.symm.trans ha.1.2)

/-- Proceedings that run before the indictment is confirmed, where that is possible: for offences punishable by more than five years the condition collides too. The claim does not rest on it. -/
theorem collision_heavier_before_indictment (src : Source) (s : Person) (hs : CandidateRuns s) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (ho : s.otherGround = false) : Collide (bar src CandidateRuns) (notBefore .anyRight) s :=
  collision hs trivial (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hs.2.2 ho

/-! ## BIH-3428 -/

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24", article }

/-- The witness in words: the indictment of a lawyer who applies for the independent board is confirmed for a grave bodily injury by negligence (KZ čl. 172 st. 5), punishable by up to three years. There is no detention,
no ban by the court, no judgment, and every other condition is met. The condition shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (usk "čl. 30 st. 1 tač. g") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same person, already a member of the board: the proceedings came after the appointment, the condition is no longer met, and the Assembly has to dismiss. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal : GenuineConflict (bar (usk "čl. 34 st. 1 tač. a") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_on_narrow_reading : GenuineConflict (bar (usk "čl. 34 st. 1 tač. a") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

end BihLaw.Findings.Bih3428
