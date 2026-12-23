import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0836: book, original achievement and mentorships as minimum conditions for associate and full professor (Okvirni zakon o visokom obrazovanju čl. 28) vs their replacement by further papers, mentorships or achievements (Kanton Sarajevo Zakon o visokom obrazovanju čl. 127 st. 2)

Formalized in MH-816, on the reading of 'minimalni uslovi' of the certified BIH-0327, BIH-0277 and BIH-0335.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 28: 'Minimalni uslovi za
izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … - vanredni profesor: proveden najmanje
jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena
knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta,
mentorstvo kandidata za stepen drugog ciklusa; - redovni profesor: proveden najmanje jedan izborni period u zvanju
vanrednog profesora, najmanje dvije objavljene knjige, najmanje osam naučnih radova objavljenih u priznatim publikacijama,
sve nakon sticanja zvanja vanrednog profesora, te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa.'

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; 28/25 did not touch these articles):
* čl. 112 st. 2 tač. e (associate professor): a full period as docent, 'minimalno pet naučnih radova objavljenih u priznatim
  publikacijama nakon izbora u zvanje docenta, od čega su dva naučna rada objavljena u publikacijama indeksiranim u
  relevantnim naučnim bazama, objavljena knjiga, originalni stručni uspjeh kao što je projekt, patent ili originalni metod te
  uspješno mentorstvo najmanje dva kandidata za stepen drugog ciklusa/integriranog studija odnosno ekvivalenta'; tač. f
  (full professor): a full period as associate professor, eight papers, four of them indexed, 'dvije objavljene knjige, dva
  originalna stručno-naučna djela', three successful second-cycle mentorships and one of the third cycle.
* čl. 112 st. 1, 3, 4, čl. 116: further criteria (teaching, internationalisation, contribution to society) in the
  institution's statute and guidelines. čl. 119 st. 1: only results since the last election count.
* čl. 127 st. 2: 'U slučaju da kandidat pri izboru u akademsko zvanje nije ispunio neki od sljedećih uslova: objavljena
  knjiga, mentorstvo ili originalni stručni uspjeh kao što je projekt, patent ili originalni metod, navedeni uslov može biti
  zamijenjen ispunjavanjem drugih kriterija kako slijedi: a) knjiga se može zamijeniti s tri dodatna naučna rada objavljena u
  priznatim publikacijama u relevantnim naučnim bazama ili s tri originalna naučna uspjeha …; c) mentorstvo na trećem ciklusu
  studija se može zamijeniti s jedan dodatna naučna rada objavljena u priznatim publikacijama u relevantnim naučnim bazama
  dva dodatna mentorstva na drugom ciklusu; d) mentorstvo na drugom ciklusu studija može se zamijeniti s jednim dodatnim
  naučnim radom objavljenim u priznatoj publikaciji, odnosno, jednim javno predstavljenim umjetničkim radom u slučaju
  umjetničko-nastavnih zvanja i projekat, patent ili metod ili povećane administrativno-stručne obaveze …; f) originalni
  stručni uspjeh … se može zamijeniti s dva dodatna naučna rada objavljena u priznatoj publikaciji u relevantnim naučnim
  bazama ili s objavljenom knjigom.'
* čl. 127 st. 3: 'Objektivni razlozi i dodatne zamjene za naučne grane koje zbog specifičnosti istraživanja … imaju poseban
  način vrednovanja … preciznije će se utvrditi statutom visokoškolske ustanove.'

Modelling choices.
* Situation: a docent or associate professor at a university in the canton who applies for the next title: whether a full
  period was served, the works since the last election, and the further criteria.
