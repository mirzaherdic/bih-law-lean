import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0277: election of an associate professor in Unsko-sanski kanton with a patent or original method instead of a published book (Zakon o visokom obrazovanju na području Unsko-sanskog kantona čl. 91 st. 1 tač. e: 'knjigu … ili patent') vs a published book and an original achievement such as a patent (Okvirni zakon o visokom obrazovanju čl. 28)

Formalized in MH-633, on the reading of 'minimalni uslovi' of the certified BIH-0327 (Republika Srpska).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 28: 'Minimalni uslovi za
izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … - vanredni profesor: proveden najmanje
jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena
knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta,
mentorstvo kandidata za stepen drugog ciklusa;'. čl. 63 st. 1: cantonal higher education laws 'uskladit će se s
odredbama ovog zakona'; st. 2 leaves to the cantons only what the framework does not regulate.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24), čl. 91 st. 1
tač. e: 'za vanrednog profesora može biti biran kandidat koji: - ima proveden najmanje jedan izborni period u zvanju
docenta, - ima najmanje pet naučnih radova iz oblasti za koju se bira, objavljenih u naučnim časopisima i zbornicima sa
recenzijom nakon izbora u zvanje docenta, - ima objavljenu knjigu (naučnu knjigu ili univerzitetski udžbenik) ili
patent, odnosno originalni metod u odgovarajućoj naučnoj oblasti, priznat kao zaštićena intelektualna svojina, nakon
izbora u zvanje docenta, - ima učešće u najmanje jednom domaćem ili međunarodnom projektu nakon sticanja zvanja docenta,
- ima mentorstvo kandidata za stepen drugog ciklusa;'. čl. 79 st. 2 tač. h: the senate elects. Transitional čl. 139 st.
2: elections begun under the earlier rules finish under them (an `Exception` of the cantonal permission).

Modelling choices.
* Situation: a docent of a university in the canton proposed for associate professor, with the conditions both
  articles name as fields: a full election period as docent, the number of papers after it, a published book (a
  scientific book or a university textbook), a patent or original method recognised as protected intellectual property,
  a project, a second-cycle mentorship (all after the election as docent), and whether the election was begun under
  the earlier law.
* Conduct: whether the senate elects him associate professor (`Bool`).
* Reading (BIH-0327, certified): 'minimalni uslovi' in framework čl. 28 makes each listed condition necessary, so the
  framework forbids electing an associate professor without a published book. Its 'originalni stručni uspjeh kao što je
  projekat, patent ili originalni metod' is met by a project or a patent; the witness has both, so the finding does not
  rest on how that open list is read.
* The cantonal norm is a permission ('može biti biran'); 'ili patent, odnosno originalni metod' lets a patent stand for
  the book. Its st. 2 (extra papers for a missing mentorship) and čl. 96 st. 2 (early election) only widen it; they are
  left out, which only narrows the cantonal norm.
* No open term: the conditions are facts the commission reports.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0277

/-- A docent of a university in Unsko-sanski kanton proposed for associate professor. -/
structure Candidate where
  /-- At least one election period served as docent. -/
  fullPeriodDocent : Bool
  /-- Scientific papers published in recognised (reviewed) publications after the election as docent. -/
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

/-- Framework čl. 28: 'Minimalni uslovi za izbor … su: … - vanredni profesor: proveden najmanje jedan izborni period u
zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni
stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo
kandidata za stepen drugog ciklusa;'

Conditions encoded: a candidate for associate professor who does not meet every minimum condition. Compliant: he is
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

/-- USK čl. 91 st. 1 tač. e: 'za vanrednog profesora može biti biran kandidat koji: … ima objavljenu knjigu (naučnu
knjigu ili univerzitetski udžbenik) ili patent, odnosno originalni metod …'.

Conditions encoded: a full period as docent, at least five papers, a book or a patent, a project, a second-cycle
mentorship. Exception: an election begun under the earlier law. Allowed: election. -/
def uskAssociate : Norm Candidate Bool :=
  { source := uskSource "čl. 91 st. 1 tač. e"
    scope := fun c => c.fullPeriodDocent = true ∧ 5 ≤ c.papers ∧ (c.book = true ∨ c.patent = true) ∧
      c.project = true ∧ c.mentorship = true
    exceptions := [begunEarlier]
    deontic := .permission fun _ elected => elected = true }

/-- Witness: a docent of the Technical Faculty of the University of Bihać, elected docent in 2020 under the earlier
law, has served his five-year period; since then he has published six reviewed papers, holds a registered patent,
took part in an international project and mentored a master's thesis, but has published no book. The competition for
associate professor is announced in 2026, under 26/24. -/
def witness : Candidate :=
  { fullPeriodDocent := true, papers := 6, book := false, patent := true, project := true, mentorship := true,
    begunUnderEarlierLaw := false }

theorem framework_applies : frameworkMinimum.applies witness :=
  Norm.applies_of_no_exceptions rfl (show ¬ witness.frameworkMinimum by decide)

theorem usk_applies : uskAssociate.applies witness := by
  refine ⟨⟨rfl, by decide, Or.inr rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [uskAssociate, List.mem_singleton] at he
  subst he
  simp [begunEarlier, witness]

/-- In the witness both norms govern: the cantonal law allows the senate to elect him (the patent stands for the
book); the framework's minimum conditions require a published book besides an original achievement, so it forbids the
election. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkMinimum uskAssociate :=
  ⟨witness, ⟨framework_applies, usk_applies, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with a published book as well, the candidate meets the framework's minimum and nothing collides. -/
theorem no_collision_with_book :
    ¬ Collide frameworkMinimum uskAssociate { witness with book := true } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h (by decide)

/-- Control: an election begun under the earlier law is outside the cantonal permission (čl. 139 st. 2). -/
theorem no_collision_begunEarlier :
    ¬ Collide frameworkMinimum uskAssociate { witness with begunUnderEarlierLaw := true } :=
  not_collide_of_defeated_right ⟨begunEarlier, by simp [uskAssociate], rfl⟩

end BihLaw.Findings.Bih0277
