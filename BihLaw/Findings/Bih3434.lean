import BihLaw.Findings.Bih3428

/-!
# BIH-3434: Candidate for the police board in Kanton Sarajevo charged with an offence punishable by up to five years: not eligible while criminal proceedings run (Zakon o policijskim službenicima čl. 121 st. 4 tač. g) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2435. Cantonal act: Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 121 st. 4 tač. g: 'Član policijskog odbora može biti svako lice koje: … da se protiv njega ne vodi krivični postupak,'
* čl. 121 st. 2: the Government appoints the members after a public competition.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`; the conditions, the
lemmas and the controls on this wording are in `BihLaw/Findings/Bih3428.lean`.

**Only candidates.** The act has no rule on dismissing a member of the board, so on the reading that čl. 19 covers only rights already held nothing collides (`no_conflict_on_narrow_reading`).

**No day is named** ('ne vodi' or 'nije pokrenut', without a stage), so čl. 19 may be read as giving the first day; then nothing collides (`Bih3428.no_collision_if_zkp_sets_the_day`). Not taken: see `Bih3428`.

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3434

open BihLaw Bih3299 Bih3302 Bih3428

def ksPolice (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article }

/-- The witness in words: the indictment of a lawyer who applies for the police board is confirmed for a grave bodily injury by negligence (KZ čl. 172 st. 5), punishable by up to three years. There is no detention,
no ban by the court, no judgment, and every other condition is met. The condition shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (ksPolice "čl. 121 st. 4 tač. g") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- On the reading that čl. 19 covers only rights already held the finding falls. -/
theorem no_conflict_on_narrow_reading : ¬ GenuineConflict (bar (ksPolice "čl. 121 st. 4 tač. g") CandidateRuns) (notBefore .heldRight) := no_conflict_candidate_on_narrow_reading _

end BihLaw.Findings.Bih3434
