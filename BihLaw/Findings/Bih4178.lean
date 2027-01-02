import BihLaw.Defeasible

/-!
# BIH-4178 (rejected): the means of a household member who is the opponent, free legal aid in Zeničko-dobojski kanton

Zakon o pružanju besplatne pravne pomoći (Službene novine Zeničko-dobojskog kantona 1/14) čl. 15:

* st. 2: 'Licem lošeg imovinskog stanja se … smatra lice čiji mjesečni prihod i ukupan mjesečni prihod članova njegovog porodičnog domaćinstva ne prelazi iznos od 30% … za jednog
  člana, i po 10% za svakog narednog člana njegovog porodičnog domaćinstva, a nema nekretnine i/ili drugu imovinu koja može biti predmet izvršenja …'
* st. 3: 'Ne smatra se licem lošeg imovinskog stanja lice koje živi u zajedničkom domaćinstvu sa punoljetnim članom svoje porodice, a koji je takvog imovinskog stanja da je u
  mogućnosti da snosi njegove troškove advokatskih usluga.'
* st. 4: 'Kod utvrđivanja slabog imovinskog stanja lica iz stava (2) ovog člana, neće se uzimati u obzir prihod i imovina članova njegove porodice, koji sa njim žive u zajedničkom
  domaćinstvu, a protivstranka su u postupku.'

**The reading taken: st. 4 also limits st. 3** (as in BIH-4021 and BIH-4027 for the same words in two other cantons). (1) What st. 4 governs is 'utvrđivanje slabog imovinskog stanja' as a
whole, the one finding čl. 15 st. 1 asks for; st. 3 is its negative part and uses the very term st. 2 defines. 'Lice iz stava (2)' names the person, not one step of the reckoning. (2) St. 4
leaves out the members' 'imovina' too. St. 2 asks only for the applicant's own property ('nema nekretnine i/ili drugu imovinu') and counts of the members their income alone; within čl. 15 it
is st. 3 that makes a member's property count. This is an inference, no clause 'osim ako'. Čl. 4 st. 1 c) also counts the means of household members, in general words, and says nothing of an
opponent.

**The other reading gives no collision either.** If st. 4 reaches only the reckoning of st. 2, st. 3 is a separate bar: the Institute finds st. 2 met without the opponent's means and
refuses under st. 3. The result for the applicant is the opposite, but both paragraphs are kept. They collide only if st. 4 reaches the whole finding and yet does not limit st. 3.
-/

namespace BihLaw.Findings.Bih4178

open BihLaw

/-- A family member of the applicant who lives in the same household. -/
structure Member where
  /-- 'punoljetnim članom svoje porodice' -/
  adult : Bool
  /-- 'takvog imovinskog stanja da je u mogućnosti da snosi njegove troškove advokatskih usluga' -/
  canPayLawyer : Bool
  /-- 'protivstranka su u postupku' -/
  opponent : Bool
  deriving DecidableEq, Repr

structure Applicant where
  /-- The family members in the household. -/
  members : List Member
  /-- The monthly income of the applicant and the household is within 30 % of the average pay and 10 % for each further member, the income of opponents left out. -/
  withinLimitWithoutOpponents : Bool
  /-- The applicant has real or other property that can be subject to enforcement. -/
  ownProperty : Bool

/-- What the Institute finds. -/
structure Determination where
  /-- The conditions of st. 2 are met. -/
  meetsSt2 : Bool
  /-- The applicant is held to be a person of poor means. -/
  poor : Bool

def law (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći"
    gazette := "Službene novine Zeničko-dobojskog kantona 1/14", article := article }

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
  { source := law "čl. 15 st. 3"
    scope := fun a => ∃ m ∈ a.members, m.OfMeans
    deontic := .duty fun _ d => d.poor = false }

/-- St. 3 as limited by st. 4: it does not hold where every member of means is an opponent. -/
def bar : Norm Applicant Determination :=
  { barAlone with exceptions := [ { source := law "čl. 15 st. 4", holds := fun a => ∀ m ∈ a.members, m.OfMeans → m.opponent = true } ] }

/-- St. 4 (quoted above), for the whole finding of poor means. Condition: a family member in the household is an opposing party. Compliant: both
the test of st. 2 and the result are those reached without the opponents' income and property. -/
def leftOut : Norm Applicant Determination :=
  { source := law "čl. 15 st. 4"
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

end BihLaw.Findings.Bih4178
