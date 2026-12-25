import BihLaw.Defeasible

/-!
# BIH-1565, second formalization (cross-check, MH-1432)

The conduct is which candidates of one list get the seats the list won.

* Canton, čl. 21 st. 4: "Izabrani zastupnici Skupštine iz svake stranke su osobe s vrha liste te stranke, prema broju dobijenih
  glasova." St. 5: "Zamjene za zastupnike obavljaju se od osoba koje slijede na vrhu ostatka liste." A voter has one vote, for a
  party (st. 2), so the votes are the party's: they fix how many persons are taken from the top of the list. The other reading
  (the persons with most votes) is proved to collide too (`conflict_votes_reading`). Čl. V.5 st. 4 of the Constitution of the
  Federation has the same rule as the canton.
* Election law, čl. 13.5 st. 4: the seats of a list go "najprije među kandidatima sa te liste, od kojih je svaki dobio najmanje
  dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila, … prema redoslijedu od najvećeg do
  najmanjeg broja glasova"; what is left "prema njihovom redoslijedu na listi". Čl. 13.6 st. 1: a seat that ends under čl. 1.10
  goes "sljedećem kandidatu, u skladu sa članom 13.5 stav (4)".

'Sukladno Ustavu Federacije i zakonu' stands in čl. 21 st. 1, on how the voters elect, and is not repeated in st. 4 and 5; it is
not read as a clause by which those paragraphs give way.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation. The two norms are of
different legal orders, so no date is given: *lex posterior* does not reach across them.
-/

namespace BihLaw.Findings.Bih1565CrossCheck

open BihLaw

inductive ListKind where
  /-- a registered political party (čl. 21 st. 2 to 4 of the canton's constitution) -/
  | party
  | coalition | independents
  deriving DecidableEq, Repr

inductive Phase where
  /-- the seats won at the election -/
  | election
  /-- a seat of the list whose holder's mandate ended under čl. 1.10 of the election law -/
  | replacement
  deriving DecidableEq, Repr

/-- One list that won seats in the Assembly. At a replacement, `votes` holds the candidates left on the list. -/
structure Situation where
  kind : ListKind
  phase : Phase
  /-- valid votes of the list -/
  listVotes : Nat
  /-- votes of the candidates, in the order of the list -/
  votes : List Nat
  /-- seats to give to these candidates -/
  seats : Nat
  deriving DecidableEq, Repr

/-- `c i`: the candidate at place `i` of the list (from 0) gets a seat. -/
abbrev Conduct := Nat → Bool

def Situation.v (s : Situation) (i : Nat) : Nat := s.votes.getD i 0

/-- At least 20 % of the list's valid votes. -/
def Situation.Twenty (s : Situation) (i : Nat) : Prop := s.listVotes ≤ 5 * s.v i

/-- The seats are all given, and nobody is passed over for a candidate who comes after them in the order `before`. -/
def Follows (before : Situation → Nat → Nat → Prop) (s : Situation) (c : Conduct) : Prop :=
  ((List.range s.votes.length).filter c).length = s.seats ∧
    ∀ i j, i < s.votes.length → j < s.votes.length → before s i j → c j = true → c i = true

/-- The order of the list. -/
def listOrder (_ : Situation) (i j : Nat) : Prop := i < j

/-- The order of the candidates' votes. -/
def voteOrder (s : Situation) (i j : Nat) : Prop := s.v j < s.v i

/-- Čl. 13.5 st. 4: those with 20 % first, by votes; then the others by their place. Equal votes above 20 % are left open. -/
def stateOrder (s : Situation) (i j : Nat) : Prop :=
  (s.Twenty i ∧ s.Twenty j ∧ s.v j < s.v i) ∨ (s.Twenty i ∧ ¬ s.Twenty j) ∨ (¬ s.Twenty i ∧ ¬ s.Twenty j ∧ i < j)

/-- There are seats to give, and enough candidates for them. -/
def Situation.Fillable (s : Situation) : Prop := 0 < s.seats ∧ s.seats ≤ s.votes.length

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution, act := "Ustav Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
    article }

