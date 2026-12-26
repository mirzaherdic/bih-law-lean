import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3263 (rejected): seats in the Assembly of Kanton 10: the election rules are to ensure that every municipality is represented (Constitution of the canton čl. 18 st. 3), and the seats are allotted to the lists by proportional representation (Izborni zakon BiH čl. 13.1, 13.5 st. 1)

Decided in MH-2261: the two speak to different persons.

Ustav Hercegbosanske županije:
* čl. 18 st. 3: 'Izbornim propisima osigurat će se zastupljenost svake općine u Skupštini.'
* čl. 6: six municipalities; čl. 19: 25 deputies
* čl. 21 st. 1: the deputies are elected 'na cijeloj teritoriji Županije'; st. 2 to 4: votes go to parties, whose lists fill the seats

Izborni zakon Bosne i Hercegovine:
* čl. 13.1: 'Mandati za kantonalne skupštine, … dodjeljuju se po sistemu proporcionalne zastupljenosti, u skladu s odredbom člana 13.5 ovog zakona.'
* čl. 13.5 st. 1: the seats are divided under čl. 9.5 (quotients of the votes divided by 1, 3, 5, …; more than 3 % of the ballots); st. 4: within a
  list by votes from 20 % of the list's votes on, then by the order of the list.

Why čl. 18 st. 3 does not bind the allotting of seats (an inference from its words):
* It names the means, 'izbornim propisima', and the task, 'osigurat će se': whoever writes the election rules is to ensure the representation. It
  gives no municipality a seat, and does not say how one is filled or who counts as representing a municipality.
* Čl. 21 of the same Constitution, which does say how seats are filled, has one constituency and party lists, and no seat of a municipality. A
  reading of čl. 18 st. 3 as a rule for the allotment would set it against čl. 21 too.
* BIH-3006 (Kanton Sarajevo čl. 17 st. 2) is worded otherwise: 'garantuje se jedno poslaničko mjesto', a seat that exists, with the election rules
  only for filling it. Its result does not carry over.
What is left is a task that the election rules in force, now those of the State, do not fulfil; it is not a collision of two duties.

Read as a duty of whoever allots the seats, čl. 18 st. 3 would collide (`genuine_if_direct`).
-/

namespace BihLaw.Findings.Bih3263

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution,
    act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- The municipalities of čl. 6. -/
inductive Municipality where
  | bosanskoGrahovo
  | glamoc
  | livno
  | tomislavgrad
  | kupres
  | drvar
  deriving Repr, DecidableEq

/-- Whose conduct is judged. -/
inductive Actor where
  /-- whoever writes the election rules -/
  | ruleMaker
  /-- the authority that allots the seats after an election -/
  | allottingAuthority
  deriving Repr, DecidableEq

/-- An election of the Assembly with two lists, and the actor concerned. -/
structure Situation where
  actor : Actor
  votesA : Nat
  votesB : Nat
  /-- The municipality each candidate comes from, in the order of čl. 13.5 st. 4. -/
  listA : List Municipality
  listB : List Municipality
  deriving Repr, DecidableEq

/-- What the actor does: the deputies seated from each list and otherwise, and whether the rules written ensure every municipality's
representation. -/
structure Conduct where
  fromA : List Municipality
  fromB : List Municipality
  otherwise : List Municipality
  rulesEnsureRepresentation : Bool
  deriving Repr, DecidableEq

/-- Čl. 9.5 st. 3: more than 3 % of the valid ballots. -/
def OverThreshold (v total : Nat) : Prop := 3 * total < 100 * v

/-- The quotients of čl. 9.5 st. 1, 2: each seat given has a quotient at least as large as the other list's next one. -/
def ByQuotients (va vb a b : Nat) : Prop :=
  (0 < a → vb * (2 * a - 1) ≤ va * (2 * b + 1)) ∧ (0 < b → va * (2 * b - 1) ≤ vb * (2 * a + 1))

/-- Čl. 18 st. 3 (quoted above). Condition encoded: the actor writes the election rules. Compliant: the rules ensure the representation of every
municipality. -/
def taskOfElectionRules : Norm Situation Conduct :=
  { source := cantonal "čl. 18 st. 3"
    scope := fun s => s.actor = .ruleMaker
    deontic := .duty fun _ c => c.rulesEnsureRepresentation = true }

