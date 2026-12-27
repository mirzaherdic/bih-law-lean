import BihLaw.Defeasible

/-!
# BIH-3907, blind cross-check (MH-2605)

Independent second formalization, from the claim and the corpus text only. The members of a limited company vote on a change of their
members' agreement. The conduct judged is how the company treats the proposal after the vote: as adopted or as not adopted.
-/

namespace BihLaw.Findings.Bih3907CrossCheck

/-- The RS law on companies, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Закон о привредним друштвима"
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25"
    article }

/-- What the members decide on. -/
inductive Matter where
  /-- a change of the members' agreement ('уговор чланова друштва', čl. 102) -/
  | membersAgreement
  /-- a change of the founding act -/
  | foundingAct
  /-- another matter listed in čl. 141 st. 2 (capital, status changes, legal form, winding up, profit, own shares, large property) -/
  | otherListed
  /-- a matter čl. 141 st. 2 does not list -/
  | unlisted
  deriving DecidableEq

structure Situation where
  matter : Matter
  /-- the founding act lays down another majority for the decision -/
  foundingActSetsMajority : Bool
  /-- the members' agreement lays down another majority for the decision -/
  agreementSetsMajority : Bool
  /-- the decision cuts or changes the rights of a member (čl. 141 st. 3, čl. 168 st. 5) -/
  touchesMemberRights : Bool
  /-- the votes of all members of the company -/
  allVotes : Nat
  votesFor : Nat

/-- Whether the company treats the proposal as adopted. -/
structure Conduct where
  adopted : Bool

/-- Two thirds of the votes of the company's members. -/
def twoThirds (s : Situation) : Prop := 2 * s.allVotes ≤ 3 * s.votesFor

/-- All members are for it. -/
def unanimous (s : Situation) : Prop := s.votesFor = s.allVotes

/-- Čl. 141 st. 2: 'Изузетно од одредбе става 1. овог члана скупштина чланова друштва са ограниченом одговорношћу одлучује двотрећинском
већином гласова чланова друштва, осим ако оснивачким актом или уговором чланова друштва није одређено да се одлучује већином гласова, али
не мањом већином од укупног броја гласова о: измјенама и допунама оснивачког акта и уговора чланова друштва; …'
The rule is written here for the one item the claim is about, the members' agreement, which the paragraph names in words. The members
make up the assembly (čl. 131 st. 1), and what they sign outside a session is its decision too (čl. 142 st. 3), so 'скупштина' adds no
condition. 'Осим ако' and st. 3 ('Изузетно од одредбе ст. 1. и 2. овог члана …') are exceptions. -/
def twoThirdsSuffice : Norm Situation Conduct where
  source := law "čl. 141 st. 2"
  scope s := s.matter = .membersAgreement
  exceptions := [
    { source := law "čl. 141 st. 2", holds := fun s => s.foundingActSetsMajority = true ∨ s.agreementSetsMajority = true },
    { source := law "čl. 141 st. 3", holds := fun s => s.touchesMemberRights = true }]
  deontic := .duty fun s c => c.adopted = true ↔ twoThirds s

/-- Čl. 168 st. 3: 'Уговор чланова друштва са ограниченом одговорношћу може се мијењати само једногласном одлуком свих чланова друштва, ако
тим актом није другачије одређено.' 'Тим актом' is the agreement itself (st. 4 says what it may lay down). St. 5: 'Изузетно од ст. 1. до 4.
овог члана измјене … којима се мијењају права неког члана друштва врше се уз сагласност тог члана.' -/
def onlyUnanimously : Norm Situation Conduct where
  source := law "čl. 168 st. 3"
  scope s := s.matter = .membersAgreement
  exceptions := [
    { source := law "čl. 168 st. 3", holds := fun s => s.agreementSetsMajority = true },
    { source := law "čl. 168 st. 5", holds := fun s => s.touchesMemberRights = true }]
  deontic := .duty fun s c => c.adopted = true ↔ unanimous s

/-- Neither act of the company says anything on the majority. The change touches no member's rights. Of 100 votes 75 are for it. -/
def witness : Situation :=
  { matter := .membersAgreement, foundingActSetsMajority := false, agreementSetsMajority := false, touchesMemberRights := false
    allVotes := 100, votesFor := 75 }

/-- Both paragraphs name the change of the members' agreement; they stand in one act and no clause orders them. -/
theorem unsettled : ¬ Settled twoThirdsSuffice onlyUnanimously ∧ ¬ Settled onlyUnanimously twoThirdsSuffice :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- 75 of 100 votes are for changing the agreement. By čl. 141 st. 2 the change is adopted; by čl. 168 st. 3 it is not, as only a
unanimous decision changes the agreement. -/
theorem conflict : GenuineConflict twoThirdsSuffice onlyUnanimously := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩, unsettled⟩
  · simp [twoThirdsSuffice, witness]
  · simp [onlyUnanimously, witness]
  · intro c ⟨h1, h2⟩
    have h : c.adopted = true := h1.2 (by simp [twoThirds, witness])
    have := h2.1 h
    simp [unanimous, witness] at this

/-! ## The other readings -/

/-- Čl. 141 st. 2 with its whole list. -/
def wholeList : Norm Situation Conduct :=
  { twoThirdsSuffice with scope := fun s => s.matter ≠ .unlisted }

/-- Control: if the whole list is compared with čl. 168 st. 3, the latter is the narrower rule and prevails. `conflict` does not use this
comparison: the list names the members' agreement itself, and the narrower rule would leave those words without a single case
(`item_would_be_empty`). -/
theorem settled_if_list_compared_whole : Settled onlyUnanimously wholeList :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by simp only [onlyUnanimously] at h; simp [wholeList, h],
      { witness with matter := .otherListed }, by simp [wholeList], by simp [onlyUnanimously]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Every case the words 'и уговора чланова друштва' of čl. 141 st. 2 govern is also governed by čl. 168 st. 3. -/
theorem item_would_be_empty (s : Situation) (h : twoThirdsSuffice.applies s) : onlyUnanimously.applies s := by
  refine ⟨h.1, ?_⟩
  have h1 := h.2 _ (List.mem_cons_self ..)
  have h2 := h.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))
  intro e he
  simp only [onlyUnanimously, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun ha => h1 (Or.inr ha)
  · exact h2

/-- Čl. 141 st. 2 as a floor only: no decision with fewer votes, but more may be asked. -/
def twoThirdsAtLeast : Norm Situation Conduct :=
  { twoThirdsSuffice with deontic := .duty fun s c => c.adopted = true → twoThirds s }

/-- Control: on that reading nothing collides; the proposal is not adopted. The paragraph says with which majority the assembly 'одлучује',
as st. 1 does for the simple one, so the floor is not its reading. -/
theorem no_collision_if_floor : ¬ Collide twoThirdsAtLeast onlyUnanimously witness := by
  intro h
  exact h.2.2 ⟨false⟩ ⟨by simp, by simp [unanimous, witness]⟩

/-- Control: a unanimous vote honours both. -/
theorem no_collision_if_unanimous (s : Situation) (h : unanimous s) : ¬ Collide twoThirdsSuffice onlyUnanimously s := by
  intro hc
  refine hc.2.2 ⟨true⟩ ⟨⟨fun _ => ?_, fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩
  simp only [unanimous] at h
  simp only [twoThirds]
  omega

end BihLaw.Findings.Bih3907CrossCheck
