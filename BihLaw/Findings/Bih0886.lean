import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0886: private practice of a general nurse-technician in patient nursing: only on a doctor's instructions and under a doctor's supervision (Kanton 10 Zakon o zdravstvenoj zaštiti čl. 91 st. 1) vs 'samostalno' (FBiH Zakon o zdravstvenoj zaštiti čl. 164 st. 3)

Formalized in MH-831.

Kanton 10 Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22; the articles are the 11/05
text):
* čl. 90 st. 1: 'Privatnu praksu može samostalno obavljati zdravstveni djelatnik s visokom stručnom spremom …'
* čl. 91 st. 1: 'Zdravstveni djelatnici više i srednje stručne spreme mogu obavljati privatnu praksu sukladno svom stručnom
  zvanju, a prema naputku i stručnom nadzoru ovlaštenog doktora medicine ili doktora stomatologije, na način i pod uvjetima
  reguliranim zasebnim ugovorom.'
* čl. 129 alineja 2: 500 to 2.000 KM for the private practitioner who 'obavlja privatnu praksu bez nadzora doktora medicine
  i doktora stomatolog ije (članak 91. stavak 1.)'.

FBiH Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), part XV 'Privatna praksa':
* čl. 164 st. 1: workers with a faculty of health studies and those 'više ili srednje stručne spreme mogu obavljati privatnu
  praksu iz svoje stručne spreme i to: … medicinska sestra - tehničar svih profila; …'
* st. 3: 'Medicinske sestre - tehničari opšteg smjera iz stava 1. ovog člana poslove zdravstvene njege bolesnika obavljaju
  samostalno.'
* st. 4: 'Medicinske sestre - tehničari i zubni tehničari iz stava 1. ovog člana poslove privatne prakse obavljaju prema
  uputama i stručnom nadzoru doktora medicine ili doktora stomatologije, na način i pod uslovima utvrđenim posebnim
  ugovorom.'

**The reading of 'samostalno' (`Reading`).** Taken: without a doctor's instructions and supervision (`.unsupervised`).
* St. 3 and 4 stand side by side in one article on private practice; st. 4 puts the other work of nurses under
  supervision. If st. 3 did not lift the supervision for nursing by general nurses, it would add nothing to st. 4.
* The same chapter uses the word so in čl. 162 st. 1 ('Privatnu praksu može samostalno obavljati zdravstveni radnik sa
  visokom stručnom spremom'), and so does the cantonal law in čl. 90 st. 1 against čl. 91 st. 1.
St. 3 is thus read as the special rule beside st. 4, inside the federal law. On the other reading (`.professional`: the
nurse answers for her own work, within a supervised practice; compare Kanton 10 čl. 81 st. 2, where the licence gives the
right 'samostalno obavljati poslove u svojoj struci' to every health worker) both laws can be met
(`no_collision_professional`): the finding rests on the first.

Modelling choices.
* Situation: a health worker with an approved private practice (Kanton 10 čl. 92, FBiH čl. 165–166; the approval is a
  condition of any practice under both laws and is put in both norms alike), the worker's education and profile, and the
  kind of work. Conduct: whether it is done on a doctor's instructions and under a doctor's supervision by contract.
* Work in an institution for home care is under a doctor's instructions in both laws (Kanton 10 čl. 56, FBiH čl. 91) and is
  no private practice.
* Priority: two legal orders, so *specialis* and *posterior* do not order them. Kanton 10 čl. 92 st. 1 grants the approval
  once the conditions 'propisani ovim Zakonom i važećim propisima' are met: that adds conditions and does not drop the
  supervision of čl. 91, so it is no `yields` clause.
-/

namespace BihLaw.Findings.Bih0886

open BihLaw

/-- The worker's education. -/
inductive Education where
  /-- 'srednja stručna sprema' -/
  | secondary
  /-- 'viša stručna sprema' -/
  | higher
  /-- 'visoka stručna sprema', the faculty of health studies included -/
  | university
  deriving DecidableEq, Repr

inductive Profession where
  /-- 'medicinska sestra - tehničar opšteg smjera' -/
  | generalNurse
  /-- a nurse-technician of another profile -/
  | otherNurse
  | dentalTechnician
  | otherWorker
  deriving DecidableEq, Repr

/-- Work a health worker does in a private practice. -/
structure Work where
  education : Education
  profession : Profession
  /-- The private practice is approved by the cantonal minister's (ministry's) rješenje. -/
  approvedPrivatePractice : Bool
  /-- 'poslovi zdravstvene njege bolesnika' -/
  patientNursing : Bool
  deriving DecidableEq, Repr

