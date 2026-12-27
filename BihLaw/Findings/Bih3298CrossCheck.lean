import BihLaw.Defeasible

/-!
# BIH-3298, cross-check (MH-2424): who concludes the branch agreement for a municipality's public institutions

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Zakon o radu of Zapadnohercegovački kanton:

* čl. 137 st. 3: "Granske kolektivne ugovore za uposlenike u tijelima državne službe, sudske vlasti, javnih ustanova i drugih proračunskih korisnika
  na području Županije zaključuju mjerodavna ministarstva, odnosno Vlada Županije s jedne strane i reprezentativni sindikati … s druge strane."
* čl. 137a st. 1: "Granski kolektivni ugovor za područja djelatnosti koja se financiraju iz proračuna ili izvanproračunskih fondova, zaključuju
  Vlada Županije, odnosno nadležna ministarstva s jedne strane i reprezentativni sindikati tih područja djelatnosti s druge strane."
* čl. 137a st. 2: "Granske kolektivne ugovore za javna poduzeća i javne ustanove čiji je osnivač Županija, grad ili općina, zaključuju
  reprezentativni sindikati i osnivači."

**Budget users.** 'Javnih ustanova i drugih proračunskih korisnika': the public institutions of čl. 137 st. 3 are those that are budget users.
'Na području Županije' is not 'of the canton's budget', and the canton's law on budgets covers the budgets of towns and municipalities too
(Zakon o proračunima, čl. 1), so an institution on a municipality's budget is one of them.

**Conditions that cross.** Čl. 137 st. 3 also covers state bodies, čl. 137a st. 2 also public companies: neither is narrower. Čl. 137a came
with 23/25, which also amended čl. 137, but both are parts of one act.

**The founder.** For the canton's own institutions the founder acts through its Government, and the two rules can be met together. The conflict
is about a town's or a municipality's.

**The other reading.** Čl. 137a st. 1 can be read as taking everything financed from a budget out of st. 2, which would then keep public
companies and institutions without a budget. The text does not say so: st. 2 names 'javne ustanove čiji je osnivač Županija, grad ili općina'
without that limit, and as the rule for a named kind of employer it is just as well read as the special one. `Reading` carries both;
`no_collision_if_residual` shows that the conflict rests on the first.
-/

namespace BihLaw.Findings.Bih3298CrossCheck

inductive Employer where
  /-- 'tijelima državne službe' -/
  | stateBody
  /-- 'sudske vlasti' -/
  | judiciary
  /-- 'javne ustanove' -/
  | publicInstitution
  /-- 'javna poduzeća' -/
  | publicCompany
  | other
  deriving Repr, DecidableEq

inductive Founder where
  | canton
  /-- 'grad ili općina' -/
  | localUnit
  | someoneElse
  deriving Repr, DecidableEq

/-- How čl. 137a st. 2 stands to its st. 1. -/
inductive Reading where
  /-- st. 2 covers every public institution founded by the canton, a town or a municipality -/
  | asWritten
  /-- st. 2 covers only what is not financed from a budget or an extra-budgetary fund -/
  | residual
  deriving Repr, DecidableEq

/-- One collective agreement and the employers it is for. -/
structure Agreement where
  /-- 'granski' -/
  branch : Bool
  /-- 'na području Županije' -/
  inCanton : Bool
  employer : Employer
  founder : Founder
  /-- 'proračunskih korisnika': financed from the budget of the canton, a town or a municipality -/
  budgetUser : Bool
  /-- another law or a treaty in force has its own rule (čl. 1) -/
  otherLawOtherwise : Bool
  deriving Repr

/-- Who concludes the agreement. -/
structure Signatories where
  /-- 'mjerodavna ministarstva, odnosno Vlada Županije' -/
  ministriesOrGovernment : Bool
  /-- 'osnivači' -/
  founders : Bool
  /-- 'reprezentativni sindikati' -/
  unions : Bool
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def otherLaw : Exception Agreement :=
  { source := law "čl. 1", holds := fun a => a.otherLawOtherwise = true }

