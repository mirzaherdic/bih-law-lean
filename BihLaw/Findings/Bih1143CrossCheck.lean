import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1143, cross-check (MH-1232)

Second formalization, written without reading `BihLaw.Findings.Bih1143` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1232 and the texts in `corpus/`.

**The texts.**

* Canton čl. 30 st. 1: "Odgojitelji i stručni suradnici biraju se na temelju javnog natječaja." St. 4: "Ako se na raspisani
  natječaj ne javi osoba koja ispunjava uvjete utvrđene ovim Zakonom i drugim propisom, može se izabrati osoba koja ne
  ispunjava propisane uvjete, s tim što je dječji vrtić obvezan raspisivati novi natječaj najmanje jednom u šest (6) mjeseci sve
  do popune radnog mjesta".
* State čl. 54 st. 1: "odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu u oblasti
  predškolskog odgoja"; st. 2 and 3 as exceptions; čl. 30: persons with a lower qualification may take part "u svojstvu asistenta
  i volontera".

**Readings.**

* 'Izabrati' is choosing for the post: the person chosen works as educator, not as assistant (čl. 30 of the state law).
* The 'propisani uvjeti' include the qualification (čl. 28 st. 1 and 2, and 'drugim propisom'), so st. 4 allows an educator with a
  'srednja' qualification. The state law has no case for a post nobody qualified applies for.
* St. 4 is no law of state čl. 54 st. 3: that one is for a transitional period of employees who lack the qualification; st. 4 is
  permanent, older, and brings in new people. The exception is kept.
* Čl. 29 (no conviction that makes the person unworthy) is a bar of its own and is a condition of the choice. Čl. 31 st. 2 leaves
  the manner of choice in private kindergartens to their acts: an exception. The duty to repeat the competition is a condition too.
-/

namespace BihLaw.Findings.Bih1143CrossCheck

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

inductive RadnoMjesto where
  | odgojitelj | strucniSuradnik | asistent
  deriving Repr, DecidableEq

structure Situation where
  mjesto : RadnoMjesto
  /-- the holder of the post works with children in the educational process -/
  radSDjecom : Bool
  javniNatjecaj : Bool
  /-- somebody who meets the prescribed conditions applied -/
  javioSeKvalificiran : Bool
  /-- months since the last competition for the post -/
  mjeseciOdNatjecaja : Nat
  /-- the person chosen has a conviction that makes them unworthy (canton čl. 29) -/
  nedostojan : Bool
  privatni : Bool
  /-- years of service of the person chosen -/
  staz : Nat
  /-- the person is an employee covered by a transitional law (state čl. 54 st. 3) -/
  prijelazniZakon : Bool
  dan : Nat

/-- The qualification of the person who is chosen and works on the post. -/
structure Izbor where
  stepen : Stepen
  predskolskiOdgoj : Bool
  deriving Repr, DecidableEq

/-- Canton čl. 30 st. 4: after a public competition to which nobody qualified applied, and while competitions are repeated at least
every six months, a person of any qualification may be chosen. -/
def dopusta : Norm Situation Izbor where
  source := kanton "čl. 30 st. 4"
  enacted := 20000815
  scope s := (s.mjesto = .odgojitelj ∨ s.mjesto = .strucniSuradnik) ∧ s.javniNatjecaj = true ∧ s.javioSeKvalificiran = false ∧
    s.mjeseciOdNatjecaja ≤ 6 ∧ s.nedostojan = false ∧ 20000815 ≤ s.dan
  exceptions := [ { source := kanton "čl. 31 st. 2", holds := fun s => s.privatni = true } ]
  deontic := .permission fun _ _ => True

/-- State čl. 54 st. 1, with st. 2 and 3 as exceptions. -/
def trazi : Norm Situation Izbor where
  source := okvirni "čl. 54 st. 1"
  enacted := 20071121
  scope s := s.mjesto = .odgojitelj ∧ s.radSDjecom = true ∧ 20071121 ≤ s.dan
  exceptions :=
    [ { source := okvirni "čl. 54 st. 2", holds := fun s => 20 < s.staz },
      { source := okvirni "čl. 54 st. 3", holds := fun s => s.prijelazniZakon = true } ]
  deontic := .duty fun _ c => c.stepen = .visoka ∧ c.predskolskiOdgoj = true

/-- A public kindergarten in 2026: the competition for an educator, held two months ago, brought no qualified applicant; the person
considered has never worked in education. -/
def slucaj : Situation := ⟨.odgojitelj, true, true, false, 2, false, false, 0, false, 20261224⟩

/-- In `slucaj` the canton allows the choice of a person with a 'srednja' qualification of another field; the state law forbids that
person to work as educator. The laws belong to different legal orders and neither yields. -/
theorem conflict : GenuineConflict dopusta trazi := by
  refine ⟨slucaj, ⟨⟨by simp [dopusta, slucaj], by simp [dopusta, slucaj]⟩, ⟨by simp [trazi, slucaj], by simp [trazi, slucaj]⟩,
    ⟨.srednja, false⟩, trivial, ?_⟩, unsettled_of_order_ne ?_ id id⟩
  · intro h; cases h.1
  · simp [dopusta, trazi, kanton, okvirni]

/-- Control: a person taken as assistant is outside the state rule. -/
theorem asistent_bez_sukoba {s : Situation} (h : s.mjesto = .asistent) : ¬ GenuineConflictAt dopusta trazi s := by
  intro hg
  have h1 := hg.1.2.1.1.1
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih1143CrossCheck
