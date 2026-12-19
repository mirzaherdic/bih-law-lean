import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0278, cross-check (MH-640)

Second formalization, written without reading `BihLaw.Findings.Bih0278` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-640 and the texts in
`corpus/canton-unsko-sanski/zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona/` (Službeni glasnik
Unsko-sanskog kantona 26/24, no amending law) and
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07 with 59/09
applied by the project; 59/09 changed only čl. 6 and čl. 61).

**The cantonal law.** Zakon o visokom obrazovanju na području USK (26/24):

* čl. 91 st. 1 tač. e: "za vanrednog profesora može biti biran kandidat koji: - ima proveden najmanje jedan
  izborni period u zvanju docenta, - ima najmanje pet naučnih radova iz oblasti za koju se bira, objavljenih u
  naučnim časopisima i zbornicima sa recenzijom nakon izbora u zvanje docenta, - ima objavljenu knjigu (naučnu
  knjigu ili univerzitetski udžbenik) ili patent, odnosno originalni metod …, nakon izbora u zvanje docenta, - ima
  učešće u najmanje jednom domaćem ili međunarodnom projektu nakon sticanja zvanja docenta, - ima mentorstvo
  kandidata za stepen drugog ciklusa;"
* čl. 91 st. 2: "Ukoliko kandidat za napredovanje u zvanje vanrednog ili redovnog profesora iz objektivnih razloga
  nije ispunio uslov mentorstvo na drugom ciklusu, onda je dužan objaviti još jedan rad u citatnim bazama, …"
* čl. 91 st. 3: "Objektivni razlozi za neispunjavanje uslova mentorstva iz stava (2) ovog člana su: a) ako na
  fakultetu nije organiziran studij drugog i trećeg ciklusa, odnosno postdiplomski studij; b) ako nijedan kandidat
  nije prijavio temu magistarskog ili doktorskog rada iz naučne oblasti za koju se vrši izbor; c) ako zbog broja
  kandidata u datom vremenskom periodu kandidat za izbor u određeno akademsko zvanje nije određen za mentora." A
  closed list of facts: no open term.
* čl. 2 tač. gg: "„naučni rad“ znači rad objavljen u priznatoj publikaciji"; tač. oo: a "priznata publikacija" is
  indexed in "relevantnim naučnim bazama"; tač. tt: those are "međunarodna referentna i citatna naučna baza".
* čl. 95 st. 2: only works, projects and mentorships "u vremenu od posljednjeg izbora" count.
* čl. 96 st. 1 tač. f: docent "na period od pet godina".
* čl. 139 st. 2: an election begun under the earlier regulations ends under them (`Exception`).
* čl. 1 st. 2: the law sets its principles and standards "u skladu sa relevantnim odredbama i principima
  Okvirnog zakona" — a statement of purpose, not a clause by which čl. 91 yields to the framework law.

**The state law.** Okvirni zakon o visokom obrazovanju u BiH (59/07, 59/09):

* čl. 28: "Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su:
  … - vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih radova
  objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent
  ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa;"
* čl. 27: the university awards the title vanredni profesor; čl. 33: docent for five years; čl. 32: only works
  "u vremenu od posljednjeg izbora" count.
* čl. 65: the law does not apply to theological faculties, higher theological schools and academies (a condition
  of the state norm's scope).
* čl. 63 st. 1: cantonal laws "uskladit će se s odredbama ovog zakona"; st. 2 leaves to the cantons only matters
  "koja nisu regulirana ovim zakonom". The minimum conditions are regulated.

**Readings.**

* "Minimalni uslovi" is a prohibition of electing a candidate who lacks any of them: whoever lacks the
  second-cycle mentorship may not be elected vanredni profesor. The state law states no substitute for it.
* Cantonal st. 2 read with st. 1: a candidate who for an objective reason of st. 3 has no second-cycle mentorship,
  and who has published one more paper in the citation databases, may be elected (it replaces the mentorship
  condition). That is what the claim says, and the only sense of "onda je dužan objaviti još jedan rad".
* The papers are counted since the election to docent (both laws: čl. 32 / čl. 95 st. 2). The witness has six,
  all in recognized publications indexed in citation databases, so it meets both laws' paper counts (five, and
  five plus one).
* The witness has a book, a patent and a project after the election to docent, so it meets the state law's
  "objavljena knjiga i originalni stručni uspjeh" and the cantonal "knjigu … ili patent" and "učešće u … projektu"
  on any reading of "kao što je projekat".

