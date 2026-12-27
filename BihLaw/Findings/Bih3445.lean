import BihLaw.Findings.Bih3427

/-!
# BIH-3445: Police officer in Bosansko-podrinjski kanton Goražde charged with an offence punishable by up to five years who applies for promotion: not eligible once criminal proceedings run (Zakon o policijskim službenicima čl. 86 st. 2 tač. c) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2434. Cantonal act: Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21
– ispravka, 11/21). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 86 st. 2 tač. c: 'Pri davanju preporuke … komisija za unaprijeđenje utvrđuje da policijski službenik ispunjava sve sljedeće kriterije: … da se protiv njega ne vodi krivični postupak
  ili da nije suspendovan iz Uprave policije,'
* čl. 86 st. 1 tač. c: no promotion without the recommendation. Čl. 85 st. 3: 'uz ispunjavanje uvjeta i kriterija iz člana 86. stav (1) i stav (2) tačke b), c), d) i e)'.
* čl. 131 st. 1 tač. c: 'Policijski službenik će biti suspendovan iz Uprave policije: … ako je protiv njega potvrđena optužnica.'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the entry condition and its controls are in `BihLaw/Findings/Bih3306.lean`; the reading of the promotion rules and of a bar that
names no day is in `BihLaw/Findings/Bih3427.lean`.

**'Ili'**: the finding rests on this point alone. Both criteria are asked for, 'utvrđuje … sve sljedeće kriterije' (grounds in `Bih3427`). As alternatives, a suspended officer against whom
only disciplinary proceedings run would pass, though suspension takes the officer off duty. And the witness is barred on that reading too, because the act orders the suspension once the
indictment is confirmed (`conflict_if_alternatives`), unless that suspension is itself held back by čl. 19 (`no_collision_if_alternatives_and_not_suspended`).

**No day named**: the words name the proceedings and no stage, so čl. 19 can be read as giving the first day; then nothing collides (`Bih3427.no_collision_if_zkp_sets_the_day`). Not taken,
but open.

**Other grounds** (the other criteria, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3445

open BihLaw Bih3299 Bih3302 Bih3306 Bih3427

def bpk (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- The witness in words: the indictment of a police officer who applies for a higher rank and meets every other criterion is confirmed for a grave bodily injury by negligence, punishable by up to
three years; there is no detention, no ban by the court and no judgment. Tač. c keeps the commission from recommending the officer, and without the
recommendation there is no promotion; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (bpk "čl. 86 st. 2 tač. c") Started) (notBefore .anyRight) := conflict_of rfl

/-- 'Ili' as a true alternative: čl. 131 st. 1 tač. c orders the suspension once the indictment is confirmed (`h`), so the officer of the witness meets neither criterion and is barred all the same. -/
theorem conflict_if_alternatives (notSuspended : Person → Prop) (h : ∀ s : Person, s.indictmentConfirmed = true → ¬ notSuspended s) :
    GenuineConflict (bar (bpk "čl. 86 st. 2 tač. c") (StartedIfNoneMet notSuspended)) (notBefore .anyRight) :=
  conflict_if_alternatives_and_suspension_is_ordered rfl notSuspended h

/-- The case in which 'ili' as a true alternative removes the conflict: an officer who is charged and not suspended, contrary to čl. 131 or because čl. 19 holds the suspension back too (BIH-2147). -/
theorem no_collision_if_alternatives_and_not_suspended (notSuspended : Person → Prop) (r : Reading) (s : Person) (h : notSuspended s) :
    ¬ Collide (bar (bpk "čl. 86 st. 2 tač. c") (StartedIfNoneMet notSuspended)) (notBefore r) s :=
  no_collision_if_other_alternative_met _ notSuspended r s h

end BihLaw.Findings.Bih3445
