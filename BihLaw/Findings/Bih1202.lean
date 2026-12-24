import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1202: governing board of a public preschool institution founded by Kanton Sarajevo: one member named by the Ministry, two from the parents and two from the employees (Zakon o predškolskom odgoju i obrazovanju čl. 46 st. 3) vs members chosen 'po principu paritetne zastupljenosti' of the founder, the parents' council and the professional staff (state Okvirni zakon čl. 36 st. 2)

Formalized in MH-959, with the reading of parity of the certified BIH-0261 (Unsko-sanski kanton).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 36 st. 1:
'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' st. 2: 'Članovi upravnog odbora biraju se na
osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja predškolske
ustanove u skladu s procedurom koja se utvrđuje propisima i aktima koje donose nadležne obrazovne vlasti i predškolske
ustanove.'

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21,
31/22; amending laws applied by hand, MH-808; none touched the articles cited here), čl. 46 st. 3:
'Upravni odbor predškolske ustanove kao javne ustanove kojoj je osnivač Kanton broji pet članova, a sačinjavaju ga jedan
predstavnik kojeg imenuje Ministarstvo, dva predstavnika roditelja djece i dva predstavnika iz reda zaposlenika
predškolske ustanove.' st. 2: the Government appoints the board of a public institution. čl. 51 st. 4: the parents'
council proposes the parents' representative.

Modelling choices.
* Situation: a preschool institution of the canton whose governing board is appointed: whether it is public and whether
  the Canton founded it. Conduct: the number of members of each kind. The parents' members stand for the framework's
  'vijeća roditelja', which nominates them (framework čl. 38 st. 3 tač. e, KS čl. 51 st. 4).
* 'po principu paritetne zastupljenosti' is read as the same number of members from each group, as in BIH-0261. Where the
  texts in corpus/ say what parity is, it is equal numbers: 'paritetan tako da svaki konstitutivni narod ima isti broj
  delegata' (Ustav FBiH čl. IV.A.6 st. 1); 'paritetan, tako da svaki konstitutivni narod ima isti broj zastupnika' (Ustav
  RS čl. 71). On the weaker reading (every group represented, none more than one member ahead of another) the cantonal
  board meets the framework (`compatible_balanced`).
* **The Ministry's member.** The founder is the Canton and the Ministry its organ, so this member is read as the
  founder's (`ministryIsFounder = true`). The collision does not depend on it: if the member belonged to none of the three
  groups, the founder would have no member against the parents' two. `conflict_either` proves both.
* 'iz reda zaposlenika' is wider than 'stručnog osoblja'; employees outside the professional staff have their own field
  (`otherStaff`). The clash does not use the difference: it is already between the founder and the parents.
* The procedure (public competition for every member) is not part of the claim.
* Binding force: framework čl. 3 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'), čl. 51
  (cantonal laws to be aligned within six months). No provision in corpus ranks the framework law above cantonal law;
  whether the State could bind the cantons in preschool education is a constitutional question this module does not
  decide. No clause of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1202

/-- A preschool institution in Kanton Sarajevo whose governing board is appointed. -/
structure Institution where
  /-- A public institution ('javna ustanova'). -/
  isPublic : Bool
  /-- Its founder is the Canton. -/
  foundedByCanton : Bool
  deriving Repr

/-- The board: members of each kind. -/
structure Board where
  /-- The member or members named by the cantonal Ministry. -/
  ministry : Nat
  /-- Other representatives of the founder. -/
  founderOther : Nat
  parents : Nat
  /-- Employees of the professional staff ('stručno osoblje'). -/
  professionalStaff : Nat
  /-- Other employees. -/
  otherStaff : Nat
  deriving Repr

/-- The founder's members: with or without the Ministry's. -/
def Board.founder (ministryIsFounder : Bool) (b : Board) : Nat :=
  if ministryIsFounder then b.ministry + b.founderOther else b.founderOther

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
    article := article }

