import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0279: election to associate professor in Unsko-sanski kanton after 50 % of the election period as docent (Zakon o visokom obrazovanju na području Unsko-sanskog kantona čl. 96 st. 2) vs at least one full election period as docent (Okvirni zakon o visokom obrazovanju čl. 28)

Formalized in MH-635, on the reading of 'minimalni uslovi' of the certified BIH-0327 and the binding force of the
framework law taken by BIH-0277 and BIH-0324.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 28: 'Minimalni uslovi za
izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … - vanredni profesor: proveden najmanje
jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena
knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta,
mentorstvo kandidata za stepen drugog ciklusa;'. čl. 33 st. 1: 'docent na period od pet godina s mogućnošću ponovnog
izbora'. čl. 63 st. 1: cantonal higher education laws 'uskladit će se s odredbama ovog zakona'.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24), čl. 96 st. 1
tač. f: 'docent i docent magistar – na period od pet godina s mogućnošću jednog ponovnog izbora'; st. 2: 'Sticanje prava na
izbor u viša zvanja (vanrednog i redovnog profesora) može se steći i prije predviđenog izbornog perioda, ukoliko kandidat
ispunjava sve uslove za izbor u odgovarajuće zvanje predviđene članom 91. stav (1) ovog Zakona, s tim da kandidat mora
provesti u zvanju iz kojeg se bira najmanje 50% izbornog perioda.' čl. 91 st. 1 tač. e (associate professor): a full
period as docent, five reviewed papers, 'objavljenu knjigu … ili patent, odnosno originalni metod', a project and a
second-cycle mentorship, all after the election as docent. čl. 79 st. 2 tač. h: the senate elects. Transitional čl. 139
st. 2: elections begun under the earlier rules finish under them (an `Exception` of the cantonal permission).

Modelling choices.
* Situation: a docent of a university in the canton proposed for associate professor: the whole months served as docent,
  the papers, book, patent, project and mentorship after the election as docent, and whether the election was begun under
  the earlier law. Both acts fix the docent's period at five years (framework čl. 33 st. 1, USK čl. 96 st. 1 tač. f), so
  a full period is 60 months and 50 % of it 30 months.
* Conduct: whether the senate elects her associate professor (`Bool`).
* **The reading of čl. 96 st. 2.** Read word for word, 'sve uslove … predviđene članom 91. stav (1)' include the full
  period of čl. 91 st. 1 tač. e; then st. 2 allows no election 'prije predviđenog izbornog perioda', the very case it
  names, and its proviso ('najmanje 50% izbornog perioda') could never bind (`literal_allows_nothing_early`). The
  paragraph's own words settle it: an election before the period ends, on the other conditions of čl. 91 st. 1, after
  at least half the period. That reading is encoded.
* Framework (BIH-0327, certified): 'minimalni uslovi' makes each listed condition necessary, so the framework forbids
  electing an associate professor before a full period as docent. The witness meets every other framework condition (a
  book and a project), so the finding does not rest on how the open list 'kao što je projekat, patent ili originalni
  metod' is read.
