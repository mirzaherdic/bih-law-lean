import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3508 (rejected): the national structure of the deputies of the Assembly of Zeničko-dobojski kanton reflects that of the population (Ustav ZDK čl. 26), and the seats are allotted to the lists by proportional representation (Izborni zakon BiH čl. 13.1, 13.5 st. 1)

Decided in MH-2426; compare BIH-3263 (Kanton 10, rejected) and BIH-3006 (Kanton Sarajevo, a guaranteed seat, certified).

Ustav Zeničko-dobojskog kantona:
* čl. 26: 'Nacionalna struktura poslanika u Skupštini odražava nacionalnu strukturu stanovništva u Kantonu.'
* čl. 25: 35 deputies. Čl. 28: the voters elect them 'na demokratskim i neposrednim izborima, tajnim glasanjem na cijeloj teritoriji Kantona, u skladu sa
  Ustavom Federacije i Zakonom.' Čl. 29: the seats go to the lists of the parties. Čl. 32b st. 1, 3 count with a people of whom no deputy was elected ('Ako jedan
  od konstitutivnih naroda nije zastupljen u Skupštini, …').

Izborni zakon Bosne i Hercegovine:
* čl. 13.1: 'Mandati za kantonalne skupštine, … dodjeljuju se po sistemu proporcionalne zastupljenosti, u skladu s odredbom člana 13.5 ovog zakona.'
* čl. 13.5 st. 1: the seats are divided under čl. 9.5 (quotients of the votes divided by 1, 3, 5, …; more than 3 % of the ballots); st. 4: within a list by votes
  from 20 % of the list's votes on, then by the order of the list.

Text of the cantonal Constitution: no official consolidated text; the Assembly's own web copy of the text of 1995 with the amendments of the gazette
applied in the corpus.

