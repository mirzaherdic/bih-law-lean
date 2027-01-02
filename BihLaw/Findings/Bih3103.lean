import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3103: a pupil with developmental difficulties on a programme for independent life: a numerical grade (Zakon o osnovnoj školi čl. 43 st. 2) vs no numerical grading, only notes (rulebook on the assessment of primary school pupils čl. 30)

Formalized in MH-3031. Srednjobosanski kanton.

Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; čl. 6 to 12 and 92 to 99 are missing in the source):
* čl. 1: the primary school educates 'učenika normalnog psihičkog i tjelesnog razvoja i učenika s teškoćama u psihičkom i tjelesnom razvoju'.
* čl. 43 st. 1: 'Praćenje, vrednovanje i ocjenjivanje u osnovnoj školi je stalno, u toku cijele školske godine.' St. 2: 'Ocjene su brojčane.'
  St. 3: 'Brojčane ocjene iz predmeta su: …' (5 to 1).
* čl. 44 st. 2: 'Opći uspjeh učenika utvrđuje se na osnovu zaključenih ocjena iz predmeta.'
* čl. 18 st. 1: these pupils learn 'prema programima prilagođenim njihovim individualnim potrebama'. St. 4: 'Kategorije, postupak identifikacije, planiranje i
  način rada, … te druga pitanja, bliže se uređuju podzakonskim propisom.'
* čl. 30 st. 2: an experimental school may be allowed to depart from the law on 'načinu ocjenjivanja'.

Rulebook (5/10, 7/16, 7/20; Croatian edition), čl. 30: 'Za učenike s teškoćama u razvoju koji savladavaju programe za stjecanje kompetencija za samostalni
život, provodi se praćenje napredovanja i provjeravanje, ali ne brojčano ocjenjivanje, nego se vode bilješke o učenikovim postignućima.'

**The reading it rests on** (`Reading`).
* `.everyPupil` (taken): the law has every pupil graded in the subjects, and the grade is a number. Čl. 43 st. 1 makes grading, beside following and
  evaluating, constant in the primary school; čl. 44 st. 2 draws every pupil's success from the grades; čl. 91 st. 1 item 3 fines a school that does not
  grade as čl. 43 says; čl. 1 counts these pupils among the school's.
* `.formOnly`: st. 2 says only what a grade looks like where one is given. Notes are no grade, and nothing collides (`no_collision_formOnly`).

Čl. 18 st. 4 is the second doubt. It does not name grades, and the rulebook rests on čl. 43 st. 4, not on it. If its 'druga pitanja' took the grading
of these pupils out of čl. 43, nothing would collide (`no_collision_if_left_to_bylaw`). No clause decides either point.

Modelling choices: one child and one part of the child's programme; whether that part is a subject is a condition of the law's norm, since its numbers are
'iz predmeta'. The programmes for independent life are not in the corpus.
-/

namespace BihLaw.Findings.Bih3103

open BihLaw

/-- A child in a primary school of the canton, and a part of the child's programme that is assessed. -/
structure Assessment where
  /-- the part is a teaching subject ('predmet') -/
  isSubject : Bool
  /-- a pupil with developmental difficulties -/
  withDifficulties : Bool
  /-- who follows a programme for gaining competences for independent life -/
  independentLifeProgramme : Bool
  /-- an experimental school with an approved departure on the way of assessment (law čl. 30 st. 2) -/
  approvedDeparture : Bool
  deriving DecidableEq, Repr

/-- What the teacher records. -/
structure Recorded where
  number : Option Nat
  /-- a grade in words -/
  wordGrade : Bool
  /-- notes on the pupil's achievements -/
  notes : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- every pupil is graded in the subjects, by a number -/
  | everyPupil
  /-- a grade, where one is given, is a number -/
  | formOnly
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20", article }

def ValidNumber (g : Recorded) : Prop := ∃ n, g.number = some n ∧ 1 ≤ n ∧ n ≤ 5

/-- Čl. 43 st. 2, with st. 1 and 3 (quoted above). Conditions encoded: a pupil of a primary school (the type), a subject. Exception: čl. 30 st. 2.
Compliant on `.everyPupil`: one of the five numbers; on `.formOnly`: no grade in words. In force 1 September 2001. -/
def numerical (r : Reading) : Norm Assessment Recorded :=
  { source := law "čl. 43 st. 2"
    enacted := 20010901
    scope := fun a => a.isSubject = true
    exceptions := [{ source := law "čl. 30 st. 2", holds := fun a => a.approvedDeparture = true }]
    deontic := .duty fun _ g => g.wordGrade = false ∧ (r = .everyPupil → ValidNumber g) }

/-- Rulebook čl. 30 (quoted above). Conditions encoded: a pupil with developmental difficulties; a programme for independent life. Compliant: no number, and
notes are kept. The day 5/10 was published is not known, so no date is given; no priority rule here turns on it. -/
def notesOnly : Norm Assessment Recorded :=
  { source := rulebook "čl. 30"
    scope := fun a => a.withDifficulties = true ∧ a.independentLifeProgramme = true
    deontic := .duty fun _ g => g.number = none ∧ g.notes = true }

def witness : Assessment := ⟨true, true, true, false⟩

theorem collide : Collide (numerical .everyPupil) notesOnly witness := by
  refine ⟨⟨rfl, by simp [numerical, witness]⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  rintro g ⟨⟨_, h⟩, hn, _⟩
  obtain ⟨n, h', _⟩ := h rfl
  exact Option.noConfusion (h'.symm.trans hn)

/-- The witness in words: a pupil with developmental difficulties in a regular primary school follows a programme for independent life that has
subjects. On the reading taken the law asks for a number in the subject; the rulebook forbids it and has notes kept. -/
theorem conflict : GenuineConflict (numerical .everyPupil) notesOnly :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: where both govern, the law is the norm to apply. -/
theorem law_prevails (r : Reading) (a : Assessment) (ha : (numerical r).applies a) (hb : notesOnly.applies a) :
    Prevails (numerical r) notesOnly a :=
  (superior_beats_posterior (a := numerical r) (b := notesOnly) rfl (show Rank.Above .law .bylaw by decide) (fun h => h) (fun h => h) ha hb).2

/-! ## Controls -/

/-- If st. 2 fixes only the form of a grade that is given, the teacher honours both by keeping notes and giving no grade. -/
theorem no_collision_formOnly (a : Assessment) : ¬ Collide (numerical .formOnly) notesOnly a :=
  fun ⟨_, _, h⟩ => h ⟨none, false, true⟩ ⟨⟨rfl, fun e => Reading.noConfusion e⟩, rfl, rfl⟩

/-- The reading not taken of čl. 18 st. 4: the grading of pupils with difficulties is among the 'druga pitanja' left to a bylaw. -/
def numericalSaveDifficulties (r : Reading) : Norm Assessment Recorded :=
  { numerical r with
    exceptions := [{ source := law "čl. 18 st. 4", holds := fun a => a.withDifficulties = true }] }

theorem no_collision_if_left_to_bylaw (r : Reading) (a : Assessment) :
    ¬ Collide (numericalSaveDifficulties r) notesOnly a :=
  fun h => not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h.2.1.1.1⟩ h

/-- A part of the programme that is no subject has no grade under čl. 43 st. 3. -/
theorem no_collision_outside_subjects (r : Reading) (a : Assessment) (h : a.isSubject = false) :
    ¬ Collide (numerical r) notesOnly a :=
  fun ⟨⟨hs, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hs)

end BihLaw.Findings.Bih3103
