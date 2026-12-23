import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0736: mentoring as a minimum condition for associate and full professor (Okvirni zakon o visokom obrazovanju čl. 28) vs three further papers in its place where no second or third cycle was organised in two election periods (Bosansko-podrinjski kanton Goražde Закон о високом образовању čl. 81 st. 6)

Formalized in MH-762.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 28: 'Minimalni uslovi za izbor akademskog osoblja u
naučnonastavna zvanja na visokoškolskoj ustanovi su: …'
* 'vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u
  priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod,
  sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa;'
* 'redovni profesor: proveden najmanje jedan izborni period u zvanju vanrednog profesora, najmanje dvije objavljene knjige,
  najmanje osam naučnih radova objavljenih u priznatim publikacijama, sve nakon sticanja zvanja vanrednog profesora, te
  uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa.'

Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26; one version, no amending act found;
the gazette prints the Serbian edition, in Cyrillic):
* čl. 81 st. 1 tač. а, б: the same minimum conditions as the framework, mentoring included.
* čl. 81 st. 6: 'У случају да кандидат при избору у звање ванредног, односно редовног професора, није могао испунити услов
  менторство кандидата за други, односно трећи циклус студија из разлога што у два изборна периода у звању доцента,
  односно ванредног професора није био организован други, односно трећи циклус студија, уводи се еквиваленција односно
  супституција менторства са три додатна научна рада објављена у признатим публикацијама, у односу на минималне услове
  утврђене законом.'
* čl. 78 st. 3: 'У случају да кандидат при избору у звања није могао испунити услов менторства за други, односно трећи циклус
  студија, уводи се еквиваленција, односно супституција менторства.'
* čl. 2 st. 1 tač. ии: mentoring for the two titles is 'успјешно менторство у другом и трећем циклусу студија, односно
  менторство остварено у поступку стицања научног степена магистра наука или доктора наука по предболоњском процесу'.
* čl. 155 st. 2: elections begun before the law came into force are finished under the earlier rules.

Modelling choices.
* Situation: a candidate for associate or full professor in a scientific-teaching title (the artistic titles of framework
  čl. 29 and BPK čl. 82 have no mentoring condition). Papers, books and achievement are those since the last election, so
  they count under every rule on what is taken into account (framework čl. 32, BPK čl. 81 st. 3).
* Conduct: whether the senate elects the candidate (`Bool`).
* Reading of the framework: 'minimalni uslovi' makes each listed condition necessary (as in the certified BIH-0278, BIH-0327
  and BIH-0335), so it forbids the election without the mentoring; it names no substitute.
* Reading of BPK čl. 81 st. 6: a permission to elect a candidate who meets the other minimum conditions and has three papers
  beyond the minimum number (8 for associate, 11 for full professor).
* The reason is a fact the law names ('из разлога што … није био организован'), so no open term is needed: unlike Tuzlanski
  kanton since 14/25 (BIH-0665) and Brčko ('iz objektivnih razloga', BIH-0335), nothing is left for the senate to evaluate.
* The pre-Bologna mentoring of BPK čl. 2 st. 1 tač. ии: whether the framework would count it is left open; both norms are
  written only for a candidate who has none.
* BPK čl. 78 st. 3 states the substitution without the reason or the papers. It is read as the general clause čl. 81 st. 6
  details; no wider permission is drawn from it, and the theorems rest on čl. 81 st. 6 alone.
* Theological institutions are outside the framework law (čl. 65 st. 1): an `Exception` of its norm. The BPK law has no such
  clause; its čl. 155 st. 2 is an `Exception` of the BPK norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0278, BIH-0280, BIH-0326 and BIH-0328). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0736

/-- The title the candidate applies for. -/
inductive Title where
  /-- 'vanredni profesor' (from docent). -/
  | associate
  /-- 'redovni profesor' (from associate professor). -/
  | full
  deriving Repr, DecidableEq

/-- A candidate for associate or full professor in Bosansko-podrinjski kanton Goražde. -/
structure Candidate where
  title : Title
  /-- Full election periods spent in the title below (docent, associate professor). -/
  periods : Nat
  /-- Scientific papers in recognised publications since the last election. -/
  papers : Nat
  /-- Published books since the last election. -/
  books : Nat
  /-- An original professional achievement (a project, patent or original method) since then. -/
  achievement : Bool
  /-- Has successfully mentored a candidate for the second-cycle degree. -/
  secondCycleMentored : Bool
  /-- Has successfully mentored a candidate for the third-cycle degree. -/
  thirdCycleMentored : Bool
  /-- Has mentored a pre-Bologna magistar or doctor of sciences (BPK čl. 2 st. 1 tač. ии). -/
  preBolognaMentored : Bool
  /-- A second cycle was organised at some time in the last two election periods. -/
  secondCycleOrganised : Bool
  /-- A third cycle was organised at some time in the last two election periods. -/
  thirdCycleOrganised : Bool
  /-- The election was begun before the BPK law came into force. -/
  begunBeforeLaw : Bool
  /-- The institution is a theological faculty or school. -/
  theological : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- BPK čl. 155 st. 2: 'Започети избор у звање наставника … према прописима који су важили до дана ступања на снагу овог
Закона окончаће се према тим прописима'. -/
def begunEarlier : Exception Candidate :=
  { source := bpkSource "čl. 155 st. 2", holds := fun s => s.begunBeforeLaw = true }

