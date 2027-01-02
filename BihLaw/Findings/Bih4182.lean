import BihLaw.Defeasible

/-!
# BIH-4182 (rejected): the means of a household member who is the opponent, free legal aid in Tuzlanski kanton

Zakon o pružanju besplatne pravne pomoći (Službene novine Tuzlanskog kantona 17/23) čl. 16:

* st. 1: 'Licem slabog imovnog stanja se … smatra fizičko lice čija ukupna redovna primanja i prihodi po članu domaćinstva ne prelaze iznos od 40% …, a nema nekretnine ili drugu
  imovinu koja može biti predmet izvršenja …'
* st. 2: 'Ne smatra se licem slabog imovnog stanja ono lice koje živi u zajedničkom domaćinstvu sa punoljetnim članom svoje porodice, koji je takvog imovnog stanja da je u mogućnosti
  da snosi njegove troškove advokatskih usluga.'
* st. 3: 'Kod utvrđivanja slabog imovnog stanja lica iz stava (1) ovog člana, neće se uzimati u obzir ukupan prihod i imovina članova porodice korisnika besplatne pravne pomoći koji s
  njim žive u zajedničkom domaćinstvu, a protustranka su u postupku ili je njihov interes u suprotnosti sa interesom podnosioca zahtjeva.'

