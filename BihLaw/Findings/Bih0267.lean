import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0267: criteria for financing preschool institutions: adopted by the minister (USK Zakon o predškolskom odgoju i obrazovanju čl. 15 st. 3) vs adopted by the Government on the Ministry's proposal within six months (čl. 91 st. 1 tač. b)

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26, the original text, not
amended; published 10. 3. 2026, in force on the eighth day, čl. 98). Formalized in MH-156.

The provisions.
* Čl. 15 st. 3: 'Kriterije za finansiranje predškolskih ustanova na području Unsko-sanskog kantona donosi ministar u
  skladu sa Pedagoškim standardima i normativima.'
* Čl. 91 st. 1 (transitional and final provisions): 'Vlada će u roku od šest mjeseci od dana stupanja na snagu ovog
  Zakona, a na prijedlog Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona donijeti: … b)
  Kriterije za finansiranje predškolskih ustanova na području Unsko-sanskog kantona kojima se utvrđuju uvjeti i način
  finansiranja obaveznog predškolskog odgoja i obrazovanja (član 15. Zakona).'
* The act matters: an institution is fined if 'pri sticanju i korištenju prihoda ne postupa u skladu sa Kriterijima iz
  člana 15. ovog Zakona' (čl. 87 st. 1 tač. ee), and the inspection checks 'primjenu Kriterija za finansiranje
  predškolskih ustanova' (čl. 39 st. 2 tač. e).

One act, not two. Čl. 91 st. 1 tač. b names the act with the whole title čl. 15 st. 3 gives it ('Kriterije za
finansiranje predškolskih ustanova na području Unsko-sanskog kantona') and cites čl. 15 as its basis; the law
mentions no other criteria for financing (the 'kriterijima' of čl. 13 and čl. 14 st. 10 are other matters). The
relative clause 'kojima se utvrđuju uvjeti i način finansiranja obaveznog predškolskog odgoja i obrazovanja'
describes what the criteria set; it is read as describing that act, not a second act limited to compulsory preschool
education beside the minister's. That is a reading; the explanation of the finding names it as a doubt.

Is čl. 91 st. 1 tač. b *lex specialis* for the first criteria? Not taken. Čl. 91 orders the adoption of čl. 15's act
within a time limit and cites '(član 15. Zakona)' for it, as tač. a cites čl. 15 for the standards that čl. 15 st. 4
gives to the Government; it states who adopts the act čl. 15 governs, it does not carve a special case out of čl. 15.
And čl. 91 st. 2 lists the acts the minister adopts in the same six months; the criteria are not among them. The
situation is therefore restricted, for both provisions alike, to the criteria the law calls for after its entry into
force (method: a restriction of the model goes into the situation type, not into one norm); later amendments are not
modelled.

Modelling choices.
* Both provisions are read as competence norms naming the body that adopts the one act (a duty on who adopts it), as
  in BIH-0459. 'u skladu sa Pedagoškim standardima i normativima' (čl. 15 st. 3) and the six-month time limit
  (čl. 91 st. 1) are conditions on the content and the date, which do not touch who adopts; they are not modelled.
* Situation: the criteria for financing preschool institutions that the law calls for are adopted. Conduct: who
  adopts them and on whose proposal.
* A minister's act is not the Government's, and a minister's final act is not a proposal: no adoption meets both.
* Priority: one act (no *posterior*); no clause says which provision prevails; the same act in both (the same
  scope), so *lex specialis* does not decide: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0267

/-- The adoption of the financing criteria the law calls for. -/
structure Adoption where
  /-- The 'Kriteriji za finansiranje predškolskih ustanova na području Unsko-sanskog kantona' (čl. 15 st. 3, čl. 91
  st. 1 tač. b) are adopted. -/
  criteriaAdopted : Bool
  deriving Repr

/-- The bodies that could adopt or propose the act. -/
inductive Body where
  | minister
  | ministry
  | government
  | none
  deriving DecidableEq, Repr

/-- The act adopting the criteria: who adopts it and on whose proposal. -/
structure Act where
  adoptedBy : Body
  proposedBy : Body
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

/-- Čl. 15 st. 3: "Kriterije za finansiranje predškolskih ustanova na području Unsko-sanskog kantona donosi ministar
u skladu sa Pedagoškim standardima i normativima."

Conditions encoded: the criteria are adopted. Compliant: the minister adopts them. -/
def byMinister : Norm Adoption Act :=
  { source := src "čl. 15 st. 3"
    scope := fun s => s.criteriaAdopted = true
    deontic := .duty fun _ a => a.adoptedBy = .minister }

/-- Čl. 91 st. 1 tač. b: "Vlada će u roku od šest mjeseci od dana stupanja na snagu ovog Zakona, a na prijedlog
Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona donijeti: … b) Kriterije za finansiranje
predškolskih ustanova na području Unsko-sanskog kantona kojima se utvrđuju uvjeti i način finansiranja obaveznog
predškolskog odgoja i obrazovanja (član 15. Zakona)."

Conditions encoded: the criteria are adopted. Compliant: the Government adopts them on the Ministry's proposal. -/
def byGovernment : Norm Adoption Act :=
  { source := src "čl. 91 st. 1 tač. b"
    scope := fun s => s.criteriaAdopted = true
    deontic := .duty fun _ a => a.adoptedBy = .government ∧ a.proposedBy = .ministry }

/-- Witness: the financing criteria the law calls for are adopted. -/
def witness : Adoption := { criteriaAdopted := true }

theorem collide : Collide byMinister byGovernment witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2, _⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: after the law entered into force (18 March 2026) the criteria for financing preschool
institutions in the canton, which the institutions must follow in acquiring and using their income (čl. 87 st. 1
tač. ee), are to be adopted. Čl. 15 st. 3 says the minister adopts them; čl. 91 st. 1 tač. b that the Government
adopts them, within six months, on the Ministry's proposal. One act cannot be adopted both by the minister and by the
Government. One law, the same act in both provisions, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict byMinister byGovernment :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where no criteria are adopted, neither provision governs and nothing collides. -/
theorem no_collision_without_adoption (s : Adoption) (h : s.criteriaAdopted = false) :
    ¬ Collide byMinister byGovernment s := by
  intro ⟨⟨hs, _⟩, _⟩
  have hs' : s.criteriaAdopted = true := hs
  rw [h] at hs'
  exact Bool.noConfusion hs'

end BihLaw.Findings.Bih0267