/-- How the work is done. -/
inductive Manner where
  /-- On a doctor's instructions and under a doctor's supervision, by a separate contract. -/
  | supervised
  /-- Without them. -/
  | unsupervised
  deriving DecidableEq, Repr

/-- What FBiH čl. 164 st. 3 'samostalno' allows. -/
inductive Reading where
  /-- Working without a doctor's instructions and supervision. -/
  | unsupervised
  /-- Only professional independence within a supervised practice. -/
  | professional
  deriving DecidableEq, Repr

/-- FBiH čl. 164 st. 3 (quoted above).

Conditions encoded: a nurse-technician of the general profile among those of st. 1, with secondary or higher education (the
graduate nurse, whom st. 1 lists apart, is left out); an approved private practice; the nursing of patients. Allows: on
`.unsupervised`, doing it without supervision. -/
def federal (r : Reading) : Norm Work Manner :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 164 st. 3" }
    enacted := 20100810
    scope := fun w => w.profession = .generalNurse ∧ (w.education = .secondary ∨ w.education = .higher) ∧
      w.approvedPrivatePractice = true ∧ w.patientNursing = true
    deontic := .permission fun _ m => m = .supervised ∨ r = .unsupervised }

/-- Kanton 10 čl. 91 st. 1, with the offence of čl. 129 alineja 2 (quoted above).

Conditions encoded: a health worker of higher or secondary education, of any profession; an approved private practice; any
work in it. No exception for nursing is written anywhere in the act. Compliant: on a doctor's instructions and under a
doctor's supervision. -/
def cantonal : Norm Work Manner :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 91 st. 1" }
    enacted := 20051228
    scope := fun w => (w.education = .secondary ∨ w.education = .higher) ∧ w.approvedPrivatePractice = true
    deontic := .duty fun _ m => m = .supervised }

/-- Witness: a general nurse with secondary education and an approved private practice nurses a patient at home. -/
def witness : Work :=
  { education := .secondary, profession := .generalNurse, approvedPrivatePractice := true, patientNursing := true }

/-- In 2026 a general nurse with secondary education and an approved private practice in Livno nurses patients without a
doctor's instructions or supervision. FBiH čl. 164 st. 3 lets her do that work 'samostalno'; Kanton 10 čl. 91 st. 1 allows
private practice at her level only on a doctor's instructions and under supervision, and čl. 129 fines her. The norms are of
two legal orders and neither yields: genuine. -/
theorem conflict : GenuineConflict (federal .unsupervised) cantonal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    .unsupervised, Or.inr rfl, fun h => Manner.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if 'samostalno' means only professional independence, nothing collides. -/
theorem no_collision_professional (w : Work) : ¬ Collide (federal .professional) cantonal w :=
  fun ⟨_, _, _, hp, hn⟩ => hp.elim hn (fun h => Reading.noConfusion h)

/-- Control: work other than patient nursing is outside st. 3 (st. 4 asks for the supervision the canton asks for). -/
theorem no_collision_other_work (r : Reading) (w : Work) (h : w.patientNursing = false) :
    ¬ Collide (federal r) cantonal w :=
  fun ⟨hf, _, _⟩ => Bool.noConfusion (h.symm.trans hf.1.2.2.2)

end BihLaw.Findings.Bih0886