* Conduct: whether the senate elects the candidate (`Bool`).
* 'Minimalni uslovi' makes each listed condition necessary (BIH-0327, certified) and the framework names no equivalent.
* The KS permission is one norm per substitution (`Substitution`), each for a candidate who meets every other condition of
  čl. 112 st. 2. Every substitute is encoded on its strictest reading, which only narrows the permission: the papers come on
  top of the prescribed number and are indexed; tač. c is printed without a conjunction ('jedan dodatna naučna rada … dva
  dodatna mentorstva'), so two indexed papers **and** two mentorships are asked; tač. d asks for one paper **and** one
  further project, patent or method for each missing mentorship, whatever 'odnosno … i … ili' joins. Tač. b (chapters
  for papers) and e (a project for a paper) are left out.
* Čl. 127 st. 3 speaks of 'objektivni razlozi', but st. 2 opens with the plain fact that the candidate 'nije ispunio' a
  condition and asks for no reason, and st. 3 leaves to the statute the reasons and additional substitutes for particular
  branches of science. It is read as no condition of st. 2. If it were one, the conflict would hold where the statute's
  reasons are met, as in BIH-0335.
* čl. 176 lets staff elected under the earlier law be elected once more under its conditions. It adds an option and takes
  none away, so it is no exception of the permission; the witnesses hold titles given under 36/22 and do not touch it.
* Artistic titles (umjetničko-nastavna zvanja, framework čl. 29, KS čl. 113) are outside the situation type.
* The framework does not bind theological faculties (čl. 65): an `Exception`. The KS law has no such clause.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide. Two legal orders, no clause by which either norm yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0836

/-- The title applied for, and with it the title held. -/
inductive Target where
  /-- A docent applies for associate professor. -/
  | associate
  /-- An associate professor applies for full professor. -/
  | full
  deriving Repr, DecidableEq

/-- A docent or associate professor at a university in Kanton Sarajevo who applies for the next title. -/
structure Candidate where
  target : Target
  /-- Has served at least one full election period in the title held. -/
  fullPeriod : Bool
  /-- Papers published in recognised publications since the last election. -/
  papers : Nat
  /-- Those of the papers published in publications indexed in the relevant databases. -/
  indexed : Nat
  /-- Published books since the last election. -/
  books : Nat
  /-- Original professional achievements (a project, patent or original method) since the last election. -/
  achievements : Nat
  /-- Successful second-cycle mentorships since the last election. -/
  mentoredSecond : Nat
  /-- Successful third-cycle mentorships since the last election. -/
  mentoredThird : Nat
  /-- Meets the further criteria of the statute and the guidelines (KS čl. 112 st. 1, 3, 4, čl. 116). -/
  otherCriteria : Bool
  /-- The institution is a theological faculty, school or academy (framework čl. 65). -/
  theological : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65", holds := fun c => c.theological = true }

/-- The minimum conditions of framework čl. 28 for the title applied for. -/
def Candidate.frameworkMinimum (c : Candidate) : Prop :=
  c.fullPeriod = true ∧
    match c.target with
    | .associate => 5 ≤ c.papers ∧ 1 ≤ c.books ∧ 1 ≤ c.achievements ∧ 1 ≤ c.mentoredSecond
    | .full => 8 ≤ c.papers ∧ 2 ≤ c.books ∧ 1 ≤ c.mentoredSecond ∧ 1 ≤ c.mentoredThird

/-- The numbers of KS čl. 112 st. 2 tač. e, f. -/
structure Numbers where
  papers : Nat
  indexed : Nat
  books : Nat
  achievements : Nat
  mentoredSecond : Nat
  mentoredThird : Nat

def Target.numbers : Target → Numbers
  | .associate => { papers := 5, indexed := 2, books := 1, achievements := 1, mentoredSecond := 2, mentoredThird := 0 }
  | .full => { papers := 8, indexed := 4, books := 2, achievements := 2, mentoredSecond := 3, mentoredThird := 1 }

/-- The substitutions of KS čl. 127 st. 2 modelled here. -/
inductive Substitution where
  /-- Tač. a: a missing book for three additional indexed papers. -/
  | book
  /-- Tač. c: the missing third-cycle mentorship for additional papers and second-cycle mentorships. -/
  | thirdCycle
  /-- Tač. d: missing second-cycle mentorships for an additional paper and achievement each. -/
  | secondCycle
  /-- Tač. f: a missing original achievement for two additional indexed papers. -/
  | achievement
  deriving Repr, DecidableEq

/-- The condition is missing and its substitute is met, on top of the prescribed numbers `n`; every other number of
čl. 112 st. 2 is met. -/
def Substitution.met (c : Candidate) (n : Numbers) : Substitution → Prop
  | .book => c.books + 1 = n.books ∧ n.papers + 3 ≤ c.papers ∧ n.indexed + 3 ≤ c.indexed ∧
      n.achievements ≤ c.achievements ∧ n.mentoredSecond ≤ c.mentoredSecond ∧ n.mentoredThird ≤ c.mentoredThird
  | .thirdCycle => c.mentoredThird + 1 = n.mentoredThird ∧ n.papers + 2 ≤ c.papers ∧ n.indexed + 2 ≤ c.indexed ∧
      n.books ≤ c.books ∧ n.achievements ≤ c.achievements ∧ n.mentoredSecond + 2 ≤ c.mentoredSecond
  | .secondCycle => ∃ missing, 1 ≤ missing ∧ c.mentoredSecond + missing = n.mentoredSecond ∧
      n.papers + missing ≤ c.papers ∧ n.indexed + missing ≤ c.indexed ∧ n.achievements + missing ≤ c.achievements ∧
      n.books ≤ c.books ∧ n.mentoredThird ≤ c.mentoredThird
  | .achievement => c.achievements + 1 = n.achievements ∧ n.papers + 2 ≤ c.papers ∧ n.indexed + 2 ≤ c.indexed ∧
      n.books ≤ c.books ∧ n.mentoredSecond ≤ c.mentoredSecond ∧ n.mentoredThird ≤ c.mentoredThird

def Substitution.article : Substitution → String
  | .book => "čl. 127 st. 2 tač. a"
  | .thirdCycle => "čl. 127 st. 2 tač. c"
  | .secondCycle => "čl. 127 st. 2 tač. d"
  | .achievement => "čl. 127 st. 2 tač. f"

/-- Framework čl. 28, indents 5 and 6 (quoted above).

Conditions encoded: a candidate for associate or full professor who does not meet every minimum condition. Exception:
čl. 65. Compliant: not elected. -/
def frameworkNorm : Norm Candidate Bool :=
  { source := frameworkSource "čl. 28"
    scope := fun c => ¬ c.frameworkMinimum
    exceptions := [frameworkTheological]
    deontic := .duty fun _ elected => elected = false }

theorem framework_applies {c : Candidate} (h : ¬ c.frameworkMinimum) (ht : c.theological = false) :
    frameworkNorm.applies c := by
  refine ⟨h, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  intro (h' : c.theological = true)
  exact Bool.noConfusion (ht.symm.trans h')

/-- KS čl. 127 st. 2, one of tač. a, c, d, f (quoted above), read with čl. 112 st. 2 tač. e, f.

Conditions encoded: a full period in the title held; the further criteria of the statute; the named condition missing and
replaced; every other number of čl. 112 st. 2 met. Allowed: election. -/
def ksSubstitution (r : Substitution) : Norm Candidate Bool :=
  { source := ksSource r.article
    scope := fun c => c.fullPeriod = true ∧ c.otherCriteria = true ∧ r.met c c.target.numbers
    deontic := .permission fun _ elected => elected = true }

/-- A candidate the KS law admits by a substitution and who misses a minimum condition of the framework is a genuine
conflict. -/
theorem genuine_of {r : Substitution} {c : Candidate} (hf : ¬ c.frameworkMinimum) (hk : (ksSubstitution r).scope c)
    (ht : c.theological = false) : GenuineConflictAt frameworkNorm (ksSubstitution r) c :=
  ⟨⟨framework_applies hf ht, Norm.applies_of_no_exceptions rfl hk, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by change Jurisdiction.state ≠ .canton "Sarajevo"; decide) (fun h => h) (fun h => h)⟩

/-- Witness: a docent of a faculty of the University of Sarajevo elected in October 2022 under 36/22 applies for associate
professor at the end of the five years; since then eight papers, five of them indexed, an original method, two mentored
master's theses, the further criteria of the statute, and no book. -/
def witness : Candidate :=
  { target := .associate, fullPeriod := true, papers := 8, indexed := 5, books := 0, achievements := 1,
    mentoredSecond := 2, mentoredThird := 0, otherCriteria := true, theological := false }

/-- The witness in words: three indexed papers beyond the five prescribed replace the book under KS čl. 127 st. 2 tač. a, so
the senate may elect the docent associate professor; framework čl. 28 makes a published book a minimum condition and
forbids it. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkNorm (ksSubstitution .book) :=
  ⟨witness, genuine_of (fun ⟨_, _, h, _⟩ => absurd h (by decide))
    ⟨rfl, rfl, rfl, by decide, by decide, by decide, by decide, by decide⟩ rfl⟩

/-- An associate professor with every condition for full professor but a third-cycle mentorship, two further indexed
papers and two further mentored master's theses (tač. c). The framework asks for successful mentorship at the third cycle. -/
theorem conflict_thirdCycle : GenuineConflict frameworkNorm (ksSubstitution .thirdCycle) :=
  ⟨{ target := .full, fullPeriod := true, papers := 10, indexed := 6, books := 2, achievements := 2,
     mentoredSecond := 5, mentoredThird := 0, otherCriteria := true, theological := false },
    genuine_of (fun ⟨_, _, _, _, h⟩ => absurd h (by decide))
      ⟨rfl, rfl, rfl, by decide, by decide, by decide, by decide, by decide⟩ rfl⟩

/-- A docent who has mentored no master's thesis, with two further indexed papers and two further achievements (tač. d).
The framework asks for second-cycle mentorship. -/
theorem conflict_secondCycle : GenuineConflict frameworkNorm (ksSubstitution .secondCycle) :=
  ⟨{ witness with papers := 7, indexed := 4, books := 1, achievements := 3, mentoredSecond := 0 },
    genuine_of (fun ⟨_, _, _, _, h⟩ => absurd h (by decide))
      ⟨rfl, rfl, 2, by decide, rfl, by decide, by decide, by decide, by decide, by decide⟩ rfl⟩

/-- A docent with no original professional achievement and two further indexed papers (tač. f). -/
theorem conflict_achievement : GenuineConflict frameworkNorm (ksSubstitution .achievement) :=
  ⟨{ witness with papers := 7, indexed := 4, books := 1, achievements := 0 },
    genuine_of (fun ⟨_, _, _, h, _⟩ => absurd h (by decide))
      ⟨rfl, rfl, rfl, by decide, by decide, by decide, by decide, by decide⟩ rfl⟩

/-- Control: with a book the docent meets the framework's minimum and nothing collides. -/
theorem no_collision_with_book (r : Substitution) :
    ¬ Collide frameworkNorm (ksSubstitution r) { witness with books := 1 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨rfl, by decide, by decide, by decide, by decide⟩

/-- Control: a second-cycle mentorship above the framework's one but below the KS number may be replaced without touching
the framework, which asks for no number. -/
theorem no_collision_one_mentorship :
    ¬ Collide frameworkNorm (ksSubstitution .secondCycle)
      { witness with papers := 6, indexed := 3, books := 1, achievements := 2, mentoredSecond := 1 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨rfl, by decide, by decide, by decide, by decide⟩

/-- Control: without the additional papers tač. a does not reach the candidate. -/
theorem no_collision_without_papers :
    ¬ Collide frameworkNorm (ksSubstitution .book) { witness with papers := 5, indexed := 2 } := by
  intro ⟨_, ⟨⟨_, _, _, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0836
