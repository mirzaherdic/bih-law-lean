import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0272, cross-check (MH-621)

Second formalization, written without reading `BihLaw.Findings.Bih0272` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-srednje-obrazovanje/` (Službeni glasnik
Unsko-sanskog kantona 2/23 with 23/23 and 28/24 applied by hand, MH-452; 28/24 čl. 4 replaced čl. 30 as a
whole; in force on publication, čl. 36 st. 2).

**The act.** Pedagoški standardi i normativi za srednje obrazovanje (USK 2/23, 23/23, 28/24), a bylaw of the
cantonal Government:

* čl. 1 st. 1: the standards apply "u srednjim školama Unsko-sanskog kantona"; čl. 2 st. 6 tač. h: they lay
  down the number and structure of the administrative and financial staff.
* čl. 30 st. 1 (as replaced by 28/24): for the administrative and financial work "u ustanovi
  srednjoškolskog odgoja i obrazovanja, školskim centrima i đačkom domu" the staff is "Sekretar-blagajnik 1
  Knjigovođa 0,33-1".
* čl. 30 st. 2: "Ovisno o veličini škole, odnosno o broju učenika, broj izvršilaca knjigovođa se utvrđuje u
  rasponu od 0,33 do 1 izvršioca."
* čl. 30 st. 3: "Škola koja ima do 300 učenika priznaje joj se 0,33 izvršioca. Škola koja ima od 300 do 600
  učenika, priznaje joj se 0,66 izvršioca. Škola koja ima više od 600 učenika, priznaje joj se 1 izvršilac."
* čl. 30 st. 4 ("Na svako odjeljenje preko optimalnog broja priznaje se 0,03 izvršioca knjigovođe") and
  čl. 32 st. 2 (0,10 for every adult-education group) add to the bookkeeper's share on top of st. 3 and
  change none of its classes.

**The collision.** A secondary school of the canton with exactly 300 pupils. The first sentence of čl. 30
st. 3 ("do 300 učenika") recognises 0,33 of a bookkeeper's post, the second ("od 300 do 600 učenika")
0,66. Both take 300; the base share cannot be both (`conflict`). At 600 there is no overlap: the third
sentence is "više od 600", exclusive (`no_collide_b_c`).

**Priority.** One act and paragraph, amendments consolidated (*posterior* does not apply); the classes
cross (200 pupils only under the first sentence, 500 only under the second: no *specialis*); no clause
orders them. Genuine (`genuine_of_one_act`).

**Readings.**

* "do 300" is read inclusive, as Bosnian legal usage reads "do x" and as the paragraph itself does for
  "do 600" (the next class is "više od 600"); "od 300" is inclusive.
* "priznaje joj se 0,33 izvršioca" fixes the base share of the post (one value), within st. 2's range; the
  additions of st. 4 and čl. 32 st. 2 come on top and are not modelled: they add to both readings alike.
* "Škola" in st. 3 is read as the secondary school of st. 1; whether st. 3 also reaches a pupils' home
  (đački dom, which čl. 35 st. 2 says "nije jednak školi") does not matter: the witness is a school.
* Shares of a post are counted in hundredths (0,33 is 33; unit `count`, of hundredths of a post).
-/

namespace BihLaw.Findings.Bih0272CrossCheck

open BihLaw BihLaw.Patterns

/-- A secondary school of the canton. -/
structure Situation where
  /-- a secondary school (ustanova srednjoškolskog odgoja i obrazovanja) of the Unsko-sanski canton (čl. 1 st. 1, čl. 30 st. 1) -/
  secondarySchoolUSK : Bool
  /-- the number of pupils the school has (čl. 30 st. 2, 3) -/
  pupils : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za srednje obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24", article }

def pupilsOf (s : Situation) : Qty .count := ⟨s.pupils⟩

/-- čl. 30 st. 3, first sentence: "Škola koja ima do 300 učenika priznaje joj se 0,33 izvršioca."
Condition: a secondary school of the canton with up to 300 pupils (inclusive). Outcome: 0,33 of a post
(33 hundredths). -/
def classA : ClassRule Situation .count .count :=
  { source := src "čl. 30 st. 3",
    conditions := fun s => s.secondarySchoolUSK = true,
    measure := pupilsOf,
    band := { upper := .atMost ⟨300⟩ },
    outcome := ⟨33⟩ }

/-- čl. 30 st. 3, second sentence: "Škola koja ima od 300 do 600 učenika, priznaje joj se 0,66 izvršioca."
Condition: 300 to 600 pupils (both inclusive). Outcome: 0,66 of a post. -/
def classB : ClassRule Situation .count .count :=
  { source := src "čl. 30 st. 3",
    conditions := fun s => s.secondarySchoolUSK = true,
    measure := pupilsOf,
    band := { lower := .atLeast ⟨300⟩, upper := .atMost ⟨600⟩ },
    outcome := ⟨66⟩ }

/-- čl. 30 st. 3, third sentence: "Škola koja ima više od 600 učenika, priznaje joj se 1 izvršilac."
Condition: more than 600 pupils (exclusive). Outcome: one post. -/
def classC : ClassRule Situation .count .count :=
  { source := src "čl. 30 st. 3",
    conditions := fun s => s.secondarySchoolUSK = true,
    measure := pupilsOf,
    band := { lower := .above ⟨600⟩ },
    outcome := ⟨100⟩ }

/-- The witness: a secondary school of the canton with exactly 300 pupils. -/
def witness : Situation := { secondarySchoolUSK := true, pupils := 300 }

theorem collide : Collide classA.toNorm classB.toNorm witness :=
  ClassRule.collide
    (ClassRule.applies_of rfl ⟨trivial, Nat.le_refl _⟩ (fun e he => by cases he))
    (ClassRule.applies_of rfl ⟨Nat.le_refl _, by decide⟩ (fun e he => by cases he))
    (by decide)

/-- A secondary school of the canton with exactly 300 pupils: "do 300 učenika" gives 0,33 of a bookkeeper's
post, "od 300 do 600 učenika" 0,66. Same act, classes that cross, no clause ordering them: genuine. -/
theorem conflict : GenuineConflict classA.toNorm classB.toNorm :=
  genuine_of_one_act collide rfl
    (t₁ := { secondarySchoolUSK := true, pupils := 200 }) (t₂ := { secondarySchoolUSK := true, pupils := 500 })
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the second and third sentences never collide ("do 600" and "više od 600" are disjoint). -/
theorem no_collide_b_c (s : Situation) : ¬ Collide classB.toNorm classC.toNorm s := by
  intro h
  have hb : s.pupils ≤ 600 := h.1.1.2.2
  have hc : 600 < s.pupils := h.2.1.1.2.1
  omega

end BihLaw.Findings.Bih0272CrossCheck
