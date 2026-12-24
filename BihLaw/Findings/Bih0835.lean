import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0835: at least one election period in the lower title (Okvirni zakon o visokom obrazovanju čl. 28) vs the right to be elected to the higher title after two thirds of the period (Kanton Sarajevo Zakon o visokom obrazovanju čl. 128)

Formalized in MH-816, in the shape of the certified BIH-0279 (Unsko-sanski kanton, half the period).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 28: 'Minimalni uslovi za
izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … - vanredni profesor: proveden najmanje
jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u priznatim publikacijama, objavljena
knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni metod, sve nakon izbora u zvanje docenta,
mentorstvo kandidata za stepen drugog ciklusa; - redovni profesor: proveden najmanje jedan izborni period u zvanju
vanrednog profesora, najmanje dvije objavljene knjige, najmanje osam naučnih radova objavljenih u priznatim publikacijama,
sve nakon sticanja zvanja vanrednog profesora, te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa.'
čl. 33 st. 1: 'docent na period od pet godina …'; 'vanredni profesor na period od šest godina …'.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; 28/25 did not touch these articles):
* čl. 112 st. 2 tač. e (associate professor): a full period as docent, 'minimalno pet naučnih radova objavljenih u priznatim
  publikacijama nakon izbora u zvanje docenta, od čega su dva naučna rada objavljena u publikacijama indeksiranim u
  relevantnim naučnim bazama, objavljena knjiga, originalni stručni uspjeh kao što je projekt, patent ili originalni metod te
  uspješno mentorstvo najmanje dva kandidata za stepen drugog ciklusa/integriranog studija odnosno ekvivalenta'; tač. f
  (full professor): a full period as associate professor, eight papers, four of them indexed, 'dvije objavljene knjige, dva
  originalna stručno-naučna djela', three successful second-cycle mentorships and one of the third cycle.
* čl. 112 st. 1, 3, 4, čl. 116: further criteria (teaching, internationalisation, contribution to society) in the
  institution's statute and guidelines. čl. 119 st. 1: only results since the last election count.
* čl. 117 st. 1 tač. e, f: the docent's period is five years, the associate professor's six.
* čl. 128: 'Član akademskog osoblja u zvanju docenta i vanrednog profesora ima pravo biti izabran u više zvanje i prije
  isteka perioda na koji je biran ukoliko je u zvanju na visokoškolskoj ustanovi u kojoj je biran u zvanje proveo dvije
  trećine izbornog perioda, ispunio sve uslove za izbor u više akademsko zvanje bez supstitucija u toku prethodnog izbornog
  perioda te ukoliko je realizirao više od propisanog broja radova za izbor u više zvanje i to za: a) vanrednog profesora u
  naučno-nastavnom zvanju dodatno objavio najmanje tri naučna rada u relevantnim naučnim bazama; b) redovnog profesora u
  naučno-nastavnom zvanju dodatno objavio najmanje četiri naučna rada u priznatim publikacijama u relevantnim naučnim
  bazama; …'

Modelling choices.
* Situation: a docent or associate professor at a university in the canton who applies for the next title: the whole months
  served at the institution, the works since the last election, and the further criteria. Both laws fix the periods at 60
  and 72 months; two thirds are 40 and 48.
* Conduct: whether the senate elects the candidate (`Bool`).
* **'sve uslove za izbor u više akademsko zvanje'** (čl. 128), read word for word, includes the full period of čl. 112
  st. 2; then the article would allow no election in the first period in the title (`literal_allows_nothing_early`), only
  one of a member already re-elected to it (MH-1148). Its own words settle it, as for BIH-0279: the other conditions, after
  two thirds.
* 'izborni period' in framework čl. 28 is the period for which staff are elected (čl. 33 'Period na koji se bira'), not the
  time actually served, which would empty the words 'najmanje jedan'.
* 'Minimalni uslovi' makes each listed condition necessary (BIH-0327, certified). The witnesses meet all the others.
* čl. 176 lets staff elected under the earlier law be elected once more under its conditions. It adds an option and takes
  none away, so it is no exception of the permission; the witnesses hold titles given under 36/22 and do not touch it.
* Artistic titles (umjetničko-nastavna zvanja, framework čl. 29, KS čl. 113) are outside the situation type.
* The framework does not bind theological faculties (čl. 65): an `Exception`. The KS law has no such clause.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide. Two legal orders, no clause by which either norm yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0835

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
  /-- Whole months served in the title held, at the institution that gave it. -/
  months : Nat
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

/-- The election period of the title held, in months: five years for a docent, six for an associate professor (framework
čl. 33 st. 1, KS čl. 117 st. 1 tač. e, f). -/
def Target.period : Target → Nat
  | .associate => 60
  | .full => 72

