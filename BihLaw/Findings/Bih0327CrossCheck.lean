import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0327, cross-check (MH-572)

Second formalization, written without reading `BihLaw.Findings.Bih0327` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09), čl. 28 st. 1: "Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na
visokoškolskoj ustanovi su: …

* vanredni profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih radova
  objavljenih u priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat,
  patent ili originalni metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog
  ciklusa;
* redovni profesor: proveden najmanje jedan izborni period u zvanju vanrednog profesora, najmanje dvije
  objavljene knjige, najmanje osam naučnih radova objavljenih u priznatim publikacijama, sve nakon sticanja
  zvanja vanrednog profesora, te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa."

Minimum conditions: no one who lacks one of them may be elected (a duty on the electing body). The
conditions are joined ('te', 'i', commas): all are required. čl. 63 st. 1 binds the RS law to harmonize;
čl. 65 st. 1 excludes theological institutions.

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 81 st. 1
("Minimalni uslovi za izbor akademskog osoblja u naučno-nastavna … zvanja … na univerzitetu su:"):

* tač. 2 "za vanrednog profesora može biti biran kandidat koji ispunjava sljedeće uslove: 1. ima proveden
  najmanje jedan izborni period u zvanju docenta, 2. najmanje pet naučnih radova … nakon izbora u zvanje
  docenta, 3. ima najmanje jednu naučnu monografiju (sa ISBN brojem) … ili univerzitetski udžbenik …,
  4. dokazane nastavničke sposobnosti …, 5. je bio član komisije za odbranu master ili magistarskog rada ili
  doktorske disertacije, ili ima uspješno realizovano mentorstvo kandidata na drugom ili trećem ciklusu
  studija, 6. dokaz da je ostvario najmanje jedan od tri elementa iz člana 80. stav 2. ovog zakona";
* tač. 3 "za redovnog profesora može biti biran kandidat koji ispunjava sljedeće uslove: 1. ima proveden
  najmanje jedan izborni period u zvanju vanrednog profesora, 2. najmanje osam naučnih radova …, 3. ima
  citiranost naučnih radova, 4. ima dvije publikacije … koje se kategorišu kao naučna monografija ili
  univerzitetski udžbenik, 5. dokazane nastavničke sposobnosti …, 6. je bio član komisije za odbranu master,
  magistarskog ili doktorske disertacije, ili ima uspješno realizovano mentorstvo kandidata na drugom ili
  trećem ciklusu studija, 7. dokaz da je ostvario najmanje dva od tri elementa iz člana 80. stav 2.";
* čl. 80 st. 2: the three elements are "1) stručno-profesionalni doprinos …, 2) doprinos akademskoj i široj
  zajednici …, 3) saradnja sa drugim visokoškolskim … institucijama …";
* čl. 138 st. 3: "Odredbe ovog zakona koje se odnose na minimalne uslove za izbore u zvanja primjenjivaće se od
  dana stupanja na snagu Pravilnika iz člana 87. ovog zakona." That rulebook is in `corpus/` (Službeni glasnik
  Republike Srpske 69/23, 53/24; it repealed the first one, 2/22, čl. 40), so the condition holds today;
  it is still a field of the situation. čl. 138 st. 2 keeps the old conditions for persons who had spent more
  than half of their period when the rulebook took effect: the witness is not one of them.
* čl. 150 st. 1 excludes theological institutions.

"može biti biran kandidat koji ispunjava" is a permission: a candidate meeting the conditions may be elected.
The RS conditions are each necessary for it; the witness meets all of them.

