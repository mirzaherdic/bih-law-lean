import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1812 (rejected): deputy president of the Government of Hercegovačko-neretvanski kanton (Ustav HNK čl. 48 st. 1) vs a Government of the prime minister and the ministers only (Ustav Federacije BiH čl. V.8 st. 3; Zakon o Vladi HNK čl. 6 st. 1)

Settled in MH-1334: the texts do not collide, because one of the ministers can be the deputy president.

* Ustav HNK čl. 48 st. 1: 'Vlada Kantona sastoji se od predsjednika, zamjenika predsjednika i ministara.' St. 2: 'Predsjednik i zamjenik
  predsjednika … ne mogu biti iz istog konstitutivnog naroda.'
* Ustav FBiH čl. V.8 st. 3: 'Ministri zajedno sa premijerom čine vladu kantona.'
* Zakon o Vladi HNK čl. 6 st. 1: 'Vladu čine predsjednik i jedanaest ministara koji rukovode ministarstvima.'

Text of the cantonal Constitution: the Assembly's retyped copy with the amendments applied in the corpus (no official consolidated text).

Why a minister may hold both.
* No provision of the three acts forbids it: čl. 27 st. 2 of the canton's Constitution sets members of the Government against deputies of
  the Assembly only.
* The federal Constitution knows this very shape in its own Government: 'premijera/predsjednika Vlade koji ima dva zamjenika, iz različitih
  konstitutivnih naroda, koji se biraju iz reda ministara' (čl. IV.B.4 as printed in the corpus); the deputies are competent for 'vršenje
  dužnosti ministra' (čl. IV.B.7 d) (I)).
* The Constitutional Court of FBiH, U-48/17 of 16 May 2018 (56/18), was asked to measure čl. 48 also by the federal rule on cantonal
  governments and found st. 1 and 2 in conformity with the federal Constitution (operative part, point 3; its reasons do not say why).
* 'Ministri nemaju zamjenike' (čl. V.8 st. 2) is about deputies of ministers, not of the president (BIH-1811).
Only if the deputy president had to be a person outside the ministers would the texts collide (`collide_if_separate`); čl. 48 st. 1 does not say so.
-/

namespace BihLaw.Findings.Bih1812

/-- Where the deputy president comes from. -/
inductive DeputyPresident where
  | none
  /-- One of the ministers holds the office too. -/
  | minister
  /-- A further member who heads no ministry. -/
  | separate
  deriving Repr, DecidableEq

/-- The composition of a Government, besides its president. -/
structure Composition where
  /-- Ministers who head a ministry. -/
  ministers : Nat
  deputy : DeputyPresident
  /-- The president and the deputy belong to one constituent people. -/
  samePeople : Bool
  deriving Repr, DecidableEq

/-- The forming of a Government; no fact of the case matters to these rules. -/
structure Forming where
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04", article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- A provision of the canton's law on its Government. -/
def lawOnGovernment (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o Vladi Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 3/07, 5/09", article }

/-- Ustav HNK čl. 48 st. 1, 2 (quoted above). No condition. Compliant: there are ministers and a deputy president, who is not of the
president's constituent people. -/
def withDeputy : Norm Forming Composition :=
  { source := cantonal "čl. 48 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => 0 < c.ministers ∧ c.deputy ≠ .none ∧ c.samePeople = false }

/-- Ustav FBiH čl. V.8 st. 3 (quoted above). No condition. Compliant: nobody but the prime minister and the ministers is a member. -/
def premierAndMinisters : Norm Forming Composition :=
  { source := federal "čl. V.8 st. 3"
    scope := fun _ => True
    deontic := .duty fun _ c => 0 < c.ministers ∧ c.deputy ≠ .separate }

/-- Zakon o Vladi HNK čl. 6 st. 1 (quoted above). Compliant: the president and eleven ministers who head ministries, nobody else. -/
def elevenMinisters : Norm Forming Composition :=
  { source := lawOnGovernment "čl. 6 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => c.ministers = 11 ∧ c.deputy ≠ .separate }

/-- A president and eleven ministers, one of whom, of another constituent people, is deputy president. -/
def ministerAsDeputy : Composition := { ministers := 11, deputy := .minister, samePeople := false }

/-- That one Government meets all three texts. -/
theorem all_met (f : Forming) :
    (0 < ministerAsDeputy.ministers ∧ ministerAsDeputy.deputy ≠ .none ∧ ministerAsDeputy.samePeople = false) ∧
    (0 < ministerAsDeputy.ministers ∧ ministerAsDeputy.deputy ≠ .separate) ∧
    (ministerAsDeputy.ministers = 11 ∧ ministerAsDeputy.deputy ≠ .separate) := by
  cases f
  decide

/-- The canton's Constitution and the federal one never collide on this. -/
theorem no_conflict : ¬ GenuineConflict withDeputy premierAndMinisters :=
  fun ⟨f, ⟨_, _, hc⟩, _⟩ => hc ministerAsDeputy ⟨(all_met f).1, (all_met f).2.1⟩

/-- Nor do the canton's Constitution and its law on the Government. -/
theorem no_conflict_law : ¬ GenuineConflict withDeputy elevenMinisters :=
  fun ⟨f, ⟨_, _, hc⟩, _⟩ => hc ministerAsDeputy ⟨(all_met f).1, (all_met f).2.2⟩

/-- The rejected reading: the deputy president is a member beside the ministers. -/
def separateDeputy : Norm Forming Composition :=
  { withDeputy with deontic := .duty fun _ c => 0 < c.ministers ∧ c.deputy = .separate ∧ c.samePeople = false }

/-- Control: only on that reading do the texts collide. -/
theorem collide_if_separate (f : Forming) : Collide separateDeputy premierAndMinisters f :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, fun _ ⟨ha, hb⟩ => hb.2 ha.2.1⟩

end BihLaw.Findings.Bih1812
