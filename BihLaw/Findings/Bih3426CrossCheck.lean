import BihLaw.Findings.Bih3425CrossCheck

/-!
# BIH-3426, cross-check (MH-2513)

Second formalization, made from the claim and the articles alone.

Unsko-sanski kanton, Zakon o predškolskom odgoju i obrazovanju čl. 13 st. 6 and čl. 23 st. 2: a natural person against whom
criminal proceedings are conducted cannot be the founder of a preschool institution or of a playroom, whatever the offence.
FBiH Zakon o krivičnom postupku čl. 19: for offences of up to five years the consequences of proceedings begin with the
convicting judgment.

The situations and the norm of čl. 19 are those of the cross-check of BIH-3425.
-/

namespace BihLaw.Findings.Bih3426CrossCheck

open BihLaw.Findings.Bih3425CrossCheck

/-- Zakon o predškolskom odgoju i obrazovanju čl. 13 st. 6: "Ukoliko je osnivač predškolske ustanove fizičko lice, to lice ne
može biti lice protiv koga se vodi krivični postupak, ni lice koje je pravosnažno osuđeno na kaznu …". Conditions: the founder
is a natural person (st. 5: such a person founds a private institution), and proceedings run. No offence or stage is named. The
minister decides on the conditions (čl. 16 st. 4, 5 and 8). -/
def founder : Norm Case Decision :=
  bar { jurisdiction := .canton "Unsko-sanski"
        rank := .law
        act := "Zakon o predškolskom odgoju i obrazovanju"
        gazette := "Službeni glasnik Unsko-sanskog kantona 5/26"
        article := "čl. 13 st. 6" }
    fun s => s.canton = "Unsko-sanski" ∧ s.aim = .founderOfPreschool ∧ s.naturalPerson = true ∧ s.proceedingsRun = true

/-- Čl. 23 st. 2: "Ukoliko je osnivač igraonice fizičko lice, to lice ne može biti lice protiv koga se vodi krivični postupak, …".
A playroom is no preschool institution (st. 14), so this is a case of its own. -/
def playroom : Norm Case Decision :=
  bar { jurisdiction := .canton "Unsko-sanski"
        rank := .law
        act := "Zakon o predškolskom odgoju i obrazovanju"
        gazette := "Službeni glasnik Unsko-sanskog kantona 5/26"
        article := "čl. 23 st. 2" }
    fun s => s.canton = "Unsko-sanski" ∧ s.aim = .founderOfPlayroom ∧ s.naturalPerson = true ∧ s.proceedingsRun = true

/-- Witness: a natural person with a confirmed indictment for an offence of up to three years, and no judgment, asks to found a
private preschool institution and meets every other condition. Čl. 13 st. 6 keeps them out for the proceedings alone; under
čl. 19 the proceedings do not have that consequence before a convicting judgment. Two legal orders, no clause of priority. -/
theorem conflict : GenuineConflict founder procedural :=
  genuine_of _ _ _ (chargedPerson "Unsko-sanski" .founderOfPreschool) rfl ⟨rfl, rfl, rfl, rfl⟩
    (procedural_applies _ _) rfl

/-- The same for the founder of a playroom. -/
theorem conflict_playroom : GenuineConflict playroom procedural :=
  genuine_of _ _ _ (chargedPerson "Unsko-sanski" .founderOfPlayroom) rfl ⟨rfl, rfl, rfl, rfl⟩
    (procedural_applies _ _) rfl

/-- The open reading: both paragraphs name no stage, only that proceedings run. If čl. 19 supplies the first day, nothing collides. -/
theorem no_conflict_if_timing_rule :
    ¬ GenuineConflict (timed founder) procedural ∧ ¬ GenuineConflict (timed playroom) procedural :=
  ⟨not_genuine_if_timing_rule _, not_genuine_if_timing_rule _⟩


end BihLaw.Findings.Bih3426CrossCheck
