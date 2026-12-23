import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0838: ECTS of the third cycle and of a semester: 180 and 30 (Okvirni zakon o visokom obrazovanju čl. 5 st. 1, 2) vs at least 180 and at least 30 (Kanton Sarajevo Zakon o visokom obrazovanju čl. 89 st. 4, čl. 92 st. 1)

Formalized in MH-817.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 5:
* st. 1, third indent: 'treći ciklus vodi do akademskog zvanja doktora ili ekvivalenta, traje tri godine i vrednuje se sa
  180 ECTS bodova.'
* st. 2: 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; the amending law applied to the published text;
it changed only čl. 31, 172a and 175):
* čl. 89 st. 4: 'Treći ciklus iz člana 88. tačka d) ovog zakona traje tri studijske godine, a vrednuje se sa najmanje 180
  ECTS bodova.'
* čl. 92 st. 1: 'Jedan semestar studija nosi najmanje 30 ECTS bodova, odnosno najmanje 60 ECTS bodova na nivou studijske
  godine.'

Modelling choices.
* Situation: a study programme an institution in Kanton Sarajevo adopts: its cycle.
* Conduct: the programme's credits, in each semester (every semester alike) and in all. The framework's 'tri godine' and
  the KS 'tri studijske godine' agree, so the length is no part of the conduct.
* The framework: 'vrednuje se sa 180' and 'nosi 30' are values and not floors (as in the certified BIH-0329; the first
  cycle has 'najmanje', these have not).
* KS: 'najmanje' makes both figures floors, read as a permission of every value at or above them. The act names no
  ceiling: čl. 3 tač. m ('Zbir od 60 ECTS bodova odgovara prosječnom ukupnom angažovanju studenta …') and čl. 92 st. 2
  calibrate the credit; čl. 100 st. 4 (at most 30 ECTS a semester) binds only a student who repeats a year and takes
  subjects of the next one; čl. 92 st. 3 credits a student's additional subjects and is not about the programme. On the
  reading that čl. 3 tač. m caps a year at 60 ECTS nothing collides, but 'najmanje' would then have no effect.
* The two pairs are proved separately: `conflict` for the third cycle, `conflict_semester` for a semester of any cycle.
* Theological institutions are outside the framework (čl. 65 st. 1): an `Exception` of its norm. The KS act has no such clause.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module does not
  decide (as in the certified BIH-0326 and BIH-0330). Two legal orders and no clause of either act by which one norm yields
  to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0838

/-- The cycles both acts know. -/
inductive Cycle where
  | first
  | second
  | third
  deriving Repr, DecidableEq

/-- A study programme adopted by a higher education institution in Kanton Sarajevo. -/
structure Programme where
  cycle : Cycle
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- The programme's credits: ECTS in each semester (every semester alike) and in all. -/
structure Credits where
  perSemester : Nat
  total : Nat
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitution : Exception Programme :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 5 st. 1, third indent: 'treći ciklus … traje tri godine i vrednuje se sa 180 ECTS bodova.'

Conditions encoded: a third cycle. Exception: čl. 65. Compliant: 180 ECTS in all. -/
def frameworkThirdCycle : Norm Programme Credits :=
  { source := frameworkSource "čl. 5 st. 1"
    scope := fun p => p.cycle = .third
    exceptions := [theologicalInstitution]
    deontic := .duty fun _ c => c.total = 180 }

/-- Framework čl. 5 st. 2: 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'

Conditions encoded: none beyond a study programme of any cycle. Exception: čl. 65. Compliant: 30 ECTS in each semester. -/
def frameworkSemester : Norm Programme Credits :=
  { source := frameworkSource "čl. 5 st. 2"
    scope := fun _ => True
    exceptions := [theologicalInstitution]
    deontic := .duty fun _ c => c.perSemester = 30 }

/-- KS čl. 89 st. 4: 'Treći ciklus … traje tri studijske godine, a vrednuje se sa najmanje 180 ECTS bodova.', with
čl. 92 st. 1 for its semesters.

Conditions encoded: a third cycle. Allowed: 180 ECTS or more in all, in semesters of 30 or more. -/
def ksThirdCycle : Norm Programme Credits :=
  ({ source := ksSource "čl. 89 st. 4"
     applies := fun p => p.cycle = .third
     allows := fun _ c => 180 ≤ c.total ∧ 30 ≤ c.perSemester } : Permission Programme Credits).toNorm

/-- KS čl. 92 st. 1: 'Jedan semestar studija nosi najmanje 30 ECTS bodova, odnosno najmanje 60 ECTS bodova na nivou
studijske godine.'

Conditions encoded: none beyond a study programme. Allowed: 30 ECTS or more in each semester (so 60 or more a year). -/
def ksSemester : Norm Programme Credits :=
  ({ source := ksSource "čl. 92 st. 1"
     applies := fun _ => True
     allows := fun _ c => 30 ≤ c.perSemester } : Permission Programme Credits).toNorm

/-- Witness: a doctoral programme in law at an institution in the canton. -/
def doctorate : Programme := { cycle := .third, theological := false }

/-- Six semesters of 35 ECTS, 210 in all. -/
def heavier : Credits := { perSemester := 35, total := 210 }

/-- Witness for the semester: a second-cycle programme. -/
def master : Programme := { cycle := .second, theological := false }

/-- Two semesters of 33 ECTS. -/
def heavierMaster : Credits := { perSemester := 33, total := 66 }

theorem not_theological {p : Programme} (h : p.theological = false) :
    ∀ e ∈ [theologicalInstitution], ¬ e.holds p := by
  intro e he hh
  cases List.mem_singleton.mp he
  exact Bool.noConfusion (h.symm.trans hh)

/-- In the witness both norms govern a three-year doctoral programme: the KS law allows it to carry 210 ECTS (at least
180), the framework values it at 180. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkThirdCycle ksThirdCycle :=
  ⟨doctorate, ⟨⟨rfl, not_theological rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨heavier, ⟨by decide, by decide⟩, fun h => absurd (show (210 : Nat) = 180 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The second pair of the finding: the KS law allows a master's programme whose semesters carry 33 ECTS (at least 30);
under the framework a semester carries 30 in every cycle. -/
theorem conflict_semester : GenuineConflict frameworkSemester ksSemester :=
  ⟨master, ⟨⟨trivial, not_theological rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨heavierMaster, show 30 ≤ 33 by decide, fun h => absurd (show (33 : Nat) = 30 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a doctorate of six semesters of 30 ECTS, 180 in all, meets all four norms; the collision is only with what
the KS law allows beyond it. -/
theorem framework_credits_meet_all :
    (match frameworkThirdCycle.deontic, frameworkSemester.deontic with
      | .duty f, .duty g => f doctorate ⟨30, 180⟩ ∧ g doctorate ⟨30, 180⟩
      | _, _ => False) ∧
    (match ksThirdCycle.deontic, ksSemester.deontic with
      | .permission p, .permission q => p doctorate ⟨30, 180⟩ ∧ q doctorate ⟨30, 180⟩
      | _, _ => False) :=
  ⟨⟨rfl, rfl⟩, ⟨by decide, by decide⟩, show 30 ≤ 30 by decide⟩

end BihLaw.Findings.Bih0838
