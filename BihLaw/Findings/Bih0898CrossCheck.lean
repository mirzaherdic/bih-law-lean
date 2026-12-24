import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0898, cross-check (MH-1164)

Second formalization, written without reading `BihLaw.Findings.Bih0898` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1164 and the texts in `corpus/canton-10/zakon-o-prostornom-uredjenju/`
(Narodne novine Hercegbosanske županije 12/14) and
`corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24).

**The texts.**

* Cantonal čl. 30 st. 3: "Izmjena detaljnog plana prostornog uređenja može se donijeti najranije tri godina nakon donošenja
  detaljnog plana."
* Cantonal čl. 45 st. 3: "Najraniji rok za pokretanje inicijative za izmjenu planskog dokumenta je tri godine od dana stupanja na
  snagu tog planskog dokumenta."
* Cantonal čl. 36 st. 1: the Assembly or the municipal council first adopts a decision to start the amendment.
* Federal čl. 22 st. 4: "Izmjena detaljnog plana uređenja može se donijeti najranije pet godina nakon donošenja detaljnog plana."

**Reading.** 'Može se donijeti najranije' states a power and its earliest time. In the canton's law it allows an amendment after
three years; in the federal law it forbids one before five. Čl. 45 st. 3 pushes the amendment somewhat past the third year, as the
initiative may come only three years after the plan enters into force; it is a condition of what the canton allows, and
leaves most of the two years between the limits open. Federal čl. 22 is not limited to the Parliament's plans: st. 3 and st. 6 say so
where they mean only those, st. 4 does not, and st. 5 speaks of the detailed plans of the canton and the municipality.

**Why the federal law governs cantonal and municipal plans.** Its čl. 6 lists the cantonal, municipal and detailed plans among
the planning documents, čl. 5 st. 1 has the cantons and the municipalities plan by adopting them, and čl. 116a obliges the cantonal
assemblies to align their spatial-planning laws with it. The cantonal law has no clause that yields to the federal one, nor the
federal law one that yields to the cantonal on this question.

**The witness.** The regulation plan of a municipality in Kanton 10 entered into force a month after its adoption. The initiative
comes in the 38th month and the council adopts the amendment in the 48th.
-/

namespace BihLaw.Findings.Bih0898CrossCheck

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

/-- A detailed plan in force whose amendment is considered. -/
structure Situation where
  inCanton10 : Bool
  plan : Plan
  body : Body
  /-- months from the plan's adoption ('donošenje') to its entry into force -/
  inForceAfter : Nat
  deriving DecidableEq, Repr

/-- The amendment's course, in full months from the adoption of the plan. -/
structure Amendment where
  /-- the initiative (cantonal čl. 45) -/
  initiative : Nat
  /-- the decision to start the amendment (cantonal čl. 36 st. 1) -/
  startDecision : Nat
  /-- the adoption of the amendment -/
  adoption : Nat
  deriving DecidableEq, Repr

/-- Cantonal čl. 30 st. 3 with čl. 36 st. 1 and čl. 45 st. 3. -/
def cantonAmendment : Norm Situation Amendment where
  source := cantonSrc "čl. 30 st. 3"
  enacted := 20140802
  scope s := s.inCanton10 = true ∧ s.plan.Detailed ∧ (s.body = .cantonalAssembly ∨ s.body = .municipalCouncil)
  deontic := .permission fun s c =>
    36 ≤ c.adoption ∧ s.inForceAfter + 36 ≤ c.initiative ∧ c.initiative ≤ c.startDecision ∧ c.startDecision ≤ c.adoption

/-- Federal čl. 22 st. 4, for every detailed plan of čl. 6 tač. 3, whoever adopts it. -/
def fbihAmendment : Norm Situation Amendment where
  source := fbihSrc "čl. 22 st. 4"
  enacted := 20060126
  scope s := s.plan.Detailed
  deontic := .duty fun _ c => 60 ≤ c.adoption

def municipalPlan : Situation :=
  { inCanton10 := true, plan := .regulation, body := .municipalCouncil, inForceAfter := 1 }

/-- The council amends the municipality's regulation plan four years after its adoption, on an initiative made more than three
years after its entry into force: the cantonal law allows it, the federal law not before the fifth year. Two legal
orders, neither yields. -/
theorem conflict : GenuineConflict cantonAmendment fbihAmendment :=
  ⟨municipalPlan, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl rfl), Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
    { initiative := 38, startDecision := 39, adoption := 48 },
    ⟨by decide, by decide, by decide, by decide⟩, fun h => absurd h (by decide)⟩,
    unsettled_of_order_ne (by simp [cantonAmendment, fbihAmendment, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0898CrossCheck
