import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2123, cross-check (MH-3032)

Second formalization, written from the claim and the articles without reading the first module or the
finding's explanation (`docs/method/cross-check.md`).

* Zakon o socijalnoj zaštiti … Kantona Sarajevo, čl. 163: "Pravo na subvencioniranje dijela troškova smještaja
  boravka djece u predškolskim ustanovama ostvaruju djeca zaposlenih roditelja ili čiji je jedan roditelj
  zaposlen, a drugi redovan student, čiji prihod po članu domaćinstva ne prelazi 35% prosječne plaće, pod
  uvjetom da ispunjavaju ostale kriterije za ostvarivanje prava na dječiji dodataka."
* Uredba o subvencioniranju boravka djece …, čl. 6 st. 2: "… da prihod po članu domaćinstva ne prelazi 35%
  prosječne plaće …, te da je ostvareno pravo na dodatak na djecu ili pravo na dječiji dodatak u skladu sa
  važećim pozitivno - pravnim propisima."
* The child benefit (dječiji dodatak) has its own income limit: Zakon o materijalnoj podršci porodicama s djecom
  u FBiH čl. 13 st. 1 tač. a, 40 % of the lowest pay in the Federation. The cantonal allowance (dodatak na djecu,
  čl. 136) is given whatever the income, but only to the families it lists.

So a family between the two limits that is on none of the lists has the right by the law and not by the decree.
-/

namespace BihLaw.Findings.Bih2123CrossCheck

open BihLaw

/-- An application for the subsidy of a child of preschool age. Amounts in KM a month; the two laws count income
over different periods and circles of persons, so each has its own field. -/
structure Application where
  /-- "djeca zaposlenih roditelja" -/
  bothParentsEmployed : Bool
  /-- "jedan roditelj zaposlen, a drugi redovan student" -/
  oneEmployedOneStudent : Bool
  /-- income per household member (canton, čl. 9 and 12) -/
  householdIncome : Nat
  /-- "prosječna plaća" of čl. 13 of the cantonal law -/
  averagePay : Nat
  /-- income per family member (FBiH law čl. 5) -/
  familyIncome : Nat
  /-- "najniža plata u Federaciji" -/
  lowestPay : Nat
  /-- citizen of BiH with residence in the Canton for a year (canton čl. 6, 7; FBiH law čl. 9 st. 1) -/
  citizenAndResident : Bool
  /-- already has the same right under other rules (canton čl. 8) -/
  sameRightElsewhere : Bool
  /-- a family member has a registered independent activity with income in the last year (FBiH čl. 13 st. 1 b) -/
  independentActivity : Bool
  /-- over 30 days in a foster family or institution paid from the budget (FBiH čl. 13 st. 1 c) -/
  inPublicCare : Bool
  /-- child on care allowance of group I or II, or with a malignant disease (FBiH čl. 12 st. 2) -/
  benefitWhateverIncome : Bool
  /-- a ground of canton čl. 136 st. 1 or 2 (a parent missing, disability, listed disease, permanent aid, three
  or more children) -/
  cantonalAllowanceGround : Bool
  /-- a right to either allowance was in fact obtained -/
  allowanceObtained : Bool
  /-- a household member owns a company (not in bankruptcy or liquidation) or a craft (decree čl. 8) -/
  householdBusiness : Bool

/-- The groups both provisions name. -/
def Group (a : Application) : Prop :=
  a.bothParentsEmployed = true ∨ a.oneEmployedOneStudent = true

/-- "ne prelazi 35% prosječne plaće" -/
def Within35 (a : Application) : Prop := 100 * a.householdIncome ≤ 35 * a.averagePay

/-- The federal benefit's own limit: "ne prelaze 40% … najniže plate". -/
def Within40 (a : Application) : Prop := 100 * a.familyIncome ≤ 40 * a.lowestPay

/-- "ostale kriterije za ostvarivanje prava na dječiji dodatak": those of FBiH čl. 9 and 13 other than income
(čl. 13 st. 2, a child over 16, cannot arise at preschool age). -/
def OtherBenefitCriteria (a : Application) : Prop :=
  a.citizenAndResident = true ∧ a.independentActivity = false ∧ a.inPublicCare = false

