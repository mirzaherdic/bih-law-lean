import BihLaw.Findings.Bih3427

/-!
# BIH-3437: Police officer in Kanton 10 charged with an offence punishable by up to five years who applies for promotion: not eligible once criminal proceedings run (Zakon o policijskim službenicima čl. 86 st. 2 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2434. Cantonal act: Zakon o policijskim službenicima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26). Federal act: Zakon o krivičnom postupku Federacije
Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 86 st. 2 tač. f: 'Prije davanja preporuke … povjerenstvo za promicanje utvrđuje da policijski službenik ispunjava sve sljedeće kriterije: … da se protiv njega ne vodi kazneni
  postupak;'
* čl. 86 st. 1 tač. c: no promotion without the recommendation. Čl. 89 st. 1: tač. f also holds for a special promotion.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the entry condition and its controls are in `BihLaw/Findings/Bih3306.lean`; the reading of the promotion rules and of a bar that
names no day is in `BihLaw/Findings/Bih3427.lean`.

**The clearest of the promotion rules**: 'utvrđuje', 'sve', and the proceedings in a point of their own, apart from suspension (tač. c) and disciplinary proceedings (tač. g).

**No day named**: the words name the proceedings and no stage, so čl. 19 can be read as giving the first day; then nothing collides (`Bih3427.no_collision_if_zkp_sets_the_day`). Not taken,
but open.

**Other grounds** (the other criteria, disciplinary proceedings, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3437

open BihLaw Bih3299 Bih3302 Bih3306 Bih3427

def k10police (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o policijskim službenicima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article }

/-- The witness in words: the indictment of a police officer who applies for a higher rank and meets every other criterion is confirmed for a grave bodily injury by negligence, punishable by up to
three years; there is no detention, no ban by the court and no judgment. Tač. f keeps the commission from recommending the officer, and without the
recommendation there is no promotion; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (k10police "čl. 86 st. 2 tač. f") Started) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3437