/-- Framework čl. 36 st. 2: 'Članovi upravnog odbora biraju se … po principu paritetne zastupljenosti osnivača, vijeća
roditelja i stručnog osoblja predškolske ustanove …' (st. 1: the board of a public institution).

Conditions encoded: a public preschool institution. Compliant: the same number of members from each group. -/
def frameworkParity (ministryIsFounder : Bool) : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => b.founder ministryIsFounder = b.parents ∧ b.parents = b.professionalStaff } :
    Duty Institution Board).toNorm

/-- KS čl. 46 st. 3: '… kao javne ustanove kojoj je osnivač Kanton broji pet članova, a sačinjavaju ga jedan predstavnik
kojeg imenuje Ministarstvo, dva predstavnika roditelja djece i dva predstavnika iz reda zaposlenika …'

Conditions encoded: a public institution founded by the Canton. Compliant: one member of the Ministry, no other of the
founder, two parents, two employees. -/
def ksComposition : Norm Institution Board :=
  ({ source := ksSource "čl. 46 st. 3"
     applies := fun i => i.isPublic = true ∧ i.foundedByCanton = true
     compliant := fun _ b => b.ministry = 1 ∧ b.founderOther = 0 ∧ b.parents = 2 ∧
       b.professionalStaff + b.otherStaff = 2 } : Duty Institution Board).toNorm

/-- Witness: in 2026 the Government appoints the governing board of the Canton's own public kindergarten. -/
def witness : Institution := { isPublic := true, foundedByCanton := true }

/-- Whether the Ministry's member counts as the founder's or as no group's, no board honours both norms. -/
theorem conflict_either (m : Bool) : GenuineConflict (frameworkParity m) ksComposition := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [frameworkParity, ksComposition, Duty.toNorm, frameworkSource, ksSource])
      (fun h => h) (fun h => h)⟩
  intro b ⟨⟨h1, _⟩, h3, h4, h5, _⟩
  cases m <;> simp [Board.founder] at h1 <;> omega

/-- Both norms govern the witness, and no board honours both: the cantonal law gives the founder, through its Ministry,
one member and the parents two; parity asks the same number from each group. Different legal orders and no deferring
clause: genuine. -/
theorem conflict : GenuineConflict (frameworkParity true) ksComposition := conflict_either true

/-- Control: a private institution falls under neither norm. -/
theorem no_collision_private (m c : Bool) :
    ¬ Collide (frameworkParity m) ksComposition { isPublic := false, foundedByCanton := c } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- The weaker reading, not taken: every group represented, none more than one member ahead of another. -/
def frameworkBalanced : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b =>
       let f := b.founder true
       0 < f ∧ 0 < b.parents ∧ 0 < b.professionalStaff ∧ f ≤ b.parents + 1 ∧ b.parents ≤ f + 1 ∧
       f ≤ b.professionalStaff + 1 ∧ b.professionalStaff ≤ f + 1 ∧ b.parents ≤ b.professionalStaff + 1 ∧
       b.professionalStaff ≤ b.parents + 1 } : Duty Institution Board).toNorm

/-- On the weaker reading the cantonal board of 1–2–2 meets the framework: no collision anywhere. -/
theorem compatible_balanced (i : Institution) : ¬ Collide frameworkBalanced ksComposition i := by
  intro ⟨_, _, h⟩
  refine h { ministry := 1, founderOther := 0, parents := 2, professionalStaff := 2, otherStaff := 0 }
    ⟨?_, rfl, rfl, rfl, rfl⟩
  show 0 < 1 ∧ 0 < 2 ∧ 0 < 2 ∧ 1 ≤ 2 + 1 ∧ 2 ≤ 1 + 1 ∧ 1 ≤ 2 + 1 ∧ 2 ≤ 1 + 1 ∧ 2 ≤ 2 + 1 ∧ 2 ≤ 2 + 1
  decide

end BihLaw.Findings.Bih1202