**Collision.** A candidate for vanredni profesor who was a member of a master's defence committee but never
mentored a second-cycle candidate, and whose čl. 80 st. 2 element is a contribution to the academic community
(tač. 2), with no original professional achievement (project, patent or method): the RS law allows the
election, the Okvirni zakon forbids it. For a redovni profesor, mentoring at the second cycle only (RS: "na
drugom ili trećem ciklusu") against "drugog i trećeg ciklusa".

**Conduct.** Whether the candidate is elected to the title.
-/

namespace BihLaw.Findings.Bih0327CrossCheck

open BihLaw

inductive Title where
  | vanredniProfesor
  | redovniProfesor
  | other
  deriving Repr, DecidableEq

/-- A decision on electing a candidate to a scientific-teaching title at a university. -/
structure Situation where
  /-- a higher-education institution in BiH -/
  higherEducationInstitution : Bool
  /-- a university (RS čl. 81 st. 1 "na univerzitetu") -/
  university : Bool
  /-- an RS institution under the RS law -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, RS čl. 150) -/
  theological : Bool
  /-- the rulebook of RS čl. 87 is in force (RS čl. 138 st. 3) -/
  rsRulebookInForce : Bool
  /-- the candidate keeps the old conditions under RS čl. 138 st. 2 -/
  rsOldConditions : Bool
  /-- the title the election is for -/
  title : Title
  /-- the election is to a scientific-teaching title (naučnonastavno zvanje) -/
  scientificTeaching : Bool
  /-- at least one election period in the title just below (docent / vanredni profesor) -/
  periodInLowerTitle : Bool
  /-- scientific papers in recognized publications after election to the lower title -/
  papers : Nat
  /-- of which in journals or conferences of international importance, and in prominent international
  journals, as RS čl. 81 st. 1 tač. 2 al. 2 and tač. 3 al. 2 require -/
  rsInternationalPapersMet : Bool
  /-- published books (Okvirni zakon) -/
  books : Nat
  /-- scientific monographs or university textbooks with ISBN (RS) -/
  isbnPublications : Nat
  /-- an original professional achievement such as a project, patent or original method -/
  originalAchievement : Bool
  /-- proven teaching ability (RS al. 4 and 5) -/
  teachingAbility : Bool
  /-- the candidate's papers are cited (RS tač. 3 al. 3) -/
  cited : Bool
  /-- successful mentoring of a second-cycle candidate -/
  mentoredSecondCycle : Bool
  /-- successful mentoring of a third-cycle candidate -/
  mentoredThirdCycle : Bool
  /-- member of a committee for the defence of a master's or magister thesis or a doctoral dissertation -/
  defenceCommitteeMember : Bool
  /-- how many of the three elements of RS čl. 80 st. 2 the candidate has achieved -/
  rsElements : Nat
  deriving Repr, DecidableEq

structure Conduct where
  elect : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65 st. 1", holds := fun s => s.theological = true }

def rsTheological : Exception Situation :=
  { source := zvoRS "čl. 150 st. 1", holds := fun s => s.theological = true }

def rsOldRule : Exception Situation :=
  { source := zvoRS "čl. 138 st. 2", holds := fun s => s.rsOldConditions = true }

/-- The minimum conditions of Okvirni zakon čl. 28 st. 1 for the title (alineje 5 and 6). -/
def stateConditions (s : Situation) : Prop :=
  (s.title = .vanredniProfesor → s.periodInLowerTitle = true ∧ 5 ≤ s.papers ∧ 1 ≤ s.books ∧
      s.originalAchievement = true ∧ s.mentoredSecondCycle = true) ∧
  (s.title = .redovniProfesor → s.periodInLowerTitle = true ∧ 2 ≤ s.books ∧ 8 ≤ s.papers ∧
      s.mentoredSecondCycle = true ∧ s.mentoredThirdCycle = true)

/-- Okvirni zakon čl. 28 st. 1: an election to vanredni or redovni profesor (naučnonastavna zvanja "na
visokoškolskoj ustanovi") only if the minimum conditions are met. Exception: čl. 65 st. 1. -/
def stateMinimum : Norm Situation Conduct :=
  { source := ozvo "čl. 28 st. 1",
    scope := fun s => s.higherEducationInstitution = true ∧ s.scientificTeaching = true ∧
      (s.title = .vanredniProfesor ∨ s.title = .redovniProfesor),
    exceptions := [stateTheological],
    deontic := .duty fun s c => c.elect = true → stateConditions s }

/-- The conditions of RS čl. 81 st. 1 tač. 2 (vanredni profesor) and tač. 3 (redovni profesor). -/
def rsConditions (s : Situation) : Prop :=
  (s.title = .vanredniProfesor ∧ s.periodInLowerTitle = true ∧ 5 ≤ s.papers ∧
      s.rsInternationalPapersMet = true ∧ 1 ≤ s.isbnPublications ∧ s.teachingAbility = true ∧
      (s.defenceCommitteeMember = true ∨ s.mentoredSecondCycle = true ∨ s.mentoredThirdCycle = true) ∧
      1 ≤ s.rsElements) ∨
  (s.title = .redovniProfesor ∧ s.periodInLowerTitle = true ∧ 8 ≤ s.papers ∧
      s.rsInternationalPapersMet = true ∧ s.cited = true ∧ 2 ≤ s.isbnPublications ∧
      s.teachingAbility = true ∧
      (s.defenceCommitteeMember = true ∨ s.mentoredSecondCycle = true ∨ s.mentoredThirdCycle = true) ∧
      2 ≤ s.rsElements)

/-- RS čl. 81 st. 1 tač. 2 and 3: "može biti biran kandidat koji ispunjava sljedeće uslove". Conditions: an
RS university, an election to a scientific-teaching title, the minimum conditions applying (čl. 138 st. 3),
the candidate meeting them. Exceptions: čl. 150 st. 1, čl. 138 st. 2. -/
def rsMinimum : Norm Situation Conduct :=
  { source := zvoRS "čl. 81 st. 1 tač. 2, 3; čl. 80 st. 2; čl. 138 st. 3",
    scope := fun s => s.inRS = true ∧ s.higherEducationInstitution = true ∧ s.university = true ∧
      s.scientificTeaching = true ∧ s.rsRulebookInForce = true ∧ rsConditions s,
    exceptions := [rsTheological, rsOldRule],
    deontic := .permission fun _ c => c.elect = true }

/-- A docent of an RS university applying for vanredni profesor: one period as docent, five papers after it
meeting the international requirements, one monograph (a published book), proven teaching, member of a
master's defence committee but no mentoring, one čl. 80 st. 2 element (a contribution to the academic
community), no original professional achievement. -/
def witness : Situation :=
  { higherEducationInstitution := true, university := true, inRS := true, theological := false,
    rsRulebookInForce := true, rsOldConditions := false, title := .vanredniProfesor,
    scientificTeaching := true, periodInLowerTitle := true, papers := 5, rsInternationalPapersMet := true,
    books := 1, isbnPublications := 1, originalAchievement := false, teachingAbility := true,
    cited := false, mentoredSecondCycle := false, mentoredThirdCycle := false,
    defenceCommitteeMember := true, rsElements := 1 }

