import BihLaw.Findings.Bih3302

/-!
# BIH-3304: Candidate for police director of Unsko-sanski kanton charged with an offence punishable by up to five years: not eligible once the indictment is confirmed (Zakon o unutrašnjim poslovima čl. 38 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2334. Cantonal act: Zakon o unutrašnjim poslovima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 38 tač. f: 'Za radno mjesto direktora Uprave policije kandidat mora ispunjavati sljedeće uvjete: … da protiv njega nije pokrenut krivični postupak i potvrđena optužnica u skladu sa zakonima o krivičnom
  postupku u Bosni i Hercegovini;'
* čl. 41 tač. c, čl. 43: the independent board lists the candidates who meet the conditions and proposes them.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3302.lean`.

**Only candidates**: the removal of a director in office after a confirmed indictment (čl. 51 tač. f) is only proposed by the board, and the Government may refuse it (čl. 52 st. 2), so it is not claimed
here. **Other grounds** (the other points of čl. 38, the choice between candidates) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3304

open BihLaw Bih3299 Bih3302

def usk : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24", article := "čl. 38 tač. f" }

/-- The witness in words: the indictment of a chief inspector who applies for the post of director of the police administration is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no
detention, no ban by the court, no judgment, and every other condition is met. Tač. f shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar usk ChargedCandidate) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3304
