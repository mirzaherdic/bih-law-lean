import BihLaw.Findings.Bih3427

/-!
# BIH-3449: Candidate for the police or police officer up for promotion in Srednjobosanski kanton charged with an offence punishable by up to five years: not eligible once criminal proceedings run (Zakon o policijskim službenicima čl. 46 tač. f, čl. 75 st. 2 tač. c) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2434. Cantonal act: Zakon o policijskim službenicima Kantona Središnja Bosna (Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24). Federal act: Zakon o
krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 46 tač. f: 'Da bi bila zaposlena kao policijski službenik, osoba mora ispunjavati slijedeće opće uvjete: … da protiv nje nije pokrenut kazneni postupak i da joj nije izrečena
  pravomoćna kazna zatvora za kazneno djelo, osim za kaznena djela protiv sigurnosti prometa sukladno kaznenom zakonodavstvu;' Čl. 45 st. 1: candidates who do not meet the conditions are
  excluded.
* čl. 75 st. 2 tač. c: 'Pri davanju preporuke … povjerenstvo za promicanje vodi računa o tome da policijski službenik ispunjava sve slijedeće kriterije: … da se protiv njega ne vodi kazneni
  postupak ili stegovni postupak za tešku povredu službene dužnosti;' St. 1 tač. c: no promotion without the recommendation.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the entry condition and its controls are in `BihLaw/Findings/Bih3306.lean`; the reading of the promotion rules and of a bar that
names no day is in `BihLaw/Findings/Bih3427.lean`.

**'Osim za kaznena djela protiv sigurnosti prometa'** is read as reaching the proceedings too, the reading that bars fewer people; read as an exception for convictions only, the conflict
stays (`Bih3306.conflict_if_exception_for_convictions_only`). The witness offence is not one against traffic safety.

**'Vodi računa o tome da … ispunjava sve slijedeće kriterije'** is binding (grounds in `Bih3427`): st. 1 needs the recommendation, for mere factors the act says 'uzima u obzir' (čl. 75 st.
5), and it calls the criteria conditions (čl. 74 st. 3, čl. 78 st. 1). As a mere factor the promotion rule drops out (`Bih3427.no_conflict_if_mere_factor`); the entry rule remains. 'Kazneni
postupak ili stegovni postupak' after 'ne vodi' means neither.

**No day named**: the words name the proceedings and no stage, so čl. 19 can be read as giving the first day; then nothing collides (`Bih3427.no_collision_if_zkp_sets_the_day`). Not taken,
but open.

**Other grounds** (the other criteria, disciplinary proceedings, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3449

open BihLaw Bih3299 Bih3302 Bih3306 Bih3427

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

/-- The witness in words: the indictment of a person who applies for the police is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Čl. 46 tač. f shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (sbk "čl. 46 tač. f") StartedNotTraffic) (notBefore .anyRight) := conflict_not_traffic rfl

/-- Promotion: the same indictment of a police officer who applies for a higher rank and meets every other criterion. Tač. c keeps the commission from recommending the officer, and without the
recommendation there is no promotion; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict_promotion : GenuineConflict (bar (sbk "čl. 75 st. 2 tač. c") Started) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3449
