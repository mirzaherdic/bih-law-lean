import BihLaw.Defeasible

/-!
# BIH-1788: legal personality of a students' association in Kanton Sarajevo between its two registrations

* FBiH Zakon o udruženjima i fondacijama (ZUF; Službene novine Federacije BiH 45/02) čl. 11 st. 3: 'Udruženje stiče svojstvo pravnog lica upisom u
  registar.'; čl. 26 st. 4: 'Danom upisa u registar udruženje ili fondacija stiče svojstvo pravnog lica.'
* Kanton Sarajevo Zakon o studentskom organizovanju (STU; Službene novine Kantona Sarajevo 11/10) čl. 8 st. 4: 'Studentska organizacija stiče svojstvo
  pravnog lica upisom u registar kod Ministarstva pravde i uprave Kantona Sarajevo i u registar kod Ministarstva obrazovanja i nauke …, nakon
  ispunjavanja svih uslova u skladu sa zakonom.'

A student organisation is an association: STU čl. 2 tač. d ('Udruženje studenata je udruženje građana …'), čl. 7 st. 1 (founded 'na način utvrđen
Zakonom o udruženjima i fondacijama i ovim Zakonom'). The register at the canton's Ministry of Justice is the register of associations of ZUF čl. 26
st. 2 for an association that works in one canton; the Register of student organisations is another one (STU čl. 12 st. 2), and its ministry has up to
30 days (st. 5).

**Priority.** Two legal orders. STU čl. 6 applies the ZUF 'ukoliko ovim zakonom nije drugačije određeno': the canton's own clause, not one by which the
federal law yields. The ZUF has no clause that lets a canton depart from it.

**The reading not followed** (`no_collision_if_second_entry_only_added`): čl. 8 st. 4 only adds a duty to register, and personality still arises from the
first entry. Its words make the personality depend on both entries, joined by 'i'.
-/

namespace BihLaw.Findings.Bih1788

open BihLaw

/-- An association whose statute provides for work in one canton, Kanton Sarajevo, so that the canton's Ministry of Justice keeps its register of
associations (ZUF čl. 26 st. 2), at a given day. -/
structure Association where
  /-- A student organisation founded at an accredited and licensed higher education institution in Kanton Sarajevo (STU čl. 1, 2 tač. d, 7 st. 2). -/
  studentOrganisation : Bool
  /-- Entered in the register of associations (ZUF čl. 26). -/
  inAssociationsRegister : Bool
  /-- Entered in the Register of student organisations (STU čl. 8 st. 4, 12 st. 2). -/
  inStudentRegister : Bool
  /-- It meets the other conditions the law sets (STU čl. 8 st. 4, 'nakon ispunjavanja svih uslova'). -/
  otherConditionsMet : Bool

/-- What a court, a bank or a contracting party treats the association as: `true`, a legal person. -/
abbrev Treatment := Bool

/-- ZUF čl. 26 st. 4 with čl. 11 st. 3 (quoted above). Every association; a legal person exactly from the entry. In force 28. 9. 2002 (čl. 57). -/
def federal : Norm Association Treatment :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama",
        gazette := "Službene novine Federacije BiH 45/02", article := "čl. 26 st. 4" }
    enacted := 20020928
    scope := fun _ => True
    deontic := .duty fun s c => c = s.inAssociationsRegister }

/-- STU čl. 8 st. 4 (quoted above). Condition encoded: a student organisation in the law's scope; a legal person when it is in both registers and
meets the other conditions. In force 15. 5. 2010 (čl. 50). -/
def cantonal : Norm Association Treatment :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o studentskom organizovanju na području Kantona Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 11/10", article := "čl. 8 st. 4" }
    enacted := 20100515
    scope := fun s => s.studentOrganisation = true
    deontic := .duty fun s c => c = (s.inAssociationsRegister && s.inStudentRegister && s.otherConditionsMet) }

/-- Witness: on 2 March 2026 the canton's Ministry of Justice enters a students' association of the University of Sarajevo in the register of
associations; the ministry of education has not yet entered it in the Register of student organisations. On 10 March it signs a lease. -/
def witness : Association :=
  { studentOrganisation := true, inAssociationsRegister := true, inStudentRegister := false, otherConditionsMet := true }

/-- On 10 March the association is a legal person by the federal law and not yet one by the cantonal law; it falls under the first as an
association and under the second as a student organisation. Nobody can treat it both ways. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: once it is in both registers and meets the other conditions, the two laws agree. -/
theorem no_collision_if_both (s : Association) (h₁ : s.inAssociationsRegister = true) (h₂ : s.inStudentRegister = true)
    (h₃ : s.otherConditionsMet = true) : ¬ Collide federal cantonal s :=
  fun ⟨_, _, hc⟩ => hc true ⟨h₁.symm, by simp [h₁, h₂, h₃]⟩

/-- Control: before any entry neither law makes it a legal person. -/
theorem no_collision_before_entry (s : Association) (h : s.inAssociationsRegister = false) : ¬ Collide federal cantonal s :=
  fun ⟨_, _, hc⟩ => hc false ⟨h.symm, by simp [h]⟩

/-- The reading not followed: the second entry is a further duty and does not touch the personality. -/
def cantonalAddingOnly : Norm Association Treatment :=
  { cantonal with deontic := .duty fun s c => c = s.inAssociationsRegister }

theorem no_collision_if_second_entry_only_added (s : Association) : ¬ Collide federal cantonalAddingOnly s :=
  fun ⟨_, _, hc⟩ => hc s.inAssociationsRegister ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1788
