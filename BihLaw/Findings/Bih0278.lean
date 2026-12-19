import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0278: election of an associate professor in Unsko-sanski kanton without a second-cycle mentorship, an extra paper in citation databases replacing it for 'objective reasons' (Zakon o visokom obrazovanju na području Unsko-sanskog kantona čl. 91 st. 2, st. 3) vs mentorship of a second-cycle candidate as a minimum condition (Okvirni zakon o visokom obrazovanju čl. 28)

Formalized in MH-635, on the reading of 'minimalni uslovi' of the certified BIH-0327 (Republika Srpska) and BIH-0335
(Brčko, mentorship), and the binding force of the framework law taken by BIH-0277.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 28: 'Minimalni uslovi za
izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … - vanredni profesor: proveden najmanje
jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena
knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta,
mentorstvo kandidata za stepen drugog ciklusa;'. čl. 63 st. 1: cantonal higher education laws 'uskladit će se s
odredbama ovog zakona'. The framework makes no exception for a faculty without a second cycle.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24), čl. 91 st. 1
tač. e (associate professor): a full period as docent, 'najmanje pet naučnih radova … objavljenih u naučnim časopisima i
zbornicima sa recenzijom nakon izbora u zvanje docenta', a book or a patent, a project, 'mentorstvo kandidata za stepen
drugog ciklusa'. st. 2: 'Ukoliko kandidat za napredovanje u zvanje vanrednog ili redovnog profesora iz objektivnih razloga
nije ispunio uslov mentorstvo na drugom ciklusu, onda je dužan objaviti još jedan rad u citatnim bazama, …'. st. 3: the
objective reasons: 'a) ako na fakultetu nije organiziran studij drugog i trećeg ciklusa, odnosno postdiplomski studij;
b) ako nijedan kandidat nije prijavio temu magistarskog ili doktorskog rada iz naučne oblasti za koju se vrši izbor; c)
ako zbog broja kandidata u datom vremenskom periodu kandidat za izbor u određeno akademsko zvanje nije određen za
mentora.' čl. 79 st. 2 tač. h: the senate elects. Transitional čl. 139 st. 2 (an `Exception` of the cantonal permission).

Modelling choices.
* Situation: a docent of a university in the canton proposed for associate professor, with the conditions of both
  articles as fields, the three objective reasons of st. 3, and whether the extra paper of st. 2 is published.
* Conduct: whether the senate elects her associate professor (`Bool`).
* Reading of st. 2: it is part of the conditions for election ('kandidat za napredovanje u zvanje vanrednog …'); for a
  candidate who for an objective reason of st. 3 has no second-cycle mentorship, one more paper in citation databases
  takes the place of the mentorship among the conditions of st. 1 tač. e. Read otherwise (a duty with no effect on the
  election), st. 2 would say nothing. The cantonal permission therefore reads tač. e with the mentorship indent replaced
  by 'mentorship, or an objective reason and the extra paper'.
* Framework (BIH-0327, BIH-0335, certified): 'minimalni uslovi' makes each listed condition necessary, so the framework
  forbids electing an associate professor without a second-cycle mentorship. The witness has a book and a project, so
  the finding does not rest on how 'kao što je projekat, patent ili originalni metod' is read.
* Left out: st. 2's third-cycle substitute and the full professor (framework: second- and third-cycle mentorship; USK
  tač. f: third cycle only). The same reasoning reaches them; this module proves the associate-professor case.
* No open term: st. 3 lists the objective reasons as facts (no study organised, no thesis registered, not assigned).
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0278

/-- A docent of a university in Unsko-sanski kanton proposed for associate professor. -/
structure Candidate where
  /-- At least one election period served as docent. -/
  fullPeriodDocent : Bool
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
  /-- st. 3 tač. a: no second- and third-cycle (postgraduate) study is organised at the faculty. -/
  noSecondThirdCycleAtFaculty : Bool
  /-- st. 3 tač. b: no candidate registered a master's or doctoral thesis in the field of the election. -/
  noThesisRegistered : Bool
  /-- st. 3 tač. c: because of the number of candidates she was not assigned as mentor. -/
  notAssignedMentor : Bool
  /-- st. 2: one more paper published in citation databases, besides the papers of st. 1 tač. e. -/
  extraCitedPaper : Bool
  /-- The election procedure was begun under the rules in force before 26/24 (čl. 139 st. 2). -/
  begunUnderEarlierLaw : Bool
  deriving Repr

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
  c.fullPeriodDocent = true ∧ 5 ≤ c.papers ∧ c.book = true ∧ (c.project = true ∨ c.patent = true) ∧
    c.mentorship = true

