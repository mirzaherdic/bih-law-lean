import BihLaw.Findings.Bih3302

/-!
# BIH-3303: Candidate for police director of Županija Posavska charged with an offence punishable by up to five years: not eligible once the indictment is confirmed (Zakon o unutarnjim poslovima čl. 36 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2334. Cantonal act: Zakon o unutarnjim poslovima Županije Posavske (Narodne novine Županije Posavske 14/21). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 36 tač. f: 'Za radno mjesto ravnatelja policijekandidat mora ispunjavati sljedeće uvjete: … da protiv njega nije pokrenut kazneni postupak i potvrđena optužnica sukladno zakonima o kaznenom postupku u
  Bosni i Hercegovini;'
* čl. 38 st. 5, čl. 39 st. 1: the independent board ranks the candidates and proposes at most two.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3302.lean`.

**Only candidates**: the grounds for removing a director in office (čl. 44) name neither an indictment nor the conditions of čl. 36. **Other grounds** (the other points of čl. 36, the ranking) honour both
laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3303

open BihLaw Bih3299 Bih3302

def posavina : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o unutarnjim poslovima Županije Posavske",
    gazette := "Narodne novine Županije Posavske 14/21", article := "čl. 36 tač. f" }

/-- The witness in words: the indictment of a chief inspector who applies for the post of police director is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no
detention, no ban by the court, no judgment, and every other condition is met. Tač. f shuts the candidate out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar posavina ChargedCandidate) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3303
