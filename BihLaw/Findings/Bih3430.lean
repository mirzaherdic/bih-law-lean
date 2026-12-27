import BihLaw.Findings.Bih3427

/-!
# BIH-3430: Candidate for the police or police officer up for promotion in Zeničko-dobojski kanton charged with an offence punishable by up to five years: not eligible once criminal proceedings run (Zakon o policijskim službenicima čl. 46 tač. g, čl. 75 st. 2 tač. c) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2434. Cantonal act: Zakon o policijskim službenicima Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25).
Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 46 tač. g: 'Kandidat za policijskog službenika mora ispunjavati sljedeće opće uslove: … da protiv njega nije pokrenut krivični postupak;' Čl. 45 st. 1: candidates who do not meet the
  conditions are excluded.
* čl. 75 st. 2 tač. c: 'Pri davanju preporuke … komisija za unapređenje utvrđuje da policijski službenik ispunjava sve sljedeće kriterije: … da se protiv njega ne vodi krivični postupak ili
  da nije izrečena disciplinska sankcija za težu povredu službene dužnosti ili da nije privremeno udaljen iz policijskog organa;' St. 1 tač. c: no promotion without the recommendation.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the entry condition and its controls are in `BihLaw/Findings/Bih3306.lean`; the reading of the promotion rules and of a bar that
names no day is in `BihLaw/Findings/Bih3427.lean`.

**'Ili'** joins three criteria, 'utvrđuje … sve sljedeće kriterije': all three are asked for (grounds in `Bih3427`). Read as true alternatives, the promotion rule drops out for the witness
(`no_collision_promotion_if_alternatives`): suspension is only a power here (čl. 114 st. 1 'može'), so an officer who is charged need not be suspended. The entry rule does not depend on
this.

**No day named**: the words name the proceedings and no stage, so čl. 19 can be read as giving the first day; then nothing collides (`Bih3427.no_collision_if_zkp_sets_the_day`). Not taken,
but open.

**Other grounds** (the other criteria, disciplinary proceedings, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3430

open BihLaw Bih3299 Bih3302 Bih3306 Bih3427

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25", article }

/-- The witness in words: the indictment of a person who applies for the police is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Čl. 46 tač. g shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (zdk "čl. 46 tač. g") Started) (notBefore .anyRight) := conflict_of rfl

/-- Promotion: the same indictment of a police officer who applies for a higher rank and meets every other criterion. Tač. c keeps the commission from recommending the officer, and without the
recommendation there is no promotion; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict_promotion : GenuineConflict (bar (zdk "čl. 75 st. 2 tač. c") Started) (notBefore .anyRight) := conflict_of rfl

/-- 'Ili' as true alternatives: an officer without a disciplinary sanction, or not suspended (`met`), may be recommended despite the proceedings, and the promotion rule drops out. -/
theorem no_collision_promotion_if_alternatives (met : Person → Prop) (r : Reading) (s : Person) (h : met s) :
    ¬ Collide (bar (zdk "čl. 75 st. 2 tač. c") (StartedIfNoneMet met)) (notBefore r) s :=
  no_collision_if_other_alternative_met _ met r s h

end BihLaw.Findings.Bih3430
