import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0897: building ban adopted with the decision to make a detailed plan: applied for up to three years (Kanton 10 Zakon o prostornom uređenju čl. 36 st. 4) vs for at most two years (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 23 st. 4)

Kanton 10 (Hercegbosanska županija): Zakon o prostornom uređenju (ZPU, Narodne novine Hercegbosanske županije 12/14, as published;
no amending act found). Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24). The federal amendments are applied in
`corpus/`, no official consolidation. Formalized in MH-837; the twin of BIH-0767 (Srednjobosanski kanton) and BIH-0813 (Županija
Zapadnohercegovačka), decided the same way.

Why FBiH čl. 23 st. 4 reaches the plans of the Canton and its municipalities, although čl. 1 st. 1 speaks of planning 'na nivou
Federacije'.
* st. 4 speaks to the 'zakonodavna tijela iz stava 1. ovog člana', and st. 1 names 'Parlament, zakonodavno tijelo kantona ili
  općinsko vijeće'. st. 6, by contrast, limits itself to documents 'od značaja za Federaciju'.
* The detailed plans of the cantonal act (čl. 16 tač. b: zoning plan, regulation plan, urban project) are the detailed planning
  documents of FBiH čl. 6 st. 2 tač. 3.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. ZPU čl. 35 has the documents made under the federal methodology, which sets no length for this ban (its
  čl. 66 st. 3 concerns a ban in the decision on implementing an adopted plan). FBiH čl. 116a obliges the assemblies to
  harmonise their laws and does not say which norm applies until they do.

Modelling choices.
* The situation: a request for building works in an area under a ban, at one moment. The conduct: whether the authority applies
  the ban to it.
* Time is counted by the month in which the moment falls: months 1 to 24 make up two years, 1 to 36 three. The witness is well
  inside the third year, so nothing turns on how the last day is counted.
* The two periods start differently: 'od dana donošenja odluke o pristupanju izradi' (ZPU), and the ban's own 'trajanje' (FBiH).
  Both are kept. Under both laws the ban is adopted with the decision ('Donošenjem odluke o pristupanju izradi …'); where it came
  a year later, there is no collision (`no_collision_ban_a_year_later`).
* A ban of ZPU čl. 8 tač. d on another ground (future development, infrastructure, waters, heritage) is not of čl. 36 st. 4.
* Whether a council may adopt a second ban after the first has ended is not modelled.
-/

namespace BihLaw.Findings.Bih0897

open BihLaw

/-- The body that adopts the plan and the ban. -/
inductive Adopter where
  /-- Skupština Županije. -/
  | assembly
  /-- Općinsko vijeće. -/
  | council
  deriving DecidableEq, Repr

/-- The detailed plans of ZPU čl. 16 tač. b, all detailed planning documents of FBiH čl. 6 st. 2 tač. 3. -/
inductive DetailedPlan where
  | zoningPlan
  | regulationPlan
  | urbanProject
  deriving DecidableEq, Repr

/-- A request for building works in an area under a building ban in the Canton, at one moment. -/
structure Request where
  adopter : Adopter
  plan : DetailedPlan
  /-- The ban was adopted because a decision to make the detailed plan was adopted, not on another ground of ZPU čl. 8 tač. d. -/
  forPlanMaking : Bool
  /-- The plan has been adopted by now. -/
  planAdopted : Bool
  /-- The month since the decision to make the plan in which the moment falls (the first is 1). -/
  monthSinceDecision : Nat
  /-- The month since the ban's adoption in which the moment falls. -/
  monthSinceBan : Nat
  /-- The body gave its ban a shorter term, and that term has run out. -/
  ownTermEnded : Bool
  /-- Works ZPU čl. 8 tač. d allows despite the ban: current maintenance, an extension for basic hygiene, conservation
  and, by exception and on the basis of the decision on the ban, new buildings and devices needed to maintain the existing part of
  the settlement. -/
  exemptWork : Bool
  deriving Repr

/-- What the authority does with the request. -/
structure Handling where
  /-- It applies the ban and allows no building. -/
  banApplied : Bool
  deriving DecidableEq, Repr

/-- ZPU čl. 36 st. 4: "Donošenjem odluke o pristupanju izradi detaljnoga plana prostornog uređenja, organ mjerodavan za njegovo
donošenje donosi, po potrebi, i odluku o zabrani građenja na prostoru ili dijelu prostora za koji se plan izrađuje (članak 8.
stavak 1. točka d) ovoga zakona). Odluka o zabrani građenja primjenjuje se do donošenja detaljnog plana uređenja, a najdulje tri
godine od dana donošenja odluke o pristupanju izradi detaljnoga plana." čl. 8 tač. d: "Na tim područjima ne dopušta se nikakva
izgradnja građevina i uređaja, izuzimajući tekuće održavanje, dogradnju u svrhu osiguranja osnovnih higijenskih uvjeta,
konzerviranja građevina, a samo izuzetno, podizanje novih građevina i uređaja koji služe obveznom održavanju postojećeg dijela
naselja (…) na temelju odluke o režimu zabrane građenja."

