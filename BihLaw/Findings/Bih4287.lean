import BihLaw.Findings.Bih4285

/-!
# BIH-4287: a dwelling larger than the household needs and the permanent allowance in Unsko-sanski kanton

The federal norm (FZ čl. 22), the applicant and the reading of FZ čl. 19 st. 2 are in `BihLaw/Findings/Bih4285.lean`. The cantonal rules (KZ):

* čl. 10 st. 3: 'Za ostvarivanje prava na stalnu novčanu pomoć, osim uvjeta utvrđenih federalnim i ovim Zakonom, korisnik ne smije biti vlasnik kuće ili
  stana, koji svojom veličinom prevazilazi potrebe porodičnog domaćinstva, o čemu kriterije uputstvom propisuje ministar nadležnog ministarstva.'
* čl. 11 st. 2: 'Smatra se da lice i porodica utvrđeni u članu 10. stav 3. Zakona imaju dovoljno prihoda za izdržavanje u smislu ovog Zakona.'

**Does KZ čl. 11 st. 2 make the second federal condition fail?** FZ čl. 27 st. 1 leaves the canton the amount of the allowance and 'prihodi koji se uzimaju u
obzir'. The reading adopted is that the sentence does not reach FZ čl. 22 st. 1 item 2:

* it says 'u smislu ovog Zakona', while KZ čl. 3 st. 1, 3 st. 4 and 4 say 'u smislu ovog i federalnog zakona' where both are meant;
* KZ čl. 10 st. 3 itself calls the bar a condition beside the federal ones ('osim uvjeta utvrđenih federalnim i ovim Zakonom');
* FZ čl. 27 st. 1 lets the canton say which income counts; the sentence names no income and no amount, and KZ čl. 14 st. 1 item 6 counts property by the
  income really had from it ('prihoda ostvarenih na osnovu imovinskih prava').

This is an inference, no clause. If the canton could deem the income for the federal law too, the federal right would be missing and nothing would collide
(`no_collision_if_deemed_income`).
-/

namespace BihLaw.Findings.Bih4287

open BihLaw
open BihLaw.Findings.Bih4285 (Applicant Act allowance allowanceWith allowance_applies cantonal)

/-- KZ čl. 10 st. 3. -/
def exceedsNeeds : OpenTerm Applicant :=
  { term := "svojom veličinom prevazilazi potrebe porodičnog domaćinstva"
    source := cantonal "čl. 10 st. 3"
    decidedBy := "the centre for social work, by the criteria of the minister's instruction, under appeal and court review"
    why := "the law sets no size; the criteria are left to an instruction of the minister, which is not in the corpus" }

def Barred (s : Applicant) : Prop := s.ownsDwelling = true ∧ exceedsNeeds.Holds s

/-- KZ čl. 10 st. 3 (quoted above). Conditions encoded: the person owns a house or flat, and it exceeds the household's needs (open term). Compliant: the
right is not exercised. -/
def noLargeDwelling : Norm Applicant Act :=
  { source := cantonal "čl. 10 st. 3"
    scope := Barred
    deontic := .duty fun _ a => a ≠ .exercise }

/-- Witness: a citizen of 70 living alone in an inherited family house of 250 m2 in Ključ, resident there for thirty years, without relatives able to maintain
them, with an income of 50 KM a month where 150 KM are regarded as enough. The house brings nothing. No vehicle. -/
def witness : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, beneficiary := true, resident := true, monthsResident := 360,
    monthsStay := 360, residenceUnknown := false, unfitForWork := true, income := 5000, enough := 15000, maintainedByFamily := false,
    ownVehicle := false, otherMembers := 0, otherMembersWithVehicle := 0, ownsDwelling := true }

/-- If the centre finds that the house exceeds the household's needs, the canton bars the right that the federal law gives. -/
theorem conflict (h : Determined [exceedsNeeds] witness) : GenuineConflict allowance noLargeDwelling :=
  ⟨witness, ⟨allowance_applies rfl rfl rfl (by decide) rfl rfl rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩, .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- FZ čl. 22 with item 2 read through KZ čl. 11 st. 2: the owner of such a dwelling is deemed to have enough income for the federal law too. -/
def allowanceWithDeemedIncome : Norm Applicant Act := allowanceWith fun s => ¬ Barred s

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_deemed_income (s : Applicant) : ¬ Collide allowanceWithDeemedIncome noLargeDwelling s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb.1

/-- Control: the same formula if FZ čl. 22 were only a minimum to which the canton's condition is added. -/
theorem no_collision_if_minimum (s : Applicant) : ¬ Collide (allowanceWith fun s => ¬ Barred s) noLargeDwelling s :=
  no_collision_if_deemed_income s

end BihLaw.Findings.Bih4287
