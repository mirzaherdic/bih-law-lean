import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0327: mentoring as a minimum condition for associate and full professor (Okvirni zakon o visokom obrazovanju čl. 28 st. 1) vs membership of a defence committee, or mentoring at the second or the third cycle, as enough (RS Zakon o visokom obrazovanju čl. 81 st. 1 tač. 2 podtač. 5, tač. 3 podtač. 6)

Formalized in MH-562.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 28 st. 1:
'Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: … vanredni
profesor: proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih radova objavljenih u
priznatim publikacijama, objavljena knjiga i originalni stručni uspjeh kao što je projekat, patent ili originalni
metod, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa; … redovni profesor: proveden
najmanje jedan izborni period u zvanju vanrednog profesora, najmanje dvije objavljene knjige, najmanje osam naučnih
radova objavljenih u priznatim publikacijama, sve nakon sticanja zvanja vanrednog profesora, te uspješno mentorstvo
kandidata za stepen drugog i trećeg ciklusa.' Text: 59/07 with 59/09 applied by hand (59/09 changed only čl. 6 and
čl. 61).

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 81 st. 1 tač. 2: 'za vanrednog
profesora može biti biran kandidat koji ispunjava sljedeće uslove: 1. ima proveden najmanje jedan izborni period u
zvanju docenta, 2. najmanje pet naučnih radova … od kojih je jedan naučni rad u naučnom časopisu međunarodnog značaja
ili naučnom skupu međunarodnog značaja i najmanje jedan naučni rad objavljen u istaknutom naučnom časopisu
međunarodnog značaja, nakon izbora u zvanje docenta, 3. ima najmanje jednu naučnu monografiju (sa ISBN brojem) … ili
univerzitetski udžbenik (sa ISBN brojem), 4. dokazane nastavničke sposobnosti …, 5. je bio član komisije za odbranu
master ili magistarskog rada ili doktorske disertacije, ili ima uspješno realizovano mentorstvo kandidata na drugom
ili trećem ciklusu studija, 6. dokaz da je ostvario najmanje jedan od tri elementa iz člana 80. stav 2. ovog
zakona;'. Tač. 3 (full professor): one term as associate professor, eight papers after it (two in international and
one in a leading international journal), citations, two monographs or textbooks, teaching ability, podtač. 6 as
podtač. 5 above, and two of the three elements of čl. 80 st. 2. čl. 95 st. 3: the senate decides the election.
čl. 138 st. 3: 'Odredbe ovog zakona koje se odnose na minimalne uslove za izbore u zvanja primjenjivaće se od dana
stupanja na snagu Pravilnika iz člana 87. ovog zakona.' čl. 138 st. 2: persons who had served more than half of
their term when that rulebook entered into force may be elected on the earlier conditions.

The rulebook of čl. 87 (Pravilnik o uslovima za izbor u naučno-nastavna, umjetničko-nastavna, nastavna i saradnička
zvanja, Službeni glasnik Republike Srpske 69/23, 53/24) entered into force on 10. 8. 2023 (čl. 41: the eighth day
after publication on 2. 8. 2023); it replaced the first rulebook 2/22 (čl. 40). Its čl. 8 tač. 5 and čl. 9 tač. 6
repeat the committee alternative word for word, and its čl. 3 requires the conditions of the law and of the rulebook
together, so the rulebook does not narrow the permission.

Modelling choices.
* Situation: a docent (or associate professor) of a university in Republika Srpska who applies for the next title; the
  fields are the conditions both articles name, and the dates čl. 138 makes relevant.
* Conduct: whether the senate elects him (`Bool`).
* Reading: 'minimalni uslovi' in framework čl. 28 st. 1 makes each listed condition necessary for the election, so the
  framework forbids electing an associate professor who has mentored no second-cycle candidate, and a full professor
  who has not successfully mentored both a second- and a third-cycle candidate. Only the mentoring condition is
  encoded; the other minimum conditions are separate prohibitions this finding does not rest on.
* The RS article is a permission ('može biti biran'). Its conditions are all encoded. čl. 138 st. 3 and st. 2 are
  written as exceptions: the permission does not govern an election before 10. 8. 2023, nor a candidate čl. 138
  st. 2 sends to the earlier conditions. (If the first rulebook 2/22 is the rulebook čl. 138 meant, the day is
  earlier; the witness is dated after both.)
* Binding force: framework čl. 63 st. 1. Whether the State could bind the entities in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms, so no reconciling
  priority rule applies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0327

/-- The title the candidate applies for. -/
inductive Title where
  | associateProfessor
  | fullProfessor
  deriving Repr, DecidableEq

