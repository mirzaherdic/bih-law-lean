import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1148, cross-check (MH-1232)

Second formalization, written without reading `BihLaw.Findings.Bih1148` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1232 and the texts in `corpus/`.

**The texts.**

* Canton čl. 68 st. 1: "Dječji vrtić može dio cijene koštanja svojih usluga participirati od roditelja djece, odnosno korisnika tih
  usluga sukladno mjerilima koja utvrđuje i donosi općinsko tijelo uprave nadležno za predškolski odgoj." Čl. 69 st. 1: the means
  for the specialised programmes of čl. 17 (one is 'program predškole', tač. 2 e) are agreed between the founder and the Ministry.
* State čl. 16 st. 1: "U godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu djecu predškolskog
  uzrasta." Čl. 40 st. 1: the founder provides the means. Čl. 41: "Programi predškolskog odgoja i obrazovanja, izuzev obaveznog
  predškolskog odgoja, finansijski se mogu podržavati i na sljedeći način: a) od roditelja djece …". Čl. 42: "Sredstva za
  realizaciju kraćih i specijaliziranih programa rada i troškove ishrane djece osiguravaju korisnici usluga."

**Readings.**

* Čl. 41 takes compulsory preschool education out of what parents may be asked to support; with čl. 40 its cost is the founder's.
  Read otherwise 'izuzev' would say nothing.
* Čl. 42 makes the users pay for shorter and specialised programmes and for food. It is kept as an exception to čl. 41, without
  deciding whether it reaches such a programme in the compulsory year; the witness is the price of the educational work of an ordinary
  whole programme.
* Canton čl. 69 st. 1 is a special rule on the means for specialised programmes, so čl. 68 is taken not to reach them (an exception).
  A child in the year before school who attends the regular programme (čl. 17 st. 1 tač. 1) stays under čl. 68.
* State čl. 16 st. 2 leaves the conditions and ways of financing to the canton's law, but within the framework law (čl. 3, 51): it is
  no clause by which čl. 41 yields. The canton has set no part of the year apart as the compulsory one, so čl. 16 st. 1 covers the
  educational work of that year.
-/

namespace BihLaw.Findings.Bih1148CrossCheck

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

/-- What the parents are charged for. -/
inductive Usluga where
  /-- educational work of the regular, whole programme -/
  | redovitiProgram
  /-- shorter programmes (state čl. 42) -/
  | kraciProgram
  /-- specialised programmes (canton čl. 17 st. 1 tač. 2, state čl. 42) -/
  | specijaliziraniProgram
  | ishrana
  deriving Repr, DecidableEq

structure Situation where
  usluga : Usluga
  /-- the child is in the year before starting primary school (state čl. 16 st. 1) -/
  godinaPredSkolu : Bool
  /-- the municipal body has adopted the criteria (canton čl. 68 st. 1) -/
  mjerilaDonesena : Bool
  /-- the monthly cost of the service, and the part the criteria let the kindergarten ask, in fening -/
  cijenaKostanja : Nat
  dioPoMjerilima : Nat
  dan : Nat

/-- Canton čl. 68 st. 1: the kindergarten may charge the parents a part of the cost, up to what the criteria set. The conduct is
the monthly amount charged to the parents, in fening. -/
def dopusta : Norm Situation Nat where
  source := kanton "čl. 68 st. 1"
  enacted := 20000815
  scope s := s.mjerilaDonesena = true ∧ 20000815 ≤ s.dan
  exceptions := [ { source := kanton "čl. 69 st. 1", holds := fun s => s.usluga = .specijaliziraniProgram } ]
  deontic := .permission fun s iznos => iznos ≤ s.dioPoMjerilima ∧ iznos < s.cijenaKostanja

/-- State čl. 41 with čl. 16 st. 1: compulsory preschool education, that of the year before school, is not paid by the parents. The
services of čl. 42 are the exception. -/
def zabranjuje : Norm Situation Nat where
  source := okvirni "čl. 41"
  enacted := 20071121
  scope s := s.godinaPredSkolu = true ∧ 20071121 ≤ s.dan
  exceptions :=
    [ { source := okvirni "čl. 42"
        holds := fun s => s.usluga = .kraciProgram ∨ s.usluga = .specijaliziraniProgram ∨ s.usluga = .ishrana } ]
  deontic := .duty fun _ iznos => iznos = 0

/-- A child in the year before school in the regular programme in 2026; the work costs 400 KM a month and the criteria put 100 KM on
the parents (invented figures). -/
def slucaj : Situation := ⟨.redovitiProgram, true, true, 40000, 10000, 20261224⟩

/-- In `slucaj` the canton allows a charge of 100 KM and the state law none. Different legal orders, no yielding clause. -/
theorem conflict : GenuineConflict dopusta zabranjuje := by
  refine ⟨slucaj, ⟨⟨by simp [dopusta, slucaj], by simp [dopusta, slucaj]⟩,
    ⟨by simp [zabranjuje, slucaj], by simp [zabranjuje, slucaj]⟩, 10000, by simp [slucaj], ?_⟩, unsettled_of_order_ne ?_ id id⟩
  · intro h; cases h
  · simp [dopusta, zabranjuje, kanton, okvirni]

/-- Control: before the last year, nothing collides. -/
theorem ranije_bez_sukoba {s : Situation} (h : s.godinaPredSkolu = false) : ¬ GenuineConflictAt dopusta zabranjuje s := by
  intro hg
  have h1 := hg.1.2.1.1.1
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih1148CrossCheck
