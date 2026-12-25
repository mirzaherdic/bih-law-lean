import BihLaw.Defeasible

/-!
# BIH-2157: how long work for a humanitarian or community purpose lasts beside intensified supervision (FBiH law on children and juveniles in criminal proceedings čl. 35 st. 5 against čl. 40 st. 2)

Formalized in MH-1606. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (7/14, 74/20):
* čl. 35 st. 2 d): the obligation 'da se uključi u rad humanitarnih organizacija ili poslove socijalnog, lokalnog ili ekološkog sadržaja'.
* čl. 35 st. 5: 'U okviru obaveze iz stava (2) tačka d) ovog člana maloljetnik može raditi najviše 120 sati u periodu šest mjeseci koliko može trajati
  ova posebna obaveza, …'
* čl. 40 st. 1: with a measure of intensified supervision (čl. 37, 38, 39) the court may set 'jednu ili više posebnih obaveza iz člana 35.'
* čl. 40 st. 2: 'Posebne obaveze iz člana 35. stav (2) tač. od c) do j) ovog zakona traju koliko i izrečena mjera pojačanog nadzora, s tim da sud može u
  tom vremenu izmijeniti ili obustaviti obaveze koje je izrekao.'
* čl. 37 st. 4, 38 st. 2, 39 st. 4: the supervision lasts 'najkraće šest mjeseci a najduže dvije godine'.

**The court's power to stop** (čl. 40 st. 2, second half) is an `Exception`: where the court has changed or stopped the obligation, the first half no
longer keeps it running and nothing collides (`no_collision_once_stopped`). It is a power ('može'), so the case where the court has not used it remains.

**Reading.** 'Koliko može trajati ova posebna obaveza' is a rule on the obligation wherever it is imposed. If čl. 40 st. 2 took the six months over with
the obligation ('iz člana 35.'), there would be one rule and no conflict; but čl. 40 st. 2 names item d) among those that last as long as the supervision.
-/

namespace BihLaw.Findings.Bih2157

open BihLaw

/-- The items of čl. 35 st. 2. -/
inductive Item where
  | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq

/-- A special obligation of čl. 35 st. 2 at a moment after it was imposed. -/
structure Obligation where
  item : Item
  /-- the month since it was imposed that is running: 7 once six months have passed -/
  month : Nat
  /-- the length in months of the intensified supervision (čl. 37, 38 or 39) it was set with under čl. 40 st. 1; `none` if imposed alone -/
  supervision : Option Nat
  /-- the court has changed or stopped it (čl. 40 st. 2, second half) -/
  stopped : Bool

/-- Whether the obligation is treated as running, so that the juvenile is held to the work in that month. -/
structure Conduct where
  running : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

/-- Čl. 35 st. 5 (quoted above). Condition: the obligation of item d). After six months it does not run. -/
def sixMonths : Norm Obligation Conduct :=
  { source := src "čl. 35 st. 5"
    scope := fun s => s.item = .d
    deontic := .duty fun s c => 6 < s.month → c.running = false }

/-- Čl. 40 st. 2 (quoted above). Conditions: an obligation of items c) to j), set with intensified supervision of six months to two years that still
lasts. It runs. Exception: the court has changed or stopped it. -/
def asLongAsSupervision : Norm Obligation Conduct :=
  { source := src "čl. 40 st. 2"
    scope := fun s => s.item ≠ .a ∧ s.item ≠ .b ∧ ∃ n, s.supervision = some n ∧ 6 ≤ n ∧ n ≤ 24 ∧ s.month ≤ n
    exceptions := [{ source := src "čl. 40 st. 2", holds := fun s => s.stopped = true }]
    deontic := .duty fun _ c => c.running = true }

/-- The work of item d), set with supervision of one year, in the seventh month; the court has not stopped it. -/
def witness : Obligation := ⟨.d, 7, some 12, false⟩

/-- The witness is in the seventh month of a year of supervision, with the work of item d) set beside it. By čl. 35 st. 5 the obligation has run out, by
čl. 40 st. 2 it goes on to the end of the year. One act; čl. 35 st. 5 also covers the work imposed alone, čl. 40 st. 2 also the other items, so neither
is the special one. -/
theorem conflict : GenuineConflict sixMonths asLongAsSupervision := by
  refine ⟨witness, ⟨⟨rfl, by intro e he; cases he⟩, ⟨?_, ?_⟩, ?_⟩, ?_⟩
  · exact ⟨by decide, by decide, 12, rfl, by decide, by decide, by decide⟩
  · intro e he
    simp only [asLongAsSupervision, List.mem_singleton] at he
    subst he
    exact Bool.false_ne_true
  · intro c ⟨h₁, h₂⟩
    exact Bool.false_ne_true ((h₁ (by decide)).symm.trans h₂)
  · refine unsettled_within_act_of_incomparable (a := sixMonths) (b := asLongAsSupervision) rfl ?_ ?_ ?_ ?_ ?_ ?_
    · refine not_moreSpecific_of (t := ⟨.d, 1, none, false⟩) rfl ?_
      intro ⟨_, _, n, hn, _⟩
      cases hn
    · refine not_moreSpecific_of (t := ⟨.c, 1, some 12, false⟩)
        ⟨by decide, by decide, 12, rfl, by decide, by decide, by decide⟩ ?_
      intro h
      cases h
    all_goals exact fun _ h => h

/-- Once the court has stopped the obligation, čl. 40 st. 2 no longer keeps it running. -/
theorem no_collision_once_stopped (s : Obligation) (h : s.stopped = true) :
    ¬ Collide sixMonths asLongAsSupervision s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih2157
