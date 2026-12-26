import BihLaw.Findings.Bih3306

/-!
# BIH-3308: Candidate for police cadet in Kanton Sarajevo charged with an offence punishable by up to five years: not eligible once criminal proceedings are started (Zakon o policijskim službenicima čl. 52 st. 1 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2334. Cantonal act: Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 52 st. 1 tač. f: 'Da bi lice bilo kandidat za kadeta, mora ispunjavati sljedeće opšte uslove: … da protiv njega nije pokrenut krivični postupak i da nije izrečena pravosnažna kazna zatvora za krivično
  djelo, osim za krivična djela protiv bezbjednosti saobraćaja, u skladu sa krivičnim zakonodavstvom;'
* čl. 51 st. 1: the police body 'osigurava da se kandidati koji ne ispunjavaju uslove isključe iz procesa'.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3306.lean`.

**'Osim za krivična djela protiv sigurnosti saobraćaja'** is read as reaching the proceedings too, the reading that bars fewer people; read as an exception for convictions only, the conflict stays
(`Bih3306.conflict_if_exception_for_convictions_only`). The witness offence is not one against traffic safety.

**Other grounds** (the other points of čl. 52, čl. 53, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3308

open BihLaw Bih3299 Bih3306

def ksPolice : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article := "čl. 52 st. 1 tač. f" }

/-- The witness in words: the indictment of a person who applies to become a police cadet is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Tač. f shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar ksPolice StartedNotTraffic) (notBefore .anyRight) := conflict_not_traffic rfl

end BihLaw.Findings.Bih3308
