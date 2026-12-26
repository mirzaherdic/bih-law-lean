import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3298: branch agreement for budget-funded institutions of a town or municipality: concluded by the founders (ŽZH čl. 137a st. 2) vs by a ministry or the Government (čl. 137 st. 3)

Formalized in MH-2301. Act: Zapadnohercegovački kanton, Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; "ŽZH"; the
corpus's consolidation, not an official one). Both articles have their text from 23/25 (in force 29. 10. 2025).

* ŽZH čl. 137a st. 2: 'Granske kolektivne ugovore za javna poduzeća i javne ustanove čiji je osnivač Županija, grad ili općina, zaključuju
  reprezentativni sindikati i osnivači.'
* ŽZH čl. 137 st. 3: 'Granske kolektivne ugovore za uposlenike u tijelima državne službe, sudske vlasti, javnih ustanova i drugih proračunskih
  korisnika na području Županije zaključuju mjerodavna ministarstva, odnosno Vlada Županije s jedne strane i reprezentativni sindikati … s druge
  strane.'
* ŽZH čl. 137a st. 1: 'Granski kolektivni ugovor za područja djelatnosti koja se financiraju iz proračuna ili izvanproračunskih fondova, zaključuju
  Vlada Županije, odnosno nadležna ministarstva s jedne strane i reprezentativni sindikati tih područja djelatnosti s druge strane.'

**Who is a budget user?** The canton's law on budgets (Zakon o proračunima u Županiji Zapadnohercegovačkoj) regulates the budget of the canton
'i proračuna gradova i općina' (čl. 1); budget users are 'ministarstva i ostala tijela uprave i ostali koji su u proračun uvršteni kao proračunski
korisnici', and the register lists those 'županijskog, općinskog i gradskog proračuna' (čl. 2). So an institution in a town's budget is one.
'Na području Županije' in čl. 137 st. 3 points the same way. On the narrower reading (users of the canton's budget only) nothing collides
(`no_collision_if_cantonal_budget_only`).

**What collides.** An agreement is free ('može se zaključiti', čl. 136 st. 1), so čl. 137a st. 2 is read as a power of the founders and the union.
Čl. 137 st. 3 makes a ministry or the Government the other side. Where the canton is the founder its Government or ministry signs for it and nothing
collides (`no_collision_if_canton_founded`). If the municipality and the ministry sign together, both rules are met; the clash is about the agreement
the founder and the union conclude alone.

**Priority.** One act: no *posterior*. The conditions cross, also for public institutions alone: čl. 137 st. 3 covers an institution of the
Federation in the canton, čl. 137a st. 2 one that no budget pays. No clause orders them. If the budget in čl. 137 st. 3 did not qualify public
institutions ('javnih ustanova i drugih proračunskih korisnika': 'drugih' shows that it does), its limb on institutions would be the wider one and
čl. 137a st. 2 would prevail for them (`settled_if_every_institution`).
-/

namespace BihLaw.Findings.Bih3298

/-- For whom the branch agreement is concluded. -/
inductive Kind where
  | stateService
  | judiciary
  | institution
  | enterprise
  | other
  deriving Repr, DecidableEq

inductive Founder where
  | federation
  | canton
  | town
  | municipality
  deriving Repr, DecidableEq

/-- Whose budget the employer is entered in as a budget user. -/
inductive Budget where
  | none
  | cantonal
  | local
  deriving Repr, DecidableEq

/-- The employers in the canton for whose staff a branch agreement is concluded. -/
structure Case where
  kind : Kind
  founder : Founder
  budget : Budget
  deriving Repr

/-- Who signs: a cantonal ministry or the Government, the town, the municipality, the representative union. -/
structure Signatories where
  cantonal : Bool
  town : Bool
  municipality : Bool
  union : Bool
  deriving Repr, DecidableEq

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

/-- The founder signs; for the canton its Government or ministry does. -/
def FounderSigns (s : Case) (c : Signatories) : Prop :=
  match s.founder with
  | .federation => False
  | .canton => c.cantonal = true
  | .town => c.town = true
  | .municipality => c.municipality = true

/-- 'čiji je osnivač Županija, grad ili općina' -/
def LocalFounder (s : Case) : Prop := s.founder = .canton ∨ s.founder = .town ∨ s.founder = .municipality

/-- ŽZH čl. 137a st. 2 (quoted above). Conduct: by whom the agreement is concluded.

Conditions encoded: a public enterprise or institution; the canton, a town or a municipality as its founder. Allowed: a conclusion by the
founder and the union, whoever else signs or not. -/
def founders : Norm Case Signatories :=
  { source := zzhSrc "čl. 137a st. 2"
    enacted := 20251029
    scope := fun s => (s.kind = .enterprise ∨ s.kind = .institution) ∧ LocalFounder s
    deontic := .permission fun s c => FounderSigns s c ∧ c.union = true }

/-- ŽZH čl. 137 st. 3 (quoted above).

Conditions encoded: bodies of the state service or the judiciary, or a public institution or another employer that is a budget user, in the
canton. Compliant: a conclusion by a ministry or the Government and the union. -/
def ministries : Norm Case Signatories :=
  { source := zzhSrc "čl. 137 st. 3"
    enacted := 20251029
    scope := fun s => s.kind = .stateService ∨ s.kind = .judiciary ∨ ((s.kind = .institution ∨ s.kind = .other) ∧ s.budget ≠ .none)
    deontic := .duty fun _ c => c.cantonal = true ∧ c.union = true }

/-- ŽZH čl. 137a st. 1 (quoted above), for employers paid from a budget (funds outside the budget are not modelled). -/
def budgetActivities : Norm Case Signatories :=
  { source := zzhSrc "čl. 137a st. 1"
    enacted := 20251029
    scope := fun s => s.budget ≠ .none
    deontic := .duty fun _ c => c.cantonal = true ∧ c.union = true }

/-- The public libraries of the municipalities, paid from the municipal budgets. -/
def witness : Case := { kind := .institution, founder := .municipality, budget := .local }

/-- The municipalities and the union sign. -/
def withoutCanton : Signatories := { cantonal := false, town := false, municipality := true, union := true }

/-- A municipal water company that no budget pays: only čl. 137a st. 2. -/
def waterCompany : Case := { kind := .enterprise, founder := .municipality, budget := .none }

/-- An institution founded by the Federation and paid from a budget: not čl. 137a st. 2. -/
def federalInstitution : Case := { kind := .institution, founder := .federation, budget := .cantonal }

theorem founders_not_federal : ¬ founders.scope federalInstitution := by
  simp [founders, LocalFounder, federalInstitution]

theorem collision : Collide founders ministries witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, Or.inr (Or.inr rfl)⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr ⟨Or.inl rfl, fun h => Budget.noConfusion h⟩)),
    withoutCanton, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

