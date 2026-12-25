import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1659, cross-check (MH-1499)

Second formalization, written without reading `BihLaw.Findings.Bih1659` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1499 and the articles in `corpus/`.

**One objection, one deciding body.** The law gives the decision on the objection to the school's governing board. The
rulebook sends the same objection to the assessment commission, which must answer it, and then to the Ministry, where the
minister "donosi konačnu odluku". The board has no place in that procedure. The law says nothing of a further objection to
the Ministry and leaves only 'bliži propis' on assessment to it (čl. 90 st. 3), not the choice of who decides.

**Nothing in the law gives way.** Neither article has a clause on the other act's priority, and the ranks differ.
`no_collision_if_only_an_opinion` shows what would remove the conflict: a minister's act that did not decide.
-/

namespace BihLaw.Findings.Bih1659CrossCheck

open BihLaw

inductive School where
  | primary
  | secondary
  deriving DecidableEq, Repr

/-- Whose grade is objected to. -/
inductive Role where
  /-- nastavnik (in the rulebook also učitelj, profesor: čl. 1) -/
  | teacher
  /-- stručni saradnik -/
  | professionalAssociate
  /-- saradnik: named in čl. 100 of the law, not in the rulebook -/
  | associate
  deriving DecidableEq, Repr

/-- How far the dispute on the grade has come. -/
inductive Stage where
  /-- no objection was made -/
  | none
  /-- an objection was made within three days of learning the grade (rulebook čl. 23 st. 1) -/
  | objected
  /-- the commission has answered, the person is not satisfied and has turned to the Ministry (čl. 23 st. 3) -/
  | toMinistry
  deriving DecidableEq, Repr

/-- An objection to the grade given for a person's work. -/
structure Objection where
  school : School
  role : Role
  stage : Stage
  deriving DecidableEq, Repr

inductive Body where
  | governingBoard
  | commission
  | minister
  deriving DecidableEq, Repr

/-- How the objection is dealt with. -/
structure Handling where
  /-- the body whose decision disposes of the objection -/
  decidedBy : Body
  /-- the teachers' council or the director made a proposal for the decision -/
  schoolProposal : Bool
  /-- the decision rests on the record and opinion of the inspection -/
  inspectionOpinion : Bool
  /-- the commission has answered the objection -/
  commissionAnswered : Bool
  deriving DecidableEq, Repr

def schoolLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o srednjoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- The rulebook of the Ministry of education, adopted under čl. 64 of the primary-school law and čl. 90 of the
secondary-school law. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw
    act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu"
    gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article }

/-- Zakon o srednjoj školi čl. 100: "Upravni odbor …, osim poslova utvrđenih …, obavlja i slijedeće poslove: … - odlučuje, na prijedlog nastavničkog vijeća ili direktora, o prigovoru nastavnika, stručnog saradnika i saradnika, izjavljenom na ocjenu o radu".
The proposal is part of how the board decides; it may come from either of the two. -/
def boardDecides : Norm Objection Handling :=
  { source := schoolLaw "čl. 100"
    scope := fun o => o.school = .secondary ∧ o.stage ≠ .none
    deontic := .duty fun _ h => h.decidedBy = .governingBoard ∧ h.schoolProposal = true }

/-- Rulebook čl. 23 st. 3: "Ako nastavnik i stručni saradnik nije zadovoljan odgovorom na prigovor iz stava (2) ovoga člana,
može podnijeti prigovor Ministarstvu." St. 4: "Ministar …, na osnovu zapisnika i mišljenja inspekcije, donosi konačnu
odluku." The rulebook covers teachers and professional associates of primary and secondary schools (čl. 1). -/
def ministerDecides : Norm Objection Handling :=
  { source := rulebook "čl. 23 st. 4"
    scope := fun o => (o.role = .teacher ∨ o.role = .professionalAssociate) ∧ o.stage = .toMinistry
    deontic := .duty fun _ h => h.decidedBy = .minister ∧ h.inspectionOpinion = true }

/-- Rulebook čl. 23 st. 2: "Komisija iz člana 15. ovoga pravilnika obavezna je odgovoriti na podneseni prigovor iz stava (1)
ovoga člana u roku od 15 dana". Whether the answer is a decision the text does not say; here it is only an answer. -/
def commissionAnswers : Norm Objection Handling :=
  { source := rulebook "čl. 23 st. 2"
    scope := fun o => (o.role = .teacher ∨ o.role = .professionalAssociate) ∧ o.stage ≠ .none
    deontic := .duty fun _ h => h.commissionAnswered = true }

theorem unsettled : ¬ Settled boardDecides ministerDecides ∧ ¬ Settled ministerDecides boardDecides :=
  unsettled_of_rank_ne (by simp [boardDecides, ministerDecides, schoolLaw, rulebook]) id id

/-- A teacher of a secondary school objected to the grade, was not satisfied with the commission's answer and turned to the
Ministry. -/
def witness : Objection := { school := .secondary, role := .teacher, stage := .toMinistry }

/-- **The conflict.** The objection is one "izjavljen na ocjenu o radu", which the governing board decides (čl. 100); the same
objection the minister decides, finally (čl. 23 st. 4). One body's decision disposes of it, so not both are honoured. -/
theorem conflict : GenuineConflict boardDecides ministerDecides :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      fun _ ⟨h, h'⟩ => Body.noConfusion (h.1.symm.trans h'.1)⟩,
    unsettled⟩

/-- The law, of higher rank, is the norm to apply; the rulebook is unlawful where it collides. -/
theorem law_prevails : Prevails boardDecides ministerDecides witness :=
  (superior_beats_posterior (s := witness) (a := boardDecides) (b := ministerDecides) rfl (by decide) id id
    (Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩) (Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩)).2

/-- Control: while the commission only answers, its duty alone does not collide with the board's decision; the conflict
lies in who decides. If the answer is itself the decision, the commission takes the board's place too. -/
theorem no_collision_with_an_answer (o : Objection) : ¬ Collide boardDecides commissionAnswers o :=
  fun hc => hc.2.2 ⟨.governingBoard, true, false, true⟩ ⟨⟨rfl, rfl⟩, rfl⟩

/-- Čl. 23 st. 4 if the minister gave only an opinion on the inspection's record. The text says "donosi konačnu odluku". -/
def ministerOpines : Norm Objection Handling :=
  { ministerDecides with deontic := .duty fun _ h => h.inspectionOpinion = true }

/-- Control: then nothing would collide. -/
theorem no_collision_if_only_an_opinion (o : Objection) : ¬ Collide boardDecides ministerOpines o :=
  fun hc => hc.2.2 ⟨.governingBoard, true, true, true⟩ ⟨⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih1659CrossCheck
