import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3006: seat of the national minorities in the Assembly of Kanton Sarajevo: one guaranteed (Ustav KS čl. 17 st. 2) vs all seats of a cantonal assembly allotted to the lists by proportional representation (Izborni zakon BiH čl. 13.1, 13.5 st. 1)

Formalized in MH-2086.

Ustav Kantona Sarajevo, čl. 17:
* st. 1: the Assembly has 35 deputies (Amendment XIV)
* st. 2: 'Pripadnicima nacionalnih manjina u Kantonu garantuje se jedno poslaničko mjesto u Skupštini, koje se popunjava u skladu sa izbornim
  propisima.'

Izborni zakon Bosne i Hercegovine:
* čl. 13.1: 'Mandati za kantonalne skupštine, općinska vijeća, … dodjeljuju se po sistemu proporcionalne zastupljenosti, u skladu s odredbom
  člana 13.5 ovog zakona.'
* čl. 13.5 st. 1: 'Raspodjela mandata za kantonalnu skupštinu i općinsko vijeće, odnosno skupštinu općine vrše se u skladu sa članom 9.5 ovog
  zakona.' st. 4: within a list first the candidates with at least 20 % of its votes, by votes, then by the order of the list.
* čl. 9.5: votes divided 'sa 1, 3, 5, 7, 9, 11, i tako redom' (st. 1); 'Mandati se dijele po redu, počev od najvećeg količnika, dok se ne raspodijele
  svi mandati izborne jedinice za određeni organ' (st. 2); more than 3 % of the valid ballots (st. 3).
* čl. 13.14 (chapter 13A, 'za općinski nivo') has guaranteed seats of the minorities for municipal and city councils only, given out before the
  regular ones (st. 14). For cantonal assemblies there is no such rule.

Text of the cantonal Constitution: čl. 17 st. 2 is of Amendment XLIV (6/13), read on the gazette page.

Modelling choices.
* Situation: an election with two lists (their votes, and their candidates in the order of čl. 13.5 st. 4, `true` for a member of a national
  minority). Conduct: the deputies taken from each list, and deputies seated otherwise.
* The guarantee is taken in its mildest sense: at least one of the 35 deputies, from whatever list, is a member of a minority.
* **'Koje se popunjava u skladu sa izbornim propisima' is about how the seat is filled, not whether it exists.** The seat is 'garantovano';
  the clause sends to the election rules for its filling. So `yields` is not set. Read as making the seat itself depend on the election law, that
  law settles the pair (`settled_if_seat_depends_on_law`): the guarantee would then be empty until the law has such a seat.
* Where the lists bring in a member of a minority by themselves both are met (`no_collision_if_elected`).
-/

namespace BihLaw.Findings.Bih3006

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution,
    act := "Ustav Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- An election of the Assembly with two lists. -/
structure Election where
  votesA : Nat
  votesB : Nat
  /-- The candidates of each list in the order of čl. 13.5 st. 4; `true`: a member of a national minority. -/
  listA : List Bool
  listB : List Bool
  deriving Repr, DecidableEq

/-- Who sits in the Assembly: deputies from each list and deputies seated in another way. -/
structure Seating where
  fromA : List Bool
  fromB : List Bool
  otherwise : List Bool
  deriving Repr, DecidableEq

/-- Čl. 9.5 st. 3: more than 3 % of the valid ballots. -/
def OverThreshold (v total : Nat) : Prop := 3 * total < 100 * v

/-- The quotients of čl. 9.5 st. 1, 2: each seat given has a quotient at least as large as the other list's next one. -/
def ByQuotients (va vb a b : Nat) : Prop :=
  (0 < a → vb * (2 * a - 1) ≤ va * (2 * b + 1)) ∧ (0 < b → va * (2 * b - 1) ≤ vb * (2 * a + 1))

/-- Ustav KS čl. 17 st. 2 with st. 1 (quoted above). Conditions encoded: none, every election of the Assembly. Compliant: 35 deputies, at least
one of them a member of a national minority. -/
def guaranteedSeat : Norm Election Seating :=
  { source := cantonal "čl. 17 st. 2"
    scope := fun _ => True
    deontic := .duty fun _ c => c.fromA.length + c.fromB.length + c.otherwise.length = 35 ∧
      true ∈ c.fromA ++ c.fromB ++ c.otherwise }

