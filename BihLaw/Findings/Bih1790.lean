import BihLaw.Defeasible

/-!
# BIH-1790: register of a students' association in Kanton Sarajevo whose statute provides for work in two or more cantons

* FBiH Zakon o udruženjima i fondacijama (ZUF; Službene novine Federacije BiH 45/02) čl. 26 st. 2: 'Registar udruženja vodi Federalno ministarstvo ako se
  statutom udruženja predvidi da će udruženje djelovati na području dva ili više kantona, a ako se statutom predvidi da će udruženje djelovati na
  području jednog kantona, registar udruženja će vodit kantonalni organ.'
* Kanton Sarajevo Zakon o studentskom organizovanju (STU; Službene novine Kantona Sarajevo 11/10) čl. 8 st. 4: 'Studentska organizacija stiče svojstvo
  pravnog lica upisom u registar kod Ministarstva pravde i uprave Kantona Sarajevo …'; čl. 12 st. 1: 'Studentska organizacija može početi da obavlja
  djelatnost nakon registracije kod Ministarstva pravde i uprave Kantona Sarajevo …'

ZUF čl. 26 st. 2 divides the associations between two registers: one that works in two cantons belongs in the federal one, and the cantonal body has no
competence to enter it. The STU knows only the canton's ministry, for every student organisation in its scope. Nothing in the STU limits the statute
to one canton; čl. 10 st. 7 fixes the seat at the institution, not the area of work.

**Priority.** Two legal orders. STU čl. 6 applies the ZUF 'ukoliko ovim zakonom nije drugačije određeno': the canton's own clause, not one by which the
federal law yields.

**The reading not followed** (`no_collision_if_prescribed_register_counts`): by čl. 2 tač. d a students' association is entered 'u propisane evidencije, u
skladu sa Zakonom o udruženjima i fondacijama', so the federal register would do. Čl. 8 st. 4 and 12 st. 1 name the canton's ministry.
-/

namespace BihLaw.Findings.Bih1790

open BihLaw

/-- An association that is to become a legal person and start its work, its founders and the two ministries acting on its registration. -/
structure Association where
  /-- The number of cantons in which the statute provides for work (one or more). -/
  cantons : Nat
  /-- A student organisation founded at an accredited and licensed higher education institution in Kanton Sarajevo (STU čl. 1, 2 tač. d, 7 st. 2). -/
  studentOrganisation : Bool

/-- The registers of associations it is entered in. -/
structure Entry where
  /-- The register of the Federal Ministry of Justice. -/
  federalRegister : Bool
  /-- The register of the canton's Ministry of Justice and Administration. -/
  cantonalRegister : Bool

/-- ZUF čl. 26 st. 2, first part (quoted above). Condition encoded: work in two or more cantons by the statute. Compliant: entered in the federal register
and not in the cantonal one, which is for associations of one canton. In force 28. 9. 2002 (čl. 57). -/
def federal : Norm Association Entry :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama",
        gazette := "Službene novine Federacije BiH 45/02", article := "čl. 26 st. 2" }
    enacted := 20020928
    scope := fun s => 2 ≤ s.cantons
    deontic := .duty fun _ c => c.federalRegister = true ∧ c.cantonalRegister = false }

/-- STU čl. 8 st. 4 with čl. 12 st. 1 (quoted above). Condition encoded: a student organisation in the law's scope (that it is to become a legal person and
start work is in the situation type). Compliant: entered at the canton's ministry. In force 15. 5. 2010 (čl. 50). -/
def cantonal : Norm Association Entry :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o studentskom organizovanju na području Kantona Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 11/10", article := "čl. 8 st. 4" }
    enacted := 20100515
    scope := fun s => s.studentOrganisation = true
    deontic := .duty fun _ c => c.cantonalRegister = true }

/-- Witness: students of the University of Sarajevo found an association with its seat at their faculty; its statute provides for work in Kanton Sarajevo
and in Zeničko-dobojski kanton. -/
def witness : Association := { cantons := 2, studentOrganisation := true }

/-- The federal law puts the association in the Federal Ministry's register and outside the cantonal one; the cantonal law makes its legal personality and
its work depend on entry at the canton's ministry. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Nat.le_refl 2), Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a student organisation that works in one canton is outside the first part of čl. 26 st. 2. -/
theorem no_collision_one_canton (s : Association) (h : s.cantons = 1) : ¬ Collide federal cantonal s :=
  fun ⟨⟨ha, _⟩, _⟩ => absurd (h ▸ ha : 2 ≤ 1) (by decide)

/-- The reading not followed: entry in the register the ZUF prescribes is enough for the cantonal law. -/
def cantonalPrescribed : Norm Association Entry :=
  { cantonal with
    deontic := .duty fun s c => if 2 ≤ s.cantons then c.federalRegister = true else c.cantonalRegister = true }

theorem no_collision_if_prescribed_register_counts (s : Association) : ¬ Collide federal cantonalPrescribed s :=
  fun ⟨ha, _, hc⟩ => hc ⟨true, false⟩ ⟨⟨rfl, rfl⟩, by
    have h : 2 ≤ s.cantons := ha.1
    simp [h]⟩

end BihLaw.Findings.Bih1790
