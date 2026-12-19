import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0279, cross-check (MH-640)

Second formalization, written without reading `BihLaw.Findings.Bih0279` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-640 and the texts in
`corpus/canton-unsko-sanski/zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona/` (Službeni glasnik
Unsko-sanskog kantona 26/24, no amending law) and
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07 with 59/09
applied by the project; 59/09 changed only čl. 6 and čl. 61).

**The cantonal law.** Zakon o visokom obrazovanju na području USK (26/24):

* čl. 96 st. 2: "Sticanje prava na izbor u viša zvanja (vanrednog i redovnog profesora) može se steći i prije
  predviđenog izbornog perioda, ukoliko kandidat ispunjava sve uslove za izbor u odgovarajuće zvanje predviđene
  članom 91. stav (1) ovog Zakona, s tim da kandidat mora provesti u zvanju iz kojeg se bira najmanje 50% izbornog
  perioda."
* čl. 96 st. 1 tač. f: "docent i docent magistar – na period od pet godina s mogućnošću jednog ponovnog izbora".
* čl. 91 st. 1 tač. e: for vanredni profesor "- ima proveden najmanje jedan izborni period u zvanju docenta, -
  ima najmanje pet naučnih radova iz oblasti za koju se bira, objavljenih u naučnim časopisima i zbornicima sa
  recenzijom nakon izbora u zvanje docenta, - ima objavljenu knjigu (naučnu knjigu ili univerzitetski udžbenik)
  ili patent, odnosno originalni metod …, nakon izbora u zvanje docenta, - ima učešće u najmanje jednom domaćem
  ili međunarodnom projektu nakon sticanja zvanja docenta, - ima mentorstvo kandidata za stepen drugog ciklusa;"
* čl. 91 st. 4 extends the time limits for election (maternity and childcare leave, sick leave or study leave
  over three months, other cases); čl. 111 st. 1 suspends them during a public office. The witness has none.
* čl. 139 st. 2: an election begun under the earlier regulations ends under them (`Exception`).
* čl. 1 st. 2: "u skladu sa relevantnim odredbama i principima Okvirnog zakona" — a statement of purpose, not a
  clause by which čl. 96 yields to the framework law.

**The state law.** Okvirni zakon o visokom obrazovanju u BiH (59/07, 59/09):

* čl. 28: "- vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih
  radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat,
  patent ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa;"
  These are "Minimalni uslovi".
* čl. 33: "Period na koji se bira akademsko osoblje na univerzitetu je: … - docent na period od pet godina s
  mogućnošću ponovnog izbora;". So "jedan izborni period u zvanju docenta" is five years.
* čl. 65: the law does not apply to theological faculties, schools and academies.

**Readings.**

* Cantonal čl. 96 st. 2 read as a whole: "sve uslove … predviđene članom 91. stav (1)" cannot include the full
  period as docent, since st. 2 allows the election "prije predviđenog izbornog perioda" and sets its own floor of
  50 % of the period. So it allows the election of a docent who meets every other condition of čl. 91 st. 1
  tač. e and has served at least half of the five-year period (30 months). On the literal reading (the full period
  too) st. 2 would allow nothing before the period's end and have no content; that reading is not taken.
* State čl. 28: a candidate who has not served one full five-year period as docent may not be elected vanredni
  profesor, whatever else he meets.
* Time as docent is counted in months.

**The collision.** A docent at a non-theological faculty of a university in the canton after 36 months (three
years) as docent, meeting every other condition of both laws (five papers in recognized publications, a book, a
patent and a project, all since the election to docent, and second-cycle mentorship); an election to vanredni
profesor begun under the 2024 law. Cantonal čl. 96 st. 2 allows it; state čl. 28 forbids it (`conflict`). Every
time between 30 and 59 months collides the same way (`collide_of_months`).

**Priority.** Cantonal against state law; neither yields: genuine (`unsettled_of_order_ne`).

**Controls.** After the full period (60 months) the state norm is met (`no_collision_full_period`); before half
of it the cantonal norm does not allow the election (`no_collision_under_half`); an election begun under the
earlier law is excepted (`no_collision_old_procedure`).
-/

namespace BihLaw.Findings.Bih0279CrossCheck

open BihLaw

/-- An election of a docent to vanredni profesor at a university in the canton. Counts are since the election to
docent. -/
structure Situation where
  /-- the election is to the title vanredni profesor, at a university -/
  toAssociateProfessorAtUniversity : Bool
  /-- the faculty is a theological faculty, higher theological school or academy (state čl. 65) -/
  theological : Bool
  /-- months served as docent -/
  monthsAsDocent : Nat
  /-- scientific papers in the field, published in recognized (indexed) publications -/
  papers : Nat
  /-- a published book (scientific book or university textbook) -/
  book : Bool
  /-- a patent or original method recognized as protected intellectual property -/
  patentOrMethod : Bool
  /-- participation in a domestic or international project -/
  project : Bool
  /-- mentorship of a candidate for the second-cycle degree -/
  mentorship2 : Bool
  /-- the election began under the regulations in force before the 2024 law (čl. 139 st. 2) -/
  begunUnderEarlierLaw : Bool
  deriving Repr, DecidableEq

