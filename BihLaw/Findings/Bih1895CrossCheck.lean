import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1895, cross-check (MH-1728)

Second formalization, written without reading `BihLaw.Findings.Bih1895` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The law.** Zakon o azilu čl. 78 st. 2: "izbjeglica ima pravo na … putnu ispravu u skladu s članom 75. ovog zakona".
Čl. 75 asks for an application and a final recognition, and no more; Zakon o putnim ispravama čl. 3 st. 2 gives the same
right, and none of its articles (čl. 16, 18, 19, 21) sets a last day for filing. The card is only the proof of the
status (čl. 73 st. 5) and is replaced on an application made 30 days before it expires (čl. 74 st. 3): the status
outlives it.

**The rulebook.** Čl. 5 st. 1: the refugee files "najkasnije tri mjeseca prije isteka važenja izbjegličkog kartona".

**The reading.** The law does not say 'at any time'; the permission is read from a right given on two conditions, neither
of them a time limit. The bylaw's mandate (čl. 81 st. 2: form, content, documents, 'postupanje kod izdavanja i druga
tehnička pitanja') names no time limit either. Čl. 7 of the rulebook does not list lateness among the grounds of refusal,
while the rulebook on stateless persons does (čl. 7 st. 1 tač. f); so what follows from lateness is unsaid, but filing
later still breaks čl. 5 st. 1.


**Dates.** Zakon o azilu: 11/16 of 19. 2. 2016, in force on the eighth day (čl. 83), 27. 2. 2016. Rulebook 65/16 of
2. 9. 2016, in force 10. 9. 2016 (čl. 17). Zakon o putnim ispravama: 4/97 of 23. 12. 1997, in force 31. 12. 1997
(čl. 35), last amended by 60/13. The dates decide nothing between a law and a bylaw.
-/

namespace BihLaw.Findings.Bih1895CrossCheck

open BihLaw

/-- A calendar day; the month is counted through the years (12 · year + month). -/
structure Day where
  month : Nat
  day : Nat
  deriving Repr, DecidableEq

def Day.le (a b : Day) : Prop := a.month < b.month ∨ (a.month = b.month ∧ a.day ≤ b.day)

/-- Three months before `d` (a day the month lacks counts as its last day). -/
def Day.threeMonthsBefore (d : Day) : Day := ⟨d.month - 3, d.day⟩

/-- A refugee and the validity of the refugee card. -/
structure Situation where
  /-- recognised by a final decision of čl. 41 (1) a), the status lasting -/
  refugee : Bool
  minorOrIncapable : Bool
  gravelyIllAndImmobile : Bool
  /-- the day the card expires -/
  cardExpires : Day
  deriving Repr, DecidableEq

def asylumSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o azilu",
    gazette := "Službeni glasnik BiH 11/16, 16/16", article := article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za izbjeglice",
    gazette := "Službeni glasnik BiH 65/16", article := article }

/-- Zakon o azilu čl. 78 st. 2 with čl. 75: a refugee with a final recognition may apply for the document; the conduct is
the day of filing, on which the law puts no limit. -/
def law : Norm Situation Day :=
  { source := asylumSource "čl. 78 st. 2", enacted := 20160227,
    scope := fun s => s.refugee = true,
    deontic := .permission fun _ _ => True }

/-- Rulebook čl. 5 st. 1: at the latest three months before the refugee card expires. St. 2 and st. 3 regulate the filing
for other persons; they are kept as exceptions so that the witness needs neither. -/
def rulebook : Norm Situation Day :=
  { source := rulebookSource "čl. 5 st. 1", enacted := 20160910,
    scope := fun s => s.refugee = true,
    exceptions :=
      [ { source := rulebookSource "čl. 5 st. 2", holds := fun s => s.gravelyIllAndImmobile = true },
        { source := rulebookSource "čl. 5 st. 3", holds := fun s => s.minorOrIncapable = true } ],
    deontic := .duty fun s filed => filed.le s.cardExpires.threeMonthsBefore }

theorem unsettled : ¬ Settled law rulebook ∧ ¬ Settled rulebook law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A healthy adult refugee whose card expires on 30. 9. 2026. -/
def witness : Situation := ⟨true, false, false, ⟨12 * 2026 + 9, 30⟩⟩

/-- The refugee files on 1. 8. 2026, two months before the card expires. The status lasts, so the law gives the right to
the document on that application; the rulebook wanted it by 30. 6. 2026. -/
theorem conflict : GenuineConflict law rulebook := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, ⟨12 * 2026 + 8, 1⟩, trivial, ?_⟩, unsettled⟩
  · intro e he
    simp only [rulebook, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [witness]
  · intro h
    have h' : Day.le ⟨12 * 2026 + 8, 1⟩ (Day.threeMonthsBefore ⟨12 * 2026 + 9, 30⟩) := h
    simp [Day.le, Day.threeMonthsBefore] at h'

/-- Control: an application filed in time meets both. -/
theorem in_time_meets_both : Day.le ⟨12 * 2026 + 6, 30⟩ (Day.threeMonthsBefore witness.cardExpires) := by
  simp [Day.le, Day.threeMonthsBefore, witness]

end BihLaw.Findings.Bih1895CrossCheck