/-- Čl. 137 st. 3: a branch agreement for these employers in the canton is concluded by the ministries or the Government, with the unions. It does
not ask that nobody else sign. -/
def ministries : Norm Agreement Signatories :=
  { source := law "čl. 137 st. 3"
    scope := fun a => a.branch = true ∧ a.inCanton = true ∧
      (a.employer = .stateBody ∨ a.employer = .judiciary ∨ a.budgetUser = true)
    exceptions := [otherLaw]
    deontic := .duty fun _ c => c.ministriesOrGovernment = true ∧ c.unions = true }

/-- Čl. 137a st. 2: the unions and the founders may conclude it, with no one else. On the residual reading st. 1 is an exception. -/
def founders (r : Reading) : Norm Agreement Signatories :=
  { source := law "čl. 137a st. 2"
    scope := fun a => a.branch = true ∧ a.inCanton = true ∧ (a.employer = .publicCompany ∨ a.employer = .publicInstitution) ∧
      (a.founder = .canton ∨ a.founder = .localUnit)
    exceptions := [otherLaw, { source := law "čl. 137a st. 1", holds := fun a => r = .residual ∧ a.budgetUser = true }]
    deontic := .permission fun a c => c.unions = true ∧ c.founders = true ∧
      (c.ministriesOrGovernment = true → a.founder = .canton) }

/-- A branch agreement for the kindergartens that the municipalities of the canton founded and finance from their budgets. -/
def witness : Agreement :=
  { branch := true, inCanton := true, employer := .publicInstitution, founder := .localUnit, budgetUser := true, otherLawOtherwise := false }

theorem collide : Collide (founders .asWritten) ministries witness := by
  refine ⟨⟨⟨rfl, rfl, Or.inr rfl, Or.inr rfl⟩, ?_⟩, ⟨⟨rfl, rfl, Or.inr (Or.inr rfl)⟩, ?_⟩,
    ⟨false, true, true⟩, ⟨rfl, rfl, fun h => Bool.noConfusion h⟩, fun h => Bool.noConfusion h.1⟩
  · simp [founders, otherLaw, witness]
  · simp [ministries, otherLaw, witness]

/-- Neither set of conditions is narrower: a public company off the budget falls only under čl. 137a st. 2, a state body only under čl. 137 st. 3. -/
theorem crossing : ¬ MoreSpecific (founders .asWritten) ministries ∧ ¬ MoreSpecific ministries (founders .asWritten) := by
  constructor
  · refine not_moreSpecific_of (t := { witness with employer := .publicCompany, budgetUser := false })
      ⟨rfl, rfl, Or.inl rfl, Or.inr rfl⟩ ?_
    simp [ministries, witness]
  · refine not_moreSpecific_of (t := { witness with employer := .stateBody }) ⟨rfl, rfl, Or.inl rfl⟩ ?_
    simp [founders, witness]

/-- **The conflict.** The municipalities, as founders, and the unions conclude the agreement for the kindergartens. Čl. 137a st. 2 allows it; čl. 137
st. 3 asks for the ministry or the canton's Government. -/
theorem conflict : GenuineConflict (founders .asWritten) ministries :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl crossing.1 crossing.2
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: if čl. 137a st. 1 takes everything on a budget out of st. 2, a public institution never falls under both rules. -/
theorem no_collision_if_residual (a : Agreement) (h : a.budgetUser = true) : ¬ Collide (founders .residual) ministries a :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), rfl, h⟩

/-- Control: an institution that is not a budget user is outside čl. 137 st. 3. -/
theorem no_collision_off_budget (a : Agreement) (he : a.employer = .publicInstitution) (h : a.budgetUser = false) :
    ¬ Collide (founders .asWritten) ministries a := by
  intro hc
  have hs := hc.2.1.1.2.2
  rw [he, h] at hs
  simp at hs

end BihLaw.Findings.Bih3298CrossCheck
