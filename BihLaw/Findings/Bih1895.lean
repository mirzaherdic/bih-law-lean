import BihLaw.Defeasible

/-!
# BIH-1895: refugee's travel document applied for in the last three months of the refugee card: a right (state Zakon o azilu čl. 78 st. 2) vs to be applied for at the latest three months before the card expires (rulebook 65/16 čl. 5 st. 1)

Formalized in MH-1391.

Zakon o azilu (11/16, 16/16).
* Čl. 78 st. 2: 'izbjeglica ima pravo … na putnu ispravu u skladu s članom 75. ovog zakona.' St. 3: 'Pristup pravima iz stava (1) a) i stava (2) ovog člana
  osigurava Ministarstvo.'
* Čl. 75: 'Na lični zahtjev, odnosno zahtjev staratelja, opunomoćenika ili zakonskog zastupnika stranca kome je … priznat status izbjeglice u BiH Ministarstvo
  može izdati putnu ispravu'. The one condition is the status; no time for applying is set.
* Čl. 73 st. 3, 5: the card is valid for three years and proves the status 'u postupku ostvarivanja prava'. Čl. 74 st. 3: 'Zahtjev za zamjenu izbjegličkog kartona …
  podnosi se 30 dana prije isteka roka važenja'.

Pravilnik o putnoj ispravi za izbjeglice (65/16) čl. 5 st. 1: the refugee files the application 'najkasnije tri mjeseca prije isteka važenja izbjegličkog kartona.'

**The readings.**
* *'Može izdati' (čl. 75) against 'ima pravo' (čl. 78 st. 2).* Čl. 78 st. 2 calls the document a right, st. 3 obliges the Ministry to secure it, and the Zakon o putnim
  ispravama čl. 3 st. 2 says of recognised refugees that they 'imaju pravo na putnu ispravu za izbjeglice'. Čl. 75 is read as naming who issues the document and on whose
  application. The pair does not depend on this: even a discretion is exercised on an application, and čl. 75 admits one from every recognised refugee, at any time.
* *May the bylaw set the time limit?* Čl. 81 st. 2 lets the ministry prescribe 'formu, sadržaj, potrebne dokumente …, postupanje kod izdavanja i druga tehnička pitanja'.
  A time after which a right cannot be claimed is not a technical matter of the issue (the same reading as BIH-1891, MH-1390).
* *Is the time limit binding?* Čl. 7 of the rulebook does not list a late application among the grounds of refusal, while the rulebook on stateless persons of the same day
  has such a ground (čl. 7 st. 1 tač. f). So the conduct compared here is the filing, which 'najkasnije' forbids, not a refusal. Read as advice only, the time limit
  forbids nothing and there is no conflict (`apart_if_advice_only`).
-/

namespace BihLaw.Findings.Bih1895

open BihLaw

/-- What is left of the card's validity. -/
inductive CardTime where
  /-- three months or more -/
  | threeMonthsOrMore
  /-- less than three months, and the time for replacing the card (30 days before) has not come -/
  | betweenThreeMonthsAndThirtyDays
  | thirtyDaysOrLess
  deriving DecidableEq, Repr

/-- A person who wants to apply for the travel document for refugees and holds a valid refugee card. -/
structure Person where
  /-- refugee status recognised by a final decision, not ended -/
  refugee : Bool
  card : CardTime
  deriving DecidableEq, Repr

inductive Conduct where
  | applyNow
  | notApplyNow
  deriving DecidableEq, Repr

/-- Asylum law čl. 78 st. 2 with čl. 75 (quoted above). Condition: a recognised refugee. Allowed: applying, whatever is left of the card. -/
def right : Norm Person Conduct :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o azilu", gazette := "Službeni glasnik BiH 11/16, 16/16", article := "čl. 78 st. 2" }
    enacted := 20160227
    scope := fun p => p.refugee = true
    deontic := .permission fun _ _ => True }

/-- Rulebook čl. 5 st. 1 (quoted above). Condition: a refugee. Compliant: an application is filed only while three months or more are left. -/
def timeLimit : Norm Person Conduct :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za izbjeglice", gazette := "Službeni glasnik BiH 65/16", article := "čl. 5 st. 1" }
    enacted := 20160910
    scope := fun p => p.refugee = true
    deontic := .duty fun p c => c = .applyNow → p.card = .threeMonthsOrMore }

/-- Every refugee whose card has less than three months left is in the collision. -/
theorem collide (p : Person) (hr : p.refugee = true) (hc : p.card ≠ .threeMonthsOrMore) : Collide right timeLimit p :=
  ⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl hr, .applyNow, trivial, fun h => hc (h rfl)⟩

/-- The witness in words: a refugee loses the travel document when the refugee card has two months left, and applies for a new one. The status continues and the law
lets them apply; under the rulebook the last day for applying has passed. The card cannot be replaced yet either (čl. 74 st. 3). -/
theorem conflict : GenuineConflict right timeLimit :=
  ⟨⟨true, .betweenThreeMonthsAndThirtyDays⟩, collide _ rfl CardTime.noConfusion,
    unsettled_of_rank_ne (by simp [right, timeLimit]) (fun h => h) (fun h => h)⟩

/-- Control: with three months or more left both are kept. -/
theorem apart_in_time (p : Person) (h : p.card = .threeMonthsOrMore) : ¬ Collide right timeLimit p :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- The reading **not** taken: the time limit is advice and forbids no later application. -/
def adviceOnly : Norm Person Conduct := { timeLimit with deontic := .duty fun _ _ => True }

theorem apart_if_advice_only (p : Person) : ¬ Collide right adviceOnly p := fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih1895