**The collision.** A docent at a (non-theological) faculty of a university in the canton, at the end of one full
five-year period, with six indexed papers, a book, a patent and a project, all since the election to docent, and
no second-cycle mentorship because the faculty runs no second-cycle study (čl. 91 st. 3 tač. a); an election to
vanredni profesor begun under the 2024 law. Cantonal čl. 91 st. 1 tač. e with st. 2 and 3 allows the election;
state čl. 28 forbids it (`conflict`).

**Priority.** Cantonal against state law; neither yields: genuine (`unsettled_of_order_ne`).

**Controls.** With the mentorship the state norm is met (`no_collision_with_mentorship`); without an objective
reason the cantonal norm does not allow the election (`no_collision_without_objective_reason`); without the extra
paper neither (`no_collision_without_extra_paper`); an election begun under the earlier law is excepted
(`no_collision_old_procedure`); at a theological faculty the state law does not apply (`no_collision_theological`).
-/

namespace BihLaw.Findings.Bih0278CrossCheck

open BihLaw

/-- An election of a docent to vanredni profesor at a university in the canton. Counts are since the election to
docent. -/
structure Situation where
  /-- the election is to the title vanredni profesor, at a university -/
  toAssociateProfessorAtUniversity : Bool
  /-- the faculty is a theological faculty, higher theological school or academy (state čl. 65) -/
  theological : Bool
  /-- years served as docent -/
  yearsAsDocent : Nat
  /-- scientific papers in the field, published in recognized publications indexed in citation databases -/
  indexedPapers : Nat
  /-- a published book (scientific book or university textbook) -/
  book : Bool
  /-- a patent or original method recognized as protected intellectual property -/
  patentOrMethod : Bool
  /-- participation in a domestic or international project -/
  project : Bool
  /-- mentorship of a candidate for the second-cycle degree -/
  mentorship2 : Bool
  /-- čl. 91 st. 3 tač. a: no second- and third-cycle (postgraduate) study organized at the faculty -/
  noSecondCycleAtFaculty : Bool
  /-- čl. 91 st. 3 tač. b: no candidate registered a master's or doctoral thesis topic in the field -/
  noTopicRegistered : Bool
  /-- čl. 91 st. 3 tač. c: because of the number of candidates the candidate was not assigned as mentor -/
  notAssignedMentor : Bool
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

/-- čl. 91 st. 3: an objective reason for not meeting the mentorship condition (closed list). -/
def objectiveReason (s : Situation) : Prop :=
  s.noSecondCycleAtFaculty = true ∨ s.noTopicRegistered = true ∨ s.notAssignedMentor = true

/-- USK čl. 91 st. 1 tač. e, the conditions other than the mentorship: one five-year period as docent (čl. 96
st. 1 tač. f), five papers, a book or a patent/original method, a project. -/
def uskOtherConditions (s : Situation) : Prop :=
  5 ≤ s.yearsAsDocent ∧ 5 ≤ s.indexedPapers ∧ (s.book = true ∨ s.patentOrMethod = true) ∧ s.project = true

/-- USK čl. 91 st. 2 and 3: no second-cycle mentorship for an objective reason, and one more paper in the
citation databases (six in all). -/
def uskSubstitute (s : Situation) : Prop :=
  s.mentorship2 = false ∧ objectiveReason s ∧ 6 ≤ s.indexedPapers

/-- USK čl. 91 st. 1 tač. e with st. 2 and 3. Conditions: an election to vanredni profesor at a university; the
other conditions of tač. e; the substitute for the mentorship (no mentorship for an objective reason, one more
indexed paper). Allows the election. Exception (čl. 139 st. 2): an election begun under the earlier regulations. -/
def uskElection : Norm Situation Conduct :=
  { source := uskSrc "čl. 91 st. 1 tač. e, st. 2, st. 3",
    scope := fun s => s.toAssociateProfessorAtUniversity = true ∧ uskOtherConditions s ∧ uskSubstitute s,
    exceptions := [{ source := uskSrc "čl. 139 st. 2", holds := fun s => s.begunUnderEarlierLaw = true }],
    deontic := .permission fun _ c => c.elect = true }

