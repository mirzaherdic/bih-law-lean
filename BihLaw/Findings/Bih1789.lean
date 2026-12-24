import BihLaw.Defeasible

/-!
# BIH-1789: three students who want to found an association at a higher education institution in Kanton Sarajevo

* FBiH Zakon o udruženjima i fondacijama (ZUF; Službene novine Federacije BiH 45/02) čl. 11 st. 1: 'Udruženje mogu osnovati najmanje tri fizička
  odnosno pravna lica koja su državljani Bosne i Hercegovine, ili stranci koji su stalno nastanjeni ili borave duže od jedne godine na teritoriji
  Federacije sami ili zajedno s građanima Federacije.'
* Kanton Sarajevo Zakon o studentskom organizovanju (STU; Službene novine Kantona Sarajevo 11/10) čl. 8 st. 1: 'Studentsku organizaciju mogu osnovati
  najmanje pet studenta koji su u posljednje dvije studijske godine skupili minimalno šezdeset ECTS kredita odnosno pet studenata koji nisu obnovili
  dva puta jednu godinu studija (studenti koji studiraju po starom nastavnom planu i programu).'; st. 2: founders may be students of every cycle 'uz
  ispunjavanje uslova iz stava (1) ovog člana'.

STU čl. 13 st. 2 and čl. 2 tač. d bring an association of students for their rights, interests and conditions of study under the cantonal law; čl. 7 st. 1
has student organisations founded in the manner of the ZUF 'i ovim Zakonom'. 'Mogu osnovati najmanje pet' is read as a minimum: fewer may not.

**Priority.** Two legal orders. STU čl. 6 applies the ZUF 'ukoliko ovim zakonom nije drugačije određeno': the canton's own clause, not one by which the
federal law yields. The ZUF has no clause that lets a canton raise the number of founders.
-/

namespace BihLaw.Findings.Bih1789

open BihLaw

/-- Persons about to adopt the founding act of an association with lawful aims. -/
structure Founding where
  /-- The number of founders. -/
  founders : Nat
  /-- Each is a citizen of BiH, or a foreigner permanently settled or staying over a year in the Federation (ZUF čl. 11 st. 1). -/
  allEligible : Bool
  /-- The association is a student organisation: founded at an accredited and licensed higher education institution in Kanton Sarajevo, its activity the
  rights and interests of students, better conditions of study or other matters of student status (STU čl. 1, 2 tač. d, 7 st. 2, 13 st. 2). -/
  studentOrganisation : Bool
  /-- Every founder is a student with at least 60 ECTS in the last two study years or, under the old curriculum, one who has not repeated a year twice
  (STU čl. 8 st. 1, 2). -/
  allMeetStudyCondition : Bool

inductive Act where
  | found
  | refrain
  deriving DecidableEq, Repr

/-- ZUF čl. 11 st. 1 (quoted above). Conditions encoded: at least three founders, each eligible. In force 28. 9. 2002 (čl. 57). -/
def threeMayFound : Norm Founding Act :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama",
        gazette := "Službene novine Federacije BiH 45/02", article := "čl. 11 st. 1" }
    enacted := 20020928
    scope := fun s => 3 ≤ s.founders ∧ s.allEligible = true
    deontic := .permission fun _ a => a = .found }

/-- STU čl. 8 st. 1 with st. 2 (quoted above). Condition encoded: a student organisation. Compliant: it is founded only by at least five students, each
meeting the study condition. In force 15. 5. 2010 (čl. 50). -/
def fiveStudents : Norm Founding Act :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o studentskom organizovanju na području Kantona Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 11/10", article := "čl. 8 st. 1" }
    enacted := 20100515
    scope := fun s => s.studentOrganisation = true
    deontic := .duty fun s a => a = .found → 5 ≤ s.founders ∧ s.allMeetStudyCondition = true }

/-- Witness: three students of the University of Sarajevo, citizens of BiH, two of them in the first year without any ECTS, want to found an association
for the interests of the students of their faculty. -/
def witness : Founding :=
  { founders := 3, allEligible := true, studentOrganisation := true, allMeetStudyCondition := false }

/-- The federal law lets the three found their association; the cantonal law, because it is a student organisation, does not. -/
theorem conflict : GenuineConflict threeMayFound fiveStudents :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .found, rfl, fun h => absurd (h rfl).1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The study condition collides by itself: any number of eligible founders, one of whom lacks the 60 ECTS. -/
theorem collide_study_condition (n : Nat) (h : 3 ≤ n) : Collide threeMayFound fiveStudents ⟨n, true, true, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .found, rfl, fun hd => Bool.noConfusion (hd rfl).2⟩

/-- Control: five or more students who all meet the study condition may found under both laws. -/
theorem no_collision_if_met (s : Founding) (h : 5 ≤ s.founders) (h' : s.allMeetStudyCondition = true) :
    ¬ Collide threeMayFound fiveStudents s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h, h'⟩

end BihLaw.Findings.Bih1789
