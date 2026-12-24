import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1333: the assembly of a faculty's students' council in Kanton Sarajevo has elected representatives of the students of every study year (Zakon o studentskom organizovanju čl. 38 st. 1) vs only a student with at least 60 ECTS in the last two study years may stand (čl. 39 st. 2 with čl. 8 st. 1)

Formalized in MH-997.

Modelling choices.
* Situation: the election of the representatives of one study year (the first) to a body of a student organisation, with the ECTS
  credits each student of that year holds. Conduct: the representative the year gets, if any.
* Credits: 'ECTS bodovi za svaki pojedinačni predmet se priznaju nakon uspješno položenog predmeta' (Zakon o visokom obrazovanju,
  Službene novine Kantona Sarajevo 36/22, 28/25, čl. 100 st. 2), and a semester has 30 (čl. 92 st. 1). Elections are held 'u pravilu
  između 15. i 30. aprila' (čl. 40 st. 1): students who enrolled in the autumn have one finished semester.
* `Reading` of 'predstavnici studenata sa svake studijske godine': the representative is a student of that year (`.member`, on which
  the theorem rests: 'sa' names where they come from, and čl. 9 st. 1 opens the organisations to students whatever their 'godinu
  studija'), or only represents that year and may be an older student (`.chosenFor`; then nothing collides).
* Čl. 8 st. 1 has a second branch for students of the old curriculum ('koji nisu obnovili dva puta jednu godinu studija'); a year
  of that curriculum is outside čl. 39 st. 2 as written here (`oldCurriculum`). The fee of čl. 9 st. 3 can be paid by anyone and is
  not modelled.
* Priority: one act. The conditions cross: čl. 38 st. 1 is about the council's assembly, also where every student has the credits;
  čl. 39 st. 2 about every student organisation, where a student lacks them. So *lex specialis* points to neither.
-/

namespace BihLaw.Findings.Bih1333

/-- The election of one study year's representative. -/
structure Election where
  /-- The body is the assembly of a faculty's students' council (čl. 38 st. 1), not one of another student organisation. -/
  councilAssembly : Bool
  /-- The students of the year study by the old curriculum (čl. 8 st. 1, second branch). -/
  oldCurriculum : Bool
  /-- The ECTS credits each student of the year collected in the last two study years. -/
  credits : List Nat
  deriving Repr

/-- A representative of the year. -/
structure Representative where
  /-- Is a student of that year. -/
  ofTheYear : Bool
  /-- ECTS credits collected in the last two study years. -/
  credits : Nat
  deriving Repr

inductive Reading where
  | member
  | chosenFor
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o studentskom organizovanju na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 11/10", article }

/-- Čl. 38 st. 1: 'Skupština je najviši organ studentskog vijeća SPVU-e kojeg čine predstavnici studenata sa svake studijske godine
koji su izabrani na tajnim, neposrednim izborima, između kandidata predloženih na izbornoj listi.'

Conditions encoded: the assembly of a students' council, and a study year that has students. Compliant: the year has a
representative; on `.member`, one of its own students (whose credits are among the year's). -/
def everyYear (r : Reading) : Norm Election (Option Representative) :=
  { source := src "čl. 38 st. 1"
    scope := fun s => s.councilAssembly = true ∧ s.credits ≠ []
    deontic := .duty fun s c => ∃ p, c = some p ∧ (r = .member → p.ofTheYear = true ∧ p.credits ∈ s.credits) }

/-- Čl. 39 st. 2: 'Za članstvo u studentskoj organizaciji ne može se kandidovati student koji ne ispunjava uslove iz čl. 8. i 9. ovog
Zakona.' Čl. 8 st. 1: students 'koji su u posljednje dvije studijske godine skupili minimalno šezdeset ECTS kredita'; čl. 9 st. 4:
by meeting it a student gains the right 'da bude biran u organe i tijela studentske organizacije'.

Conditions encoded: a year of the new curriculum with a student who has fewer than 60 credits. Compliant: whoever is elected has
at least 60. -/
def sixtyCredits : Norm Election (Option Representative) :=
  { source := src "čl. 39 st. 2"
    scope := fun s => s.oldCurriculum = false ∧ ∃ n ∈ s.credits, n < 60
    deontic := .duty fun _ c => ∀ p, c = some p → 60 ≤ p.credits }

/-- 20 April: three first-year students who enrolled in October and passed the exams of one semester, in whole or in part. -/
def witness : Election := { councilAssembly := true, oldCurriculum := false, credits := [30, 24, 12] }

theorem unsettled (r : Reading) :
    ¬ Settled (everyYear r) sixtyCredits ∧ ¬ Settled sixtyCredits (everyYear r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with credits := [60] }) ⟨rfl, by decide⟩
      (fun ⟨_, n, hn, h⟩ => by simp at hn; omega))
    (not_moreSpecific_of (t := { witness with councilAssembly := false })
      ⟨rfl, 30, by decide, by decide⟩ (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In the witness the first year must have a representative from its students, none of whom has 60 credits, and nobody with
fewer may stand. If one is admitted čl. 39 st. 2 is broken, if none is čl. 38 st. 1. -/
theorem conflict : GenuineConflict (everyYear .member) sixtyCredits := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, 30, by decide, by decide⟩, ?_⟩, unsettled _⟩
  intro c ⟨⟨p, hp, hm⟩, h60⟩
  have h1 := h60 p hp
  have h2 := (hm rfl).2
  simp [witness] at h2
  omega

/-- If an older student may represent the first year, nothing collides. -/
theorem no_collision_chosenFor (s : Election) : ¬ Collide (everyYear .chosenFor) sixtyCredits s :=
  fun ⟨_, _, h⟩ => h (some { ofTheYear := false, credits := 60 })
    ⟨⟨_, rfl, fun h => Reading.noConfusion h⟩, fun _ hp => by cases hp; decide⟩

/-- Control: a year with one student who has the credits (as the later years do) can meet both. -/
theorem no_collision_qualified (r : Reading) (s : Election) (n : Nat) (hn : n ∈ s.credits) (h60 : 60 ≤ n) :
    ¬ Collide (everyYear r) sixtyCredits s :=
  fun ⟨_, _, h⟩ => h (some { ofTheYear := true, credits := n })
    ⟨⟨_, rfl, fun _ => ⟨rfl, hn⟩⟩, fun _ hp => by cases hp; exact h60⟩

end BihLaw.Findings.Bih1333