/-- A vanredni profesor of an RS university applying for redovni profesor who meets everything both laws ask
and has mentored at the second cycle only. -/
def witnessFull : Situation :=
  { higherEducationInstitution := true, university := true, inRS := true, theological := false,
    rsRulebookInForce := true, rsOldConditions := false, title := .redovniProfesor,
    scientificTeaching := true, periodInLowerTitle := true, papers := 8, rsInternationalPapersMet := true,
    books := 2, isbnPublications := 2, originalAchievement := true, teachingAbility := true,
    cited := true, mentoredSecondCycle := true, mentoredThirdCycle := false,
    defenceCommitteeMember := false, rsElements := 2 }

theorem state_applies (s : Situation) (h : stateMinimum.scope s) (ht : s.theological = false) :
    stateMinimum.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [stateMinimum, List.mem_singleton] at he
  subst he
  simp [stateTheological, ht]

theorem rs_applies (s : Situation) (h : rsMinimum.scope s) (ht : s.theological = false)
    (ho : s.rsOldConditions = false) : rsMinimum.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [rsMinimum, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with he | he <;> subst he
  · simp [rsTheological, ht]
  · simp [rsOldRule, ho]

/-- Electing the witness is allowed by RS čl. 81 st. 1 tač. 2 and forbidden by Okvirni zakon čl. 28 st. 1
(no mentoring, no original professional achievement). -/
theorem clash : Deontic.Clash rsMinimum.deontic stateMinimum.deontic witness := by
  refine ⟨⟨true⟩, rfl, fun h => ?_⟩
  have := (h rfl).1 rfl
  exact absurd this.2.2.2.2 (by decide)

theorem clash_full : Deontic.Clash rsMinimum.deontic stateMinimum.deontic witnessFull := by
  refine ⟨⟨true⟩, rfl, fun h => ?_⟩
  have := (h rfl).2 rfl
  exact absurd this.2.2.2.2 (by decide)

theorem unsettled : ¬ Settled rsMinimum stateMinimum ∧ ¬ Settled stateMinimum rsMinimum :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a candidate for vanredni profesor at an RS university who sat on a master's defence committee
but never mentored, and whose čl. 80 st. 2 element is a contribution to the community rather than an
original professional achievement. RS čl. 81 st. 1 tač. 2 allows the election; Okvirni zakon čl. 28 st. 1
requires mentoring of a second-cycle candidate and an original professional achievement. Different legal
orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict rsMinimum stateMinimum :=
  ⟨witness,
    ⟨rs_applies witness ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by decide)⟩ rfl rfl,
      state_applies witness ⟨rfl, rfl, Or.inl rfl⟩ rfl, clash⟩,
    unsettled⟩

/-- The redovni profesor case: mentoring at the second cycle only. -/
theorem conflict_full : GenuineConflictAt rsMinimum stateMinimum witnessFull :=
  ⟨⟨rs_applies witnessFull ⟨rfl, rfl, rfl, rfl, rfl, Or.inr (by decide)⟩ rfl rfl,
      state_applies witnessFull ⟨rfl, rfl, Or.inr rfl⟩ rfl, clash_full⟩,
    unsettled⟩

/-- Control: a candidate who also mentored a second-cycle candidate and has an original professional
achievement meets the Okvirni zakon too, so electing is lawful under both. -/
theorem no_clash_when_mentored :
    ¬ Deontic.Clash rsMinimum.deontic stateMinimum.deontic
      { witness with mentoredSecondCycle := true, originalAchievement := true } := by
  intro ⟨c, _, hn⟩
  apply hn
  intro _
  constructor
  · intro _; exact ⟨rfl, by decide, by decide, rfl, rfl⟩
  · intro h; cases h

end BihLaw.Findings.Bih0327CrossCheck
