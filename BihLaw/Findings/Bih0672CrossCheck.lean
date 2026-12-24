import BihLaw.Defeasible

/-!
# BIH-0672, cross-check (MH-1111)

Second formalization, written from the claim and the text in `corpus/` only, before the first one was opened.

**The texts** (Tuzlanski kanton, Закон о предшколском одгоју и образовању, čl. 64):

* st. 1: "Управни одбор јавне предшколске установе броји три до пет чланова, које именује оснивач."
* st. 2: "Чланови управног одбора бирају се на основу јавног конкурса по принципу паритетне заступљености
  оснивача, вијећа родитеља и стручног особља предшколске установе."
* st. 7: "Привремени управни одбор именује се и у случају када се управни одбор не може конституисати …"

The founder fixes the number of members in the founding act (čl. 22 st. 2 tač. а), so 'три до пет' leaves the
founder the choice of three, four or five. The FBiH Uredba o ustanovama has its own range (čl. 25 st. 1, three to
nine) and says nothing on parity.

**Reading.** 'Паритетна заступљеност' of three groups is an equal number of members from each, and st. 2 speaks of
the members of the board without setting any apart, so every member represents one of the three groups. St. 2
has no softening words, while st. 9 ('у принципу') and st. 10 ('у правилу') do. `conflict` rests on this reading.
Read as asking only for shares as equal as the size permits, st. 2 is compatible with every size st. 1 allows
(`every_size_near_parity`).
-/

namespace BihLaw.Findings.Bih0672CrossCheck

/-- The board to be appointed. -/
structure Situation where
  /-- 'јавне предшколске установе' (čl. 63 st. 1: the governing board is the organ of a public institution) -/
  publicInstitution : Bool
  /-- 'привремени управни одбор' (st. 6 to 8), appointed for at most 90 days -/
  temporaryBoard : Bool

/-- The board as composed: members by the group they represent. -/
structure Board where
  founder : Nat
  parents : Nat
  staff : Nat
  /-- members representing none of the three groups -/
  others : Nat

def Board.size (b : Board) : Nat := b.founder + b.parents + b.staff + b.others

/-- 'По принципу паритетне заступљености': all members come from the three groups, equally many from each. -/
def Board.Parity (b : Board) : Prop :=
  b.others = 0 ∧ b.founder = b.parents ∧ b.parents = b.staff

def source (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о предшколском одгоју и образовању"
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25"
    article }

/-- Čl. 64 st. 1: the founder of a public preschool institution may appoint a board of three to five members. -/
def size : Norm Situation Board where
  source := source "čl. 64 st. 1"
  scope := fun s => s.publicInstitution = true
  deontic := .permission fun _ b => 3 ≤ b.size ∧ b.size ≤ 5

/-- St. 2 with `P` for what parity asks. A temporary board is appointed when the regular procedure failed or the
board does not work (st. 6 and 7), without the competition of st. 2: an exception, from another paragraph. -/
def parityAs (P : Board → Prop) : Norm Situation Board where
  source := source "čl. 64 st. 2"
  scope := fun s => s.publicInstitution = true
  exceptions := [{ source := source "čl. 64 st. 6-8", holds := fun s => s.temporaryBoard = true }]
  deontic := .duty fun _ b => P b

/-- Čl. 64 st. 2: the members are chosen on the principle of parity of the three groups. -/
def parity : Norm Situation Board := parityAs Board.Parity

/-- Of the sizes st. 1 allows, parity admits three only. -/
theorem parity_only_three {b : Board} (h : b.Parity) (h3 : 3 ≤ b.size) (h5 : b.size ≤ 5) : b.size = 3 := by
  obtain ⟨h0, h1, h2⟩ := h
  unfold Board.size at *
  omega

/-- Witness: the regular board of a public preschool institution. St. 1 lets the founder appoint five members, here
two of the founder, one of the parents' council and two of the staff; no board of five (or four) has equally many
of each group, so st. 2 forbids it. Both paragraphs govern the same boards, in one act, and neither has a clause on
priority. -/
theorem conflict : GenuineConflict size parity := by
  refine ⟨⟨true, false⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, ⟨2, 1, 2, 0⟩, by decide, ?_⟩, ?_⟩
  · intro e he
    simp only [parity, parityAs, List.mem_singleton] at he
    subst he
    simp
  · intro h
    exact absurd h.2.1 (by decide)
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h)
      (fun _ h => h)

/-- Every board of four or five members that st. 1 allows breaks st. 2, however it is composed. -/
theorem four_or_five_never_at_parity {b : Board} (h : b.size = 4 ∨ b.size = 5) : ¬ b.Parity := by
  intro hp
  have := parity_only_three hp (by omega) (by omega)
  omega

/-! ## The other reading: shares as equal as the size permits -/

/-- No group has more than one member more than another. -/
def Board.NearParity (b : Board) : Prop :=
  b.others = 0 ∧ b.founder ≤ b.parents + 1 ∧ b.founder ≤ b.staff + 1 ∧ b.parents ≤ b.founder + 1 ∧
    b.parents ≤ b.staff + 1 ∧ b.staff ≤ b.founder + 1 ∧ b.staff ≤ b.parents + 1

/-- On that reading each size st. 1 allows can be filled in line with st. 2. -/
theorem every_size_near_parity {n : Nat} (h3 : 3 ≤ n) (h5 : n ≤ 5) :
    ∃ b : Board, b.size = n ∧ b.NearParity := by
  have : n = 3 ∨ n = 4 ∨ n = 5 := by omega
  rcases this with rfl | rfl | rfl
  · exact ⟨⟨1, 1, 1, 0⟩, rfl, by unfold Board.NearParity; decide⟩
  · exact ⟨⟨1, 1, 2, 0⟩, rfl, by unfold Board.NearParity; decide⟩
  · exact ⟨⟨2, 1, 2, 0⟩, rfl, by unfold Board.NearParity; decide⟩

end BihLaw.Findings.Bih0672CrossCheck