/-- Framework čl. 28, indent 5: 'vanredni profesor: … mentorstvo kandidata za stepen drugog ciklusa' among the 'minimalni
uslovi'.

Conditions encoded: a candidate for associate professor with no second-cycle (and no pre-Bologna) mentoring.
Exception: čl. 65. Compliant: the candidate is not elected. -/
def frameworkAssociate : Norm Candidate Bool :=
  { source := frameworkSource "čl. 28"
    scope := fun s => s.title = .associate ∧ s.secondCycleMentored = false ∧ s.preBolognaMentored = false
    exceptions := [frameworkTheological]
    deontic := .duty fun _ elected => elected = false }

/-- Framework čl. 28, indent 6: 'redovni profesor: … te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa'.

Conditions encoded: a candidate for full professor who lacks the second- or the third-cycle mentoring (and has no
pre-Bologna one). Exception: čl. 65. Compliant: the candidate is not elected. -/
def frameworkFull : Norm Candidate Bool :=
  { source := frameworkSource "čl. 28"
    scope := fun s => s.title = .full ∧ (s.secondCycleMentored = false ∨ s.thirdCycleMentored = false) ∧
      s.preBolognaMentored = false
    exceptions := [frameworkTheological]
    deontic := .duty fun _ elected => elected = false }

/-- BPK čl. 81 st. 6 with st. 1 tač. б, for associate professor.

Conditions encoded: two election periods as docent; no second-cycle (or pre-Bologna) mentoring; no second cycle organised in
those periods; a book and an original achievement; eight papers (the five of tač. б and three more).
Exception: čl. 155 st. 2. Allowed: election. -/
def bpkAssociate : Norm Candidate Bool :=
  { source := bpkSource "čl. 81 st. 6"
    scope := fun s => s.title = .associate ∧ 2 ≤ s.periods ∧ s.secondCycleMentored = false ∧
      s.preBolognaMentored = false ∧ s.secondCycleOrganised = false ∧ 1 ≤ s.books ∧ s.achievement = true ∧
      5 + 3 ≤ s.papers
    exceptions := [begunEarlier]
    deontic := .permission fun _ elected => elected = true }

/-- BPK čl. 81 st. 6 with st. 1 tač. а, for full professor.

Conditions encoded: two election periods as associate professor; the second-cycle mentoring done, the third-cycle one not
(nor a pre-Bologna one); no third cycle organised in those periods; two books; eleven papers (the eight of tač. а and three
more). Exception: čl. 155 st. 2. Allowed: election. -/
def bpkFull : Norm Candidate Bool :=
  { source := bpkSource "čl. 81 st. 6"
    scope := fun s => s.title = .full ∧ 2 ≤ s.periods ∧ s.secondCycleMentored = true ∧ s.thirdCycleMentored = false ∧
      s.preBolognaMentored = false ∧ s.thirdCycleOrganised = false ∧ 2 ≤ s.books ∧ 8 + 3 ≤ s.papers
    exceptions := [begunEarlier]
    deontic := .permission fun _ elected => elected = true }

/-- Witness: a docent at a university in the canton (a hypothetical case) re-elected once, at the end of the second period,
with eight papers, a book and a patent since the re-election; the institution organised no second cycle in either period,
and the docent has mentored nobody. The election is begun under the new law. -/
def witness : Candidate :=
  { title := .associate, periods := 2, papers := 8, books := 1, achievement := true,
    secondCycleMentored := false, thirdCycleMentored := false, preBolognaMentored := false,
    secondCycleOrganised := false, thirdCycleOrganised := false, begunBeforeLaw := false, theological := false }

/-- Witness for full professor: an associate professor re-elected once, with eleven papers and two books since the
re-election and second-cycle candidates mentored; no third cycle was organised in either period. -/
def witnessFull : Candidate :=
  { title := .full, periods := 2, papers := 11, books := 2, achievement := true,
    secondCycleMentored := true, thirdCycleMentored := false, preBolognaMentored := false,
    secondCycleOrganised := true, thirdCycleOrganised := false, begunBeforeLaw := false, theological := false }

/-- In the witness the BPK law lets the senate elect the docent associate professor with three further papers in place of
the mentoring; the framework makes the mentoring a minimum condition and forbids that election. Different legal orders and
no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkAssociate bpkAssociate := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩,
    ⟨⟨rfl, by decide, rfl, rfl, rfl, by decide, rfl, by decide⟩, ?_⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion

/-- The same collision for full professor, where no third cycle was organised. -/
theorem conflict_full : GenuineConflict frameworkFull bpkFull := by
  refine ⟨witnessFull, ⟨⟨⟨rfl, Or.inr rfl, rfl⟩, ?_⟩,
    ⟨⟨rfl, by decide, rfl, rfl, rfl, rfl, by decide, by decide⟩, ?_⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion

/-- Control: a docent who has mentored a second-cycle candidate is outside both norms. -/
theorem no_collision_with_mentoring :
    ¬ Collide frameworkAssociate bpkAssociate { witness with secondCycleMentored := true } := by
  intro ⟨⟨⟨_, h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: where a second cycle was organised the substitution is not open. -/
theorem no_collision_where_organised :
    ¬ Collide frameworkAssociate bpkAssociate { witness with secondCycleOrganised := true } := by
  intro ⟨_, ⟨⟨_, _, _, _, h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0736
