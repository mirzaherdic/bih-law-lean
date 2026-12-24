import BihLaw.Findings.Bih1776

/-!
# BIH-1777: fines for a preschool institution or another legal person from 300 and 200 KM (BPK Zakon o predškolskom odgoju i obrazovanju čl. 73 st. 1, čl. 74 st. 1) vs no fine for a legal person below 500 KM (FBiH Zakon o prekršajima čl. 22 st. 4)

Formalized in MH-1285, with its twin BIH-1776, whose module holds the federal floor (čl. 22 st. 4 with 19 and 113 st. 2, quoted there), the
situation type, the general theorems, the modelling choices, the priority question and why čl. 22 st. 4, worded for the legislator, meets the
court's power to fine.

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona
Goražde 15/09, 7/14 (7/14 applied in `corpus/`; it does not touch čl. 73 and 74), in force 30. 12. 2009.
* čl. 73 st. 1: 'Novčanom kaznom od 300 KM do 2.400 KM kaznit će se za prekršaj predškolska ustanova ako: 1. Ne vodi propisanu dokumentaciju i
  evidenciju u skladu sa ovim Zakonom; …'
* čl. 74 st. 1: 'Novčanom kaznom od 200 KM do 2000 KM kaznit će se predškolska ustanova i drugo pravno lice koje realizuje kraće i druge
  specijalizovane programe bez odobrenja Ministarstva za obrazovanje.'
* čl. 18 st. 4: 'Predškolska ustanova ima svojstvo pravnog lica.'
Čl. 74 does not say 'za prekršaj', but stands among the penal provisions and its next paragraph says 'Za prekršaj iz prethodnog stava'.
-/

namespace BihLaw.Findings.Bih1777

open BihLaw BihLaw.Patterns Bih1776

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14", article := article }

/-- BPK čl. 73 st. 1 (quoted above). Conditions: a preschool institution, an offence of the paragraph. Allowed: 300 to 2.400 KM. -/
def cl73 : Norm Case Fine := fineRange (cantonalSource "čl. 73 st. 1") 20091230 (fun c => c.preschool = true) 73 300 2400

/-- BPK čl. 74 st. 1 (quoted above). Conditions: a preschool institution or another legal person, short or specialised programmes without the
Ministry's approval. Allowed: 200 to 2.000 KM. -/
def cl74 : Norm Case Fine :=
  fineRange (cantonalSource "čl. 74 st. 1") 20091230 (fun c => c.preschool = true ∨ c.legalPerson = true) 74 200 2000

/-- A company that runs short programmes without approval. -/
def company : Case := { legalPerson := true, preschool := false, article := 74, mitigated := false }

/-- The witness in words: a company, a legal person, runs short programmes without the Ministry's approval and is fined 300 KM. BPK čl. 74 st. 1
allows that amount; under ZP čl. 22 st. 4 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl74 floor :=
  genuine_of_canton "Bosansko-podrinjski" rfl company (Or.inr rfl) rfl rfl 300 (by decide) (by decide) (by decide)

/-- The same for čl. 73 st. 1: a preschool institution that does not keep the prescribed records is fined 300 KM. -/
theorem conflict_73 : GenuineConflict cl73 floor :=
  genuine_of_canton "Bosansko-podrinjski" rfl (kindergarten 73) rfl rfl rfl 300 (by decide) (by decide) (by decide)

/-- If čl. 22 st. 4 bound the legislator only, čl. 19 would still bind the court where there are mitigating circumstances. -/
theorem conflict_with_mitigation_floor : GenuineConflict cl74 mitigationFloor :=
  ⟨{ company with mitigated := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      km 300, ⟨km_le (by decide), km_le (by decide)⟩, km_not_le (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

end BihLaw.Findings.Bih1777
