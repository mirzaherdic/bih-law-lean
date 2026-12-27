import BihLaw.Findings.Bih3425CrossCheck

/-!
# BIH-3443, cross-check (MH-2513)

Second formalization, made from the claim and the articles alone.

Bosansko-podrinjski kanton Goražde: a person against whom criminal proceedings are conducted cannot be appointed head of a
primary school (čl. 89 tač. a) or of a secondary school (čl. 136 tač. b), whatever the offence. FBiH Zakon o krivičnom
postupku čl. 19: for offences of up to five years the consequences of proceedings begin with the convicting judgment.

The situations and the norm of čl. 19 are those of the cross-check of BIH-3425.
-/

namespace BihLaw.Findings.Bih3443CrossCheck

open BihLaw.Findings.Bih3425CrossCheck

/-- Закон о основном одгоју и образовању čl. 89: "За директора школе не може бити именовано лице: а) против којег се води
кривични поступак, …". Conditions: appointment as head of a primary school of the canton, and proceedings that run. No offence
or stage is named. The school board appoints, with the consent of the Government (čl. 90 st. 3). -/
def primaryHead : Norm Case Decision :=
  bar { jurisdiction := .canton "Bosansko-podrinjski"
        rank := .law
        act := "Закон о основном одгоју и образовању"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25"
        article := "čl. 89 tač. a" }
    fun s => s.canton = "Bosansko-podrinjski" ∧ s.aim = .primarySchoolHead ∧ s.proceedingsRun = true

/-- Закон о средњем образовању и одгоју čl. 136: "За директора школе не може бити именовано лице: … б) против којег се води
кривични поступак, …" (the board appoints, čl. 137 st. 3). -/
def secondaryHead : Norm Case Decision :=
  bar { jurisdiction := .canton "Bosansko-podrinjski"
        rank := .law
        act := "Закон о средњем образовању и одгоју"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25"
        article := "čl. 136 tač. b" }
    fun s => s.canton = "Bosansko-podrinjski" ∧ s.aim = .secondarySchoolHead ∧ s.proceedingsRun = true

/-- Witness: a candidate for head of a primary school with a confirmed indictment for an offence of up to three years, no judgment,
and nothing else against them. Čl. 89 forbids the appointment for the proceedings alone; under čl. 19 the proceedings do not
have that consequence before a convicting judgment. Two legal orders, no clause of priority. -/
theorem conflict : GenuineConflict primaryHead procedural :=
  genuine_of _ _ _ (chargedPerson "Bosansko-podrinjski" .primarySchoolHead) rfl ⟨rfl, rfl, rfl⟩
    (procedural_applies _ _) rfl

/-- The same for the head of a secondary school. -/
theorem conflict_secondary : GenuineConflict secondaryHead procedural :=
  genuine_of _ _ _ (chargedPerson "Bosansko-podrinjski" .secondarySchoolHead) rfl ⟨rfl, rfl, rfl⟩
    (procedural_applies _ _) rfl

/-- The open reading: both points name no stage, only that proceedings run. If čl. 19 supplies the first day, nothing collides. -/
theorem no_conflict_if_timing_rule :
    ¬ GenuineConflict (timed primaryHead) procedural ∧ ¬ GenuineConflict (timed secondaryHead) procedural :=
  ⟨not_genuine_if_timing_rule _, not_genuine_if_timing_rule _⟩


end BihLaw.Findings.Bih3443CrossCheck
