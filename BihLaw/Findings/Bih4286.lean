import BihLaw.Findings.Bih4285

/-!
# BIH-4286: a motor vehicle and the permanent allowance in Unsko-sanski kanton

The federal norm (FZ čl. 22), the applicant and the reading of FZ čl. 19 st. 2 are in `BihLaw/Findings/Bih4285.lean`. The cantonal rule (KZ):

* čl. 10 st. 3: 'Za ostvarivanje prava na stalnu novčanu pomoć, osim uvjeta utvrđenih federalnim i ovim Zakonom, korisnik ne smije biti vlasnik kuće ili
  stana, koji svojom veličinom prevazilazi potrebe porodičnog domaćinstva …'
* čl. 10 st. 4: 'Prava iz prethodnog stava ne može ostvariti korisnik i članovi porodičnog domaćinstva koji su vlasnici ili posjednici uređaja na motorni
  pogon (automobil, kamion, traktor i sl.).'

**'Prava iz prethodnog stava'** is the permanent allowance, the only right st. 3 names.

**A vehicle is not income.** KZ čl. 14 lists what counts as income, and a vehicle is not in it; KZ čl. 11 st. 2 deems only the owners of st. 3 to have enough,
not those of st. 4. So a car that brings nothing leaves FZ čl. 22 st. 1 item 2 met.

**KZ čl. 3 st. 4** says that who possesses a vehicle is not in social need 'u smislu ovog i federalnog zakona'. Read as binding for the federal law, it would
take the person out of FZ čl. 12 and nothing would collide; this is the same formula as FZ čl. 22 being a minimum (`no_collision_if_minimum`). Not adopted:
FZ čl. 11 st. 2 itself says what social need is, and čl. 12 st. 2 lets a canton only widen the circle of beneficiaries.
-/

namespace BihLaw.Findings.Bih4286

open BihLaw
open BihLaw.Findings.Bih4285 (Applicant Act allowance allowanceWith allowance_applies cantonal)

/-- Whose vehicle bars the right: that of any one of them, or only when applicant and all members have one ('korisnik i članovi'). -/
inductive Whose where
  | anyOne
  | all
  deriving DecidableEq, Repr

def HasVehicle : Whose → Applicant → Prop
  | .anyOne, s => s.ownVehicle = true ∨ 0 < s.otherMembersWithVehicle
  | .all, s => s.ownVehicle = true ∧ s.otherMembersWithVehicle = s.otherMembers

/-- KZ čl. 10 st. 4 (quoted above). Condition encoded: ownership or possession of a motor vehicle. Compliant: the right is not exercised. The article makes no
exception for value, income or a disability. -/
def noVehicle (w : Whose) : Norm Applicant Act :=
  { source := cantonal "čl. 10 st. 4"
    scope := HasVehicle w
    deontic := .duty fun _ a => a ≠ .exercise }

/-- Witness: a citizen of 70 living alone in Cazin, resident there for thirty years, without relatives able to maintain them, with an income of 50 KM a month
where 150 KM are regarded as enough, who owns an old car that brings nothing. -/
def witness : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, beneficiary := true, resident := true, monthsResident := 360,
    monthsStay := 360, residenceUnknown := false, unfitForWork := true, income := 5000, enough := 15000, maintainedByFamily := false,
    ownVehicle := true, otherMembers := 0, otherMembersWithVehicle := 0, ownsDwelling := false }

/-- The federal conditions are met; the canton bars the right because of the car, on either reading of 'korisnik i članovi'. -/
theorem conflict (w : Whose) : GenuineConflict allowance (noVehicle w) := by
  have hv : HasVehicle w witness := by
    cases w with
    | anyOne => exact .inl rfl
    | all => exact ⟨rfl, rfl⟩
  exact ⟨witness, ⟨allowance_applies rfl rfl rfl (by decide) rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl hv,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if FZ čl. 22 were only a minimum to which the canton's condition is added, or the canton could say for the federal law that the owner of a vehicle
is not in social need, nothing would collide. -/
theorem no_collision_if_minimum (w : Whose) (s : Applicant) : ¬ Collide (allowanceWith fun s => ¬ HasVehicle w s) (noVehicle w) s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb.1

end BihLaw.Findings.Bih4286
