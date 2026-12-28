import BihLaw.Defeasible

/-!
# BIH-3013: who sets the procedure of an investigation of the police ordered in the Assembly of Kanton Sarajevo: the Assembly's working body for security (Zakon o unutrašnjim poslovima čl. 63, 61 st. 1) vs the Assembly itself (Ustav Kantona Sarajevo čl. 22 st. 2)

Proved here (MH-2092), kind `duty_conflict`.

**Could the Assembly delegate the procedure by its own law?** Read as no. Čl. 22 st. 1 gives the investigation to 'Skupština ili njeni odbori'; st. 2
gives the regulation of its procedure to 'Skupština' alone, 'posebnim propisom'. The two paragraphs stand side by side, so the committees left out of
st. 2 are left out on purpose. A law of the Assembly could itself be that special regulation, but čl. 61 and 62 say only who orders, who sits in the
ad hoc body and who gets the report. How witnesses are called and heard and evidence is taken is left to čl. 63, which hands over 'sadržaj i način'
whole. The Constitution has no clause that lets the Assembly pass the task on. This is an inference: if it could, nothing collides
(`no_collision_if_delegable`).

**Is the investigation of čl. 61 the one of čl. 22?** Read as yes. The working body decides that it takes place (čl. 61 st. 1), sets how the experts are
chosen (st. 3), and delivers the report 'o izvršenom nadzoru ili istrazi' to the Assembly (čl. 62 st. 1); the ad hoc body carries it out for the
working body and has no standing of its own. Both texts have the hearing of witnesses and other evidence. If only an investigation a committee
carries out in person were meant, nothing collides (`no_collision_if_in_person`).
-/

namespace BihLaw.Findings.Bih3013

open BihLaw

/-- Who took part in the questions investigated (Ustav čl. 22 st. 1). -/
inductive Participant where
  | deputy
  | memberOfGovernment
  /-- 'organa ili službi kantonalne Vlade': the Ministry of the interior and its Police Administration (law čl. 5 st. 1) are such bodies. -/
  | bodyOfGovernment
  | other
  deriving Repr, DecidableEq

/-- Who carries the investigation out. -/
inductive Investigator where
  | assembly
  | committee
  /-- The ad hoc body of experts formed for the case (law čl. 61 st. 2, 3). -/
  | adHocBody
  deriving Repr, DecidableEq

/-- An investigation in the canton. -/
structure Investigation where
  /-- It concerns questions that arose in relations within the canton (Ustav čl. 22 st. 1). -/
  withinCanton : Bool
  participant : Participant
  /-- It is part of the supervision of the legality of the work of the Ministry and the Police Administration (law čl. 60 st. 1). -/
  supervisionOfPolice : Bool
  /-- The Assembly's working body for security decided that it be carried out (law čl. 61 st. 1). -/
  orderedByWorkingBody : Bool
  investigator : Investigator
  deriving Repr, DecidableEq

/-- Who lays down the rules on calling and hearing witnesses and taking evidence. -/
inductive Author where
  | assembly
  | workingBody
  deriving Repr, DecidableEq

/-- The rules of procedure of the investigation. -/
structure Rules where
  author : Author
  /-- The Assembly's Zakonodavno-pravna komisija consented (law čl. 63). -/
  consent : Bool
  deriving Repr, DecidableEq

/-- Law čl. 63 with čl. 60 st. 1 and 61 st. 1: "Radno tijelo iz člana 60. stav (1) ovog zakona, uz saglasnost Zakonodavno-pravne komisije Skupštine
Kantona, propisat će sadržaj i način vršenja nadzora iz čl. 60. i 61. ovog Zakona."

Conditions encoded: supervision of the Ministry and the Police Administration, an investigation the working body ordered, carried out by the ad hoc
body (čl. 61 st. 2). `enacted` is not given; between two ranks nothing depends on it. -/
def workingBodyPrescribes : Norm Investigation Rules :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o unutrašnjim poslovima Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26", article := "čl. 63, 61 st. 1" }
    scope := fun i => i.supervisionOfPolice = true ∧ i.orderedByWorkingBody = true ∧ i.investigator = .adHocBody
    deontic := .duty fun _ r => r.author = .workingBody ∧ r.consent = true }

