import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0352, cross-check (MH-561)

Second formalization, written without reading `BihLaw.Findings.Bih0352` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 18/03):

* čl. 16 st. 1: "Osnovno obrazovanje obavezno je za svu djecu."
* čl. 16 st. 5: "Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj
  djeci."
* čl. 16 st. 6: "Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života." No
  condition of citizenship.
* čl. 4 st. 1: "Svako dijete ima jednako pravo pristupa i jednake mogućnosti učešća u odgovarajućem
  obrazovanju, bez diskriminacije na bilo kojoj osnovi."
* čl. 1 st. 16: the authorities competent for the education system "u Brčko Distriktu BiH" and the schools
  must apply the law's norms; čl. 59 st. 3: the laws of the Brčko District "uskladit će se s odredbama
  ovog zakona".

**Brčko law.** Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine
(Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)):

* čl. 61: "Strani državljanin i lice bez državljanstva plaćaju troškove obrazovanja, ukoliko međunarodnim
  ugovorima, sporazumima ili drugim aktima nije drugačije utvrđeno." The treaty clause is a condition of
  the Brčko norm (no treaty or other act provides otherwise).
* čl. 16: foreign nationals and stateless persons have the right to primary and secondary education in the
  District in accordance with this law and the treaties and agreements BiH or the Assembly concluded.
* čl. 8 st. 1, 3: "Osnovno obrazovanje je obavezno." "Osnovno obrazovanje je besplatno i obezbjeđuje se
  svoj djeci."

**The conduct.** Whether the pupil (the parents) is charged the costs of primary education.

**Reading.** Brčko čl. 61 names no level of education, so it covers primary education; within the Brčko
law it is the special rule for foreign and stateless pupils against the general čl. 8 st. 3 (one act, so
specialis, not posterior, orders them), and the District may charge them. A reading of čl. 61 as limited
to secondary education, in order to agree with čl. 8 st. 3, would remove the conflict. The blind version
did not take it, giving as reason that čl. 61 sits among provisions on enrolment from the entities and
abroad that cover both levels (čl. 60), and that its words are general.

**Corrected after the comparison.** That reason was wrong: čl. 60 concerns enrolment in secondary school
only (st. 1: pupils from the entities "upisuju se u srednju školu"; st. 2: pupils who finished primary
school abroad), and čl. 58 to 63 all sit in DIO ČETVRTI, GLAVA II "UPIS UČENIKA U SREDNJU ŠKOLU". With that
placement and čl. 8 st. 3 of the same act, the secondary-only reading is at least as strong as the general
one, and on it there is no collision (the first module's `no_collision_secondaryOnly`). This module proves
the conflict on the general reading only; the finding is not certified on it (`findings/findings.json`). The state rule's "svoj djeci" with čl. 16 st. 6 covers every person under
18, whatever the citizenship. Neither law yields to the other; the Brčko treaty clause does not refer to
the Okvirni zakon.
-/

namespace BihLaw.Findings.Bih0352CrossCheck

open BihLaw

/-- A pupil in a primary school of the Brčko District. -/
structure Situation where
  /-- a primary school of the District under the Brčko law, registered for primary education -/
  brckoPrimarySchool : Bool
  /-- the pupil is under eighteen (Okvirni zakon čl. 16 st. 6) -/
  child : Bool
  /-- the pupil is in compulsory (primary) education -/
  compulsoryEducation : Bool
  /-- the pupil is a foreign national or a stateless person -/
  foreignOrStateless : Bool
  /-- an international treaty, agreement or other act provides otherwise (Brčko čl. 61) -/
  treatyOtherwise : Bool
  deriving Repr, DecidableEq

/-- Whether the pupil is charged the costs of education. -/
structure Conduct where
  charged : Bool
  deriving Repr, DecidableEq

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def brcko (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article }

/-- Okvirni zakon čl. 16 st. 5: "Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava
se svoj djeci." Conditions: a school bound by the law (čl. 1 st. 16), a child (st. 6), compulsory education.
Compliance: no charge for the education. -/
def stateFree : Norm Situation Conduct :=
  { source := ozoso "čl. 16 st. 5",
    scope := fun s => s.brckoPrimarySchool = true ∧ s.child = true ∧ s.compulsoryEducation = true,
    deontic := .duty fun _ c => c.charged = false }

/-- Brčko čl. 61: "Strani državljanin i lice bez državljanstva plaćaju troškove obrazovanja, ukoliko
međunarodnim ugovorima, sporazumima ili drugim aktima nije drugačije utvrđeno." Conditions: education in
the District, a foreign or stateless pupil, no treaty or act providing otherwise. -/
def brckoFees : Norm Situation Conduct :=
  { source := brcko "čl. 61",
    scope := fun s => s.brckoPrimarySchool = true ∧ s.foreignOrStateless = true ∧
      s.treatyOtherwise = false,
    deontic := .permission fun _ c => c.charged = true }

/-- The witness: a nine-year-old foreign national living in Brčko, enrolled in a District primary school;
no treaty or agreement exempts the child's state's nationals from the costs. -/
def witness : Situation :=
  { brckoPrimarySchool := true, child := true, compulsoryEducation := true, foreignOrStateless := true,
    treatyOtherwise := false }

theorem state_applies : stateFree.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem brcko_applies : brckoFees.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- Charging a foreign child for compulsory primary education in Brčko: allowed by Brčko čl. 61, excluded
by Okvirni zakon čl. 16 st. 5. Genuine. -/
theorem conflict : GenuineConflict stateFree brckoFees :=
  ⟨witness, ⟨state_applies, brcko_applies, ⟨⟨true⟩, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0352CrossCheck
