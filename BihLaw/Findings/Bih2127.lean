import BihLaw.Findings.Bih2125

/-!
# BIH-2127: a company or a craft in the household and the permanent allowance in Kanton Sarajevo

The federal norm (FZ čl. 22), the applicant and the reading of FZ čl. 19 st. 2 are in `BihLaw/Findings/Bih2125.lean`. The cantonal rule, KZ čl. 22:
'Pravo na stalnu novčanu pomoć ne mogu ostvariti osobe i domaćinstva ako je osoba ili jedan ili više članova domaćinstva vlasnik privrednog društva ili
ima registrovanu obrtničku ili srodnu djelatnost, osim ako je privredno društvo u postupku stečaja ili likvidacije.'

The bar has no regard to income: what a business brings is counted already (KZ čl. 9 item 9), and a business that brings nothing still bars. It cannot be
read as a rule on proving income, since it leaves no room for proof to the contrary.
-/

namespace BihLaw.Findings.Bih2127

open BihLaw
open BihLaw.Findings.Bih2125 (Applicant Act allowance allowanceWith allowance_applies cantonal)

/-- The bar of KZ čl. 22 without its exception. -/
def InBusiness (s : Applicant) : Prop := s.ownsCompany = true ∨ s.registeredCraft = true

/-- The exception 'osim ako je privredno društvo u postupku stečaja ili likvidacije': it speaks of a company only, so a registered craft beside it still bars. -/
def Winding (s : Applicant) : Prop := s.companyInBankruptcyOrLiquidation = true ∧ s.registeredCraft = false

/-- KZ čl. 22 (quoted above). Conditions encoded: the person or a member of the household owns a company or has a registered craft. Compliant: the right is
not exercised. -/
def noBusiness : Norm Applicant Act :=
  { source := cantonal "čl. 22"
    scope := InBusiness
    exceptions := [{ source := cantonal "čl. 22", holds := Winding }]
    deontic := .duty fun _ a => a ≠ .exercise }

/-- Witness: a citizen of 70, resident in Sarajevo for thirty years, sharing a household with a nephew ('nećak') who has a registered shoemaker's craft that brings
nothing. The household has 100 KM a month where 360 KM are regarded as enough; nobody obliged by law to maintain the person is able to. -/
def witness : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, residentInCanton := true, monthsResident := 360,
    returneeOf1992 := false, displaced := false, unfitForWork := true, income := 10000, enough := 36000, maintainedByFamily := false,
    ownsRealProperty := false, disposalPeriodRuns := false, ownsCompany := false, companyInBankruptcyOrLiquidation := false,
    registeredCraft := true }

/-- The federal conditions are met; the canton bars the right because of the craft. -/
theorem conflict : GenuineConflict allowance noBusiness :=
  ⟨witness, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl,
      ⟨.inr rfl, by intro e h; cases List.mem_singleton.1 h; exact fun h => Bool.noConfusion h.2⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if FZ čl. 22 were only a minimum to which the canton's condition is added, nothing would collide. -/
theorem no_collision_if_minimum (s : Applicant) :
    ¬ Collide (allowanceWith fun s => InBusiness s → Winding s) noBusiness s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.Mem.head _) (ha.1.2 hb.1)

/-- Control: a company in bankruptcy or liquidation, without a craft, bars nothing. -/
theorem no_collision_if_winding (s : Applicant) (h : Winding s) : ¬ Collide allowance noBusiness s :=
  fun ⟨_, hb, _⟩ => hb.2 _ (List.Mem.head _) h

end BihLaw.Findings.Bih2127
