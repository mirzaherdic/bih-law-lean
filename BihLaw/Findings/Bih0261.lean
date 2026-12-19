import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0261: governing board of a public preschool institution in Unsko-sanski kanton: two members from the founder, two from the professional staff and one from the parents (Zakon o predškolskom odgoju i obrazovanju čl. 62 st. 2) vs members chosen 'po principu paritetne zastupljenosti' of the founder, the parents' council and the professional staff (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 36 st. 2)

Formalized in MH-651, with the framework reading of BIH-0262 (certified).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 36 st. 1:
'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' st. 2: 'Članovi upravnog odbora biraju se na
osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja predškolske
ustanove u skladu s procedurom koja se utvrđuje propisima i aktima koje donose nadležne obrazovne vlasti i predškolske
ustanove.' čl. 3 binds the education authorities of the cantons and the registered institutions to apply 'principe i
norme utvrđene ovim zakonom'; čl. 1 st. 2: its principles, aims and standards 'ne mogu se smanjivati'; čl. 51: the
cantons had six months to harmonise their laws.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26), čl. 62 st. 1: 'Upravni odbor
javne predškolske ustanove imenuje i razrješava osnivač.' st. 2: 'Upravni odbor javne predškolske ustanove ima pet
članova. Dva člana imenuju se iz reda osnivača, dva iz reda stručnih zaposlenika predškolske ustanove i jedan iz reda
roditelja.' čl. 6 repeats the framework's čl. 3 for the canton's education authorities and institutions and names the
framework law ('U skladu sa … Okvirnim zakonom o predškolskom odgoju i obrazovanju u Bosni i Hercegovini …').

Modelling choices.
* Situation: a preschool institution of the canton whose founder appoints the governing board; only whether it is
  public matters (both paragraphs speak of the board of a public institution; framework čl. 36 st. 1, USK čl. 62 st. 1
  and 2, st. 10 for private institutions).
* Conduct: the board's composition, the number of members from each of the three groups the two articles name (the
  founder; the professional staff, 'stručnih zaposlenika' / 'stručnog osoblja'; the parents, whose member the parents'
  council proposes, USK st. 5, and whom the framework names by 'vijeća roditelja').
* 'po principu paritetne zastupljenosti' is read as the same number of members from each group. Where the texts in
  corpus/ say what parity is, it is equal numbers: 'Sastav Doma naroda … će biti paritetan tako da svaki konstitutivni
  narod ima isti broj delegata' (Ustav FBiH čl. IV.A.6 st. 1); 'Sastav Vijeća naroda će biti paritetan, tako da svaki
  konstitutivni narod ima isti broj zastupnika' (Ustav RS čl. 71); 'Sastav Vijeća naroda zasniva se na paritetu tako
  da svaki konstitutivni narod ima isti broj predstavnika' (Izborni zakon BiH čl. 11.10 st. 1); 'na bazi pariteta. U
  Upravni odbor biraju se po dva predstavnika iz svakog konstitutivnog naroda …' (Okvirni zakon o visokom obrazovanju
  čl. 46 st. 4). MH-489 drew the same line between 'paritetna' and 'ravnopravna' zastupljenost (BIH-0343,
  rejected_reason point 3). `compatible_balanced` shows that on the weaker reading of 'ravnopravna' (every group
  represented, none more than one member ahead) the two would not collide.
* Not claimed: the procedure. The framework has all members chosen 'na osnovu javnog konkursa', the cantonal law only
  the founder's (st. 3), the staff's by all employees (st. 4) and the parents' on the council's proposal (st. 5). The
  cantonal law forbids no competition before the employees' vote or the council's proposal, and the framework leaves
  the procedure to the cantonal regulations, so a founder can honour both; this module models only the composition.
* Binding force and priority as in BIH-0262: framework čl. 3, čl. 51, čl. 1 st. 2, and USK čl. 6. Two legal orders, no
  clause of either act yields to the other (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih0261

/-- A preschool institution of the canton whose founder appoints the governing board. -/
structure Institution where
  /-- A public institution ('javna predškolska ustanova'). -/
  isPublic : Bool
  deriving Repr

/-- The board the founder appoints: members from each group. -/
structure Board where
  founder : Nat
  staff : Nat
  parents : Nat
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
    article := article }

/-- Framework čl. 36 st. 2: 'Članovi upravnog odbora biraju se … po principu paritetne zastupljenosti osnivača, vijeća
roditelja i stručnog osoblja predškolske ustanove …' (st. 1: the board of a public institution).

Conditions encoded: a public preschool institution. Compliant: the same number of members from the founder, the
parents and the professional staff. -/
def frameworkParity : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => b.founder = b.parents ∧ b.parents = b.staff } : Duty Institution Board).toNorm

/-- USK čl. 62 st. 2: 'Upravni odbor javne predškolske ustanove ima pet članova. Dva člana imenuju se iz reda osnivača,
dva iz reda stručnih zaposlenika predškolske ustanove i jedan iz reda roditelja.'

Conditions encoded: a public preschool institution of the canton. Compliant: two members from the founder, two from
the professional staff, one from the parents. -/
def uskComposition : Norm Institution Board :=
  ({ source := uskSource "čl. 62 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => b.founder = 2 ∧ b.staff = 2 ∧ b.parents = 1 } : Duty Institution Board).toNorm

/-- Witness: in 2026 the Town of Bihać, founder of a public kindergarten, appoints its governing board. -/
def witness : Institution := { isPublic := true }

/-- Both norms govern the witness, and no board honours both: the cantonal law fixes two members from the founder and
one from the parents, parity asks the same number from each group. Different legal orders and no deferring clause:
genuine. -/
theorem conflict : GenuineConflict frameworkParity uskComposition :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun b ⟨⟨h1, h2⟩, h3, h4, h5⟩ => by
      omega⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- No board of five members from the three groups has the same number from each: the cantonal size alone already
excludes parity. -/
theorem no_parity_of_five (b : Board) (h : b.founder + b.staff + b.parents = 5) :
    ¬ (b.founder = b.parents ∧ b.parents = b.staff) := by
  intro ⟨h1, h2⟩
  omega

/-- Control: a private institution (USK čl. 62 st. 10, framework čl. 36 st. 1) falls under neither norm. -/
theorem no_collision_private : ¬ Collide frameworkParity uskComposition { isPublic := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- The weaker reading, not taken (that of 'ravnopravna zastupljenost', MH-489): every group represented, none more
than one member ahead of another. -/
def frameworkBalanced : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => 0 < b.founder ∧ 0 < b.staff ∧ 0 < b.parents ∧
       b.founder ≤ b.staff + 1 ∧ b.staff ≤ b.founder + 1 ∧ b.founder ≤ b.parents + 1 ∧
       b.parents ≤ b.founder + 1 ∧ b.staff ≤ b.parents + 1 ∧ b.parents ≤ b.staff + 1 } :
    Duty Institution Board).toNorm

/-- On the weaker reading the cantonal board of 2–2–1 meets the framework: no collision anywhere. -/
theorem compatible_balanced (i : Institution) : ¬ Collide frameworkBalanced uskComposition i := by
  intro ⟨_, _, h⟩
  exact h { founder := 2, staff := 2, parents := 1 }
    ⟨show 0 < 2 ∧ 0 < 2 ∧ 0 < 1 ∧ 2 ≤ 2 + 1 ∧ 2 ≤ 2 + 1 ∧ 2 ≤ 1 + 1 ∧ 1 ≤ 2 + 1 ∧ 2 ≤ 1 + 1 ∧ 1 ≤ 2 + 1 by decide,
      rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0261
