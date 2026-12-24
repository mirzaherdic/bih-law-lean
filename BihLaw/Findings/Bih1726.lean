import BihLaw.Defeasible

/-!
# BIH-1726: who prescribes the form of the travel certificate (putni list): the Ministry of Civil Affairs (state Zakon o putnim ispravama čl. 12 st. 2) or the Ministry of Foreign Affairs (čl. 12 st. 4)

Zakon o putnim ispravama Bosne i Hercegovine (Službeni glasnik BiH 4/97 … 60/13), with the amendments applied in the corpus;
paragraphs are counted by position. Formalized in MH-1269.

* Čl. 12 st. 2: 'Oblik i sadržaj putnog lista propisat će Ministarstvo civilnih poslova BiH'
* Čl. 12 st. 4: 'Oblik i sadržaj putnog lista će propisati Ministarstvo inostranih poslova Bosne i Hercegovine.'

47/04 čl. 6 wrote st. 2 in place of a sentence on another matter and left the last paragraph standing. The certificate is that of st. 1, issued to
a person abroad without a passport for the return to Bosnia and Herzegovina. Čl. 16 st. 2 gives the foreign ministry the form of the
*application* for the certificate, another form.

**One form, one author.** The paragraphs use the same words for the same subject and name two bodies: rules of competence, as in
BIH-0266 and BIH-1725.

**Reading not taken.** If an act both ministries adopt together met each paragraph, nothing would collide (`apart_if_joint`). Neither
paragraph gives a joint power or asks for the other ministry's consent.

**Priority.** One act, the same scope, no clause.
-/

namespace BihLaw.Findings.Bih1726

open BihLaw

/-- The form and content of the travel certificate of čl. 12. -/
structure Form where
  /-- they are to be prescribed or changed -/
  toBePrescribed : Bool
  deriving Repr

/-- Who adopts the act prescribing them. -/
inductive Author where
  | civilAffairs
  | foreignAffairs
  | bothJointly
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article }

/-- Čl. 12 st. 2 (quoted above). Condition encoded: the form is to be prescribed. Compliant: the Ministry of Civil Affairs does it. -/
def byCivilAffairs : Norm Form Author :=
  { source := src "čl. 12 st. 2"
    scope := fun s => s.toBePrescribed = true
    deontic := .duty fun _ a => a = .civilAffairs }

/-- Čl. 12 st. 4 (quoted above). Condition encoded: the form is to be prescribed. Compliant: the Ministry of Foreign Affairs does it. -/
def byForeignAffairs : Norm Form Author :=
  { source := src "čl. 12 st. 4"
    scope := fun s => s.toBePrescribed = true
    deontic := .duty fun _ a => a = .foreignAffairs }

/-- The witness: the form of the travel certificate is to be changed. St. 2 has the Ministry of Civil Affairs prescribe it, st. 4 the
Ministry of Foreign Affairs. The act of either leaves the other paragraph unmet; both have the same conditions and stand in one act. -/
theorem conflict : GenuineConflict byCivilAffairs byForeignAffairs :=
  ⟨⟨true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h1, h2⟩ => Author.noConfusion (h1.symm.trans h2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The paragraphs under the reading **not** taken: a joint act meets each. -/
def civilOrJoint : Norm Form Author :=
  { byCivilAffairs with deontic := .duty fun _ a => a = .civilAffairs ∨ a = .bothJointly }

def foreignOrJoint : Norm Form Author :=
  { byForeignAffairs with deontic := .duty fun _ a => a = .foreignAffairs ∨ a = .bothJointly }

/-- Under that reading nothing collides. -/
theorem apart_if_joint (s : Form) : ¬ Collide civilOrJoint foreignOrJoint s :=
  fun ⟨_, _, h⟩ => h .bothJointly ⟨Or.inr rfl, Or.inr rfl⟩

end BihLaw.Findings.Bih1726
