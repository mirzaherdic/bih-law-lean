import BihLaw.Defeasible

/-!
# BIH-0767, cross-check (MH-1131)

Second formalization, written from the articles' text without the first module.

How long a building ban adopted with the decision to make a detailed plan may be applied: up to three
years from that decision under the law of Srednjobosanski kanton, at most two years under the
Federation's law, which names the cantonal legislature and the municipal council as its addressees.
-/

namespace BihLaw.Findings.Bih0767CrossCheck

/-- The planning documents of the FBiH law's čl. 6 st. 2 the two rules speak of. -/
inductive Plan where
  | spatial
  | urban
  | zoning
  | regulation
  | urbanProject
  deriving DecidableEq

/-- 'detaljni planovi': SBK čl. 16 tač. b and FBiH čl. 6 st. 2 tač. 3 list the same three. -/
def Plan.Detailed (p : Plan) : Prop := p = .zoning ∨ p = .regulation ∨ p = .urbanProject

inductive Body where
  | federalParliament
  | cantonalAssembly
  | municipalCouncil
  deriving DecidableEq

/-- A plan being made in Srednjobosanski kanton. Times in full months from the decision to start
making it ('odluka o pristupanju izradi'), twelve to a year. -/
structure Case where
  plan : Plan
  body : Body
  /-- The body adopted the decision to start making the plan. -/
  startDecision : Bool
  /-- With it, it adopted a building ban ('i odluku o zabrani građenja') for the plan's area. -/
  banAdopted : Bool
  /-- Months from the start decision to the ban decision. -/
  banDelay : Nat
  /-- The month in which the plan is adopted. -/
  planAdopted : Nat

/-- The month, from the start decision, up to which the ban is applied. -/
structure Conduct where
  appliedUntil : Nat

/-- SBK Zakon o prostornom uređenju čl. 35 st. 4: "Donošenjem odluke o pristupanju izradi detaljnoga
plana prostornog uređenja, organ nadležan za njegovo donošenje donosi, prema potrebi, i odluku o
zabrani građenja na prostoru ili dijelu prostora za koji se plan izrađuje [tačka d) stava (1) člana 8.
ovoga zakona]. Odluka o zabrani građenja primjenjuje se do donošenja detaljnoga plana uređenja, a
najdulje tri godine od dana donošenja odluke o pristupanju izradi detaljnoga plana." Čl. 8 tač. d
says what the ban forbids; it sets no other time. The body is the Assembly or the council (st. 1). -/
def threeYears : Norm Case Conduct where
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o prostornom uređenju"
      gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25"
      article := "čl. 35 st. 4" }
  scope := fun s => s.plan.Detailed ∧ (s.body = .cantonalAssembly ∨ s.body = .municipalCouncil) ∧
    s.startDecision = true ∧ s.banAdopted = true
  deontic := .permission fun s c => c.appliedUntil ≤ s.planAdopted ∧ c.appliedUntil ≤ 36

/-- FBiH Zakon o prostornom planiranju čl. 23 st. 4: "Donošenjem odluke o pristupanju izradi planskog
dokumenta zakonodavna tijela iz stava 1. ovog člana, po potrebi, donose i odluku o zabrani građenja na
prostoru ili dijelu prostora za koji se plan izrađuje. Odluka o zabrani građenja primjenjuje se do
donošenja planskog dokumenta a najduže u trajanju od dvije godine." St. 1 names the bodies:
"Parlament, zakonodavno tijelo kantona ili općinsko vijeće". Any planning document of čl. 6, so also
a detailed plan (čl. 7 tač. 7).

The two years are the ban's own duration, so they are counted here from the ban decision, the reading
more favourable to the canton. The paragraph has no clause giving way to cantonal law, and čl. 116a
obliges the cantons to align their spatial planning laws with it. -/
def twoYears : Norm Case Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24"
      article := "čl. 23 st. 4" }
  enacted := 20060126
  scope := fun s => s.startDecision = true ∧ s.banAdopted = true
  deontic := .duty fun s c => c.appliedUntil ≤ s.planAdopted ∧ c.appliedUntil ≤ s.banDelay + 24

/-- A municipal regulation plan, the ban adopted with the start decision, the plan adopted only after
40 months. -/
def witness : Case := ⟨.regulation, .municipalCouncil, true, true, 0, 40⟩

theorem collide : Collide threeYears twoYears witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ⟨30⟩, ?_, ?_⟩
  · exact ⟨Or.inr (Or.inl rfl), Or.inr rfl, rfl, rfl⟩
  · exact ⟨rfl, rfl⟩
  · exact ⟨by decide, by decide⟩
  · intro h; exact absurd h.2 (by decide)

/-- A municipal council starts making a regulation plan and bans building in its area the same day;
the plan takes 40 months. The canton's law lets the ban run for 36 months, so it may be applied in the
30th; the Federation's law ends it after 24. The laws are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict threeYears twoYears :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) id id⟩

/-- The clash does not depend on the witness: it arises for every such ban adopted less than a year
after the start decision when the plan is not adopted within two years of the ban, if the body set no
shorter term for its ban (a case this model leaves out and the first module has). -/
theorem collide_of_late_plan {s : Case} (h : threeYears.scope s) (hd : s.banDelay < 12)
    (hp : s.banDelay + 24 < s.planAdopted) : Collide threeYears twoYears s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.2.2,
    ⟨s.banDelay + 25⟩, ?_, ?_⟩
  · exact ⟨by show s.banDelay + 25 ≤ _; omega, by show s.banDelay + 25 ≤ 36; omega⟩
  · intro h
    have h2 : s.banDelay + 25 ≤ s.banDelay + 24 := h.2
    omega

end BihLaw.Findings.Bih0767CrossCheck