* Full professor (the same st. 2 against framework čl. 28's period as associate professor) is not modelled; it differs
  only in the period (six years, 36 months).
* No open term: the months and the works are facts the commission reports.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0279

/-- A docent of a university in Unsko-sanski kanton proposed for associate professor. -/
structure Candidate where
  /-- Whole months served as docent. -/
  monthsAsDocent : Nat
  /-- Scientific papers published in reviewed (recognised) publications after the election as docent. -/
  papers : Nat
  /-- A published book (scientific book or university textbook) after the election as docent. -/
  book : Bool
  /-- A patent or original method recognised as protected intellectual property, after the election as docent. -/
  patent : Bool
  /-- Participation in a domestic or international project after the election as docent. -/
  project : Bool
  /-- Mentorship of a candidate for the second-cycle degree. -/
  mentorship : Bool
  /-- The election procedure was begun under the rules in force before 26/24 (čl. 139 st. 2). -/
  begunUnderEarlierLaw : Bool
  deriving Repr

/-- The docent's election period in months: five years in both acts (framework čl. 33 st. 1, USK čl. 96 st. 1 tač. f). -/
def docentPeriodMonths : Nat := 60

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- The framework's minimum conditions for associate professor (čl. 28, indent 5). -/
def Candidate.frameworkMinimum (c : Candidate) : Prop :=
  docentPeriodMonths ≤ c.monthsAsDocent ∧ 5 ≤ c.papers ∧ c.book = true ∧ (c.project = true ∨ c.patent = true) ∧
    c.mentorship = true

instance (c : Candidate) : Decidable c.frameworkMinimum := by unfold Candidate.frameworkMinimum; infer_instance

/-- The conditions of USK čl. 91 st. 1 tač. e other than the full period as docent. -/
def Candidate.uskOtherConditions (c : Candidate) : Prop :=
  5 ≤ c.papers ∧ (c.book = true ∨ c.patent = true) ∧ c.project = true ∧ c.mentorship = true

/-- Framework čl. 28: 'Minimalni uslovi za izbor … su: … - vanredni profesor: proveden najmanje jedan izborni period u
zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni
stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo
kandidata za stepen drugog ciklusa;'

Conditions encoded: a candidate for associate professor who does not meet every minimum condition. Compliant: she is
not elected. -/
def frameworkMinimum : Norm Candidate Bool :=
  { source := frameworkSource "čl. 28"
    scope := fun c => ¬ c.frameworkMinimum
    deontic := .duty fun _ elected => elected = false }

/-- USK čl. 139 st. 2: 'Započeti izbor u zvanje nastavnika, saradnika i profesora emeritusa prema propisima koji su
važili do dana stupanja na snagu ovog Zakona okončat će se prema tim propisima …'. -/
def begunEarlier : Exception Candidate :=
  { source := uskSource "čl. 139 st. 2"
    holds := fun c => c.begunUnderEarlierLaw = true }

/-- USK čl. 96 st. 2: 'Sticanje prava na izbor u viša zvanja (vanrednog i redovnog profesora) može se steći i prije
predviđenog izbornog perioda, ukoliko kandidat ispunjava sve uslove za izbor u odgovarajuće zvanje predviđene članom 91.
stav (1) ovog Zakona, s tim da kandidat mora provesti u zvanju iz kojeg se bira najmanje 50% izbornog perioda.'

Conditions encoded (the paragraph's reading, see the module doc): at least 50 % of the docent's period served, and the
other conditions of čl. 91 st. 1 tač. e (five papers, a book or a patent, a project, a second-cycle mentorship).
Exception: an election begun under the earlier law. Allowed: election. -/
def uskEarly : Norm Candidate Bool :=
  { source := uskSource "čl. 96 st. 2"
    scope := fun c => docentPeriodMonths ≤ 2 * c.monthsAsDocent ∧ c.uskOtherConditions
    exceptions := [begunEarlier]
    deontic := .permission fun _ elected => elected = true }

/-- The word-for-word reading of čl. 96 st. 2: all conditions of čl. 91 st. 1 tač. e, the full period included. -/
def uskEarlyLiteral : Norm Candidate Bool :=
  { uskEarly with
    scope := fun c => docentPeriodMonths ≤ 2 * c.monthsAsDocent ∧ docentPeriodMonths ≤ c.monthsAsDocent ∧
      c.uskOtherConditions }

/-- On the word-for-word reading čl. 96 st. 2 reaches no candidate 'prije predviđenog izbornog perioda', the only case
it speaks of: that reading leaves the paragraph without effect, and so is not the one encoded. -/
theorem literal_allows_nothing_early (c : Candidate) (h : c.monthsAsDocent < docentPeriodMonths) :
    ¬ uskEarlyLiteral.scope c :=
  fun ⟨_, hp, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hp)

/-- Witness: a docent of a faculty of the University of Bihać (a hypothetical case), elected docent in March 2023 for five
years, has served three years (36 months) when the competition for associate professor is announced in March 2026 under
26/24; since her election she has published seven reviewed papers and a university textbook, took part in a domestic
project and mentored a master's thesis. -/
def witness : Candidate :=
  { monthsAsDocent := 36, papers := 7, book := true, patent := false, project := true, mentorship := true,
    begunUnderEarlierLaw := false }

theorem framework_applies : frameworkMinimum.applies witness :=
  Norm.applies_of_no_exceptions rfl (show ¬ witness.frameworkMinimum by decide)

theorem usk_applies : uskEarly.applies witness := by
  refine ⟨⟨by decide, by decide, Or.inl rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [uskEarly, List.mem_singleton] at he
  subst he
  simp [begunEarlier, witness]

/-- In the witness both norms govern: three of the docent's five years served is more than half the period, and she
meets every other condition of čl. 91 st. 1 tač. e, so the cantonal law allows the senate to elect her associate
professor; the framework's minimum conditions require a full election period as docent, so it forbids the election.
Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkMinimum uskEarly :=
  ⟨witness, ⟨framework_applies, usk_applies, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after the full five years the candidate meets the framework's minimum and nothing collides. -/
theorem no_collision_after_full_period :
    ¬ Collide frameworkMinimum uskEarly { witness with monthsAsDocent := 60 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h (by decide)

/-- Control: below half the period (two years) the cantonal permission does not reach her. -/
theorem no_collision_below_half :
    ¬ Collide frameworkMinimum uskEarly { witness with monthsAsDocent := 24 } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: an election begun under the earlier law is outside the cantonal permission (čl. 139 st. 2). -/
theorem no_collision_begunEarlier :
    ¬ Collide frameworkMinimum uskEarly { witness with begunUnderEarlierLaw := true } :=
  not_collide_of_defeated_right ⟨begunEarlier, by simp [uskEarly], rfl⟩

end BihLaw.Findings.Bih0279
