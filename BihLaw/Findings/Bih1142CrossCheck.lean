import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1142, cross-check (MH-1232)

Second formalization, written without reading `BihLaw.Findings.Bih1142` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1232 and the texts in `corpus/`.

**The texts.**

* Canton čl. 28 st. 1: work of care, education and schooling "mogu raditi djelatnici koji pored općih uvjeta utvrđenih zakonom
  imaju odgovarajuću stručnu spremu i položen stručni ispit"; st. 2: they are "1. odgojitelji s višom stručnom spremom za rad s
  djecom od navršene,u pravilu, jedne (1) godine života do polaska u školu, 2. odgojitelji s visokom stručnom spremom za rad s
  djecom koja imaju teškoće u psiho-fizičkom razvoju, … 4. učitelji i odgojitelji za posebne programe, s visokom ili višom".
* State čl. 54 st. 1: "Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati
  visoku stručnu spremu u oblasti predškolskog odgoja." St. 2: those with more than 20 years of service and a 'viša' or
  'srednja' qualification may stay until retirement. St. 3: the transitional period for employees without the right
  qualification is regulated by a law of the competent authorities.

**Readings.**

* St. 1 stands among the transitional provisions but is a general rule for every educator from the day of entry into force;
  only st. 2 and 3 are transitional. Čl. 29 st. 2 says the same in the body of the law ("s visokom stručnom spremom").
* Čl. 28 st. 2 tač. 1 is no law of st. 3: it is permanent, was made seven years earlier, and is the qualification itself. The
  canton's transitional rules (čl. 81–83) cover people employed on 15. 8. 2000 and gave them five years. They are kept as an
  exception all the same.
* Assistants and volunteers (state čl. 30) may have a lower qualification, but they are not educators.
* If tač. 1 set 'viša' as a minimum it would still allow it, which is all the proof uses.
-/

namespace BihLaw.Findings.Bih1142CrossCheck

open BihLaw

/-- The cantonal law, in force since 15. 8. 2000 (čl. 92; published 7. 8. 2000). -/
def kanton (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o predškolskom odgoju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article := article }

/-- The state framework law, in force since 21. 11. 2007 (čl. 55; published 20. 11. 2007). -/
def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article := article }

/-- Level of professional qualification (stručna sprema). -/
inductive Stepen where
  | srednja | visa | visoka
  deriving Repr, DecidableEq

/-- The part in which a person takes part in the work with children. -/
inductive Svojstvo where
  | odgojitelj
  /-- medical nurses, expert associates, assistants and volunteers (state čl. 29 st. 3, čl. 30) -/
  | drugo
  deriving Repr, DecidableEq

structure Situation where
  svojstvo : Svojstvo
  /-- the work is direct educational work with children -/
  radSDjecom : Bool
  /-- age of the children in completed years -/
  dob : Nat
  polazeSkolu : Bool
  /-- children with difficulties in psycho-physical development (canton čl. 28 st. 2 tač. 2) -/
  teskoce : Bool
  /-- a special programme (canton čl. 28 st. 2 tač. 4) -/
  posebniProgram : Bool
  opciUvjeti : Bool
  strucniIspit : Bool
  /-- completed years of service of the educator -/
  staz : Nat
  /-- the person is an employee covered by a transitional law of the competent authorities (state čl. 54 st. 3) -/
  prijelazniZakon : Bool
  /-- the day, as YYYYMMDD -/
  dan : Nat

/-- The qualification with which the person does the work. -/
structure Sprema where
  stepen : Stepen
  predskolskiOdgoj : Bool
  deriving Repr, DecidableEq

/-- Canton čl. 28 st. 1 and st. 2 tač. 1: with the general conditions and the professional examination, an educator with a 'viša'
qualification may work with children from, as a rule, one year of age until school, outside the cases of tač. 2 and 4. -/
def dopusta : Norm Situation Sprema where
  source := kanton "čl. 28 st. 2 tač. 1"
  enacted := 20000815
  scope s := s.svojstvo = .odgojitelj ∧ s.radSDjecom = true ∧ 1 ≤ s.dob ∧ s.polazeSkolu = false ∧ s.teskoce = false ∧
    s.posebniProgram = false ∧ s.opciUvjeti = true ∧ s.strucniIspit = true ∧ 20000815 ≤ s.dan
  deontic := .permission fun _ c => c.stepen = .visa ∧ c.predskolskiOdgoj = true

/-- State čl. 54 st. 1, with st. 2 (more than 20 years of service) and st. 3 (transitional law) as exceptions. -/
def trazi : Norm Situation Sprema where
  source := okvirni "čl. 54 st. 1"
  enacted := 20071121
  scope s := s.svojstvo = .odgojitelj ∧ s.radSDjecom = true ∧ 20071121 ≤ s.dan
  exceptions :=
    [ { source := okvirni "čl. 54 st. 2", holds := fun s => 20 < s.staz },
      { source := okvirni "čl. 54 st. 3", holds := fun s => s.prijelazniZakon = true } ]
  deontic := .duty fun _ c => c.stepen = .visoka ∧ c.predskolskiOdgoj = true

/-- A newly employed educator of a regular group of four-year-olds in 2026, with the professional examination and three years of
service, whose qualification in preschool education is 'viša'. -/
def slucaj : Situation :=
  ⟨.odgojitelj, true, 4, false, false, false, true, true, 3, false, 20261224⟩

/-- The canton allows the educator of `slucaj` to work; the state law asks for a 'visoka' qualification. No exception covers the
educator, and the two laws belong to different legal orders with no clause that yields. -/
theorem conflict : GenuineConflict dopusta trazi := by
  refine ⟨slucaj, ⟨⟨by simp [dopusta, slucaj], by simp [dopusta]⟩, ⟨by simp [trazi, slucaj], by simp [trazi, slucaj]⟩,
    ⟨.visa, true⟩, ⟨rfl, rfl⟩, ?_⟩, unsettled_of_order_ne ?_ id id⟩
  · intro h; cases h.1
  · simp [dopusta, trazi, kanton, okvirni]

/-- Control: nothing collides for an educator with more than 20 years of service. -/
theorem staz_bez_sukoba {s : Situation} (h : 20 < s.staz) : ¬ GenuineConflictAt dopusta trazi s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih1142CrossCheck