def izborni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

/-- Čl. 21 st. 4. Conditions: the election, a list of a registered party that won seats. Duty: those at the top of the list. -/
def topOfList : Norm Situation Conduct where
  source := zzh "čl. 21 st. 4"
  scope s := s.kind = .party ∧ s.phase = .election ∧ s.Fillable
  deontic := .duty (Follows listOrder)

/-- Čl. 21 st. 5. Conditions: a deputy of such a list is replaced. Duty: the person next at the top of the rest of the list. -/
def topOfRest : Norm Situation Conduct where
  source := zzh "čl. 21 st. 5"
  scope s := s.kind = .party ∧ s.phase = .replacement ∧ s.Fillable
  deontic := .duty (Follows listOrder)

/-- Čl. 21 st. 4 in the other reading: from each party those with the most votes. -/
def mostVotes : Norm Situation Conduct := { topOfList with deontic := .duty (Follows voteOrder) }

/-- Čl. 13.5 st. 4. Conditions: a list of any kind that won seats in a cantonal assembly. -/
def twentyPercentFirst : Norm Situation Conduct where
  source := izborni "čl. 13.5 st. 4"
  scope s := s.phase = .election ∧ s.Fillable
  deontic := .duty (Follows stateOrder)

/-- Čl. 13.6 st. 1. Conditions: the mandate of a candidate of a list of any kind ended under čl. 1.10. -/
def nextByTwentyPercent : Norm Situation Conduct where
  source := izborni "čl. 13.6 st. 1"
  scope s := s.phase = .replacement ∧ s.Fillable
  deontic := .duty (Follows stateOrder)

/-- Two candidates and one seat: orders that rank the two oppositely cannot both be followed. -/
theorem clash {p q : Situation → Nat → Nat → Prop} {s : Situation} (hl : s.votes.length = 2) (hs : s.seats = 1)
    (hp : p s 0 1) (hq : q s 1 0) (c : Conduct) : ¬ (Follows p s c ∧ Follows q s c) := by
  rintro ⟨⟨hn, h1⟩, _, h2⟩
  have a := h1 0 1 (by omega) (by omega) hp
  have b := h2 1 0 (by omega) (by omega) hq
  rw [hl, hs] at hn
  have r : List.range 2 = [0, 1] := rfl
  rw [r] at hn
  cases h0 : c 0 <;> cases h1' : c 1 <;> simp_all [List.filter]

/-- Witness: a party's list with 1000 votes won one seat; its first candidate has 250 votes, its second 400. Čl. 21 st. 4 gives
the seat to the first, čl. 13.5 st. 4 to the second. -/
theorem conflict : GenuineConflict topOfList twentyPercentFirst :=
  ⟨⟨.party, .election, 1000, [250, 400], 1⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      clash rfl rfl (by show 0 < 1; decide) (Or.inl (by unfold Situation.Twenty; decide))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The replacement (st. 5 against čl. 13.6 st. 1): the first of the two left on the list has 100 votes of 1000, the second 300. -/
theorem conflict_replacement : GenuineConflict topOfRest nextByTwentyPercent :=
  ⟨⟨.party, .replacement, 1000, [100, 300], 1⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      clash rfl rfl (by show 0 < 1; decide) (Or.inr (Or.inl (by unfold Situation.Twenty; decide)))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of st. 4 collides as well: nobody has 20 %, so the state law follows the list, while the second candidate
has more votes than the first. -/
theorem conflict_votes_reading : GenuineConflict twentyPercentFirst mostVotes :=
  ⟨⟨.party, .election, 1000, [100, 150], 1⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
      clash rfl rfl (Or.inr (Or.inr (by unfold Situation.Twenty; decide))) (by unfold voteOrder; decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where no candidate has 20 %, both orders are the order of the list. -/
theorem same_order_below_twenty {s : Situation} (h : ∀ i, ¬ s.Twenty i) (i j : Nat) :
    stateOrder s i j ↔ listOrder s i j := by
  simp [stateOrder, listOrder, h]

end BihLaw.Findings.Bih1565CrossCheck