/-- Whether the candidate is elected vanredni profesor. -/
structure Conduct where
  elect : Bool
  deriving Repr, DecidableEq

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- The docent's election period in months: five years (USK čl. 96 st. 1 tač. f; state čl. 33). -/
def docentPeriod : Nat := 60

/-- USK čl. 91 st. 1 tač. e, every condition but the period as docent. -/
def uskOtherConditions (s : Situation) : Prop :=
  5 ≤ s.papers ∧ (s.book = true ∨ s.patentOrMethod = true) ∧ s.project = true ∧ s.mentorship2 = true

/-- USK čl. 96 st. 2. Conditions: an election to vanredni profesor at a university; every other condition of
čl. 91 st. 1 tač. e; at least 50 % of the docent's period served. Allows the election. Exception (čl. 139 st. 2):
an election begun under the earlier regulations. -/
def uskEarlyElection : Norm Situation Conduct :=
  { source := uskSrc "čl. 96 st. 2",
    scope := fun s => s.toAssociateProfessorAtUniversity = true ∧ uskOtherConditions s ∧
      2 * s.monthsAsDocent ≥ docentPeriod,
    exceptions := [{ source := uskSrc "čl. 139 st. 2", holds := fun s => s.begunUnderEarlierLaw = true }],
    deontic := .permission fun _ c => c.elect = true }

/-- State čl. 28 (with čl. 33), minimum conditions for vanredni profesor. -/
def stateConditions (s : Situation) : Prop :=
  docentPeriod ≤ s.monthsAsDocent ∧ 5 ≤ s.papers ∧ s.book = true ∧
    (s.project = true ∨ s.patentOrMethod = true) ∧ s.mentorship2 = true

/-- State čl. 28 (with čl. 33 and čl. 65). Conditions: an election to vanredni profesor at a university that is
not a theological faculty, school or academy. Duty: elect only a candidate who meets the minimum conditions. -/
def stateMinimum : Norm Situation Conduct :=
  { source := stateSrc "čl. 28",
    scope := fun s => s.toAssociateProfessorAtUniversity = true ∧ s.theological = false,
    deontic := .duty fun s c => c.elect = true → stateConditions s }

/-- A docent meeting every condition but the period, after `m` months. -/
def candidate (m : Nat) : Situation :=
  { toAssociateProfessorAtUniversity := true, theological := false, monthsAsDocent := m, papers := 5,
    book := true, patentOrMethod := true, project := true, mentorship2 := true, begunUnderEarlierLaw := false }

/-- The witness: three years (36 months) as docent. -/
def witness : Situation := candidate 36

/-- Any time from half the period (30 months) to just under the full period (59 months) collides. -/
theorem collide_of_months {m : Nat} (h1 : 30 ≤ m) (h2 : m < 60) :
    Collide uskEarlyElection stateMinimum (candidate m) := by
  refine ⟨⟨⟨rfl, ⟨Nat.le_refl 5, Or.inl rfl, rfl, rfl⟩, ?_⟩, ?_⟩, ⟨⟨rfl, rfl⟩, fun e he => by cases he⟩,
    ⟨true⟩, rfl, ?_⟩
  · show 2 * m ≥ 60
    omega
  · intro e he
    simp [uskEarlyElection] at he
    subst he
    intro h; cases h
  · intro h
    have := (h rfl).1
    simp [candidate, docentPeriod] at this
    omega

theorem collide : Collide uskEarlyElection stateMinimum witness :=
  collide_of_months (by decide) (by decide)

theorem unsettled : ¬ Settled uskEarlyElection stateMinimum ∧ ¬ Settled stateMinimum uskEarlyElection :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A docent at a non-theological faculty of a university in the canton after three years as docent, meeting every
other condition of both laws: USK čl. 96 st. 2 allows the election to vanredni profesor (more than 50 % of the
five-year period served), state čl. 28 forbids it (one full period as docent is a minimum condition). Cantonal
against state law, no priority clause: genuine. -/
theorem conflict : GenuineConflict uskEarlyElection stateMinimum :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- After the full five-year period the state's conditions are met: no collision. -/
theorem no_collision_full_period : ¬ Collide uskEarlyElection stateMinimum (candidate 60) := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => ⟨Nat.le_refl _, by decide, rfl, Or.inl rfl, rfl⟩

/-- Before half of the period (29 months) the cantonal norm does not allow the election. -/
theorem no_collision_under_half : ¬ Collide uskEarlyElection stateMinimum (candidate 29) := by
  intro ⟨ha, _, _⟩
  exact absurd ha.1.2.2 (by decide)

/-- An election begun under the earlier law is excepted from the cantonal norm (čl. 139 st. 2). -/
theorem no_collision_old_procedure :
    ¬ Collide uskEarlyElection stateMinimum { witness with begunUnderEarlierLaw := true } := by
  intro ⟨ha, _, _⟩
  exact ha.2 _ (List.Mem.head _) rfl

end BihLaw.Findings.Bih0279CrossCheck
