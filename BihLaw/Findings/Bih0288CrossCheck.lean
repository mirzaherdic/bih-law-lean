import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0288, cross-check (MH-640)

Second formalization, written without reading `BihLaw.Findings.Bih0288` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-640 and the texts in
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH
88/07, no amending law) and `corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (Službeni
glasnik USK 5/26, no amending law; in force on the eighth day after publication on 10 March 2026, čl. 98).

**The state law.** Okvirni zakon o predškolskom odgoju i obrazovanju u BiH (88/07):

* čl. 31 st. 1: "Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u predškolskoj
  ustanovi, obavezni su nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada,
  položiti stručni ispit."
* čl. 31 st. 2: the competent authorities regulate the exam "posebnim propisom" — how it is taken, not when.
* čl. 3: the competent authorities of the cantons and the registered institutions must apply the law's norms;
  čl. 51: cantons had to harmonise their laws with it. So the state norm binds the canton.

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju (USK 5/26):

* čl. 50 st. 1: "Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u predškolskoj
  ustanovi imaju status pripravnika."
* čl. 50 st. 2: "Pripravnički staž traje najmanje šest mjeseci, a najviše jednu godinu, a po završetku
  pripravničkog staža, pripravnik je obavezan položiti stručni ispit."
* čl. 50 st. 4: "Predškolska ustanova dužna je pripravniku izdati rješenje o pripravničkom stažu sa rokom
  polaganja stručnog ispita …"; st. 5: whoever does not pass by the deadline in the rješenje loses the post.
* čl. 50 st. 3: persons without experience may volunteer and take the exam without employment — not "prvi put
  zasnivaju radni odnos"; outside both norms (a condition of the situation).
* No clause by which čl. 50 yields to the framework law; čl. 6 is a general statement of conformity.

**Readings.**

* State: the exam is to be passed in a window: after one year (12 months) and before the end of the second
  (24 months) of direct educational work. "nakon jedne godine" is a floor: an exam passed after six months is not
  what the article requires. Months of employment and of direct work are equal for an educator who works with
  children from the start (a condition of the situation).
* Cantonal: an internship of six to twelve months, at whose end ("po završetku") the intern must pass the exam.
  Read narrowly, the norm allows (indeed requires) passing the exam at the end of the internship; the witness
  passes it exactly then, so the reading of "po završetku" (at the end, or any time after) does not matter.
  The internship's length is set in the institution's rješenje (st. 4); a six-month internship is lawful.

**The collision.** An educator who first takes up employment in a preschool institution in the canton (under
5/26) and works directly with children from the start; the rješenje sets a six-month internship, and the educator
passes the exam at its end, after six months of direct work. Cantonal čl. 50 st. 2 allows that; state čl. 31 st. 1
forbids it (the exam comes before one year of work) (`conflict`). Every internship shorter than a year collides the
same way (`collide_of_short_internship`).

**Priority.** Cantonal against state law; neither yields: genuine (`unsettled_of_order_ne`).

**Controls.** A twelve-month internship with the exam at its end meets both (`no_collision_one_year`); a volunteer
(no employment) falls under neither (`no_collision_volunteer`).
-/

namespace BihLaw.Findings.Bih0288CrossCheck

open BihLaw

/-- A person starting in a preschool institution in the canton. -/
structure Situation where
  /-- an educator, professional associate or associate ("odgajatelj, stručni saradnik, saradnik") -/
  staffRole : Bool
  /-- first establishes employment ("prvi put zasniva radni odnos") in a preschool institution -/
  firstEmployment : Bool
  /-- does direct educational work from the start of employment (months employed = months of direct work) -/
  directWorkFromStart : Bool
  deriving Repr, DecidableEq

/-- The internship set in the rješenje and the month (of employment and direct work) in which the exam is
passed. -/
structure Conduct where
  internshipMonths : Nat
  examMonth : Nat
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

/-- USK čl. 50 st. 2 (with st. 1 and st. 4). Conditions: an educator, professional associate or associate who
first establishes employment in a preschool institution (an intern). Allows an internship of six to twelve months
with the exam passed at its end. -/
def uskInternship : Norm Situation Conduct :=
  { source := uskSrc "čl. 50 st. 2",
    scope := fun s => s.staffRole = true ∧ s.firstEmployment = true,
    deontic := .permission fun _ c =>
      6 ≤ c.internshipMonths ∧ c.internshipMonths ≤ 12 ∧ c.examMonth = c.internshipMonths }

/-- State čl. 31 st. 1. Conditions: an educator, professional associate or associate who first establishes
employment in a preschool institution and does direct educational work from the start. Duty: pass the exam after
one year and before the end of the second year of direct work. -/
def stateWindow : Norm Situation Conduct :=
  { source := stateSrc "čl. 31 st. 1",
    scope := fun s => s.staffRole = true ∧ s.firstEmployment = true ∧ s.directWorkFromStart = true,
    deontic := .duty fun _ c => 12 ≤ c.examMonth ∧ c.examMonth < 24 }

/-- The witness: a new educator who works with children from the first day. -/
def witness : Situation := { staffRole := true, firstEmployment := true, directWorkFromStart := true }

/-- Any internship of six to eleven months, exam at its end, collides. -/
theorem collide_of_short_internship {m : Nat} (h1 : 6 ≤ m) (h2 : m < 12) :
    ∃ c : Conduct, (6 ≤ c.internshipMonths ∧ c.internshipMonths ≤ 12 ∧ c.examMonth = c.internshipMonths) ∧
      ¬ (12 ≤ c.examMonth ∧ c.examMonth < 24) :=
  ⟨⟨m, m⟩, ⟨h1, Nat.le_of_lt h2, rfl⟩, fun h => by simp at h; omega⟩

theorem collide : Collide uskInternship stateWindow witness :=
  ⟨⟨⟨rfl, rfl⟩, fun e he => by cases he⟩, ⟨⟨rfl, rfl, rfl⟩, fun e he => by cases he⟩,
    collide_of_short_internship (m := 6) (by decide) (by decide)⟩

theorem unsettled : ¬ Settled uskInternship stateWindow ∧ ¬ Settled stateWindow uskInternship :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- An educator newly employed in a preschool institution in the canton, working with children from the start,
with a six-month internship and the exam passed at its end: USK čl. 50 st. 2 allows it, state čl. 31 st. 1 forbids
an exam before one year of direct work. Cantonal against state law, no priority clause: genuine. -/
theorem conflict : GenuineConflict uskInternship stateWindow :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- A twelve-month internship with the exam at its end (month 12) is allowed by the canton and meets the state
window. -/
theorem no_collision_one_year :
    (6 ≤ 12 ∧ 12 ≤ 12 ∧ 12 = 12) ∧ (12 ≤ 12 ∧ 12 < 24) := by decide

/-- A volunteer (st. 3) establishes no employment and falls under neither norm. -/
theorem no_collision_volunteer :
    ¬ Collide uskInternship stateWindow { witness with firstEmployment := false } := by
  intro ⟨ha, _, _⟩
  exact absurd ha.1.2 (by decide)

end BihLaw.Findings.Bih0288CrossCheck