Conditions encoded: a ban adopted for the making of a detailed plan; the plan not adopted; at most three years since the
decision to make it; the ban's own shorter term, if any, not ended; a work čl. 8 tač. d does not exempt. Allowed: applying the
ban. -/
def banThreeYears : Norm Request Handling :=
  ({ source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o prostornom uređenju",
                 gazette := "Narodne novine Hercegbosanske županije 12/14", article := "čl. 36 st. 4" }
     applies := fun s => s.forPlanMaking = true ∧ s.planAdopted = false ∧ s.monthSinceDecision ≤ 36 ∧
       s.ownTermEnded = false ∧ s.exemptWork = false
     allows := fun _ c => c.banApplied = true } : Permission Request Handling).toNorm

/-- FBiH čl. 23 st. 4: "Donošenjem odluke o pristupanju izradi planskog dokumenta zakonodavna tijela iz stava 1. ovog člana, po
potrebi, donose i odluku o zabrani građenja na prostoru ili dijelu prostora za koji se plan izrađuje. Odluka o zabrani građenja
primjenjuje se do donošenja planskog dokumenta a najduže u trajanju od dvije godine."

Conditions encoded: a ban adopted for the making of a planning document, by any body of st. 1. Compliant: the ban is applied
only while the document is not adopted and at most two years. -/
def banTwoYears : Norm Request Handling :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 23 st. 4" }
    scope := fun s => s.forPlanMaking = true
    deontic := .duty fun s c => c.banApplied = true → s.planAdopted = false ∧ s.monthSinceBan ≤ 24 }

/-- Every case of ZPU čl. 36 st. 4 in which the ban is more than two years old is a collision. -/
theorem collide_of (s : Request) (h : banThreeYears.scope s) (hb : 24 < s.monthSinceBan) :
    Collide banThreeYears banTwoYears s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.1,
    ⟨⟨true⟩, rfl, fun hc => Nat.not_lt.mpr (hc rfl).2 hb⟩⟩

/-- Witness: a new house, two years and some weeks after the council's decision and ban, the regulation plan not adopted. -/
def witness : Request :=
  { adopter := .council, plan := .regulationPlan, forPlanMaking := true, planAdopted := false, monthSinceDecision := 26,
    monthSinceBan := 26, ownTermEnded := false, exemptWork := false }

/-- The witness in words: a municipal council in the Canton decided to make a regulation plan and, with that decision, banned
building in its area without setting a shorter term. In the 26th month the plan is not adopted, and an owner asks to build a
house. ZPU čl. 36 st. 4 lets the ban be applied until three years from the decision. FBiH čl. 23 st. 4 lets it be applied for
two years at most, so it may no longer stop the owner. The norms are of two legal orders and neither yields, so no reconciling
rule decides. -/
theorem conflict : GenuineConflict banThreeYears banTwoYears :=
  ⟨witness, collide_of witness ⟨rfl, rfl, by decide, rfl, rfl⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in the ban's first two years the two laws agree. -/
theorem no_collision_first_two_years (s : Request) (h : s.monthSinceBan ≤ 24) :
    ¬ Collide banThreeYears banTwoYears s :=
  fun ⟨⟨⟨_, hp, _⟩, _⟩, _, _, _, hn⟩ => hn (fun _ => ⟨hp, h⟩)

/-- Control: a ban adopted at least a year after the decision ends under the cantonal law before its own two years are over. -/
theorem no_collision_ban_a_year_later (s : Request) (h : s.monthSinceBan + 12 ≤ s.monthSinceDecision) :
    ¬ Collide banThreeYears banTwoYears s := by
  intro hc
  have h36 : s.monthSinceDecision ≤ 36 := hc.1.1.2.2.1
  exact no_collision_first_two_years s (by omega) hc

/-- Control: a ban on another ground of ZPU čl. 8 tač. d is outside both norms. -/
theorem no_collision_other_ground (s : Request) (h : s.forPlanMaking = false) :
    ¬ Collide banThreeYears banTwoYears s := by
  intro ⟨⟨⟨hp, _⟩, _⟩, _⟩
  rw [h] at hp
  exact Bool.noConfusion hp

end BihLaw.Findings.Bih0897
