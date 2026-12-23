import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1081: governing board of a public preschool institution in Srednjobosanski kanton: two members from the founder, two from the parents and one from the employees (Zakon o predškolskom odgoju i obrazovanju čl. 55 st. 3) vs members chosen 'po principu paritetne zastupljenosti' of the founder, the parents' council and the professional staff (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 36 st. 2)

Formalized in MH-922, with the reading of parity of the certified BIH-0261.

Texts read: Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07, no
amending law known), 'framework'; Zakon o predškolskom odgoju i obrazovanju (Službene novine Srednjobosanskog kantona
10/17 with 11/21 applied in MH-767, not an official consolidated text), 'SBK'.

Modelling choices.
* Situation: a preschool institution of the canton whose board is chosen; only whether it is public matters (framework
  čl. 36 st. 1; SBK čl. 55 st. 3, st. 4 for private ones).
* Conduct: the composition of the board. SBK's third group is 'zaposlenika', all employees; the framework's is 'stručnog
  osoblja'. The employees' member may or may not be of the professional staff, so the two are separate fields and the
  cantonal duty fixes only their sum. Parents' members count as the framework's 'vijeća roditelja'.
* 'po principu paritetne zastupljenosti' is the same number of members from each group, as in BIH-0261, whose module
  lists the texts in corpus/ that say so (Ustav FBiH čl. IV.A.6 st. 1, Ustav RS čl. 71, Izborni zakon BiH čl. 11.10
  st. 1). SBK čl. 55 does not call its own composition parity. `compatible_balanced` shows that on the weaker reading
  (every group represented, none more than one member ahead) the two would not collide.
* The procedure is not in issue: both articles ask for a public competition (SBK čl. 55 st. 7 and 8).
* Binding force: framework čl. 3 binds the cantons' education authorities and the registered institutions to 'principe i
  norme utvrđene ovim zakonom'; čl. 51 obliged the cantons to align their laws within six months. No provision in corpus
  ranks the framework law above cantonal law; whether the State could bind the cantons in preschool education is a
  constitutional question this module does not decide.
  No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1081

/-- A preschool institution of the canton whose governing board is chosen. -/
structure Institution where
  /-- A public institution ('javna ustanova'). -/
  isPublic : Bool
  deriving Repr

/-- The board: members from each group. -/
structure Board where
  founder : Nat
  parents : Nat
  /-- Employees who belong to the professional staff ('stručnog osoblja'). -/
  professionalStaff : Nat
  /-- Other employees. -/
  otherEmployees : Nat
  /-- Members who represent none of these. -/
  others : Nat
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21",
    article := article }

/-- Framework čl. 36 st. 2: 'Članovi upravnog odbora biraju se na osnovu javnog konkursa po principu paritetne
zastupljenosti osnivača, vijeća roditelja i stručnog osoblja predškolske ustanove …' (st. 1: 'Organ upravljanja u javnoj
predškolskoj ustanovi je upravni odbor.').

Conditions encoded: a public preschool institution. Compliant: the same number of members from the founder, the parents
and the professional staff. -/
def frameworkParity : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => b.founder = b.parents ∧ b.parents = b.professionalStaff } :
    Duty Institution Board).toNorm

/-- SBK čl. 55 st. 3: 'Upravni odbor predškolske ustanove, kao javne ustanove, ima pet članova, a čine ga: dva
predstavnika osnivača, dva predstavnika roditelja / staratelja djece i jedan predstavnik zaposlenika predškolske
ustanove.'

Conditions encoded: a public preschool institution of the canton. Compliant: two members from the founder, two from the
parents, one employee, nobody else. -/
def cantonComposition : Norm Institution Board :=
  ({ source := cantonSource "čl. 55 st. 3"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => b.founder = 2 ∧ b.parents = 2 ∧ b.professionalStaff + b.otherEmployees = 1 ∧
       b.others = 0 } : Duty Institution Board).toNorm

/-- Witness: in 2026 a municipality of the canton, founder of a public kindergarten, has its governing board chosen. -/
def witness : Institution := { isPublic := true }

/-- Both norms govern the witness, and no board honours both: the cantonal law fixes two members from the founder and at
most one from the professional staff, parity asks the same number from each group. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkParity cantonComposition :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun b ⟨⟨h1, h2⟩, h3, h4, h5, h6⟩ => by omega⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- No board of five members from the three groups has the same number from each: the size alone excludes parity. -/
theorem no_parity_of_five (b : Board) (h : b.founder + b.parents + b.professionalStaff = 5) :
    ¬ (b.founder = b.parents ∧ b.parents = b.professionalStaff) := by
  intro ⟨h1, h2⟩
  omega

/-- Control: a private institution (SBK čl. 55 st. 4) falls under neither norm. -/
theorem no_collision_private : ¬ Collide frameworkParity cantonComposition { isPublic := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- The weaker reading, not taken: every group represented, none more than one member ahead of another. -/
def frameworkBalanced : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => 0 < b.founder ∧ 0 < b.parents ∧ 0 < b.professionalStaff ∧
       b.founder ≤ b.parents + 1 ∧ b.parents ≤ b.founder + 1 ∧ b.founder ≤ b.professionalStaff + 1 ∧
       b.professionalStaff ≤ b.founder + 1 ∧ b.parents ≤ b.professionalStaff + 1 ∧
       b.professionalStaff ≤ b.parents + 1 } : Duty Institution Board).toNorm

/-- On the weaker reading the cantonal board, its employee taken from the professional staff, meets the framework: no
collision anywhere. -/
theorem compatible_balanced (i : Institution) : ¬ Collide frameworkBalanced cantonComposition i := by
  intro ⟨_, _, h⟩
  exact h { founder := 2, parents := 2, professionalStaff := 1, otherEmployees := 0, others := 0 }
    ⟨show 0 < 2 ∧ 0 < 2 ∧ 0 < 1 ∧ 2 ≤ 2 + 1 ∧ 2 ≤ 2 + 1 ∧ 2 ≤ 1 + 1 ∧ 1 ≤ 2 + 1 ∧ 2 ≤ 1 + 1 ∧ 1 ≤ 2 + 1 by decide,
      rfl, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih1081
