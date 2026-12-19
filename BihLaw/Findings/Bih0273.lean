import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0273 (rejected): the bookkeeper's range of 0,33 to 1 posts (čl. 30 st. 2) and the 0,03 per class above the optimum (čl. 30 st. 4)

Unsko-sanski kanton, Pedagoški standardi i normativi za srednje obrazovanje (Službeni glasnik Unsko-sanskog
kantona 2/23, 23/23, 28/24; čl. 30 as replaced by 28/24), čl. 30 (Administrativno-finansijska služba):

* st. 1: the table "Sekretar-blagajnik 1", "Knjigovođa 0,33-1";
* st. 2: "Ovisno o veličini škole, odnosno o broju učenika, broj izvršilaca knjigovođa se utvrđuje u rasponu od 0,33
  do 1 izvršioca."
* st. 3: "Škola koja ima do 300 učenika priznaje joj se 0,33 izvršioca. Škola koja ima od 300 do 600 učenika,
  priznaje joj se 0,66 izvršioca. Škola koja ima više od 600 učenika, priznaje joj se 1 izvršilac."
* st. 4: "Na svako odjeljenje preko optimalnog broja priznaje se 0,03 izvršioca knjigovođe."

**The reading taken.** St. 2 fixes the range of the number that depends on the size of the school ("Ovisno o
veličini škole, odnosno o broju učenika"); st. 3 gives that number step by step, and its three values are exactly
the range's ends and middle. St. 4 adds posts on another ground, the classes above the optimum, on top of it. The
same article and the next use the same technique: the table of st. 1 gives the secretary 1 post, and čl. 31 st. 2
adds "Na svako odjeljenje preko optimalnog broja priznaje se 0,03 izvršioca sekretara-blagajnik" (and st. 3 a
further 0,10 for adult education) on top of that 1. The table's figures are base numbers, not ceilings, so the
range of st. 2 does not cap the addition of st. 4. Read so, a school of more than 600 pupils with classes above the
optimum is recognised 1 + 0,03 per such class, and that honours both paragraphs (`no_collision`, `not_genuine`).

**The literal reading** (the range caps the total) makes them collide for every school above 600 pupils with a
class above the optimum (`collide_if_cap`), and would leave st. 4 without effect for those schools. It is stated,
not taken. Posts are counted in hundredths of a post (0,33 = 33).
-/

namespace BihLaw.Findings.Bih0273

open BihLaw

/-- A secondary school: its pupils and its classes above the optimum ("odjeljenje preko optimalnog broja"). -/
structure School where
  pupils : Nat
  classesAboveOptimum : Nat

/-- The bookkeeper posts the school is recognised, in hundredths of a post, split by ground: the number that
depends on the size of the school (st. 2–3) and the addition for classes above the optimum (st. 4). -/
structure Posts where
  sizeBased : Nat
  classAddition : Nat

def Posts.total (p : Posts) : Nat := p.sizeBased + p.classAddition

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za srednje obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24", article }

/-- čl. 30 st. 2 on the reading taken: the number that depends on the size of the school lies between 0,33 and 1.
Conditions encoded: none (every school the standards govern). -/
def range : Norm School Posts :=
  { source := src "čl. 30 st. 2",
    scope := fun _ => True,
    deontic := .duty fun _ p => 33 ≤ p.sizeBased ∧ p.sizeBased ≤ 100 }

/-- čl. 30 st. 3 sentence 3 with st. 4: a school of more than 600 pupils is recognised 1 post, and 0,03 for every
class above the optimum. Conditions encoded: more than 600 pupils ("više od 600 učenika"). -/
def recognised : Norm School Posts :=
  { source := src "čl. 30 st. 3–4",
    scope := fun s => 600 < s.pupils,
    deontic := .duty fun s p => p.sizeBased = 100 ∧ p.classAddition = 3 * s.classesAboveOptimum }

/-- On the reading taken the two never collide: 1 post plus the addition honours both. -/
theorem no_collision (s : School) : ¬ Collide range recognised s := by
  intro ⟨_, _, h⟩
  exact h { sizeBased := 100, classAddition := 3 * s.classesAboveOptimum } ⟨⟨Nat.le_of_ble_eq_true rfl, Nat.le_refl _⟩, rfl, rfl⟩

/-- The rejection: no genuine conflict, on the reading taken. -/
theorem not_genuine : ¬ GenuineConflict range recognised :=
  fun ⟨s, h, _⟩ => no_collision s h

/-- The literal reading: the range of st. 2 caps the total. -/
def rangeAsCap : Norm School Posts :=
  { range with deontic := .duty fun _ p => 33 ≤ p.total ∧ p.total ≤ 100 }

/-- 650 pupils, two classes above the optimum: 1,06 posts under st. 3–4. -/
def school650 : School := { pupils := 650, classesAboveOptimum := 2 }

/-- Control: on the literal reading the paragraphs collide (1,06 against a cap of 1). -/
theorem collide_if_cap : Collide rangeAsCap recognised school650 := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (show 600 < 650 by decide), ?_⟩
  intro p ⟨⟨_, hle⟩, hs, ha⟩
  simp only [Posts.total, hs, ha, school650] at hle
  omega

end BihLaw.Findings.Bih0273
