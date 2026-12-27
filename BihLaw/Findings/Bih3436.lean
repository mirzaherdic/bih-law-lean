import BihLaw.Findings.Bih3428

/-!
# BIH-3436: Candidate for or member of the independent board for selection and review or the public complaints office in Kanton 10 charged with an offence punishable by up to five years: not eligible, and dismissed, while criminal proceedings run (Zakon o unutarnjim poslovima čl. 29 tač. h, čl. 33 st. 1 tač. a, g, čl. 59 tač. g, čl. 63 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2435. Cantonal act: Zakon o unutarnjim poslovima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 29 tač. h: 'Član Neovisnog odbora za izbor i reviziju može biti svaka osoba koja: … protiv koje se ne vodi kazneni postupak;'
* čl. 33 st. 1: 'Skupština će na prijedlog Povjerenstva za izbor i imenovanje razriješiti člana Neovisnog odbora … ako: a) prestane ispunjavati bilo koji od uvjeta na temelju kojih je imenovan …; g) nastupe
  okolnosti suprotne članku 29. ovog Zakona.'
* čl. 59 tač. g (the complaints office): 'mora ispunjavati sljedeće uvjete: … da se protiv njega ne vodi kazneni postupak;'
* čl. 63 st. 1: 'Ministar razrješuje predsjedavajućeg ili člana Ureda ako više ne ispunjavaju bilo koji od uvjeta predviđenih za imenovanje.'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the witness person is in `BihLaw/Findings/Bih3302.lean`; the conditions, the
lemmas and the controls on this wording are in `BihLaw/Findings/Bih3428.lean`.

**No day is named** ('ne vodi' or 'nije pokrenut', without a stage), so čl. 19 may be read as giving the first day; then nothing collides (`Bih3428.no_collision_if_zkp_sets_the_day`). Not taken: see `Bih3428`. The same act names the confirmed indictment for the commissioner
(čl. 37 tač. f, BIH-3302) and not here, which speaks for a bar during the whole of the proceedings.

**Other grounds** honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3436

open BihLaw Bih3299 Bih3302 Bih3428

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o unutarnjim poslovima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article }

/-- The witness in words: the indictment of a lawyer who applies for the independent board is confirmed for a grave bodily injury by negligence (KZ čl. 172 st. 5), punishable by up to three years. There is no detention,
no ban by the court, no judgment, and every other condition is met. The condition shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (k10 "čl. 29 tač. h") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same for a candidate for the public complaints office. -/
theorem conflict_office : GenuineConflict (bar (k10 "čl. 59 tač. g") CandidateRuns) (notBefore .anyRight) := conflict_candidate rfl

/-- The same person, already a member of the independent board: the proceedings came after the appointment, the condition is no longer met, and the Assembly has to dismiss. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal : GenuineConflict (bar (k10 "čl. 33 st. 1 tač. a, g") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_on_narrow_reading : GenuineConflict (bar (k10 "čl. 33 st. 1 tač. a, g") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

/-- The same person, already a member of the complaints office: the proceedings came after the appointment, the condition is no longer met, and the minister dismisses. Under čl. 19 the consequence begins only with the convicting judgment. -/
theorem conflict_dismissal_office : GenuineConflict (bar (k10 "čl. 63 st. 1") MemberRuns) (notBefore .anyRight) := conflict_member rfl trivial

/-- The dismissal takes away a post already held, so the conflict stays on the reading that čl. 19 covers only rights already held. -/
theorem conflict_dismissal_office_on_narrow_reading : GenuineConflict (bar (k10 "čl. 63 st. 1") MemberRuns) (notBefore .heldRight) := conflict_member rfl rfl

end BihLaw.Findings.Bih3436