/-- Izborni zakon čl. 13.1 with 13.5 st. 1, 4 and 9.5 (quoted above). Conditions encoded: the actor allots the seats of a cantonal assembly; both
lists are over the threshold. Compliant: all 25 seats go to the lists by the quotients, and within a list in the order of čl. 13.5 st. 4. -/
def proportional : Norm Situation Conduct :=
  { source := election "čl. 13.1, 13.5 st. 1"
    scope := fun s => s.actor = .allottingAuthority ∧
      OverThreshold s.votesA (s.votesA + s.votesB) ∧ OverThreshold s.votesB (s.votesA + s.votesB)
    deontic := .duty fun s c => c.fromA.length + c.fromB.length = 25 ∧ c.otherwise = [] ∧
      ByQuotients s.votesA s.votesB c.fromA.length c.fromB.length ∧
      c.fromA = s.listA.take c.fromA.length ∧ c.fromB = s.listB.take c.fromB.length }

/-- No situation falls under both: one speaks to whoever writes the rules, the other to whoever applies them. -/
theorem no_common_situation (s : Situation) : ¬ (taskOfElectionRules.applies s ∧ proportional.applies s) := by
  intro ⟨h1, h2⟩
  have ha : s.actor = .ruleMaker := h1.1
  have hb : s.actor = .allottingAuthority := h2.1.1
  rw [ha] at hb
  exact nomatch hb

theorem not_genuine : ¬ GenuineConflict taskOfElectionRules proportional :=
  fun ⟨s, h, _⟩ => no_common_situation s ⟨h.1, h.2.1⟩

/-- The reading not taken: whoever allots the seats must seat 25 deputies with at least one from each municipality. -/
def directGuarantee : Norm Situation Conduct :=
  { source := cantonal "čl. 18 st. 3"
    scope := fun s => s.actor = .allottingAuthority
    deontic := .duty fun _ c => c.fromA.length + c.fromB.length + c.otherwise.length = 25 ∧
      ∀ m, m ∈ c.fromA ++ c.fromB ++ c.otherwise }

/-- 60,000 votes for list A and 40,000 for list B; the only candidate from Drvar is the twentieth of list A. -/
def witness : Situation :=
  { actor := .allottingAuthority, votesA := 60000, votesB := 40000
    listA := List.replicate 19 .livno ++ .drvar :: List.replicate 5 .livno
    listB := List.replicate 25 .tomislavgrad }

/-- What the law gives in the witness: 15 seats and 10. -/
theorem fifteen_ten : ByQuotients 60000 40000 15 10 := by unfold ByQuotients; decide

/-- Control: on that reading the pair would be a genuine conflict; the quotients seat nobody from Drvar. -/
theorem genuine_if_direct : GenuineConflict directGuarantee proportional := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · unfold OverThreshold witness; decide
  · unfold OverThreshold witness; decide
  intro ⟨fa, fb, o, _⟩ ⟨⟨_, hall⟩, hsum, ho, ⟨hq, _⟩, ha, hb⟩
  have hsum' : fa.length + fb.length = 25 := hsum
  have ho' : o = [] := ho
  have hq' : 0 < fa.length → 40000 * (2 * fa.length - 1) ≤ 60000 * (2 * fb.length + 1) := hq
  have ha' : fa = (List.replicate 19 Municipality.livno ++ Municipality.drvar :: List.replicate 5 Municipality.livno).take fa.length := ha
  have hb' : fb = (List.replicate 25 Municipality.tomislavgrad).take fb.length := hb
  have hlen : fa.length ≤ 19 := by omega
  rw [List.take_append_of_le_length (by simpa using hlen)] at ha'
  have hmem : Municipality.drvar ∈ fa ++ fb ++ o := hall .drvar
  rw [ho'] at hmem
  simp only [List.append_nil, List.mem_append] at hmem
  rcases hmem with h | h
  · rw [ha'] at h
    exact absurd (List.eq_of_mem_replicate (List.mem_of_mem_take h)) (by decide)
  · rw [hb'] at h
    exact absurd (List.eq_of_mem_replicate (List.mem_of_mem_take h)) (by decide)

end BihLaw.Findings.Bih3263
