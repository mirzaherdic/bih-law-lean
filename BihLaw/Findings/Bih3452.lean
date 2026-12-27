import BihLaw.Findings.Bih3424

/-!
# BIH-3452: Candidate for civil servant in Tuzlanski kanton charged with an offence punishable by up to five years: may not be admitted once criminal proceedings run (Zakon o državnoj službi čl. 38 st. 1 tač. g) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2432. Cantonal act: Закон о државној служби у Тузланском кантону (Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst). Federal act: Zakon o krivičnom postupku Federacije Bosne i
Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 38 st. 1 tač. g ('г'): 'Да би било постављено на радно мјесто државног службеника, лице мора испуњавати сљедеће опште услове: … да се против њега не води кривични поступак.'
* čl. 38 st. 2: the same conditions for the persons of čl. 9 st. 2 and 3 (heads of administrations, advisers), who are no civil servants. The point on employees (čl. 77) has no such condition.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on the other
readings are in `BihLaw/Findings/Bih3299.lean`; the condition, the witness and the controls on its wording are in `BihLaw/Findings/Bih3424.lean`.

**Does čl. 19 supply the first day?** As in BIH-3424 (`Bih3424.no_collision_if_zkp_sets_the_day`). **Other grounds** honour both laws; the witness has none.
-/

namespace BihLaw.Findings.Bih3452

open BihLaw Bih3299 Bih3424

def tk : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article := "čl. 38 st. 1 tač. g" }

/-- The witness in words: the indictment of a person who applies for a post as civil servant is confirmed for a light bodily injury, punishable by a fine or up to one year. There is no detention, no ban by
the court, no judgment, and every other condition is met. Tač. g shuts the person out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar tk Running) (notBefore .anyRight) := conflict_of rfl

end BihLaw.Findings.Bih3452