**The reading taken: st. 3 also limits st. 2** (as in BIH-4021 and BIH-4027 for nearly the same words in two other cantons; here st. 3 also leaves out members whose interest is contrary to the
applicant's). (1) What st. 3 governs is 'utvrđivanje slabog imovnog stanja' as a whole, the one finding čl. 14 st. 1 asks for; st. 2 is its negative part and uses the very term st. 1
defines. 'Lice iz stava (1)' names the person, not one step of the reckoning. (2) St. 3 leaves out the members' 'imovina' too. St. 1 asks only for the applicant's own property ('nema
nekretnine ili drugu imovinu'), and st. 4 speaks of the property 'lica iz stava (1)'; within čl. 16 it is st. 2 that makes a member's property count. This is an inference, no clause 'osim ako'.

**The other reading gives no collision either.** If st. 3 reaches only the reckoning of st. 1, st. 2 is a separate bar: the Institute finds st. 1 met without the opponent's means and
refuses under st. 2. The result for the applicant is the opposite, but both paragraphs are kept. They collide only if st. 3 reaches the whole finding and yet does not limit st. 2.
-/

namespace BihLaw.Findings.Bih4182

open BihLaw

/-- A family member of the applicant who lives in the same household. -/
structure Member where
  /-- 'punoljetnim članom svoje porodice' -/
  adult : Bool
  /-- 'takvog imovnog stanja da je u mogućnosti da snosi njegove troškove advokatskih usluga' -/
  canPayLawyer : Bool
  /-- 'protustranka su u postupku' -/
  opposingParty : Bool
  /-- 'njihov interes [je] u suprotnosti sa interesom podnosioca zahtjeva' -/
  adverseInterest : Bool
  deriving DecidableEq, Repr

/-- The members st. 3 leaves out: opposing parties and those whose interest is contrary to the applicant's. Called opponents below. -/
def Member.opponent (m : Member) : Bool := m.opposingParty || m.adverseInterest

structure Applicant where
  /-- The family members in the household. -/
  members : List Member
  /-- Receipts and income per household member are within 40 %, the income of opponents left out. -/
  withinLimitWithoutOpponents : Bool
  /-- The applicant has real or other property that can be subject to enforcement. -/
  ownProperty : Bool

/-- What the Institute finds. -/
structure Determination where
  /-- The conditions of st. 1 are met. -/
  meetsSt1 : Bool
  /-- The applicant is held to be a person of poor means. -/
  poor : Bool

def law (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći"
    gazette := "Službene novine Tuzlanskog kantona 17/23", article := article }

/-- The member is one st. 2 speaks of. -/
def Member.OfMeans (m : Member) : Prop := m.adult = true ∧ m.canPayLawyer = true

def HasOpponent (a : Applicant) : Prop := ∃ m ∈ a.members, m.opponent = true

/-- St. 1 is met when the opponents' means are left out. -/
def St1WithoutOpponents (a : Applicant) : Prop := a.withinLimitWithoutOpponents = true ∧ a.ownProperty = false

/-- The applicant is of poor means by st. 1 and 2 when the opponents' income and property are left out. -/
def PoorWithoutOpponents (a : Applicant) : Prop :=
  St1WithoutOpponents a ∧ ¬ ∃ m ∈ a.members, m.OfMeans ∧ m.opponent = false

/-- St. 2 (quoted above) by its words alone. -/
def barAlone : Norm Applicant Determination :=
  { source := law "čl. 16 st. 2"
    scope := fun a => ∃ m ∈ a.members, m.OfMeans
    deontic := .duty fun _ d => d.poor = false }

/-- St. 2 as limited by st. 3: it does not hold where every member of means is an opponent. -/
def bar : Norm Applicant Determination :=
  { barAlone with exceptions := [ { source := law "čl. 16 st. 3", holds := fun a => ∀ m ∈ a.members, m.OfMeans → m.opponent = true } ] }

/-- St. 3 (quoted above), for the whole finding of poor means. Condition: a family member in the household is an opposing party or has a contrary interest. Compliant: both
the test of st. 1 and the result are those reached without the opponents' income and property. -/
def leftOut : Norm Applicant Determination :=
  { source := law "čl. 16 st. 3"
    scope := HasOpponent
    deontic := .duty fun a d => (d.meetsSt1 = true ↔ St1WithoutOpponents a) ∧ (d.poor = true ↔ PoorWithoutOpponents a) }

/-- St. 3 if it reaches only the reckoning of st. 1. -/
def leftOutOfSt1Only : Norm Applicant Determination :=
  { leftOut with deontic := .duty fun a d => d.meetsSt1 = true ↔ St1WithoutOpponents a }

open Classical in
/-- On the reading taken no situation makes the two paragraphs collide: where only opponents have means st. 2 gives way, and where another adult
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
  refine hclash { meetsSt1 := decide (St1WithoutOpponents a), poor := false } ⟨rfl, decide_eq_true_iff, ?_⟩
  exact ⟨fun h => Bool.noConfusion h, fun h => absurd hother h.2⟩

open Classical in
/-- The other reading: nothing collides either, as st. 1 can be found met and the applicant still refused under st. 2. -/
theorem not_genuine_if_only_st1 : ¬ GenuineConflict barAlone leftOutOfSt1Only := by
  rintro ⟨a, ⟨_, _, hclash⟩, _⟩
  exact hclash { meetsSt1 := decide (St1WithoutOpponents a), poor := false } ⟨rfl, decide_eq_true_iff⟩

/-- A wife without income or property sues for divorce and still lives with her husband, who could pay her lawyer. -/
def divorce : Applicant :=
  { members := [{ adult := true, canPayLawyer := true, opposingParty := true, adverseInterest := true }], withinLimitWithoutOpponents := true, ownProperty := false }

/-- The same applicant in a case against someone else. -/
def otherCase : Applicant := { divorce with members := [{ adult := true, canPayLawyer := true, opposingParty := false, adverseInterest := false }] }

/-- The same applicant; the husband could not pay a lawyer. -/
def modestOpponent : Applicant := { divorce with members := [{ adult := true, canPayLawyer := false, opposingParty := true, adverseInterest := true }] }

/-- St. 2 keeps its field: members of means who are not opponents. -/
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

/-- Control: if st. 3 reached the whole finding and did not limit st. 2, the two would collide, and no rule would decide it (the conditions cross). -/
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

end BihLaw.Findings.Bih4182
