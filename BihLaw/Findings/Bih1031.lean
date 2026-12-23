import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1031: governing board of a public preschool institution in Bosansko-podrinjski kanton Goražde: one member from the founder, two from the parents and two from the professional staff (Zakon o predškolskom odgoju i obrazovanju čl. 55) vs members chosen 'po principu paritetne zastupljenosti' of the founder, the parents' council and the professional staff (state Okvirni zakon čl. 36 st. 2)

Formalized in MH-914, with the reading of parity of the certified BIH-0261 (Unsko-sanski kanton).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 36 st. 1:
'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' st. 2: 'Članovi upravnog odbora biraju se na
osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja predškolske
ustanove u skladu s procedurom koja se utvrđuje propisima i aktima koje donose nadležne obrazovne vlasti i predškolske
ustanove.' čl. 3 binds the cantons' education authorities and the registered institutions; čl. 51: cantonal laws to be
aligned within six months.

Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 15/09, 7/14; 7/14 did not touch the article), čl. 55, first two paragraphs (printed without numbers):
'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor, koji ima pet članova.' 'Članovi upravnog odbora
biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti i to jedan član iz reda osnivača, dva člana iz
reda roditelja i dva člana iz reda stručnog osoblja predškolske ustanove u skladu sa procedurom koja se utvrđuje
propisima i aktima koje donosi osnivač predškolske ustanove.' Paragraph numbered 2: the founder appoints the board.

Modelling choices.
* Situation: a preschool institution of the canton whose founder appoints the governing board; only whether it is public
  matters. Conduct: the number of members from each of the three groups. The parents' members stand for the framework's
  'vijeća roditelja', which nominates them (framework čl. 38 st. 3 tač. e).
* 'po principu paritetne zastupljenosti' is read as the same number of members from each group, as in BIH-0261. Where the
  texts in corpus/ say what parity is, it is equal numbers: 'paritetan tako da svaki konstitutivni narod ima isti broj
  delegata' (Ustav FBiH čl. IV.A.6 st. 1); 'paritetan, tako da svaki konstitutivni narod ima isti broj zastupnika' (Ustav
  RS čl. 71).
* **The doubt peculiar to this canton.** Čl. 55 calls its own 1–2–2 'princip paritetne zastupljenosti'. The canton thus
  uses the word more loosely, but what the framework's word means is not for the cantonal law to say; the cantonal duty is
  encoded by its numbers alone, the operative part ('i to …'). On the loose reading (every group represented, none more
  than one member ahead of another) the board meets the framework (`compatible_balanced`).
* The procedure is not in issue: both articles ask for a public competition.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the
  State could bind the cantons in preschool education is a constitutional question this module does not decide. No clause
  of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1031

/-- A preschool institution of the canton whose founder appoints the governing board. -/
structure Institution where
  /-- A public institution ('javna predškolska ustanova'). -/
  isPublic : Bool
  deriving Repr

/-- The board the founder appoints: members from each group. -/
structure Board where
  founder : Nat
  parents : Nat
  staff : Nat
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14",
    article := article }

/-- Framework čl. 36 st. 2: 'Članovi upravnog odbora biraju se … po principu paritetne zastupljenosti osnivača, vijeća
roditelja i stručnog osoblja predškolske ustanove …' (st. 1: the board of a public institution).

Conditions encoded: a public preschool institution. Compliant: the same number of members from each group. -/
def frameworkParity : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => b.founder = b.parents ∧ b.parents = b.staff } : Duty Institution Board).toNorm

/-- BPK čl. 55: the board of a public institution 'ima pet članova', '… i to jedan član iz reda osnivača, dva člana iz
reda roditelja i dva člana iz reda stručnog osoblja predškolske ustanove'.

Conditions encoded: a public preschool institution of the canton. Compliant: one member from the founder, two from the
parents, two from the professional staff. -/
def bpkComposition : Norm Institution Board :=
  ({ source := bpkSource "čl. 55"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => b.founder = 1 ∧ b.parents = 2 ∧ b.staff = 2 } : Duty Institution Board).toNorm

/-- Witness: in 2026 the municipal council of Goražde, founder of the public kindergarten, appoints its governing
board. -/
def witness : Institution := { isPublic := true }

/-- Both norms govern the witness, and no board honours both: the cantonal law fixes one member from the founder and two
from the parents, parity asks the same number from each group. Different legal orders and no deferring clause:
genuine. -/
theorem conflict : GenuineConflict frameworkParity bpkComposition :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun b ⟨⟨h1, h2⟩, h3, h4, h5⟩ => by
      omega⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- No board of five members from the three groups has the same number from each: the cantonal size alone already
excludes parity. -/
theorem no_parity_of_five (b : Board) (h : b.founder + b.parents + b.staff = 5) :
    ¬ (b.founder = b.parents ∧ b.parents = b.staff) := by
  intro ⟨h1, h2⟩
  omega

/-- Control: a private institution falls under neither norm. -/
theorem no_collision_private : ¬ Collide frameworkParity bpkComposition { isPublic := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- The weaker reading, not taken: every group represented, none more than one member ahead of another. -/
def frameworkBalanced : Norm Institution Board :=
  ({ source := frameworkSource "čl. 36 st. 2"
     applies := fun i => i.isPublic = true
     compliant := fun _ b => 0 < b.founder ∧ 0 < b.parents ∧ 0 < b.staff ∧
       b.founder ≤ b.parents + 1 ∧ b.parents ≤ b.founder + 1 ∧ b.founder ≤ b.staff + 1 ∧
       b.staff ≤ b.founder + 1 ∧ b.parents ≤ b.staff + 1 ∧ b.staff ≤ b.parents + 1 } :
    Duty Institution Board).toNorm

/-- On the weaker reading the cantonal board of 1–2–2 meets the framework: no collision anywhere. -/
theorem compatible_balanced (i : Institution) : ¬ Collide frameworkBalanced bpkComposition i := by
  intro ⟨_, _, h⟩
  exact h { founder := 1, parents := 2, staff := 2 }
    ⟨show 0 < 1 ∧ 0 < 2 ∧ 0 < 2 ∧ 1 ≤ 2 + 1 ∧ 2 ≤ 1 + 1 ∧ 1 ≤ 2 + 1 ∧ 2 ≤ 1 + 1 ∧ 2 ≤ 2 + 1 ∧ 2 ≤ 2 + 1 by decide,
      rfl, rfl, rfl⟩

end BihLaw.Findings.Bih1031
