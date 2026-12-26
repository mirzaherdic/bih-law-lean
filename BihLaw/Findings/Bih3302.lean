import BihLaw.Findings.Bih3299

/-!
# BIH-3302: Candidate for police commissioner of Kanton 10 charged with an offence punishable by up to five years: not eligible once the indictment is confirmed (Zakon o unutarnjim poslovima čl. 37 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2334. Cantonal act: Zakon o unutarnjim poslovima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 37 tač. f: 'Za radno mjesto policijskog komesara, kandidat mora ispunjavati sljedeće uvjete: … da protiv njega nije pokrenut kazneni postupak i potvrđena optužnica sukladno zakonima o kaznenom postupku
  u Bosni i Hercegovini;'
* čl. 39 tač. c, čl. 41 st. 1: the independent board lists and proposes the candidates who meet the conditions.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`. This module also holds what BIH-3303, 3304 and 3305 share: the condition, the witness and the controls. Their tač. f says the same.

**'Nije pokrenut … i potvrđena optužnica'** is read as one bar that needs both: started proceedings and a confirmed indictment. If one of the two sufficed, the witness would be covered too
(`conflict_if_either_suffices`).

**Only candidates.** The condition is one for the post still to be got, so on the reading that čl. 19 covers only rights already held nothing collides (`no_conflict_on_narrow_reading`). The removal of a
commissioner in office who no longer meets the conditions of čl. 37 (čl. 46 st. 1 tač. g) is only proposed by the board and decided by the Government (st. 4), so it is not claimed here.

**Other grounds** (the other points of čl. 37, the ranking of the candidates) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none. Tač. e is about convictions.
-/

namespace BihLaw.Findings.Bih3302

open BihLaw Bih3299

/-! ## Shared with BIH-3303, 3304 and 3305 -/

/-- Tač. f of the four acts. Conditions: a candidate for the post of police commissioner or director; criminal proceedings are started and the indictment is confirmed, for any offence. -/
def ChargedCandidate (s : Person) : Prop := s.holds = false ∧ s.started = true ∧ s.indictmentConfirmed = true

/-- The indictment of a candidate for a grave bodily injury by negligence (Krivični zakon FBiH čl. 172 st. 5, 'kaznom zatvora do tri godine') is confirmed. No detention, court ban or judgment; no other
ground. The offence is not one against traffic safety (`listed`, used in BIH-3307 to 3309). -/
def negligent : Person := { applicant with minPrisonMonths := 0, maxPrisonMonths := 36, violent := false, listed := false }

/-- The witness in a canton: tač. f shuts the candidate out, čl. 19 forbids it before the convicting judgment. -/
theorem conflict_of {src : Source} {c : String} (hs : src.jurisdiction = .canton c) : GenuineConflict (bar src ChargedCandidate) (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-! ### Controls -/

/-- The other reading of 'i': started proceedings or a confirmed indictment each suffice. The conflict stays. -/
theorem conflict_if_either_suffices {src : Source} {c : String} (hs : src.jurisdiction = .canton c) :
    GenuineConflict (bar src fun s => s.holds = false ∧ (s.started = true ∨ s.indictmentConfirmed = true)) (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, Or.inl rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-- On the reading that čl. 19 covers only rights already held nothing collides. -/
theorem no_conflict_on_narrow_reading (src : Source) : ¬ GenuineConflict (bar src ChargedCandidate) (notBefore .heldRight) :=
  fun ⟨s, h, _⟩ => no_collision_for_candidate_on_narrow_reading _ s h.1.1.1 h

/-- Only offences punishable by up to five years or a fine: for heavier ones the two laws agree, because tač. f waits for the confirmation of the indictment. -/
theorem no_collision_heavier (src : Source) (r : Reading) (s : Person) (hy : 60 < s.maxPrisonMonths) : ¬ Collide (bar src ChargedCandidate) (notBefore r) s :=
  fun h => no_collision_heavier_confirmed _ r s hy h.1.1.2.2 h

/-! ## BIH-3302 -/

def k10 : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o unutarnjim poslovima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article := "čl. 37 tač. f" }

/-- The witness in words: the indictment of a chief inspector who applies for the post of police commissioner is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no
detention, no ban by the court, no judgment, and every other condition is met. Tač. f shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar k10 ChargedCandidate) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3302