/-- State čl. 28, minimum conditions for vanredni profesor: one period as docent (five years, čl. 33), five papers
in recognized publications, a published book and an original professional achievement (project, patent or
method), all after the election to docent, and second-cycle mentorship. -/
def stateConditions (s : Situation) : Prop :=
  5 ≤ s.yearsAsDocent ∧ 5 ≤ s.indexedPapers ∧ s.book = true ∧
    (s.project = true ∨ s.patentOrMethod = true) ∧ s.mentorship2 = true

/-- State čl. 28 (with čl. 65). Conditions: an election to vanredni profesor at a university that is not a
theological faculty, school or academy. Duty: elect only a candidate who meets the minimum conditions. -/
def stateMinimum : Norm Situation Conduct :=
  { source := stateSrc "čl. 28",
    scope := fun s => s.toAssociateProfessorAtUniversity = true ∧ s.theological = false,
    deontic := .duty fun s c => c.elect = true → stateConditions s }

/-- The witness: a docent at a non-theological faculty that runs no second-cycle study, after five years as
docent, with six indexed papers, a book, a patent and a project since that election, no second-cycle mentorship;
an election to vanredni profesor begun under the 2024 law. -/
def witness : Situation :=
  { toAssociateProfessorAtUniversity := true, theological := false, yearsAsDocent := 5, indexedPapers := 6,
    book := true, patentOrMethod := true, project := true, mentorship2 := false,
    noSecondCycleAtFaculty := true, noTopicRegistered := false, notAssignedMentor := false,
    begunUnderEarlierLaw := false }

theorem usk_applies : uskElection.applies witness := by
  refine ⟨⟨rfl, ⟨by decide, by decide, Or.inl rfl, rfl⟩, ⟨rfl, Or.inl rfl, by decide⟩⟩, ?_⟩
  intro e he
  simp [uskElection] at he
  subst he
  intro h; cases h

theorem state_applies : stateMinimum.applies witness :=
  ⟨⟨rfl, rfl⟩, fun e he => by cases he⟩

theorem collide : Collide uskElection stateMinimum witness := by
  refine ⟨usk_applies, state_applies, ⟨true⟩, rfl, ?_⟩
  intro h
  have := (h rfl).2.2.2.2
  cases this

theorem unsettled : ¬ Settled uskElection stateMinimum ∧ ¬ Settled stateMinimum uskElection :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A docent at a non-theological faculty of a university in the canton that runs no second-cycle study, after
one full five-year period, with six indexed papers, a book, a patent and a project since that election, but no
second-cycle mentorship: USK čl. 91 st. 1 tač. e with st. 2 and 3 allows the election to vanredni profesor, state
čl. 28 forbids it (mentorship is a minimum condition). Cantonal against state law, no priority clause: genuine. -/
theorem conflict : GenuineConflict uskElection stateMinimum :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- With the second-cycle mentorship the state's conditions are met and the cantonal substitute does not apply. -/
theorem no_collision_with_mentorship :
    ¬ Collide uskElection stateMinimum { witness with mentorship2 := true } := by
  intro ⟨ha, _, _⟩
  exact absurd ha.1.2.2.1 (by decide)

/-- Without an objective reason of čl. 91 st. 3 the cantonal norm does not allow the election. -/
theorem no_collision_without_objective_reason :
    ¬ Collide uskElection stateMinimum { witness with noSecondCycleAtFaculty := false } := by
  intro ⟨ha, _, _⟩
  rcases ha.1.2.2.2.1 with h | h | h <;> cases h

/-- Without the extra indexed paper (five only) the cantonal norm does not allow the election. -/
theorem no_collision_without_extra_paper :
    ¬ Collide uskElection stateMinimum { witness with indexedPapers := 5 } := by
  intro ⟨ha, _, _⟩
  exact absurd ha.1.2.2.2.2 (by decide)

/-- An election begun under the earlier law is excepted from the cantonal norm (čl. 139 st. 2). -/
theorem no_collision_old_procedure :
    ¬ Collide uskElection stateMinimum { witness with begunUnderEarlierLaw := true } := by
  intro ⟨ha, _, _⟩
  exact ha.2 _ (List.Mem.head _) rfl

/-- At a theological faculty the state law does not apply (čl. 65). -/
theorem no_collision_theological :
    ¬ Collide uskElection stateMinimum { witness with theological := true } := by
  intro ⟨_, hb, _⟩
  exact absurd hb.1.2 (by decide)

end BihLaw.Findings.Bih0278CrossCheck