/-- The minimum conditions of framework čl. 28 for the title applied for. -/
def Candidate.frameworkMinimum (c : Candidate) : Prop :=
  c.target.period ≤ c.months ∧
    match c.target with
    | .associate => 5 ≤ c.papers ∧ 1 ≤ c.books ∧ 1 ≤ c.achievements ∧ 1 ≤ c.mentoredSecond
    | .full => 8 ≤ c.papers ∧ 2 ≤ c.books ∧ 1 ≤ c.mentoredSecond ∧ 1 ≤ c.mentoredThird

/-- The conditions of KS čl. 112 st. 2 tač. e, f other than the period, without substitutions, with the additional
indexed papers of čl. 128 tač. a (three) and b (four). -/
def Candidate.ksEarlyConditions (c : Candidate) : Prop :=
  c.otherCriteria = true ∧
    match c.target with
    | .associate => 5 + 3 ≤ c.papers ∧ 2 + 3 ≤ c.indexed ∧ 1 ≤ c.books ∧ 1 ≤ c.achievements ∧ 2 ≤ c.mentoredSecond
    | .full => 8 + 4 ≤ c.papers ∧ 4 + 4 ≤ c.indexed ∧ 2 ≤ c.books ∧ 2 ≤ c.achievements ∧ 3 ≤ c.mentoredSecond ∧
        1 ≤ c.mentoredThird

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

/-- KS čl. 128 (quoted above).

Conditions encoded: two thirds of the period served at the institution; every other condition of čl. 112 st. 2 without
substitutions; the additional indexed papers. Allowed: election. -/
def ksEarly : Norm Candidate Bool :=
  { source := ksSource "čl. 128"
    scope := fun c => 2 * c.target.period ≤ 3 * c.months ∧ c.ksEarlyConditions
    deontic := .permission fun _ elected => elected = true }

/-- The word-for-word reading of čl. 128: 'sve uslove', the full period of čl. 112 st. 2 included. -/
def ksEarlyLiteral : Norm Candidate Bool :=
  { ksEarly with
    scope := fun c => 2 * c.target.period ≤ 3 * c.months ∧ c.target.period ≤ c.months ∧ c.ksEarlyConditions }

/-- On the word-for-word reading čl. 128 reaches no candidate with less than one whole period in the title. -/
theorem literal_allows_nothing_early (c : Candidate) (h : c.months < c.target.period) : ¬ ksEarlyLiteral.scope c :=
  fun ⟨_, hp, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hp)

/-- Every candidate the KS law admits before the period ends is one the framework excludes. -/
theorem genuine_of_early {c : Candidate} (hm : c.months < c.target.period) (hk : ksEarly.scope c)
    (ht : c.theological = false) : GenuineConflictAt frameworkNorm ksEarly c :=
  ⟨⟨framework_applies (fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hm h.1)) ht,
    Norm.applies_of_no_exceptions rfl hk, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Witness: a docent of a faculty of the University of Sarajevo, elected on 1 October 2022 under 36/22 for five years,
who has served 40 months when elected in February 2026; since then eight papers, five of them indexed, a book, a patent,
two mentored master's theses, and the further criteria of the statute. -/
def witness : Candidate :=
  { target := .associate, months := 40, papers := 8, indexed := 5, books := 1, achievements := 1, mentoredSecond := 2,
    mentoredThird := 0, otherCriteria := true, theological := false }

/-- The witness in words: 40 of 60 months are two thirds and the candidate meets every other condition with three papers
to spare, so KS čl. 128 lets the senate elect the docent associate professor; framework čl. 28 requires at least one whole
election period as docent and forbids it. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkNorm ksEarly :=
  ⟨witness, genuine_of_early (by decide) ⟨by decide, rfl, by decide, by decide, by decide, by decide, by decide⟩ rfl⟩

/-- The same for an associate professor after four of six years (čl. 128 tač. b). -/
def witnessFull : Candidate :=
  { target := .full, months := 48, papers := 12, indexed := 8, books := 2, achievements := 2, mentoredSecond := 3,
    mentoredThird := 1, otherCriteria := true, theological := false }

theorem conflict_full : GenuineConflictAt frameworkNorm ksEarly witnessFull :=
  genuine_of_early (by decide)
    ⟨by decide, rfl, by decide, by decide, by decide, by decide, by decide, by decide⟩ rfl

/-- Control: after the full five years the candidate meets the framework's minimum and nothing collides. -/
theorem no_collision_after_full_period : ¬ Collide frameworkNorm ksEarly { witness with months := 60 } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h ⟨by decide, by decide, by decide, by decide, by decide⟩

/-- Control: before two thirds of the period the KS permission does not reach the candidate. -/
theorem no_collision_below_two_thirds : ¬ Collide frameworkNorm ksEarly { witness with months := 39 } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0835
