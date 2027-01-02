import BihLaw.Defeasible

/-!
# BIH-4021 (rejected): the means of a household member who is the opponent, free legal aid in Kanton 10

Zakon o pružanju besplatne pravne pomoći (Narodne novine Hercegbosanske županije 9/16) čl. 14:

* st. 2: 'Građaninom lošeg imovinskog stanja se … smatra osoba čija ukupna imovna primanja i prihodi po članu kućanstva ne prelaze iznos od 25% …
  a koja nema ni imovine iz koje se mogu podmiriti troškovi tražene pravne pomoći.'
* st. 3: 'Ne smatra se građaninom lošeg imovnog stanja osoba koja živi u zajedničkom kućanstvu sa punoljetnim članom svoje obitelji, a koji je
  takvog imovinskog stanja daje u mogućnosti da snosi njegove troškove odvjetmčkih usluga.'
* st. 4: 'Kod utvrđivanja lošeg imovinskog stanja građanina iz stavka 2. ovog članka, neće se uzimati u obzir prihod i imovina članova obitelji
  korisnika pravne pomoći, koji sa njim žive u zajedničkom kućanstvu a protivne stranke su u postupku.'

**The reading taken: st. 4 also limits st. 3.** (1) What st. 4 governs is 'utvrđivanje lošeg imovinskog stanja' as a whole, one finding under čl. 12
st. 2 and čl. 14 st. 1; st. 3 is its negative part and uses the very term st. 2 defines. 'Građanin iz stavka 2.' names the person, not one step of the
reckoning. (2) St. 4 leaves out the members' 'imovina' too. St. 2 asks only for the applicant's own property ('koja nema ni imovine'); within čl. 14
it is st. 3 that makes a member's property count. This is an inference, no clause 'osim ako' (and the law of Županija Posavska, čl. 13 st. 2, has the
same words without a paragraph like st. 3).

**The other reading gives no collision either.** If st. 4 reaches only the reckoning of st. 2, st. 3 is a separate bar: the director finds st. 2 met
without the opponent's means and refuses under st. 3. The result for the applicant is the opposite, but both paragraphs are kept. They collide only
if st. 4 reaches the whole finding and yet does not limit st. 3.
-/

namespace BihLaw.Findings.Bih4021

open BihLaw

/-- A family member of the applicant who lives in the same household. -/
structure Member where
  /-- 'punoljetnim članom svoje obitelji' -/
  adult : Bool
  /-- 'takvog imovinskog stanja [da ga] daje u mogućnosti da snosi njegove troškove' of a lawyer -/
  canPayLawyer : Bool
  /-- 'protivne stranke su u postupku' -/
  opponent : Bool
  deriving DecidableEq, Repr

structure Applicant where
  /-- The family members in the household. -/
  members : List Member
  /-- Receipts and income per household member are within 25 %, the income of opponents left out. -/
  withinLimitWithoutOpponents : Bool
  /-- The applicant has property from which the aid can be paid. -/
  ownProperty : Bool

/-- What the director finds. -/
structure Determination where
  /-- The conditions of st. 2 are met. -/
  meetsSt2 : Bool
  /-- The applicant is held to be a person of poor means. -/
  poor : Bool

def law (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći"
    gazette := "Narodne novine Hercegbosanske županije 9/16", article := article }

/-- The member is one st. 3 speaks of. -/
def Member.OfMeans (m : Member) : Prop := m.adult = true ∧ m.canPayLawyer = true

def HasOpponent (a : Applicant) : Prop := ∃ m ∈ a.members, m.opponent = true

/-- St. 2 is met when the opponents' means are left out. -/
def St2WithoutOpponents (a : Applicant) : Prop := a.withinLimitWithoutOpponents = true ∧ a.ownProperty = false

/-- The applicant is of poor means by st. 2 and 3 when the opponents' income and property are left out. -/
def PoorWithoutOpponents (a : Applicant) : Prop :=
  St2WithoutOpponents a ∧ ¬ ∃ m ∈ a.members, m.OfMeans ∧ m.opponent = false

/-- St. 3 (quoted above) by its words alone. -/
def barAlone : Norm Applicant Determination :=
  { source := law "čl. 14 st. 3"
    scope := fun a => ∃ m ∈ a.members, m.OfMeans
    deontic := .duty fun _ d => d.poor = false }

/-- St. 3 as limited by st. 4: it does not hold where every member of means is an opponent. -/
def bar : Norm Applicant Determination :=
  { barAlone with exceptions := [ { source := law "čl. 14 st. 4", holds := fun a => ∀ m ∈ a.members, m.OfMeans → m.opponent = true } ] }

