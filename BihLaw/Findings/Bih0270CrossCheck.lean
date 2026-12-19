import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0270, cross-check (MH-621)

Second formalization, written without reading `BihLaw.Findings.Bih0270` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-osnovno-obrazovanje/` (Službeni glasnik
Unsko-sanskog kantona 20/24, the original text; in force on adoption, 19. 6. 2024, čl. 83).

**The act.** Pedagoški standardi i normativi za osnovno obrazovanje (USK 20/24), a bylaw of the cantonal
Government:

* čl. 1: they lay down "pedagoški i materijalni uvjeti za rad osnovnih škola na području Unsko-sanskog
  kantona"; čl. 2 st. 4 tač. f: they lay down the number and structure of the managing staff.
* čl. 39: one director per primary school ("Osnovna škola/ustanova Direktor 1").
* čl. 40 st. 5: "Direktoru se priznaje dodatak na platu kako slijedi: a) škola koja ima do 400 učenika,
  priznaje se dodatak na platu direktoru škole od 10%, b) škola koja ima od 400 do 600 učenika, priznaje se
  dodatak na platu direktoru škole od 15%, c) škola koja ima preko 600 učenika, priznaje se dodatak na
  platu direktoru škole od 20%."
* No provision of the act carves a case out of čl. 40 st. 5 or orders its points (read: čl. 39 to 42 and
  the general articles čl. 1 to 3; the act has no definition of "do" or "od").

**The collision.** The director of a primary school in the canton with exactly 400 pupils. Point a)
("do 400 učenika") recognises a supplement of 10 %, point b) ("od 400 do 600 učenika") 15 %. Both classes
take 400, and one supplement cannot be both 10 % and 15 % (`conflict`). At 600 there is no overlap: point
c) is "preko 600", exclusive (`no_collide_b_c`).

**Priority.** One act and paragraph, so *posterior* does not apply; the classes cross (300 pupils only
under a, 500 only under b), so *specialis* does not; no clause orders the points. Genuine
(`genuine_of_one_act`).

**Readings.**

* "do 400" is read inclusive (400 is "up to 400"), as Bosnian legal usage reads "do x" and as this
  paragraph itself does: c) begins "preko 600", so b)'s "do 600" includes 600; read the same way, a)'s
  "do 400" includes 400. "od 400" is inclusive ("from 400").
* "priznaje se dodatak … od 10%" fixes the supplement (one exact value), not a minimum: the three points are
  alternative classes of one supplement, each with its own rate. The rates are in basis points (10 % is
  1 000).
* The measure is the number of pupils the school has ("škola koja ima … učenika"); the act fixes no date for
  counting it, and the witness needs none.
-/

namespace BihLaw.Findings.Bih0270CrossCheck

open BihLaw BihLaw.Patterns

/-- A primary school of the canton, through its director. -/
structure Situation where
  /-- a primary school on the territory of the Unsko-sanski canton (čl. 1) -/
  primarySchoolUSK : Bool
  /-- the number of pupils the school has (čl. 40 st. 5) -/
  pupils : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

def pupilsOf (s : Situation) : Qty .count := ⟨s.pupils⟩

/-- čl. 40 st. 5 tač. a: "škola koja ima do 400 učenika, priznaje se dodatak na platu direktoru škole od
10%". Condition: a primary school in the canton with up to 400 pupils (inclusive). Outcome: 10 %. -/
def classA : ClassRule Situation .count .basisPoint :=
  { source := src "čl. 40 st. 5 tač. a",
    conditions := fun s => s.primarySchoolUSK = true,
    measure := pupilsOf,
    band := { upper := .atMost ⟨400⟩ },
    outcome := pct 10 }

/-- čl. 40 st. 5 tač. b: "škola koja ima od 400 do 600 učenika, priznaje se dodatak na platu direktoru škole
od 15%". Condition: a primary school in the canton with 400 to 600 pupils (both inclusive). Outcome: 15 %. -/
def classB : ClassRule Situation .count .basisPoint :=
  { source := src "čl. 40 st. 5 tač. b",
    conditions := fun s => s.primarySchoolUSK = true,
    measure := pupilsOf,
    band := { lower := .atLeast ⟨400⟩, upper := .atMost ⟨600⟩ },
    outcome := pct 15 }

/-- čl. 40 st. 5 tač. c: "škola koja ima preko 600 učenika, priznaje se dodatak na platu direktoru škole od
20%". Condition: more than 600 pupils (exclusive). Outcome: 20 %. -/
def classC : ClassRule Situation .count .basisPoint :=
  { source := src "čl. 40 st. 5 tač. c",
    conditions := fun s => s.primarySchoolUSK = true,
    measure := pupilsOf,
    band := { lower := .above ⟨600⟩ },
    outcome := pct 20 }

/-- The witness: a primary school of the canton with exactly 400 pupils. -/
def witness : Situation := { primarySchoolUSK := true, pupils := 400 }

theorem collide : Collide classA.toNorm classB.toNorm witness :=
  ClassRule.collide
    (ClassRule.applies_of rfl ⟨trivial, Nat.le_refl _⟩ (fun e he => by cases he))
    (ClassRule.applies_of rfl ⟨Nat.le_refl _, by decide⟩ (fun e he => by cases he))
    (by decide)

/-- The director of a primary school of the canton with exactly 400 pupils: point a) ("do 400") gives a
supplement of 10 %, point b) ("od 400 do 600") 15 %. Same act, classes that cross, no clause ordering
them: genuine. -/
theorem conflict : GenuineConflict classA.toNorm classB.toNorm :=
  genuine_of_one_act collide rfl
    (t₁ := { primarySchoolUSK := true, pupils := 300 }) (t₂ := { primarySchoolUSK := true, pupils := 500 })
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: points b) and c) never collide ("do 600" and "preko 600" are disjoint). -/
theorem no_collide_b_c (s : Situation) : ¬ Collide classB.toNorm classC.toNorm s := by
  intro h
  have hb : s.pupils ≤ 600 := h.1.1.2.2
  have hc : 600 < s.pupils := h.2.1.1.2.1
  omega

/-- Control: below 400 only point a) applies. -/
theorem no_collide_a_b_below (s : Situation) (h4 : s.pupils < 400) :
    ¬ Collide classA.toNorm classB.toNorm s := by
  intro h
  have hb : 400 ≤ s.pupils := h.2.1.1.2.1
  omega

end BihLaw.Findings.Bih0270CrossCheck