instance (c : Candidate) : Decidable c.frameworkMinimum := by unfold Candidate.frameworkMinimum; infer_instance

/-- USK čl. 91 st. 3: one of the objective reasons. -/
def Candidate.objectiveReason (c : Candidate) : Prop :=
  c.noSecondThirdCycleAtFaculty = true ∨ c.noThesisRegistered = true ∨ c.notAssignedMentor = true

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

/-- USK čl. 91 st. 1 tač. e with st. 2 and st. 3: 'za vanrednog profesora može biti biran kandidat koji: …'; 'Ukoliko
kandidat za napredovanje u zvanje vanrednog … profesora iz objektivnih razloga nije ispunio uslov mentorstvo na drugom
ciklusu, onda je dužan objaviti još jedan rad u citatnim bazama'.

Conditions encoded: a full period as docent, at least five papers, a book or a patent, a project, and a second-cycle
mentorship or, for an objective reason of st. 3, one more paper in citation databases. Exception: an election begun
under the earlier law. Allowed: election. -/
def uskSubstitute : Norm Candidate Bool :=
  { source := uskSource "čl. 91 st. 2"
    scope := fun c => c.fullPeriodDocent = true ∧ 5 ≤ c.papers ∧ (c.book = true ∨ c.patent = true) ∧
      c.project = true ∧ (c.mentorship = true ∨ (c.objectiveReason ∧ c.extraCitedPaper = true))
    exceptions := [begunEarlier]
    deontic := .permission fun _ elected => elected = true }

/-- Witness: a docent of a faculty of the University of Bihać at which no second- or third-cycle study is organised
(a hypothetical faculty), has served her five-year period; since then she has published six reviewed papers (one of them, beyond
the five, in a journal indexed in citation databases), a university textbook, and took part in a domestic project. She
has mentored no master's thesis. The competition for associate professor is announced in 2026, under 26/24. -/
def witness : Candidate :=
  { fullPeriodDocent := true, papers := 6, book := true, patent := false, project := true, mentorship := false,
    noSecondThirdCycleAtFaculty := true, noThesisRegistered := false, notAssignedMentor := false,
    extraCitedPaper := true, begunUnderEarlierLaw := false }

theorem framework_applies : frameworkMinimum.applies witness :=
  Norm.applies_of_no_exceptions rfl (show ¬ witness.frameworkMinimum by decide)

theorem usk_applies : uskSubstitute.applies witness := by
  refine ⟨⟨rfl, by decide, Or.inl rfl, rfl, Or.inr ⟨Or.inl rfl, rfl⟩⟩, ?_⟩
  intro e he
  simp only [uskSubstitute, List.mem_singleton] at he
  subst he
  simp [begunEarlier, witness]

/-- In the witness both norms govern: no second cycle is organised at her faculty (st. 3 tač. a), so the extra
indexed paper takes the place of the mentorship and the cantonal law allows the senate to elect her associate
professor; the framework's minimum conditions require a second-cycle mentorship, so it forbids the election. Different
legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkMinimum uskSubstitute :=
  ⟨witness, ⟨framework_applies, usk_applies, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with a second-cycle mentorship the candidate meets the framework's minimum and nothing collides. -/
theorem no_collision_with_mentorship :
    ¬ Collide frameworkMinimum uskSubstitute { witness with mentorship := true } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h (by decide)

/-- Control: without an objective reason of st. 3, the extra paper does not replace the mentorship and the cantonal
permission does not reach her. -/
theorem no_collision_without_objective_reason :
    ¬ Collide frameworkMinimum uskSubstitute { witness with noSecondThirdCycleAtFaculty := false } := by
  intro ⟨_, ⟨⟨_, _, _, _, h⟩, _⟩, _⟩
  simp [witness, Candidate.objectiveReason] at h

/-- Control: an election begun under the earlier law is outside the cantonal permission (čl. 139 st. 2). -/
theorem no_collision_begunEarlier :
    ¬ Collide frameworkMinimum uskSubstitute { witness with begunUnderEarlierLaw := true } :=
  not_collide_of_defeated_right ⟨begunEarlier, by simp [uskSubstitute], rfl⟩

end BihLaw.Findings.Bih0278
