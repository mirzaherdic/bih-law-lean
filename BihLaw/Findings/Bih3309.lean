import BihLaw.Findings.Bih3306

/-!
# BIH-3309: Candidate for the police in Županija Zapadnohercegovačka charged with an offence punishable by up to five years: not eligible once criminal proceedings are started (Zakon o policijskim službenicima čl. 46 tač. f) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2334. Cantonal act: Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 46 tač. f: 'Kako bi bila uposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … da protiv nje nije pokrenut kazneni postupak i da nije izrečena pravomoćna kazna zatvora za
  kazneno djelo, osim za kaznena djela protiv sigurnosti prometa sukladno kaznenom zakonodavstvu;'
* čl. 45 st. 1: the police body 'isključuje iz postupka kandidate koji ne ispunjavaju uvjete'.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3306.lean`.

**'Osim za kaznena djela protiv sigurnosti prometa'** is read as reaching the proceedings too, the reading that bars fewer people; read as an exception for convictions only, the conflict stays
(`Bih3306.conflict_if_exception_for_convictions_only`). The witness offence is not one against traffic safety.

**Other grounds** (the other points of čl. 46, čl. 47, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3309

open BihLaw Bih3299 Bih3306

def zzh : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25", article := "čl. 46 tač. f" }

/-- The witness in words: the indictment of a person who applies for the police is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Tač. f shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar zzh StartedNotTraffic) (notBefore .anyRight) := conflict_not_traffic rfl

end BihLaw.Findings.Bih3309
