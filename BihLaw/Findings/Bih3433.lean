import BihLaw.Findings.Bih3428

/-!
# BIH-3433: Candidate for or member of the independent board, or candidate for the public complaints board, in Kanton Sarajevo charged with an offence punishable by up to five years: not eligible, and a member of the independent board dismissed, while criminal proceedings run (Zakon o unutrašnjim poslovima čl. 27 tač. g, čl. 31 st. 1 tač. a, čl. 64 st. 4 tač. g) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2435. Cantonal act: Zakon o unutrašnjim poslovima Kantona Sarajevo (Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 27 tač. g: 'Član Nezavisnog odbora može biti svako lice koje: … protiv kojeg se ne vodi krivični postupak,'
* čl. 31 st. 1 tač. a: 'Skupština Kantona će smijeniti člana Nezavisnog odbora ako: a) prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan za člana Nezavisnog odbora,'
* čl. 64 st. 4 tač. g: 'Član Odbora za žalbe javnosti može biti svako lice koje: … da se protiv njega ne vodi krivični postupak,'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`; the conditions, the
lemmas and the controls on this wording are in `BihLaw/Findings/Bih3428.lean`.

**The complaints board**: the act has no rule on dismissing its members (čl. 70 speaks of it only in its heading), so only the candidate is claimed there.

**No day is named** ('ne vodi' or 'nije pokrenut', without a stage), so čl. 19 may be read as giving the first day; then nothing collides (`Bih3428.no_collision_if_zkp_sets_the_day`). Not taken: see `Bih3428`.

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3433

open BihLaw Bih3299 Bih3302 Bih3428

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o unutrašnjim poslovima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26", article }

/-- The witness in words: the indictment of a lawyer who applies for the independent board is confirmed for a grave bodily injury by negligence (KZ čl. 172 st. 5), punishable by up to three years. There is no detention,
no ban by the court, no judgment, and every other condition is met. The condition shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (ks "čl. 27 tač. g") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same for a candidate for the public complaints board. -/
theorem conflict_complaints_board : GenuineConflict (bar (ks "čl. 64 st. 4 tač. g") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same person, already a member of the independent board: the proceedings came after the appointment, the condition is no longer met, and the Assembly has to dismiss. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal : GenuineConflict (bar (ks "čl. 31 st. 1 tač. a") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_on_narrow_reading : GenuineConflict (bar (ks "čl. 31 st. 1 tač. a") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

end BihLaw.Findings.Bih3433
