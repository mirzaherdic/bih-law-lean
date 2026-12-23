import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0665: mentoring as a minimum condition for associate professor (Okvirni zakon o visokom obrazovanju čl. 28) vs three further papers in its place for a candidate who could not mentor in two election periods (Tuzlanski kanton Zakon o visokom obrazovanju čl. 80 st. 6, čl. 77 st. 3)

Formalized in MH-734.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 28: 'Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj
ustanovi su: … vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih radova
objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent ili
originalni metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa; …'

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje,
5/22, 11/22, 16/22, 5/25, 14/25; the amending laws applied to the consolidated text):
* čl. 80 st. 1 tač. b: 'vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te namanje pet naučnih
  radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent
  ili originalni metod, sve nakon izbora u zvanje docenta te mentorstvo/komentorstvo kandidata za stepen drugog ciklusa;'
* čl. 80 st. 6: 'U slučaju da kandidat pri izboru u zvanje vanrednog, odnosno redovnog profesora, nije mogao ispuniti uslov
  mentorstvo/komentorstvo kandidata za drugi, odnosno treći ciklus studija u dva izborna perioda u zvanju docenta, odnosno
  vanrednog profesora, uvodi se ekvivalencija odnosno supstitucija mentorstva/komentorstva sa tri dodatna naučna rada
  odnosno kliničke studije za područje medicine i zdravstvenih nauka objavljena/e u priznatim publikacijama, u odnosu na
  minimalne uslove utvrđene zakonom.' (14/25 struck the reason 'iz razloga što nije bio organizovan drugi, odnosno treći
  ciklus studija'.)
* čl. 77 st. 3: the same substitution in general words.

Modelling choices.
* Situation: a docent applying for associate professor in a scientific-teaching title ('naučno-nastavno zvanje'; the
  artistic titles of framework čl. 29 and TK čl. 81 have no mentoring condition). Papers, book and achievement are those
  since the last election, so they count under every rule on what is taken into account (framework čl. 32, TK čl. 80 st. 3).
* Conduct: whether the senate elects the candidate (`Bool`).
* Reading of the framework: 'minimalni uslovi' makes each listed condition necessary (as in the certified BIH-0278,
  BIH-0327 and BIH-0335), so it forbids electing an associate professor without the mentoring; it names no substitute.
  Whether co-mentoring is mentoring there is left open: the norm is written only for a candidate with neither.
* Reading of TK čl. 80 st. 6: a permission to elect a candidate who meets the other minimum conditions and has three papers
  beyond the five. The clinical studies that may stand in for the papers in medicine are left out; that only narrows
  the permission.
* 'nije mogao ispuniti uslov' is an `OpenTerm`: since 14/25 the law no longer says what must have prevented the candidate,
  and the senate judges it. That no candidate was mentored in two periods is a fact and a field of its own.
* The full-professor case (third-cycle mentoring) rests on the same readings and is not formalized.
* Theological institutions are outside both laws (framework čl. 65 st. 1, TK čl. 160 st. 1): an `Exception` of each norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0278, BIH-0280, BIH-0326 and BIH-0328). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0665

/-- A docent applying for associate professor (a scientific-teaching title) in Tuzlanski kanton. -/
structure Candidate where
  /-- Full election periods spent as docent. -/
  periodsAsDocent : Nat
  /-- Scientific papers in recognised publications since the last election. -/
  papers : Nat
  /-- A published book since the last election. -/
  book : Bool
  /-- One of the named original professional achievements (a project, patent or original method) since then. -/
  achievement : Bool
  /-- Has mentored a candidate for the second-cycle degree. -/
  mentored : Bool
  /-- Has co-mentored a candidate for the second-cycle degree ('komentorstvo'). -/
  coMentored : Bool
  /-- The institution is a theological faculty or school. -/
  theological : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- TK čl. 160 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole.' -/
def tkTheological : Exception Candidate :=
  { source := tkSource "čl. 160 st. 1", holds := fun s => s.theological = true }

/-- 'nije mogao ispuniti uslov mentorstvo/komentorstvo' (TK čl. 80 st. 6). -/
def couldNotMentor : OpenTerm Candidate :=
  { term := "nije mogao ispuniti uslov mentorstvo/komentorstvo"
    source := tkSource "čl. 80 st. 6"
    decidedBy := "the senate of the higher education institution deciding on the election (čl. 63 st. 1 tač. g)"
    why := "since 14/25 the law does not say what must have prevented the candidate from mentoring" }

/-- Framework čl. 28, indent 5: 'vanredni profesor: … mentorstvo kandidata za stepen drugog ciklusa' among the 'minimalni
uslovi'.

Conditions encoded: a candidate for associate professor who has neither mentored nor co-mentored a second-cycle candidate.
Exception: čl. 65. Compliant: the candidate is not elected. -/
def frameworkMentoring : Norm Candidate Bool :=
  { source := frameworkSource "čl. 28"
    scope := fun s => s.mentored = false ∧ s.coMentored = false
    exceptions := [frameworkTheological]
    deontic := .duty fun _ elected => elected = false }

/-- TK čl. 80 st. 6 with st. 1 tač. b and čl. 77 st. 3.

Conditions encoded: two election periods as docent; no mentoring and no co-mentoring; the candidate could not meet that
condition (open term); a book and an original achievement; eight papers (the five of st. 1 tač. b and three more).
Exception: čl. 160 st. 1. Allowed: election. -/
def tkSubstitution : Norm Candidate Bool :=
  { source := tkSource "čl. 80 st. 6"
    scope := fun s => 2 ≤ s.periodsAsDocent ∧ s.mentored = false ∧ s.coMentored = false ∧ s.book = true ∧
      s.achievement = true ∧ 5 + 3 ≤ s.papers ∧ couldNotMentor.Holds s
    exceptions := [tkTheological]
    deontic := .permission fun _ elected => elected = true }

/-- Witness: a docent at a faculty of the University of Tuzla (a hypothetical case) re-elected once, at the end of the
second period, with eight papers, a book and a patent since the re-election and no second-cycle candidate mentored or
co-mentored. -/
def witness : Candidate :=
  { periodsAsDocent := 2, papers := 8, book := true, achievement := true, mentored := false, coMentored := false,
    theological := false }

theorem framework_applies : frameworkMentoring.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

theorem tk_applies (h : Determined [couldNotMentor] witness) : tkSubstitution.applies witness := by
  refine ⟨⟨by decide, rfl, rfl, rfl, rfl, by decide, h couldNotMentor (List.mem_singleton.mpr rfl)⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- In the witness, if the senate finds that the docent could not mentor, the TK law lets it elect the docent associate
professor with three further papers in place of the mentoring; the framework makes the mentoring a minimum condition and
forbids that election. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : Determined [couldNotMentor] witness) :
    GenuineConflict frameworkMentoring tkSubstitution :=
  ⟨witness, ⟨framework_applies, tk_applies h, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a docent who has mentored a second-cycle candidate is outside both norms. -/
theorem no_collision_with_mentoring :
    ¬ Collide frameworkMentoring tkSubstitution { witness with mentored := true } := by
  intro ⟨⟨⟨h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: after one period as docent the substitution is not open. -/
theorem no_collision_after_one_period :
    ¬ Collide frameworkMentoring tkSubstitution { witness with periodsAsDocent := 1 } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0665