Why čl. 26 does not bind the allotting of seats (an inference from its words and place):
* It describes the Assembly ('odražava') and orders nobody anything: it names no authority, no means and no measure, reserves no seat for a people and
  does not say how one would be filled. Where the same Constitution wants a structure secured it gives somebody the task (čl. 50 tač. f: 'osiguranje
  da nacionalna struktura policije odražava …').
* The rules on how deputies are elected, čl. 28 and 29, know only votes and party lists and send to the law. A duty to correct the result by nation would set
  čl. 26 against them too.
* Čl. 32b st. 3 provides for an Assembly in which a constituent people has no deputy, so the Constitution itself counts with such a result.
So čl. 26 states an aim for whoever writes the election rules, as čl. 18 st. 3 does in Kanton 10 with other words. BIH-3006 is worded otherwise: 'garantuje se
jedno poslaničko mjesto', a seat that exists.

Read as a duty of whoever allots the seats, čl. 26 would collide (`genuine_if_direct`).
-/

namespace BihLaw.Findings.Bih3508

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .constitution,
    act := "Ustav Zeničko-dobojskog kantona",
    gazette := "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04 (amandmani i ispravka)",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

inductive Nation where
  | bosniak
  | croat
  | serb
  | other
  deriving Repr, DecidableEq

/-- Whose conduct is judged. -/
inductive Actor where
  /-- whoever writes the election rules -/
  | ruleMaker
  /-- the authority that allots the seats after an election -/
  | allottingAuthority
  deriving Repr, DecidableEq

/-- An election of the Assembly with two lists, the canton's population by nation, and the actor concerned. -/
structure Situation where
  actor : Actor
  population : Nation → Nat
  votesA : Nat
  votesB : Nat
  /-- The nation of each candidate, in the order of čl. 13.5 st. 4. -/
  listA : List Nation
  listB : List Nation

/-- What the actor does: the deputies seated from each list and otherwise, and whether the rules written aim at the structure of the population. -/
structure Conduct where
  fromA : List Nation
  fromB : List Nation
  otherwise : List Nation
  rulesAimAtStructure : Bool
  deriving Repr, DecidableEq

/-- Čl. 9.5 st. 3: more than 3 % of the valid ballots. -/
def OverThreshold (v total : Nat) : Prop := 3 * total < 100 * v

/-- The quotients of čl. 9.5 st. 1, 2: each seat given has a quotient at least as large as the other list's next one. -/
def ByQuotients (va vb a b : Nat) : Prop :=
  (0 < a → vb * (2 * a - 1) ≤ va * (2 * b + 1)) ∧ (0 < b → va * (2 * b - 1) ≤ vb * (2 * a + 1))

/-- Čl. 26 (quoted above). Condition encoded: the actor writes the election rules. Compliant: the rules aim at that structure. -/
def aimOfElectionRules : Norm Situation Conduct :=
  { source := cantonal "čl. 26"
    scope := fun s => s.actor = .ruleMaker
    deontic := .duty fun _ c => c.rulesAimAtStructure = true }

/-- Izborni zakon čl. 13.1 with 13.5 st. 1, 4 and 9.5 (quoted above). Conditions encoded: the actor allots the seats of a cantonal assembly; both lists are over
the threshold. Compliant: all 35 seats go to the lists by the quotients, and within a list in the order of čl. 13.5 st. 4. -/
def proportional : Norm Situation Conduct :=
  { source := election "čl. 13.1, 13.5 st. 1"
    scope := fun s => s.actor = .allottingAuthority ∧
      OverThreshold s.votesA (s.votesA + s.votesB) ∧ OverThreshold s.votesB (s.votesA + s.votesB)
    deontic := .duty fun s c => c.fromA.length + c.fromB.length = 35 ∧ c.otherwise = [] ∧
      ByQuotients s.votesA s.votesB c.fromA.length c.fromB.length ∧
      c.fromA = s.listA.take c.fromA.length ∧ c.fromB = s.listB.take c.fromB.length }

/-- No situation falls under both: one speaks to whoever writes the rules, the other to whoever applies them. -/
theorem no_common_situation (s : Situation) : ¬ (aimOfElectionRules.applies s ∧ proportional.applies s) := by
  intro ⟨h1, h2⟩
  have ha : s.actor = .ruleMaker := h1.1
  have hb : s.actor = .allottingAuthority := h2.1.1
  rw [ha] at hb
  exact nomatch hb

theorem not_genuine : ¬ GenuineConflict aimOfElectionRules proportional :=
  fun ⟨s, h, _⟩ => no_common_situation s ⟨h.1, h.2.1⟩

/-- The people whose size gives them at least one whole seat of 35. -/
def WholeSeat (s : Situation) (n : Nation) : Prop :=
  s.population .bosniak + s.population .croat + s.population .serb + s.population .other ≤ 35 * s.population n

/-- The reading not taken: whoever allots the seats must seat 35 deputies who reflect the population, in the mildest sense, that no constituent people large
enough for a whole seat is without a deputy. -/
def directDuty : Norm Situation Conduct :=
  { source := cantonal "čl. 26"
    scope := fun s => s.actor = .allottingAuthority
    deontic := .duty fun s c => c.fromA.length + c.fromB.length + c.otherwise.length = 35 ∧
      ∀ n, n ≠ .other → WholeSeat s n → n ∈ c.fromA ++ c.fromB ++ c.otherwise }

/-- An invented election: a fifth of the population are Serbs, whose only candidate is the thirtieth of list A; 60,000 votes for list A, 40,000 for list B. -/
def witness : Situation :=
  { actor := .allottingAuthority
    population := fun | .bosniak => 50 | .croat => 20 | .serb => 20 | .other => 10
    votesA := 60000, votesB := 40000
    listA := List.replicate 29 .bosniak ++ .serb :: List.replicate 5 .bosniak
    listB := List.replicate 35 .croat }

/-- What the law gives in the witness: 21 seats and 14. -/
theorem twentyone_fourteen : ByQuotients 60000 40000 21 14 := by unfold ByQuotients; decide

/-- Control: on that reading the pair would be a genuine conflict; the quotients seat no Serb. -/
theorem genuine_if_direct : GenuineConflict directDuty proportional := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · unfold OverThreshold witness; decide
  · unfold OverThreshold witness; decide
  intro ⟨fa, fb, o, _⟩ ⟨⟨_, hall⟩, hsum, ho, ⟨hq, _⟩, ha, hb⟩
  have hsum' : fa.length + fb.length = 35 := hsum
  have ho' : o = [] := ho
  have hq' : 0 < fa.length → 40000 * (2 * fa.length - 1) ≤ 60000 * (2 * fb.length + 1) := hq
  have ha' : fa = (List.replicate 29 Nation.bosniak ++ Nation.serb :: List.replicate 5 Nation.bosniak).take fa.length := ha
  have hb' : fb = (List.replicate 35 Nation.croat).take fb.length := hb
  have hlen : fa.length ≤ 29 := by omega
  rw [List.take_append_of_le_length (by simpa using hlen)] at ha'
  have hmem : Nation.serb ∈ fa ++ fb ++ o := hall .serb (by decide) (by unfold WholeSeat witness; decide)
  rw [ho'] at hmem
  simp only [List.append_nil, List.mem_append] at hmem
  rcases hmem with h | h
  · rw [ha'] at h
    exact absurd (List.eq_of_mem_replicate (List.mem_of_mem_take h)) (by decide)
  · rw [hb'] at h
    exact absurd (List.eq_of_mem_replicate (List.mem_of_mem_take h)) (by decide)

end BihLaw.Findings.Bih3508
