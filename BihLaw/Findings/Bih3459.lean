import BihLaw.Findings.Bih3427

/-!
# BIH-3459: Police officer in Županija Zapadnohercegovačka charged with an offence punishable by up to five years who applies for promotion: not eligible once criminal proceedings run (Zakon o policijskim službenicima čl. 75 st. 2 tač. 3) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2434. Cantonal act: Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21,
29/21, 27/23, 2/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 75 st. 2 tač. 3: 'Pri davanju preporuke … povjerenstvo za promicanje vodi računa da policijski službenik ispunjava sve sljedeće kriterije: … da se protiv njega ne vodi kazneni postupak
  ili stegovni postupak za težu povredu službene dužnosti;'
* čl. 75 st. 1 tač. 3: no promotion without the recommendation.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the entry condition and its controls are in `BihLaw/Findings/Bih3306.lean`; the reading of the promotion rules and of a bar that
names no day is in `BihLaw/Findings/Bih3427.lean`.

**'Vodi računa da … ispunjava sve sljedeće kriterije'** is binding (grounds in `Bih3427`): st. 1 needs the recommendation, for mere factors the act says 'uzima u obzir' (čl. 75 st. 3), and
it calls the criteria conditions (čl. 74 st. 3, čl. 78 st. 1). The finding rests on this rule alone: as a mere factor nothing collides (`no_conflict_if_factor`). 'Kazneni postupak ili
stegovni postupak' after 'ne vodi' means neither.

**No day named**: the words name the proceedings and no stage, so čl. 19 can be read as giving the first day; then nothing collides (`Bih3427.no_collision_if_zkp_sets_the_day`). Not taken,
but open.

**Other grounds** (the other criteria, disciplinary proceedings, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3459

open BihLaw Bih3299 Bih3302 Bih3306 Bih3427

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25", article }

/-- The witness in words: the indictment of a police officer who applies for a higher rank and meets every other criterion is confirmed for a grave bodily injury by negligence, punishable by up to
three years; there is no detention, no ban by the court and no judgment. Tač. 3 keeps the commission from recommending the officer, and without the
recommendation there is no promotion; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (zzh "čl. 75 st. 2 tač. 3") Started) (notBefore .anyRight) := conflict_of rfl

/-- As a mere factor to weigh, the rule on which this finding rests alone would collide with nothing. -/
theorem no_conflict_if_factor (r : Reading) : ¬ GenuineConflict (factor (zzh "čl. 75 st. 2 tač. 3")) (notBefore r) := no_conflict_if_mere_factor _ r

end BihLaw.Findings.Bih3459
