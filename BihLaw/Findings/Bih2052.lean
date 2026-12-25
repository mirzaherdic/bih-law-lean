import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2052 (rejected): plan of needed specialisations: adopted by the cantonal minister (ŽZH Zakon o zdravstvenoj zaštiti čl. 131 st. 2) vs the annual plan adopted by the federal minister (FBiH Zakon o zdravstvenoj zaštiti čl. 154 st. 3)

Zapadnohercegovački kanton: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22).
Federation: Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13). Formalized in MH-1486.

**Why the finding is rejected.** The two texts order two acts, and both can be done.
* Cantonal st. 2 has two sentences: 'Plan potrebnih specijalizacija i subspecijalizacija donosi Ministar.' and 'Odobrenje za
  specijalizaciju odnosno subspecijalizaciju daje federalni ministar.' It does not say that the approval rests on the cantonal
  plan. Posavina čl. 84 st. 3 and Kanton 10 čl. 88 st. 3 do say so ('na temelju … plana … kojeg donosi'), and that link is the
  collision of BIH-2051 and BIH-0883.
* The federal law gives the cantonal ministry a planning act of its own: 'Godišnji prijedlog specijalizacija odnosno
  subspecijalizacija za područje kantona' (čl. 154 st. 5), which the cantonal ministry 'utvrđuje' from the needs of the canton's
  institutions and practices (rulebook 75/20, čl. 11 st. 2). A cantonal plan of needs adopted by the minister serves as that
  proposal; no federal provision forbids the canton to adopt one.
* The cantonal law regulates health care 'na području Županije' (čl. 1), and a cantonal minister's plan is a plan for the canton.

So the cantonal minister adopts the canton's plan, the federal minister the annual plan on the canton's proposal, and the approval
rests on the latter (`both_acts_honour_both`, `not_genuine`). MH-214 dropped the pair on this ground; the rulebook, read since,
separates the two steps and confirms it. A plan that differs from the federal one is then a proposal not accepted, not a breach.

They would collide only if there were a single plan to adopt (`one_plan_clash`). The common words 'plan potrebnih
specijalizacija i subspecijalizacija' speak for that reading, and it is the weak point of the rejection.
-/

namespace BihLaw.Findings.Bih2052

inductive Body where
  /-- 'Ministar' of cantonal čl. 131 st. 2: the cantonal one, the federal minister being named apart in the next sentence. -/
  | cantonalMinister
  | federalMinister
  deriving DecidableEq, Repr

/-- A planning year for specialisations in the canton. -/
structure Year where
  /-- The cantonal ministry has sent its proposal (rulebook čl. 11 st. 3: by the end of September). -/
  proposalSent : Bool
  deriving DecidableEq, Repr

/-- What is done in the year. -/
structure Planning where
  /-- The cantonal minister adopts the plan of the canton's needs. -/
  cantonalPlanAdopted : Bool
  /-- The federal minister adopts the annual plan. -/
  federalPlanAdopted : Bool
  /-- Whose plan the approvals rest on. -/
  approvalsRestOn : Body
  /-- Who gives the approvals. -/
  approvalsBy : Body
  deriving DecidableEq, Repr

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article := "čl. 131 st. 2" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 154 st. 3" }

/-- Cantonal čl. 131 st. 2: "Plan potrebnih specijalizacija i subspecijalizacija donosi Ministar. Odobrenje za specijalizaciju
odnosno subspecijalizaciju daje federalni ministar." -/
def cantonalPlan : Norm Year Planning :=
  { source := cantonSource
    enacted := 20130216
    scope := fun _ => True
    deontic := .duty fun _ p => p.cantonalPlanAdopted = true ∧ p.approvalsBy = .federalMinister }

/-- Federal čl. 154 st. 3: "Odobrenje za specijalizaciju, odnosno subspecijalizaciju daje federalni ministar, na osnovu
godišnjeg plana potrebnih specijalizacija i subspecijalizacija koji donosi na prijedlog kantonalnih ministarstava zdravstva."
Condition: the proposal is there. -/
def federalPlan : Norm Year Planning :=
  { source := fbihSource
    enacted := 20100810
    scope := fun y => y.proposalSent = true
    deontic := .duty fun _ p => p.federalPlanAdopted = true ∧ p.approvalsRestOn = .federalMinister ∧
      p.approvalsBy = .federalMinister }

/-- Both ministers adopt their plan; approvals are the federal minister's, on the federal plan. -/
def bothActs : Planning :=
  { cantonalPlanAdopted := true, federalPlanAdopted := true, approvalsRestOn := .federalMinister,
    approvalsBy := .federalMinister }

/-- Doing both acts meets what each norm asks. -/
theorem both_acts_honour_both :
    (bothActs.cantonalPlanAdopted = true ∧ bothActs.approvalsBy = .federalMinister) ∧
      (bothActs.federalPlanAdopted = true ∧ bothActs.approvalsRestOn = .federalMinister ∧
        bothActs.approvalsBy = .federalMinister) :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl, rfl⟩⟩

theorem no_collision (y : Year) : ¬ Collide cantonalPlan federalPlan y :=
  fun ⟨_, _, h⟩ => h bothActs both_acts_honour_both

/-- No year is a genuine conflict: the rejection of BIH-2052. -/
theorem not_genuine : ∀ y, ¬ GenuineConflictAt cantonalPlan federalPlan y :=
  fun y h => no_collision y h.1

/-- Both norms govern a year in which the proposal was sent (the theorem above is not vacuous). -/
theorem both_apply : cantonalPlan.applies ⟨true⟩ ∧ federalPlan.applies ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl⟩

/-- The candidate's reading, not taken: one plan, and each text names who adopts it. -/
theorem one_plan_clash :
    ∀ adoptedBy : Body, ¬ (adoptedBy = .cantonalMinister ∧ adoptedBy = .federalMinister) := by
  intro b ⟨h1, h2⟩
  rw [h1] at h2
  exact Body.noConfusion h2

end BihLaw.Findings.Bih2052