/-- Whether any law in force lets the family obtain one of the two allowances. -/
def AllowanceObtainable (a : Application) : Prop :=
  (OtherBenefitCriteria a ∧ Within40 a) ∨ a.benefitWhateverIncome = true ∨ a.cantonalAllowanceGround = true

/-- The decision: the subsidy is recognised (`true`) or refused. -/
abbrev Recognised := Bool

def lawAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"

def lawSource : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := lawAct
  gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
  article := "čl. 163"

def decreeSource : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .bylaw
  act := "Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 9/20, 16/21, 22/22, 46/22, 46/23"
  article := "čl. 6 st. 2"

/-- Čl. 163: the children of the two groups, up to 35 % of the average pay, who meet the other criteria of the
child benefit, have ("ostvaruju") the right, so it is to be recognised. Čl. 6 to 8 of the law are included. -/
def law : Norm Application Recognised where
  source := lawSource
  scope := fun a => Group a ∧ Within35 a ∧ OtherBenefitCriteria a ∧ a.sameRightElsewhere = false
  deontic := .duty fun _ c => c = true

/-- Čl. 6 st. 2: for the same two groups the subsidy is recognised only within 35 % and only where one of the two
allowances "je ostvareno". -/
def decree : Norm Application Recognised where
  source := decreeSource
  scope := Group
  deontic := .duty fun a c => c = true → Within35 a ∧ a.allowanceObtained = true

/-- Two employed parents and one healthy child, citizens long resident, no business. Average pay 1,500 KM (limit
525), lowest pay 1,000 KM (limit 400); income 450 KM a head. -/
def witness : Application where
  bothParentsEmployed := true
  oneEmployedOneStudent := false
  householdIncome := 450
  averagePay := 1500
  familyIncome := 450
  lowestPay := 1000
  citizenAndResident := true
  sameRightElsewhere := false
  independentActivity := false
  inPublicCare := false
  benefitWhateverIncome := false
  cantonalAllowanceGround := false
  allowanceObtained := false
  householdBusiness := false

/-- The family of the witness could not have obtained either allowance: the gap is not a missing application. -/
theorem witness_cannot_obtain : ¬ AllowanceObtainable witness := by
  simp [AllowanceObtainable, OtherBenefitCriteria, Within40, witness]

theorem collide : Collide law decree witness := by
  refine ⟨⟨⟨Or.inl rfl, ?_, ⟨rfl, rfl, rfl⟩, rfl⟩, ?_⟩, ⟨Or.inl rfl, ?_⟩, ?_⟩
  · simp [Within35, witness]
  · intro e he; cases he
  · intro e he; cases he
  · intro c ⟨h, g⟩
    have := (g h).2
    simp [witness] at this

/-- **The conflict.** The family of the witness is within the law's 35 %, meets every criterion of the child benefit
but its income limit, and so has the right by čl. 163. By čl. 6 st. 2 of the decree it is refused, because it has no
allowance and cannot have one. A decree against the law it implements: no reconciling rule decides it. Čl. 164 lets
the Government set "druge kriterije"; this one is not another criterion but the income limit of the benefit, which
čl. 163 replaces by its own (see `settled_if_cl164_reaches_income` for the other reading). -/
theorem conflict : GenuineConflict law decree :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The gap holds for every such family, not only the witness: whoever falls under čl. 163 without an allowance. -/
theorem clash_of_no_allowance (a : Application) (h : a.allowanceObtained = false) :
    Deontic.Clash law.deontic decree.deontic a := by
  intro c ⟨hc, hd⟩
  have := (hd hc).2
  rw [h] at this
  cases this

/-- Control: čl. 163 read as giving way to whatever criteria the Government sets under čl. 164. -/
def lawYielding : Norm Application Recognised :=
  { law with yields := fun src => src.act = decreeSource.act }

theorem settled_if_cl164_reaches_income : Settled decree lawYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd h.2.1 (by unfold SameRank; decide)
  | superior => exact h.2 rfl
  | express => rcases h with h | h
               · exact h
               · exact h.1

end BihLaw.Findings.Bih2123CrossCheck
