import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0335, cross-check (MH-572)

Second formalization, written without reading `BihLaw.Findings.Bih0335` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09), čl. 28 st. 1: "Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na
visokoškolskoj ustanovi su: … vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te
najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni
uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo
kandidata za stepen drugog ciklusa; redovni profesor: proveden najmanje jedan izborni period u zvanju
vanrednog profesora, najmanje dvije objavljene knjige, najmanje osam naučnih radova objavljenih u priznatim
publikacijama, sve nakon sticanja zvanja vanrednog profesora, te uspješno mentorstvo kandidata za stepen
drugog i trećeg ciklusa." No substitute for the mentoring is written anywhere in the act. čl. 65 st. 1
excludes theological institutions.

**Brčko law.** Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko
distrikta BiH 21/24 (prečišćeni tekst), 4/26):

* čl. 121 st. 1 tač. e and f: the same minimum conditions as the Okvirni zakon, with "mentorstvo najmanje
  jednog kandidata za stepen drugog ciklusa studija" (vanredni) and "mentorstvo najmanje po jednog kandidata za
  stepen drugog i trećeg ciklusa studija" (redovni); st. 2: "Minimalni uslovi za izbor u naučno-nastavna
  zvanja propisani su odredbom člana 28 Okvirnog zakona o visokom obrazovanju u Bosni i Hercegovini …".
* čl. 135 st. 2: "U slučaju da kandidat pri izboru u zvanja iz objektivnih razloga nije mogao ispuniti uslov
  mentorstva za drugi, odnosno treći ciklus studija, uvodi se ekvivalencija, odnosno supstitucija mentorstva sa
  tri dodatna naučna rada objavljena u priznatim publikacijama, u odnosu na minimalne uslove utvrđene
  zakonom."
* čl. 135 st. 3: "Objektivni razlozi definiraju se statutom visokoškolske ustanove."
* čl. 163 st. 1: not for theological faculties, schools and academies.

*Reading.* St. 2 lets a candidate who for objective reasons could not mentor be elected with three papers more
than the minimum in place of the mentoring: a permission to elect without mentoring. "iz objektivnih razloga"
is an `OpenTerm`: the law gives no criteria and leaves them to each institution's statute (st. 3), applied by
the institution's election bodies (čl. 130–132); no statute is in `corpus/`. The theorem takes its
determination as a hypothesis. "u odnosu na minimalne uslove utvrđene zakonom" is read as: three papers above
the paper minimum of the title (5 + 3 for vanredni profesor), every other minimum condition still met.

**Statut Brčko distrikta BiH** (Službeni glasnik Brčko distrikta BiH 17/08, 39/09), čl. 1 st. 4: "Zakoni i
odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i
Hercegovine." Encoded as `outranks` on the state norm over Brčko norms: it decides which norm applies but does
not reconcile them. Brčko čl. 158 (the Okvirni zakon applies to questions the Brčko law does not regulate)
makes no norm yield.

**Conduct.** Whether the candidate is elected to the title.
-/

namespace BihLaw.Findings.Bih0335CrossCheck

open BihLaw

inductive Title where
  | vanredniProfesor
  | redovniProfesor
  | other
  deriving Repr, DecidableEq

/-- A decision on electing a candidate to a scientific-teaching title. -/
structure Situation where
  /-- a higher-education institution in BiH -/
  higherEducationInstitution : Bool
  /-- an institution under the Brčko law -/
  inBrcko : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, Brčko čl. 163) -/
  theological : Bool
  /-- the election is to a scientific-teaching title -/
  scientificTeaching : Bool
  /-- the title the election is for -/
  title : Title
  /-- at least one election period in the title just below -/
  periodInLowerTitle : Bool
  /-- scientific papers in recognized publications after election to the lower title -/
  papers : Nat
  /-- published books -/
  books : Nat
  /-- an original professional achievement such as a project, patent or original method -/
  originalAchievement : Bool
  /-- successful mentoring of a second-cycle candidate -/
  mentoredSecondCycle : Bool
  /-- successful mentoring of a third-cycle candidate -/
  mentoredThirdCycle : Bool
  deriving Repr, DecidableEq

