import BihLaw.Findings.Bih3302

/-!
# BIH-3305: Candidate for police commissioner of Kanton Sarajevo charged with an offence punishable by up to five years: not eligible once the indictment is confirmed (Zakon o unutrašnjim poslovima čl. 35 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2334. Cantonal act: Zakon o unutrašnjim poslovima Kantona Sarajevo (Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 35 tač. f: 'Za radno mjesto policijskog komesara kandidat mora ispunjavati sljedeće uslove: … da protiv njega nije pokrenut krivični postupak i potvrđena optužnica u skladu sa zakonima o krivičnom
  postupku u Bosni i Hercegovini;'
* čl. 38 tač. c, čl. 40: the independent board lists the candidates who meet the conditions and proposes at least two.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3302.lean`.

**Only candidates**: the removal of a commissioner in office after a confirmed indictment (čl. 48 tač. f) is only proposed by the board, and the Government may refuse it (čl. 49 st. 2), so it is not claimed
here. **Other grounds** (the other points of čl. 35, the choice between candidates) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3305

open BihLaw Bih3299 Bih3302

def ks : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o unutrašnjim poslovima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26", article := "čl. 35 tač. f" }

/-- The witness in words: the indictment of a chief inspector who applies for the post of police commissioner is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no
detention, no ban by the court, no judgment, and every other condition is met. Tač. f shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar ks ChargedCandidate) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3305