/-- A candidate for election to associate or full professor at a university in Republika Srpska. -/
structure Candidate where
  /-- The title he applies for. -/
  title : Title
  /-- He has spent at least one term in the title below (docent, or associate professor). -/
  termInLowerTitle : Bool
  /-- Scientific papers of the field published in reviewed journals, proceedings or other scientific publications
  after his election to the title below. -/
  papers : Nat
  /-- Of these, papers in a journal or at a conference of international significance. -/
  internationalPapers : Nat
  /-- Of these, papers in a leading journal of international significance. -/
  leadingPapers : Nat
  /-- His papers are cited ('ima citiranost naučnih radova'). -/
  cited : Bool
  /-- Scientific monographs or university textbooks with an ISBN in the field. -/
  books : Nat
  /-- Proven teaching ability (the institution's positive evaluation or positive student surveys). -/
  teaching : Bool
  /-- He has been a member of a committee for the defence of a master's or magister's thesis or a doctoral
  dissertation. -/
  committeeMember : Bool
  /-- He has (successfully) mentored a candidate for the second-cycle degree. -/
  mentoredSecond : Bool
  /-- He has (successfully) mentored a candidate for the third-cycle degree. -/
  mentoredThird : Bool
  /-- How many of the three elements of RS čl. 80 st. 2 he has achieved. -/
  elements : Nat
  /-- The day of the senate's decision, as `YYYYMMDD`. -/
  decisionDate : Nat
  /-- He had served more than half of his term when the rulebook of čl. 87 entered into force (čl. 138 st. 2). -/
  overHalfAtRulebook : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- The day the rulebook of RS čl. 87 (69/23) entered into force: 10. 8. 2023. -/
def rulebookInForce : Nat := 20230810

/-- Framework čl. 28 st. 1, indent 5: 'vanredni profesor: … mentorstvo kandidata za stepen drugog ciklusa'.

Conditions encoded: an election to associate professor of a candidate who has mentored no second-cycle candidate.
Compliant: he is not elected. -/
def frameworkAssociate : Norm Candidate Bool :=
  (fixes (frameworkSource "čl. 28 st. 1")
    (fun s => s.title = .associateProfessor ∧ s.mentoredSecond = false) false).toNorm

/-- Framework čl. 28 st. 1, indent 6: 'redovni profesor: … te uspješno mentorstvo kandidata za stepen drugog i trećeg
ciklusa'.

Conditions encoded: an election to full professor of a candidate who has not successfully mentored both a second-
and a third-cycle candidate. Compliant: he is not elected. -/
def frameworkFull : Norm Candidate Bool :=
  (fixes (frameworkSource "čl. 28 st. 1")
    (fun s => s.title = .fullProfessor ∧ ¬ (s.mentoredSecond = true ∧ s.mentoredThird = true)) false).toNorm

/-- RS čl. 138 st. 3: the minimum conditions of the law apply only from the rulebook's entry into force. -/
def beforeRulebook : Exception Candidate :=
  { source := rsSource "čl. 138 st. 3", holds := fun s => s.decisionDate < rulebookInForce }

/-- RS čl. 138 st. 2: 'Lica koja su birana u zvanja i koja su do stupanja na snagu Pravilnika … provela više od jedne
polovine izbornog perioda, imaju pravo na izbor po uslovima koji su važili do stupanja na snagu ovog zakona.' -/
def earlierConditions : Exception Candidate :=
  { source := rsSource "čl. 138 st. 2", holds := fun s => s.overHalfAtRulebook = true }

/-- RS čl. 81 st. 1 tač. 2 podtač. 5: committee membership, or successful mentoring at the second or the third cycle. -/
def committeeOrMentoring (s : Candidate) : Prop :=
  s.committeeMember = true ∨ s.mentoredSecond = true ∨ s.mentoredThird = true

/-- RS čl. 81 st. 1 tač. 2: 'za vanrednog profesora može biti biran kandidat koji ispunjava sljedeće uslove' (podtač.
1–6, quoted above).

Conditions encoded: one term as docent; five papers after it, one international and one in a leading international
journal; a monograph or textbook; teaching ability; committee membership or mentoring at the second or third cycle;
one element of čl. 80 st. 2. Exceptions: čl. 138 st. 3 and st. 2. Allowed: election. -/
def rsAssociate : Norm Candidate Bool :=
  { source := rsSource "čl. 81 st. 1 tač. 2"
    scope := fun s => s.title = .associateProfessor ∧ s.termInLowerTitle = true ∧ 5 ≤ s.papers ∧
      1 ≤ s.internationalPapers ∧ 1 ≤ s.leadingPapers ∧ 1 ≤ s.books ∧ s.teaching = true ∧
      committeeOrMentoring s ∧ 1 ≤ s.elements
    exceptions := [beforeRulebook, earlierConditions]
    deontic := .permission fun _ c => c = true }

/-- RS čl. 81 st. 1 tač. 3: 'za redovnog profesora može biti biran kandidat koji ispunjava sljedeće uslove' (podtač.
1–7).

Conditions encoded: one term as associate professor; eight papers after it, two international and one in a leading
international journal; citations; two monographs or textbooks; teaching ability; committee membership or mentoring at
the second or third cycle; two elements of čl. 80 st. 2. Exceptions: čl. 138 st. 3 and st. 2. Allowed: election. -/
def rsFull : Norm Candidate Bool :=
  { source := rsSource "čl. 81 st. 1 tač. 3"
    scope := fun s => s.title = .fullProfessor ∧ s.termInLowerTitle = true ∧ 8 ≤ s.papers ∧
      2 ≤ s.internationalPapers ∧ 1 ≤ s.leadingPapers ∧ s.cited = true ∧ 2 ≤ s.books ∧ s.teaching = true ∧
      committeeOrMentoring s ∧ 2 ≤ s.elements
    exceptions := [beforeRulebook, earlierConditions]
    deontic := .permission fun _ c => c = true }

/-- Witness: a docent of a faculty of the University of Banja Luka, elected docent on 1. 6. 2021 for five years
(RS čl. 88 tač. 1), so with two years and two months of his term served on 10. 8. 2023 (less than half; under 2/22,
in force from January 2022, less than a year). Since then: five papers in reviewed journals, one in an international
and one in a leading international journal; a monograph with an ISBN; positive student surveys; member of two
master's defence committees; co-author of a patent (čl. 80 st. 2 tač. 1; the rulebook's supplementary condition of
čl. 27 tač. 1 podtač. 3, and the framework's 'originalni stručni uspjeh … patent'). He has mentored no master's or
doctoral candidate. The senate decides on 15. 5. 2026. -/
def witness : Candidate :=
  { title := .associateProfessor, termInLowerTitle := true, papers := 5, internationalPapers := 1,
    leadingPapers := 1, cited := false, books := 1, teaching := true, committeeMember := true,
    mentoredSecond := false, mentoredThird := false, elements := 1, decisionDate := 20260515,
    overHalfAtRulebook := false }

/-- Witness: an associate professor elected on 1. 3. 2020 for six years (before the rulebook, under half his term
served in August 2023), with eight papers since (two international, one in a leading international journal), cited,
two monographs, positive evaluations, successful mentor of two master's theses and of no doctoral dissertation,
co-author of a patent and guest professor abroad (čl. 80 st. 2 tač. 1 and 3). The senate decides on 15. 2. 2026. -/
def witnessFull : Candidate :=
  { title := .fullProfessor, termInLowerTitle := true, papers := 8, internationalPapers := 2,
    leadingPapers := 1, cited := true, books := 2, teaching := true, committeeMember := false,
    mentoredSecond := true, mentoredThird := false, elements := 2, decisionDate := 20260215,
    overHalfAtRulebook := false }

theorem rsAssociate_applies : rsAssociate.applies witness := by
  refine ⟨⟨rfl, rfl, by decide, by decide, by decide, by decide, rfl, Or.inl rfl, by decide⟩, ?_⟩
  intro e he
  simp only [rsAssociate, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl <;> simp [beforeRulebook, earlierConditions, witness, rulebookInForce]

theorem rsFull_applies : rsFull.applies witnessFull := by
  refine ⟨⟨rfl, rfl, by decide, by decide, by decide, rfl, by decide, rfl, Or.inr (Or.inl rfl), by decide⟩, ?_⟩
  intro e he
  simp only [rsFull, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl <;> simp [beforeRulebook, earlierConditions, witnessFull, rulebookInForce]

/-- The witness in words: a docent who has sat on master's defence committees but has mentored no second-cycle
candidate meets every condition of RS čl. 81 st. 1 tač. 2 (podtač. 5 by the committee alternative) after the rulebook
entered into force and outside čl. 138 st. 2, so the RS law lets the senate elect him associate professor. Framework
čl. 28 st. 1 makes mentoring of a second-cycle candidate a minimum condition, so it forbids that election. Different
legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkAssociate rsAssociate :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, rsAssociate_applies, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- An associate professor who has mentored master's candidates only meets RS čl. 81 st. 1 tač. 3 podtač. 6 ('na
drugom ili trećem ciklusu'), so the RS law lets the senate elect him full professor; the framework asks for
successful mentoring at the second and the third cycle and forbids it. Genuine as above. -/
theorem conflict_full : GenuineConflict frameworkFull rsFull :=
  ⟨witnessFull,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Bool.noConfusion h.2⟩, rsFull_applies,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a candidate who has mentored a second-cycle candidate is outside the framework's prohibition, so his RS
election collides with nothing in it. -/
theorem no_collision_with_mentoring :
    ¬ Collide frameworkAssociate rsAssociate { witness with mentoredSecond := true } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  cases h

/-- Control: before the rulebook entered into force (čl. 138 st. 3) the RS permission does not govern, so the same
election on 1. 3. 2023 collides with nothing. -/
theorem no_collision_before_rulebook :
    ¬ Collide frameworkAssociate rsAssociate { witness with decisionDate := 20230301 } := by
  intro ⟨_, ⟨_, h⟩, _⟩
  exact h beforeRulebook (by simp [rsAssociate]) (by simp [beforeRulebook, rulebookInForce])

end BihLaw.Findings.Bih0327