/-- The investigation is one of the Assembly or its committees: carried out by them, or by an ad hoc body for the working body that ordered it. -/
def ofAssembly (i : Investigation) : Prop :=
  i.investigator = .assembly ∨ i.investigator = .committee ∨ (i.investigator = .adHocBody ∧ i.orderedByWorkingBody = true)

/-- The narrower reading, not taken: only what the Assembly or a committee carries out in person. -/
def inPerson (i : Investigation) : Prop :=
  i.investigator = .assembly ∨ i.investigator = .committee

/-- Ustav čl. 22 st. 2 with st. 1: "Postupak provođenja istrage u smislu prethodnog stava uređuje Skupština posebnim propisom." St. 1: "Skupština ili
njeni odbori mogu provoditi istrage radi raspravljanja određenih pitanja koja su se pojavila u odnosima unutar Kantona, a u kojima je učestvovao bilo
koji od poslanika, članova Vlade odnosn organa ili službi kantonalne Vlade, te u tom cilju pozivati svjedoke ili prikupljati druge dokaze."

`own` says which investigations are those of the Assembly or its committees, `regulates` which rules count as laid down by the Assembly. -/
def constitution (own : Investigation → Prop) (regulates : Rules → Prop) : Norm Investigation Rules :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
                article := "čl. 22 st. 2" }
    scope := fun i => i.withinCanton = true ∧ i.participant ≠ .other ∧ own i
    deontic := .duty fun _ r => regulates r }

/-- The reading taken: the Assembly lays the rules down itself. -/
def byAssembly (r : Rules) : Prop := r.author = .assembly

/-- The other reading: the Assembly may also have its working body lay them down, by a law. -/
def byAssemblyOrDelegate (r : Rules) : Prop := r.author = .assembly ∨ r.author = .workingBody

/-- The working body for security has a question about the work of the Police Administration investigated by an ad hoc body. -/
def witness : Investigation := ⟨true, .bodyOfGovernment, true, true, .adHocBody⟩

/-- Witness: the working body decides that a question about the work of the Police Administration is to be investigated and witnesses heard. It falls
under čl. 61 st. 1 and 63 of the law, and under čl. 22 of the Constitution, because the Police Administration is a body of the cantonal Government and
the investigation is the working body's. The rules on the hearing have one author: the working body under the law, the Assembly under the
Constitution. The law is below the Constitution and no clause gives way, so no reconciling rule decides. -/
theorem conflict : GenuineConflict workingBodyPrescribes (constitution ofAssembly byAssembly) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, Or.inr (Or.inr ⟨rfl, rfl⟩)⟩,
      fun _ h => Author.noConfusion (h.1.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution names the norm to apply. That does not settle the pair: the law is unlawful to that extent. -/
theorem constitution_prevails : Prevails (constitution ofAssembly byAssembly) workingBodyPrescribes witness :=
  (superior_beats_posterior (a := constitution ofAssembly byAssembly) (b := workingBodyPrescribes) rfl (by decide)
    (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, Or.inr (Or.inr ⟨rfl, rfl⟩)⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩)).2

/-- Control: if the Assembly could pass the regulation on to its working body by a law, nothing would collide. -/
theorem no_collision_if_delegable (own : Investigation → Prop) (i : Investigation) :
    ¬ Collide workingBodyPrescribes (constitution own byAssemblyOrDelegate) i :=
  fun h => h.2.2 ⟨.workingBody, true⟩ ⟨⟨rfl, rfl⟩, Or.inr rfl⟩

/-- Control: if čl. 22 reached only what the Assembly or a committee carries out in person, the ad hoc body's investigation would not fall under it. -/
theorem no_collision_if_in_person (regulates : Rules → Prop) (i : Investigation) :
    ¬ Collide workingBodyPrescribes (constitution inPerson regulates) i := by
  intro ⟨ha, hb, _⟩
  have h := ha.1.2.2
  rcases hb.1.2.2 with h' | h' <;> exact Investigator.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3013
