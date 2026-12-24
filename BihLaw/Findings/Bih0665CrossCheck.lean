import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0665, cross-check (MH-1104)

Second formalization, written without reading `BihLaw.Findings.Bih0665` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1104 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (59/07 with 59/09) and
`corpus/canton-tuzlanski/zakon-o-visokom-obrazovanju/` (21/21 consolidated, with 5/22, 11/22, 16/22, 5/25, 14/25
applied by the project).

**The texts.**

* Okvirni zakon čl. 28: "Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj
  ustanovi su: … - vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih
  radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent
  ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa".
* Zakon TK čl. 80 st. 1 b): the same, "te mentorstvo/komentorstvo kandidata za stepen drugog ciklusa"; st. 6: "U slučaju
  da kandidat pri izboru u zvanje vanrednog, odnosno redovnog profesora, nije mogao ispuniti uslov
  mentorstvo/komentorstvo kandidata za drugi, odnosno treći ciklus studija u dva izborna perioda u zvanju docenta,
  odnosno vanrednog profesora, uvodi se ekvivalencija odnosno supstitucija mentorstva/komentorstva sa tri dodatna naučna
  rada odnosno kliničke studije za područje medicine i zdravstvenih nauka objavljena/e u priznatim publikacijama, u
  odnosu na minimalne uslove utvrđene zakonom."; čl. 77 st. 3: the same principle, without its measure.

**Reading.** The state conditions are minimal ("Minimalni uslovi") and joined; the law has no substitute for any of
them, so an election without mentoring is below the minimum. 'Nije mogao ispuniti' names no cause. It is an
open term the senate determines (`couldNotMentor`); the clearest case is a field with no second-cycle candidates in either
period. 'Uvodi se
ekvivalencija' lets the candidate be elected without mentoring, so it is a permission to elect. Three further papers over
the minimum of five make eight (clinical studies count as papers in medicine). The artistic titles (state čl. 29) have
no mentoring condition and are outside.

**Changed after the comparison.** The blind version (commit bc1da0b2b) wrote the inability as a fact of the situation (no
second-cycle candidate the person could have mentored). Whether that is what 'nije mogao' requires is itself a
determination, so it is now an `OpenTerm`, as in the first module. The doc comments of `papers`, `book` and
`originalSuccess` now count from the last election (state čl. 32, TK čl. 80 st. 3), not from the first election as
docent. Nothing else changed.

**The norms.** Both address the senate's decision on an election to associate professor (scientific-teaching title). The
conduct is whether the candidate is elected.