/-- Izborni zakon čl. 13.1 with 13.5 st. 1, 4 and 9.5 (quoted above). Conditions encoded: a cantonal assembly (here always); both lists are
over the threshold. Compliant: all 35 seats go to the lists in the order of the quotients, and within a list in the order of čl. 13.5 st. 4. -/
def proportional : Norm Election Seating :=
  { source := election "čl. 13.1, 13.5 st. 1"
    scope := fun s => OverThreshold s.votesA (s.votesA + s.votesB) ∧ OverThreshold s.votesB (s.votesA + s.votesB)
    deontic := .duty fun s c => c.fromA.length + c.fromB.length = 35 ∧ c.otherwise = [] ∧
      ByQuotients s.votesA s.votesB c.fromA.length c.fromB.length ∧
      c.fromA = s.listA.take c.fromA.length ∧ c.fromB = s.listB.take c.fromB.length }

/-- Witness: 60,000 votes for list A and 40,000 for list B; the only candidate from a minority is the thirtieth of list A. -/
def witness : Election :=
  { votesA := 60000, votesB := 40000, listA := List.replicate 29 false ++ true :: List.replicate 5 false,
    listB := List.replicate 35 false }

theorem witness_in_scope : proportional.scope witness := by
  constructor <;> (unfold OverThreshold witness; decide)

/-- What the law gives in the witness: 21 seats and 14. -/
theorem twentyone_fourteen : ByQuotients 60000 40000 21 14 := by unfold ByQuotients; decide

/-- The quotients give list A 21 seats, far from its thirtieth candidate: the law seats no member of a minority, the canton's Constitution
guarantees one. -/
theorem conflict : GenuineConflict guaranteedSeat proportional := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl witness_in_scope, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro ⟨fa, fb, o⟩ ⟨⟨_, hmem⟩, hsum, ho, ⟨hq, _⟩, ha, hb⟩
  have hsum' : fa.length + fb.length = 35 := hsum
  have ho' : o = [] := ho
  have hq' : 0 < fa.length → 40000 * (2 * fa.length - 1) ≤ 60000 * (2 * fb.length + 1) := hq
  have ha' : fa = (List.replicate 29 false ++ true :: List.replicate 5 false).take fa.length := ha
  have hb' : fb = (List.replicate 35 false).take fb.length := hb
  have hlen : fa.length ≤ 29 := by omega
  rw [List.take_append_of_le_length (by simpa using hlen)] at ha'
  have hmem' : true ∈ fa ++ fb ++ o := hmem
  rw [ho'] at hmem'
  simp only [List.append_nil, List.mem_append] at hmem'
  rcases hmem' with h | h
  · rw [ha'] at h
    exact absurd (List.eq_of_mem_replicate (List.mem_of_mem_take h)) (by decide)
  · rw [hb'] at h
    exact absurd (List.eq_of_mem_replicate (List.mem_of_mem_take h)) (by decide)

/-- The same election with the candidate from a minority tenth on list A. -/
def minorityElected : Election :=
  { witness with listA := List.replicate 9 false ++ true :: List.replicate 25 false }

/-- Control: the lists bring the member of a minority in, and nothing collides. -/
theorem no_collision_if_elected : ¬ Collide guaranteedSeat proportional minorityElected :=
  fun ⟨_, _, h⟩ => h { fromA := minorityElected.listA.take 21, fromB := minorityElected.listB.take 14, otherwise := [] }
    ⟨⟨by decide, by decide⟩, ⟨by decide, rfl, twentyone_fourteen, by decide, by decide⟩⟩

/-- Čl. 17 st. 2 read as making the seat itself depend on the election rules. -/
def seatDependsOnLaw : Norm Election Seating :=
  { guaranteedSeat with yields := fun src => src.act = "Izborni zakon Bosne i Hercegovine" }

/-- Control: on that reading the state law settles the pair. -/
theorem settled_if_seat_depends_on_law : Settled proportional seatDependsOnLaw := by
  refine ⟨⟨.express, rfl, .inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact nomatch (show Jurisdiction.canton "Sarajevo" = .state from h.1)
  | posterior => exact nomatch (show Jurisdiction.canton "Sarajevo" = .state from h.1)
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact nomatch (show Jurisdiction.canton "Sarajevo" = .state from h)
    · exact nomatch (show Jurisdiction.canton "Sarajevo" = .state from h)
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih3006