/-- St. 4 (quoted above), for the whole finding of poor means. Condition: a family member in the household is an opposing party. Compliant: both
the test of st. 2 and the result are those reached without the opponents' income and property. -/
def leftOut : Norm Applicant Determination :=
  { source := law "čl. 14 st. 4"
    scope := HasOpponent
    deontic := .duty fun a d => (d.meetsSt2 = true ↔ St2WithoutOpponents a) ∧ (d.poor = true ↔ PoorWithoutOpponents a) }

/-- St. 4 if it reaches only the reckoning of st. 2. -/
def leftOutOfSt2Only : Norm Applicant Determination :=
  { leftOut with deontic := .duty fun a d => d.meetsSt2 = true ↔ St2WithoutOpponents a }

open Classical in
/-- On the reading taken no situation makes the two paragraphs collide: where only opponents have means st. 3 gives way, and where another adult
member has them both lead to a refusal. -/
theorem not_genuine : ¬ GenuineConflict bar leftOut := by
  rintro ⟨a, ⟨⟨_, hex⟩, _, hclash⟩, _⟩
  have h := hex _ (List.mem_singleton.2 rfl)
  have hother : ∃ m ∈ a.members, m.OfMeans ∧ m.opponent = false := by
    apply Classical.byContradiction
    intro hn
    apply h
    intro m hm hmeans
    cases ho : m.opponent with
    | true => rfl
    | false => exact absurd ⟨m, hm, hmeans, ho⟩ hn
  refine hclash { meetsSt2 := decide (St2WithoutOpponents a), poor := false } ⟨rfl, decide_eq_true_iff, ?_⟩
  exact ⟨fun h => Bool.noConfusion h, fun h => absurd hother h.2⟩

open Classical in
/-- The other reading: nothing collides either, as st. 2 can be found met and the applicant still refused under st. 3. -/
theorem not_genuine_if_only_st2 : ¬ GenuineConflict barAlone leftOutOfSt2Only := by
  rintro ⟨a, ⟨_, _, hclash⟩, _⟩
  exact hclash { meetsSt2 := decide (St2WithoutOpponents a), poor := false } ⟨rfl, decide_eq_true_iff⟩

/-- A wife without income or property sues for divorce and still lives with her husband, who could pay her lawyer. -/
def divorce : Applicant :=
  { members := [{ adult := true, canPayLawyer := true, opponent := true }], withinLimitWithoutOpponents := true, ownProperty := false }

/-- The same applicant in a case against someone else. -/
def otherCase : Applicant := { divorce with members := [{ adult := true, canPayLawyer := true, opponent := false }] }

/-- The same applicant; the husband could not pay a lawyer. -/
def modestOpponent : Applicant := { divorce with members := [{ adult := true, canPayLawyer := false, opponent := true }] }

/-- St. 3 keeps its field: members of means who are not opponents. -/
theorem bar_keeps_field : bar.applies otherCase := by
  refine ⟨⟨_, List.mem_singleton.2 rfl, rfl, rfl⟩, ?_⟩
  intro e he h
  simp only [bar, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (h _ (List.mem_singleton.2 rfl) ⟨rfl, rfl⟩)

/-- On the reading taken the wife in the divorce case is of poor means. -/
theorem divorce_poor : PoorWithoutOpponents divorce := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  rintro ⟨m, hm, _, ho⟩
  simp only [divorce, List.mem_singleton] at hm
  subst hm
  cases ho

/-- Control: if st. 4 reached the whole finding and did not limit st. 3, the two would collide, and no rule would decide it (the conditions cross). -/
theorem conflict_side_by_side : GenuineConflict barAlone leftOut := by
  refine ⟨divorce, ⟨Norm.applies_of_no_exceptions rfl ⟨_, List.mem_singleton.2 rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨_, List.mem_singleton.2 rfl, rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherCase) ⟨_, List.mem_singleton.2 rfl, rfl, rfl⟩ ?_)
      (not_moreSpecific_of (t := modestOpponent) ⟨_, List.mem_singleton.2 rfl, rfl⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · rintro d ⟨h, _, h'⟩
    have hp := h'.2 divorce_poor
    rw [h] at hp
    cases hp
  · rintro ⟨m, hm, ho⟩
    simp only [otherCase, List.mem_singleton] at hm
    subst hm
    cases ho
  · rintro ⟨m, hm, _, hp⟩
    simp only [modestOpponent, List.mem_singleton] at hm
    subst hm
    cases hp

end BihLaw.Findings.Bih4021