/-- The municipalities of the canton and the representative union conclude a branch agreement for the municipal public libraries, which are paid
from the municipal budgets; no cantonal ministry and not the Government sign. Čl. 137a st. 2 lets the founders conclude it; čl. 137 st. 3 has a
ministry or the Government conclude it. -/
theorem conflict : GenuineConflict founders ministries :=
  ⟨witness, collision, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := waterCompany) ⟨Or.inl rfl, Or.inr (Or.inr rfl)⟩ (by simp [ministries, waterCompany]))
    (not_moreSpecific_of (t := federalInstitution) (Or.inr (Or.inr ⟨Or.inl rfl, fun h => Budget.noConfusion h⟩)) founders_not_federal)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same clash within čl. 137a, between st. 2 and st. 1. -/
theorem conflict_137a : GenuineConflict founders budgetActivities :=
  ⟨witness, ⟨collision.1, Norm.applies_of_no_exceptions rfl (fun h => Budget.noConfusion h),
      withoutCanton, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := waterCompany) ⟨Or.inl rfl, Or.inr (Or.inr rfl)⟩ (fun h => h rfl))
      (not_moreSpecific_of (t := federalInstitution) (fun h => Budget.noConfusion h) founders_not_federal)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where the canton is the founder, both rules lead to the same side. -/
theorem no_collision_if_canton_founded (s : Case) (h : s.founder = .canton) : ¬ Collide founders ministries s := by
  rintro ⟨_, _, c, ⟨hf, hu⟩, hn⟩
  unfold FounderSigns at hf
  rw [h] at hf
  exact hn ⟨hf, hu⟩

/-- The reading not taken: only users of the canton's own budget are meant in čl. 137 st. 3. -/
def ministriesCantonalBudget : Norm Case Signatories :=
  { ministries with
    scope := fun s => s.kind = .stateService ∨ s.kind = .judiciary ∨ ((s.kind = .institution ∨ s.kind = .other) ∧ s.budget = .cantonal) }

theorem no_collision_if_cantonal_budget_only (s : Case) (h : s.budget = .local) : ¬ Collide founders ministriesCantonalBudget s := by
  rintro ⟨⟨⟨hk, _⟩, _⟩, ⟨hb, _⟩, _⟩
  rcases hb with hb | hb | ⟨_, hb⟩
  · rw [hb] at hk; rcases hk with hk | hk <;> cases hk
  · rw [hb] at hk; rcases hk with hk | hk <;> cases hk
  · rw [h] at hb; cases hb

/-- The other reading not taken: čl. 137 st. 3 means every public institution, budget user or not. Compared for institutions alone, čl. 137a
st. 2 is then strictly narrower and prevails. -/
theorem settled_if_every_institution :
    Settled { founders with scope := fun s => s.kind = .institution ∧ LocalFounder s }
      { ministries with scope := fun s => s.kind = .institution } :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, federalInstitution, rfl, by simp [LocalFounder, federalInstitution]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3298
