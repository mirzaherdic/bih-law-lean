import BihLaw.Findings.Bih3428

/-!
# BIH-3431: Candidate for police commissioner, candidate for or member of the independent board or the public complaints office in Zeničko-dobojski kanton charged with an offence punishable by up to five years: not eligible, and a member dismissed, while criminal proceedings run (Zakon o unutrašnjim poslovima čl. 26 tač. g, čl. 32 st. 1 tač. a, čl. 33 tač. f, čl. 56 st. 1 tač. g, čl. 59 st. 1 tač. a) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2435. Cantonal act: Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 26 tač. g: 'Član Nezavisnog odbora mora ispunjavati sljedeće uslove: … da se protiv njega ne vodi krivični postupak;'; čl. 32 st. 1 tač. a: 'Skupština Kantona razrješava dužnosti člana Nezavisnog
  odbora …: a) ako prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan …'
* čl. 33 tač. f: 'Kandidat za policijskog komesara mora ispunjavati sljedeće uslove: … da se protiv njega ne vodi krivični postupak u skladu sa zakonima o krivičnom postupku u Bosni i Hercegovini;'
* čl. 56 st. 1 tač. g: 'Član Ureda mora ispunjavati sljedeće uslove: … da se protiv njega ne vodi krivični postupak'; čl. 59 st. 1 tač. a: the Assembly dismisses the head or a member of the complaints office
  who 'prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`; the conditions, the
lemmas and the controls on this wording are in `BihLaw/Findings/Bih3428.lean`.

**The commissioner in office** is not claimed: čl. 42 does not name the condition as a ground for dismissal, and the suspension of čl. 53 is BIH-2683.

**No day is named** ('ne vodi' or 'nije pokrenut', without a stage), so čl. 19 may be read as giving the first day; then nothing collides (`Bih3428.no_collision_if_zkp_sets_the_day`). Not taken: see `Bih3428`. Čl. 33 tač. f names the criminal procedure
laws ('u skladu sa zakonima o krivičnom postupku'), which helps that reading there; the words belong to how the proceedings are conducted.

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3431

open BihLaw Bih3299 Bih3302 Bih3428

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23", article }

/-- The witness in words: the indictment of a lawyer who applies for the independent board is confirmed for a grave bodily injury by negligence (KZ čl. 172 st. 5), punishable by up to three years. There is no detention,
no ban by the court, no judgment, and every other condition is met. The condition shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (zdk "čl. 26 tač. g") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same offence and stage for a police officer who applies for the post of police commissioner. -/
theorem conflict_commissioner : GenuineConflict (bar (zdk "čl. 33 tač. f") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same for a candidate for the public complaints office. -/
theorem conflict_office : GenuineConflict (bar (zdk "čl. 56 st. 1 tač. g") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same person, already a member of the independent board: the proceedings came after the appointment, the condition is no longer met, and the Assembly dismisses. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal : GenuineConflict (bar (zdk "čl. 32 st. 1 tač. a") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_on_narrow_reading : GenuineConflict (bar (zdk "čl. 32 st. 1 tač. a") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

/-- The same person, already a member of the complaints office: the proceedings came after the appointment, the condition is no longer met, and the Assembly dismisses. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal_office : GenuineConflict (bar (zdk "čl. 59 st. 1 tač. a") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_office_on_narrow_reading : GenuineConflict (bar (zdk "čl. 59 st. 1 tač. a") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

end BihLaw.Findings.Bih3431