structure Conduct where
  elect : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoBD (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65 st. 1", holds := fun s => s.theological = true }

def bdTheological : Exception Situation :=
  { source := zvoBD "čl. 163 st. 1", holds := fun s => s.theological = true }

/-- "iz objektivnih razloga nije mogao ispuniti uslov mentorstva" (Brčko čl. 135 st. 2). -/
def objectiveReasons : OpenTerm Situation :=
  { term := "iz objektivnih razloga nije mogao ispuniti uslov mentorstva",
    source := zvoBD "čl. 135 st. 2",
    decidedBy := "the higher-education institution: its statute defines the objective reasons (čl. 135 st. 3) and its election bodies (komisija, vijeće, senat; čl. 130–132) apply them",
    why := "the law gives no criteria for objective reasons and leaves them to each institution's statute" }

/-- The minimum conditions of Okvirni zakon čl. 28 st. 1, alineje 5 and 6. -/
def stateConditions (s : Situation) : Prop :=
  (s.title = .vanredniProfesor → s.periodInLowerTitle = true ∧ 5 ≤ s.papers ∧ 1 ≤ s.books ∧
      s.originalAchievement = true ∧ s.mentoredSecondCycle = true) ∧
  (s.title = .redovniProfesor → s.periodInLowerTitle = true ∧ 2 ≤ s.books ∧ 8 ≤ s.papers ∧
      s.mentoredSecondCycle = true ∧ s.mentoredThirdCycle = true)

/-- Okvirni zakon čl. 28 st. 1: no election to vanredni or redovni profesor without the minimum conditions,
mentoring included. Exception: čl. 65 st. 1. Priority over Brčko norms: Statut čl. 1 st. 4 (`outranks`). -/
def stateMinimum : Norm Situation Conduct :=
  { source := ozvo "čl. 28 st. 1",
    scope := fun s => s.higherEducationInstitution = true ∧ s.scientificTeaching = true ∧
      (s.title = .vanredniProfesor ∨ s.title = .redovniProfesor),
    exceptions := [stateTheological],
    outranks := fun src => src.jurisdiction = .brcko,
    deontic := .duty fun s c => c.elect = true → stateConditions s }

/-- The Brčko conditions with the substitution of čl. 135 st. 2: every condition of čl. 121 st. 1 tač. e
(vanredni) or f (redovni) except the mentoring, and three papers above the minimum in its place. -/
def bdSubstituted (s : Situation) : Prop :=
  (s.title = .vanredniProfesor ∧ s.periodInLowerTitle = true ∧ 5 + 3 ≤ s.papers ∧ 1 ≤ s.books ∧
      s.originalAchievement = true) ∨
  (s.title = .redovniProfesor ∧ s.periodInLowerTitle = true ∧ 2 ≤ s.books ∧ 8 + 3 ≤ s.papers)

/-- Brčko čl. 135 st. 2 and 3 with čl. 121 st. 1 tač. e, f: a candidate who "iz objektivnih razloga nije mogao
ispuniti uslov mentorstva" may be elected with "tri dodatna naučna rada" in place of the mentoring.
Conditions: a Brčko institution, an election to a scientific-teaching title, the objective reasons
(determined by the institution), the substituted conditions. Exception: čl. 163 st. 1. -/
def bdSubstitution : Norm Situation Conduct :=
  { source := zvoBD "čl. 135 st. 2, 3; čl. 121 st. 1 tač. e, f",
    scope := fun s => s.inBrcko = true ∧ s.higherEducationInstitution = true ∧
      s.scientificTeaching = true ∧ objectiveReasons.Holds s ∧ bdSubstituted s,
    exceptions := [bdTheological],
    deontic := .permission fun _ c => c.elect = true }

/-- A docent of a university in Brčko District applying for vanredni profesor: one period as docent, eight
papers after it (five plus three), a published book, an original professional achievement, and no mentored
second-cycle candidate. -/
def witness : Situation :=
  { higherEducationInstitution := true, inBrcko := true, theological := false, scientificTeaching := true,
    title := .vanredniProfesor, periodInLowerTitle := true, papers := 8, books := 1,
    originalAchievement := true, mentoredSecondCycle := false, mentoredThirdCycle := false }

theorem state_applies : stateMinimum.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [stateMinimum, List.mem_singleton] at he
  subst he
  simp [stateTheological, witness]

theorem bd_applies (h : Determined [objectiveReasons] witness) : bdSubstitution.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, h objectiveReasons (List.Mem.head _), Or.inl ⟨rfl, rfl, by decide, by decide, rfl⟩⟩,
    ?_⟩
  intro e he
  simp only [bdSubstitution, List.mem_singleton] at he
  subst he
  simp [bdTheological, witness]

/-- Electing the witness: allowed by Brčko čl. 135 st. 2, forbidden by Okvirni zakon čl. 28 st. 1 (no
mentoring). -/
theorem clash : Deontic.Clash bdSubstitution.deontic stateMinimum.deontic witness := by
  refine ⟨⟨true⟩, rfl, fun h => ?_⟩
  have := (h rfl).1 rfl
  exact absurd this.2.2.2.2 (by decide)

theorem unsettled : ¬ Settled bdSubstitution stateMinimum ∧ ¬ Settled stateMinimum bdSubstitution :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a candidate for vanredni profesor at a Brčko university who has not mentored a second-cycle
candidate and has eight papers. **If** the institution determines that objective reasons kept the candidate
from mentoring (the hypothesis), Brčko čl. 135 st. 2 allows the election and Okvirni zakon čl. 28 st. 1
forbids it. Different legal orders, neither yielding: genuine. -/
theorem conflict (h : Determined [objectiveReasons] witness) :
    GenuineConflict bdSubstitution stateMinimum :=
  ⟨witness, ⟨bd_applies h, state_applies, clash⟩, unsettled⟩

/-- Control: without the determination of objective reasons the Brčko substitution does not apply to a
candidate who simply did not mentor: its scope requires `objectiveReasons.Holds`. -/
theorem bd_needs_objective_reasons (s : Situation) (h : bdSubstitution.scope s) :
    objectiveReasons.Holds s :=
  h.2.2.2.1

end BihLaw.Findings.Bih0335CrossCheck
