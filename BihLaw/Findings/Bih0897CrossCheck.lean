import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0897, cross-check (MH-1164)

Second formalization, written without reading `BihLaw.Findings.Bih0897` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1164 and the texts in `corpus/canton-10/zakon-o-prostornom-uredjenju/`
(Narodne novine Hercegbosanske županije 12/14) and
`corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24).

**The texts.**

* Cantonal čl. 36 st. 4: "Donošenjem odluke o pristupanju izradi detaljnoga plana prostornog uređenja, organ mjerodavan za njegovo
  donošenje donosi, po potrebi, i odluku o zabrani građenja na prostoru ili dijelu prostora za koji se plan izrađuje (članak 8.
  stavak 1. točka d) ovoga zakona). Odluka o zabrani građenja primjenjuje se do donošenja detaljnog plana uređenja, a najdulje tri
  godine od dana donošenja odluke o pristupanju izradi detaljnoga plana."
* Cantonal čl. 8 tač. d: under the ban no building is allowed, "izuzimajući tekuće održavanje, dogradnju u svrhu osiguranja
  osnovnih higijenskih uvjeta, konzerviranja građevina, a samo izuzetno, podizanje novih građevina i uređaja koji služe obveznom
  održavanju postojećeg dijela naselja".
* Federal čl. 23 st. 4: "Donošenjem odluke o pristupanju izradi planskog dokumenta zakonodavna tijela iz stava 1. ovog člana, po
  potrebi, donose i odluku o zabrani građenja na prostoru ili dijelu prostora za koji se plan izrađuje. Odluka o zabrani građenja
  primjenjuje se do donošenja planskog dokumenta a najduže u trajanju od dvije godine." St. 1 names the Parliament, the
  cantonal legislature and the municipal council.

**Reading.** The three years run from the decision to start the plan. The federal two years are the ban's own duration, so they
run from the ban; both laws have the ban adopted with the starting decision ('donošenjem odluke'). 'Po potrebi' is the body's
choice to adopt a ban; in the situation it has adopted one. The conduct is the time for which that ban is applied, in months
from its adoption. The cantonal sentence lets it be applied up to the third year; the federal one forbids it after the second.

**Why the federal law governs cantonal and municipal plans.** Its čl. 6 lists the cantonal, municipal and detailed plans among
the planning documents, čl. 5 st. 1 has the cantons and the municipalities plan by adopting them, and čl. 116a obliges the cantonal
assemblies to align their spatial-planning laws with it. The cantonal law has no clause that yields to the federal one, nor the
federal law one that yields to the cantonal on this question.

**The witness.** A municipal council decides to make a regulation plan and adopts the building ban the same day; the plan is
still not adopted after three years.
-/

namespace BihLaw.Findings.Bih0897CrossCheck

open BihLaw

/-- Who is competent to adopt the plan. -/
inductive Body where
  | parliament
  | cantonalAssembly
  | municipalCouncil
  deriving DecidableEq, Repr

/-- The planning documents: cantonal čl. 16, federal čl. 6. `parcellation` ('plan parcelacije') is the canton's auxiliary
plan, which the federal list does not have. -/
inductive Plan where
  | spatial
  | urban
  | zoning
  | regulation
  | urbanProject
  | parcellation
  deriving DecidableEq, Repr

/-- 'detaljni planovi prostornog uređenja' (cantonal čl. 16 tač. b), 'detaljni planski dokumenti' (federal čl. 6 tač. 3):
the same three. -/
def Plan.Detailed (p : Plan) : Prop := p = .zoning ∨ p = .regulation ∨ p = .urbanProject

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Hercegbosanske županije 12/14", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24"
    article }

/-- A building ban adopted for the area of a plan being made. Times are in full months. -/
structure Situation where
  inCanton10 : Bool
  plan : Plan
  body : Body
  /-- 'odluka o pristupanju izradi' has been adopted -/
  startDecision : Bool
  /-- 'odluka o zabrani građenja' was adopted with it, by the same body, for the plan's area or a part of it -/
  banWithDecision : Bool
  /-- months from the starting decision to the ban (0: adopted together, as both articles have it) -/
  banAfterDecision : Nat
  /-- the building proposed is one of the works cantonal čl. 8 tač. d leaves out of the ban -/
  exemptWork : Bool
  /-- months from the ban to the adoption of the plan; `none`: not adopted -/
  planAdoptedAfter : Option Nat
  deriving DecidableEq, Repr

/-- `m` is not after the adoption of the plan ('do donošenja'). -/
def UntilPlan (s : Situation) (m : Nat) : Prop := ∀ a, s.planAdoptedAfter = some a → m ≤ a

/-- Cantonal čl. 36 st. 4: the ban for a detailed plan may be applied until the plan is adopted, at most three years from the
starting decision. The works of čl. 8 tač. d are exceptions. -/
def cantonBan : Norm Situation Nat where
  source := cantonSrc "čl. 36 st. 4"
  enacted := 20140802
  scope s := s.inCanton10 = true ∧ s.plan.Detailed ∧ (s.body = .cantonalAssembly ∨ s.body = .municipalCouncil) ∧
    s.startDecision = true ∧ s.banWithDecision = true
  exceptions := [{ source := cantonSrc "čl. 8 tač. d", holds := fun s => s.exemptWork = true }]
  deontic := .permission fun s m => UntilPlan s m ∧ s.banAfterDecision + m ≤ 36

/-- Federal čl. 23 st. 4, for every planning document of čl. 6 and every body of čl. 23 st. 1: the ban is applied until the
document is adopted, and for two years at most. -/
def fbihBan : Norm Situation Nat where
  source := fbihSrc "čl. 23 st. 4"
  enacted := 20060126
  scope s := s.plan ≠ .parcellation ∧ s.startDecision = true ∧ s.banWithDecision = true
  deontic := .duty fun s m => UntilPlan s m ∧ m ≤ 24

def slowPlan : Situation :=
  { inCanton10 := true, plan := .regulation, body := .municipalCouncil, startDecision := true, banWithDecision := true
    banAfterDecision := 0, exemptWork := false, planAdoptedAfter := none }

/-- A municipal regulation plan in Kanton 10 is not adopted for three years. The cantonal law has the ban applied against a new
building in the thirty-sixth month; the federal law ended it after the twenty-fourth. Two legal orders, neither yields. -/
theorem conflict : GenuineConflict cantonBan fbihBan := by
  refine ⟨slowPlan, ⟨⟨⟨rfl, Or.inr (Or.inl rfl), Or.inr rfl, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩, 36, ⟨?_, by decide⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonBan, fbihBan, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  · simp [cantonBan, slowPlan]
  · intro a h; cases h
  · intro h; exact absurd h.2 (by decide)

/-- When the plan is adopted within two years of the ban, the two laws agree on it. -/
theorem no_collision_when_adopted_in_time (s : Situation) (a : Nat) (h : s.planAdoptedAfter = some a) (ha : a ≤ 24) :
    ¬ Collide cantonBan fbihBan s := by
  intro ⟨_, _, m, hm, hn⟩
  exact hn ⟨hm.1, Nat.le_trans (hm.1 a h) ha⟩

end BihLaw.Findings.Bih0897CrossCheck
