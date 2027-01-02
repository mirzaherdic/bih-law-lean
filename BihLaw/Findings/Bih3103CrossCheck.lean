import BihLaw.Defeasible

/-!
# BIH-3103, cross-check (MH-3699)

Second formalization, written from the claim and the articles' text only.

Zakon o osnovnoj školi (Srednjobosanski kanton, 11/01, 17/04):
* čl. 43 st. 1: "Praćenje, vrednovanje i ocjenjivanje u osnovnoj školi je stalno, u toku cijele školske godine."; st. 2:
  "Ocjene su brojčane. …"; st. 3: the numbers 5 to 1. Čl. 91 st. 1 tač. 3 fines a school "ako ne obavlja i redovno
  ocjenjivanje učenika na način utvrđen zakonom (član 43 ovoga zakona)". So čl. 43 orders that pupils be graded, and how.
* čl. 1 counts "učenika s teškoćama u psihičkom i tjelesnom razvoju" among the school's pupils; čl. 18 st. 1 gives them
  adapted programmes in regular schools and st. 2, 3 special institutions or classes. None says they are not graded.
* čl. 18 st. 4 leaves 'druga pitanja' on the work with them to a bylaw, without a word on grades.
* čl. 30 st. 2: an experimental school may be allowed to depart from the law on 'načinu ocjenjivanja' (an exception).

Rulebook on assessment (5/10, 7/16, 7/20) čl. 30: "Za učenike s teškoćama u razvoju koji savladavaju programe za stjecanje
kompetencija za samostalni život, provodi se praćenje napredovanja i provjeravanje, ali ne brojčano ocjenjivanje, nego se vode
bilješke o učenikovim postignućima."
-/

namespace BihLaw.Findings.Bih3103CrossCheck

/-- A pupil of a primary school of the canton attends a subject and the achievement in it is to be assessed. -/
structure Situation where
  /-- 'učenik s teškoćama u razvoju' -/
  developmentalDifficulties : Bool
  /-- The pupil follows a programme 'za stjecanje kompetencija za samostalni život'. -/
  independentLifeProgramme : Bool
  /-- An experimental school with an approved departure on the way of grading (law, čl. 30 st. 2). -/
  approvedDeparture : Bool

/-- What the school does: the number it gives, if any, and whether it keeps notes on the achievements. -/
structure Assessment where
  number : Option Nat
  notes : Bool

def lawSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o osnovnoj školi"
  gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04"
  article := "čl. 43 st. 2"

def experimentalSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o osnovnoj školi"
  gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04"
  article := "čl. 30 st. 2"

def rulebookSource : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .bylaw
  act := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi"
  gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20"
  article := "čl. 30"

/-- Čl. 43 st. 1 to 3: every pupil is graded, with a number from 1 to 5; notes beside it are not forbidden. -/
def numerical : Norm Situation Assessment where
  source := lawSource
  enacted := 20010901
  scope := fun _ => True
  exceptions := [{ source := experimentalSource, holds := fun s => s.approvedDeparture = true }]
  deontic := .duty fun _ c => ∃ n, c.number = some n ∧ 1 ≤ n ∧ n ≤ 5

/-- Čl. 30: for a pupil with developmental difficulties ('koji', so both conditions) on such a programme no number is given
and notes are kept. The day 5/10 entered into force is not known, so `enacted` is left out; the ranks differ anyway. -/
def notesOnly : Norm Situation Assessment where
  source := rulebookSource
  scope := fun s => s.developmentalDifficulties = true ∧ s.independentLifeProgramme = true
  deontic := .duty fun _ c => c.number = none ∧ c.notes = true

/-- A pupil with developmental difficulties on a programme for independent life, in a school without any approved departure. -/
def witness : Situation where
  developmentalDifficulties := true
  independentLifeProgramme := true
  approvedDeparture := false

theorem collide : Collide numerical notesOnly witness := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  · intro e hmem hh
    simp only [numerical, List.mem_singleton] at hmem
    subst hmem
    simp [witness] at hh
  · intro c ⟨⟨n, hn, _⟩, hnone, _⟩
    rw [hnone] at hn
    cases hn

/-- **The conflict.** The law has the witness pupil graded with a number; the rulebook forbids the number and has notes kept
instead. The rulebook's rule is narrower, but *specialis* does not reach across ranks. -/
theorem conflict : GenuineConflict numerical notesOnly :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails numerical notesOnly witness :=
  (superior_beats_posterior (a := numerical) (b := notesOnly) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: in an experimental school with an approved departure nothing collides. -/
theorem no_conflict_with_departure (s : Situation) (h : s.approvedDeparture = true) :
    ¬ GenuineConflictAt numerical notesOnly s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h⟩)

/-- Control: if čl. 43 st. 2 only said what a grade looks like when one is given, a school that gives none and keeps notes
would honour both. Čl. 43 st. 1 and čl. 91 st. 1 tač. 3 speak against that reading. -/
theorem no_clash_if_law_sets_form_only (s : Situation) :
    ¬ Deontic.Clash (.duty fun _ c => ∀ n, c.number = some n → 1 ≤ n ∧ n ≤ 5) notesOnly.deontic s :=
  fun h => h ⟨none, true⟩ (And.intro (fun _ hn => by cases hn) (And.intro rfl rfl))

/-- Control: if 'druga pitanja' in čl. 18 st. 4 made the law give way to this rulebook on grading, the pair would be settled
for the rulebook. That paragraph does not name grades, and the rulebook rests on čl. 43 st. 4 ('bliže propise'), not on it. -/
theorem settled_if_law_gave_way :
    Settled notesOnly { numerical with yields := fun src => src.act = rulebookSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (fun h => by cases h)
  | posterior => exact absurd hp.2.1 (fun h => by cases h)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih3103CrossCheck