**Priority.** Different legal orders: *specialis* and *posterior* do not reach across them. Neither provision has a
clause giving way to the other. Okvirni zakon čl. 63 st. 1 binds the canton ("Zakoni Republike Srpske i kantonalni
zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona"), and st. 2 leaves to the cantons only
"pitanja … koja nisu regulirana ovim zakonom", which this one is not. Neither norm is settled: a genuine conflict.
Transitional rules (Okvirni zakon čl. 57 and 59, TK čl. 154 and 155) concern cases begun before the laws; the
witness is a present one.
-/

namespace BihLaw.Findings.Bih0665CrossCheck

open BihLaw

/-- An application for election to a scientific-teaching title at a university in Tuzlanski kanton. -/
structure Situation where
  /-- the election is to the scientific-teaching title of vanredni profesor -/
  toAssociateProfessor : Bool
  /-- election periods spent as docent -/
  docentPeriods : Nat
  /-- papers in recognised publications since the last election (in medicine and health sciences the clinical
  studies of čl. 80 st. 6 among them) -/
  papers : Nat
  /-- a book published since the last election -/
  book : Bool
  /-- "originalni stručni uspjeh kao što je projekat, patent ili originalni metod", since the last election -/
  originalSuccess : Bool
  /-- the candidate mentored a candidate for a second-cycle degree -/
  mentored : Bool
  /-- the candidate was co-mentor of one (enough for the canton's čl. 80 st. 1 b) -/
  coMentored : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

/-- The senate's decision. -/
inductive Conduct where
  | elect
  | refuse
  deriving DecidableEq, Repr

/-- The conditions both laws share: at least one period as docent, the book and the original success. -/
def SharedMinimum (s : Situation) : Prop :=
  1 ≤ s.docentPeriods ∧ s.book = true ∧ s.originalSuccess = true

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
    article }

/-- Okvirni zakon čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i
akademije." -/
def theologicalState : Exception Situation :=
  { source := okvirni "čl. 65", holds := fun s => s.theological = true }

/-- Zakon TK čl. 160 st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole." -/
def theologicalCanton : Exception Situation :=
  { source := tk "čl. 160 st. 1", holds := fun s => s.theological = true }

theorem not_theological {n : Norm Situation Conduct} {e : Exception Situation} {s : Situation}
    (hn : n.exceptions = [e]) (hs : n.scope s) (he : ¬ e.holds s) : n.applies s := by
  refine ⟨hs, ?_⟩
  rw [hn]
  intro x hx
  cases List.mem_singleton.mp hx
  exact he

/-- "nije mogao ispuniti uslov mentorstvo/komentorstvo" (Zakon TK čl. 80 st. 6). -/
def couldNotMentor : OpenTerm Situation :=
  { term := "nije mogao ispuniti uslov mentorstvo/komentorstvo"
    source := tk "čl. 80 st. 6"
    decidedBy := "the senate of the higher education institution deciding on the election"
    why := "the law does not say what must have prevented the candidate from mentoring" }

/-- Okvirni zakon čl. 28 al. 5: nobody is elected associate professor who does not meet every minimum condition,
"mentorstvo kandidata za stepen drugog ciklusa" among them. -/
def mentoringRequired : Norm Situation Conduct :=
  { source := okvirni "čl. 28"
    enacted := 20070815
    scope := fun s => s.toAssociateProfessor = true
    exceptions := [theologicalState]
    deontic := .duty fun s c => c = .elect → SharedMinimum s ∧ 5 ≤ s.papers ∧ s.mentored = true }

/-- Zakon TK čl. 80 st. 6 (with st. 1 b) and čl. 77 st. 3): the candidate who "nije mogao ispuniti uslov
mentorstvo/komentorstvo … u dva izborna perioda u zvanju docenta" may be elected with "tri dodatna naučna rada" over the
minimum, the other conditions being met. -/
def papersInstead : Norm Situation Conduct :=
  { source := tk "čl. 80 st. 6"
    scope := fun s => s.toAssociateProfessor = true ∧ s.mentored = false ∧ s.coMentored = false ∧
      2 ≤ s.docentPeriods ∧ SharedMinimum s ∧ 5 + 3 ≤ s.papers ∧ couldNotMentor.Holds s
    exceptions := [theologicalCanton]
    deontic := .permission fun _ c => c = .elect }

/-- A docent for two periods with eight papers, a book and a project, in a field with no second-cycle candidates. -/
def witness : Situation :=
  { toAssociateProfessor := true, docentPeriods := 2, papers := 8, book := true, originalSuccess := true
    mentored := false, coMentored := false, theological := false }

theorem collide (hd : Determined [couldNotMentor] witness) :
    Collide papersInstead mentoringRequired witness := by
  refine ⟨not_theological rfl ?_ ?_, not_theological rfl rfl ?_, .elect, rfl, ?_⟩
  · exact ⟨rfl, rfl, rfl, by decide, ⟨by decide, rfl, rfl⟩, by decide, hd _ (List.mem_singleton.mpr rfl)⟩
  · simp [theologicalCanton, witness]
  · simp [theologicalState, witness]
  · intro h
    have := (h rfl).2.2
    simp [witness] at this

theorem unsettled : ¬ Settled papersInstead mentoringRequired ∧ ¬ Settled mentoringRequired papersInstead :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a docent for two election periods, with eight papers, a book and an original project, had no second-cycle
candidate to mentor. If the senate determines that they could not mentor (the open term), the canton allows the election to associate professor; the state law's minimum conditions exclude
it. -/
theorem conflict (h : Determined [couldNotMentor] witness) :
    GenuineConflict papersInstead mentoringRequired :=
  ⟨witness, collide h, unsettled⟩

/-- Control: a candidate who has mentored needs no substitute; čl. 80 st. 6 does not apply. -/
theorem no_collide_when_mentored :
    ¬ Collide papersInstead mentoringRequired { witness with mentored := true } :=
  fun h => absurd h.1.1.2.1 (by decide)

/-- Control: with seven papers there is no substitution. -/
theorem no_collide_seven_papers :
    ¬ Collide papersInstead mentoringRequired { witness with papers := 7 } :=
  fun h => absurd h.1.1.2.2.2.2.2.1 (by decide)

end BihLaw.Findings.Bih0665CrossCheck
