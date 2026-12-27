import BihLaw.Defeasible

/-!
# BIH-3907: changing the members' agreement of a limited company: two thirds of the votes (RS Закон о привредним друштвима čl. 141 st. 2) vs only a unanimous decision of all members (čl. 168 st. 3)

Formalized in MH-2601.

* čl. 141 st. 2: 'Изузетно од одредбе става 1. овог члана скупштина чланова друштва са ограниченом одговорношћу одлучује двотрећинском већином гласова чланова друштва, осим ако оснивачким актом или уговором чланова друштва није
  одређено да се одлучује већином гласова, али не мањом већином од укупног броја гласова о: измјенама и допунама оснивачког акта и уговора чланова друштва; повећању и смањењу основног капитала …; статусним промјенама; …'
* čl. 168 st. 3: 'Уговор чланова друштва са ограниченом одговорношћу може се мијењати само једногласном одлуком свих чланова друштва, ако тим актом није другачије одређено.'
* čl. 141 st. 3 and 168 st. 5: a change that touches a member's rights needs that member's consent.

**Origin.** 17/23 čl. 18 put 'двотрећинском већином гласова' in čl. 141 st. 2 for 'сагласношћу свих'; 17/23 čl. 20 did the same in čl. 168 st. 1 (the founding act) and left st. 3 (the agreement) as it was in 127/08.

**What is compared?** (`Comparison`) Both paragraphs stand in one act, so the later date of the words in čl. 141 orders nothing (`docs/method/formalizing.md`, "Priority data").
* *The rule on this decision* (`.thisItem`), the reading of `conflict`: čl. 141 st. 2 is a closed list of decisions and names the change of the agreement itself. On that decision the two rules have the same conditions.
* *The paragraph whole* (`.wholeList`): then čl. 168 st. 3, on one decision of the list, is narrower and prevails (`settled_if_whole_list`). The words 'и уговора чланова друштва' in čl. 141 st. 2 would then decide nothing.
No words of the act choose.

The provisos 'осим ако' / 'ако тим актом није другачије одређено' and the consent rules are exceptions. The vote is content, not a condition: each rule says for every vote whether the change is adopted.
-/

namespace BihLaw.Findings.Bih3907

inductive Matter where
  /-- a change of the members' agreement -/
  | agreementChange
  /-- another decision listed in čl. 141 st. 2 (capital, status changes, profit, …) -/
  | otherListed
  /-- a decision čl. 141 st. 2 does not list -/
  | unlisted
  deriving DecidableEq, Repr

/-- A vote in the assembly of a limited company. -/
structure Vote where
  matter : Matter
  /-- the founding act sets its own majority for the decision -/
  foundingActProvides : Bool
  /-- the members' agreement sets its own majority for the decision -/
  agreementProvides : Bool
  /-- the decision changes or reduces rights of a member (čl. 141 st. 3, 168 st. 5) -/
  touchesMemberRights : Bool
  /-- votes of all members of the company -/
  totalVotes : Nat
  votesFor : Nat
  /-- every member of the company voted for -/
  allMembersFor : Bool
  deriving DecidableEq, Repr

/-- Whether the change is treated as adopted. -/
abbrev Adopted := Bool

/-- What of čl. 141 st. 2 is compared with čl. 168 st. 3. -/
inductive Comparison where
  | thisItem
  | wholeList
  deriving DecidableEq, Repr

def zpdSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

/-- 'осим ако оснивачким актом или уговором чланова друштва није одређено …' -/
def ownMajority : Exception Vote :=
  { source := zpdSource "čl. 141 st. 2", holds := fun s => s.foundingActProvides = true ∨ s.agreementProvides = true }

/-- 'ако тим актом није другачије одређено': the agreement itself. -/
def agreementSaysOtherwise : Exception Vote :=
  { source := zpdSource "čl. 168 st. 3", holds := fun s => s.agreementProvides = true }

/-- čl. 141 st. 3, 168 st. 5: 'само уз сагласност члана'. -/
def memberConsent (article : String) : Exception Vote :=
  { source := zpdSource article, holds := fun s => s.touchesMemberRights = true }

/-- čl. 141 st. 2 (quoted above). Conditions: a decision it lists. Compliant: adopted exactly when two thirds of the votes of the members are for it. -/
def twoThirds (k : Comparison) : Norm Vote Adopted :=
  { source := zpdSource "čl. 141 st. 2"
    scope := fun s => s.matter = .agreementChange ∨ (k = .wholeList ∧ s.matter = .otherListed)
    exceptions := [ownMajority, memberConsent "čl. 141 st. 3"]
    deontic := .duty fun s c => (c = true ↔ 2 * s.totalVotes ≤ 3 * s.votesFor) }

/-- čl. 168 st. 3 (quoted above). Conditions: a change of the members' agreement. Compliant: adopted only when all members are for it. -/
def unanimity : Norm Vote Adopted :=
  { source := zpdSource "čl. 168 st. 3"
    scope := fun s => s.matter = .agreementChange
    exceptions := [agreementSaysOtherwise, memberConsent "čl. 168 st. 5"]
    deontic := .duty fun s c => c = true → s.allMembersFor = true }

def witness : Vote := ⟨.agreementChange, false, false, false, 100, 70, false⟩

theorem twoThirds_applies (k : Comparison) : (twoThirds k).applies witness :=
  ⟨Or.inl rfl, by simp [twoThirds, ownMajority, memberConsent, witness]⟩

theorem unanimity_applies : unanimity.applies witness :=
  ⟨rfl, by simp [unanimity, agreementSaysOtherwise, memberConsent, witness]⟩

theorem collide (k : Comparison) : Collide (twoThirds k) unanimity witness :=
  ⟨twoThirds_applies k, unanimity_applies, fun _ hc => Bool.noConfusion (hc.2 (hc.1.2 (by decide)))⟩

theorem unsettled : ¬ Settled (twoThirds .thisItem) unanimity ∧ ¬ Settled unanimity (twoThirds .thisItem) :=
  unsettled_within_act rfl rfl
    (fun _ => ⟨fun h => h.elim id (fun h => Comparison.noConfusion h.1), Or.inl⟩)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: neither the founding act nor the members' agreement says how the agreement is changed. At a meeting where all are present, members with 70 of the 100 votes vote for a change that touches nobody's rights in the company;
the others vote against. Under čl. 141 st. 2 the change is adopted, under čl. 168 st. 3 it is not. -/
theorem conflict : GenuineConflict (twoThirds .thisItem) unanimity :=
  ⟨witness, collide .thisItem, unsettled⟩

/-! ## Controls -/

/-- If čl. 141 st. 2 is compared whole, čl. 168 st. 3 is the narrower rule and prevails. -/
theorem settled_if_whole_list : Settled unanimity (twoThirds .wholeList) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, { witness with matter := .otherListed }, Or.inr ⟨rfl, rfl⟩, fun h => Matter.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An agreement with its own majority: neither rule governs. -/
theorem no_collision_if_agreement_provides (k : Comparison) (s : Vote) (h : s.agreementProvides = true) : ¬ Collide (twoThirds k) unanimity s :=
  not_collide_of_defeated_right ⟨agreementSaysOtherwise, List.Mem.head _, h⟩

/-- All members for the change: adopting it honours both. -/
theorem no_collision_if_unanimous (k : Comparison) (s : Vote) (h : s.allMembersFor = true) (hv : s.votesFor = s.totalVotes) :
    ¬ Collide (twoThirds k) unanimity s :=
  fun hc => hc.2.2 true ⟨⟨fun _ => by omega, fun _ => rfl⟩, fun _ => h⟩

end BihLaw.Findings.Bih3907
