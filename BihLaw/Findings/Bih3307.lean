import BihLaw.Findings.Bih3306

/-!
# BIH-3307: Candidate for the police in Bosansko-podrinjski kanton Goražde charged with an offence punishable by up to five years: not eligible once criminal proceedings are started (Zakon o policijskim službenicima čl. 54 st. 1 tač. g) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2334. Cantonal act: Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 54 st. 1 tač. g: 'Da bi bila zaposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … da protiv nje nije pokrenut krivični postupak i da nije izrečena pravomoćna kazna zatvora za
  krivično djelo, osim za krivična djela protiv sigurnosti saobraćaja u skladu sa krivičnim zakonodavstvom, te da nije kažnjavana za prekršaj sa obilježjem nasilja,'
* čl. 54 st. 4: the police administration obtains the data on tač. g ex officio, for the candidates proposed.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3306.lean`.

**'Osim za krivična djela protiv sigurnosti saobraćaja'** is read as reaching the proceedings too, the reading that bars fewer people; read as an exception for convictions only, the conflict stays
(`Bih3306.conflict_if_exception_for_convictions_only`). The witness offence is not one against traffic safety.

**Other grounds** (the other points of čl. 54, a violent misdemeanour under tač. g, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3307

open BihLaw Bih3299 Bih3306

def bpk : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article := "čl. 54 st. 1 tač. g" }

/-- The witness in words: the indictment of a person who applies for the police is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Tač. g shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar bpk StartedNotTraffic) (notBefore .anyRight) := conflict_not_traffic rfl

end BihLaw.Findings.Bih3307
