import BihLaw.Findings.Bih3427

/-!
# BIH-3447: Candidate for the police or police officer up for promotion in Hercegovačko-neretvanski kanton charged with an offence punishable by up to five years: not eligible once criminal proceedings run (Zakon o policijskim službenicima čl. 46 tač. f, čl. 47, čl. 75 st. 2 tač. 3) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2434. Cantonal act: Zakon o policijskim službenicima Hercegovačko-neretvanske županije (Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23,
12/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 46 tač. f: 'Kako bi bila uposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … da protiv nje nije pokrenut kazneni postupak i da nije postala pravomoćna
  kazna zatvora za kazneno djelo, osim za kazneno djela protiv sigurnosti prometa sukladno kaznenom zakonodavstvom,'
* čl. 47: 'Nije dostojna za obavljanje policijskih poslova osoba protiv koje se vodi kazneni postupak za kaznena djela za koja se goni po službenoj dužnosti …'; st. 1 tač. a asks that the
  candidate is worthy. Čl. 45 st. 1: candidates who do not meet the conditions are excluded.
* čl. 75 st. 2 tač. 3: 'Pri davanju preporuke … povjerenstvo za promicanje vodi računa da policijski službenik ispunjava sve sljedeće kriterije: … da se protiv njega ne vodi kazneni postupak
  ili disciplinski postupak za tešku povredu službene dužnosti,' St. 1 tač. 3: no promotion without the recommendation.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the entry condition and its controls are in `BihLaw/Findings/Bih3306.lean`; the reading of the promotion rules and of a bar that
names no day is in `BihLaw/Findings/Bih3427.lean`. This module also holds the rule on unworthy persons, which BIH-3455 shares.

**'Osim za kaznena djela protiv sigurnosti prometa'** is read as reaching the proceedings too, the reading that bars fewer people; read as an exception for convictions only, the conflict
stays (`Bih3306.conflict_if_exception_for_convictions_only`). The witness offence is not one against traffic safety.

**'Goni po službenoj dužnosti'**: the prosecutor has to prosecute every offence unless a law says otherwise (ZKP čl. 18), and the Krivični zakon FBiH has no offence prosecuted only on a
motion or private action, so the witness offence is one of them (`listed` in `UnworthyByProceedings`). The rest of the list of unworthy persons (convictions, misdemeanours, conduct) holds
other grounds.

**'Vodi računa da … ispunjava sve sljedeće kriterije'** is binding (grounds in `Bih3427`): st. 1 needs the recommendation, for mere factors the act says 'uzima u obzir' (čl. 75 st. 5), and
it calls the criteria conditions (čl. 74 st. 3, čl. 78 st. 1). As a mere factor the promotion rule drops out (`Bih3427.no_conflict_if_mere_factor`); the entry rule remains. 'Kazneni postupak
ili disciplinski postupak' after 'ne vodi' means neither.

**No day named**: the words name the proceedings and no stage, so čl. 19 can be read as giving the first day; then nothing collides (`Bih3427.no_collision_if_zkp_sets_the_day`). Not taken,
but open.

**Other grounds** (the other criteria, disciplinary proceedings, a better applicant) honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3447

open BihLaw Bih3299 Bih3302 Bih3306 Bih3427

/-! ## Shared with BIH-3455 -/

/-- The unworthy. Conditions: a candidate for the police; criminal proceedings run; the offence is prosecuted ex officio (`listed`). -/
def UnworthyByProceedings (s : Person) : Prop := Started s ∧ s.listed = true

theorem conflict_unworthy_of {src : Source} {c : String} (hs : src.jurisdiction = .canton c) : GenuineConflict (bar src UnworthyByProceedings) (notBefore .anyRight) :=
  ⟨{ negligent with listed := true }, collision ⟨⟨rfl, rfl⟩, rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-! ## BIH-3447 -/

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25", article }

/-- The witness in words: the indictment of a person who applies for the police is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Čl. 46 tač. f shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (hnk "čl. 46 tač. f") StartedNotTraffic) (notBefore .anyRight) := conflict_not_traffic rfl

/-- The same applicant is also unworthy under čl. 47, because proceedings run for an offence prosecuted ex officio. -/
theorem conflict_unworthy : GenuineConflict (bar (hnk "čl. 47") UnworthyByProceedings) (notBefore .anyRight) := conflict_unworthy_of rfl

/-- Promotion: the same indictment of a police officer who applies for a higher rank and meets every other criterion. Tač. 3 keeps the commission from recommending the officer, and without the
recommendation there is no promotion; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict_promotion : GenuineConflict (bar (hnk "čl. 75 st. 2 tač. 3") Started) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3447
