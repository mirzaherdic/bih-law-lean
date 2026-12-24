import BihLaw.Defeasible

/-!
# BIH-1084, cross-check: who sets the conditions and manner of financing compulsory preschool education (Srednjobosanski kanton)

Second formalization, written from the claim and the articles only (MH-1226).
-/

namespace BihLaw.Findings.Bih1084CrossCheck

/-- The implementing acts čl. 77 st. 1 lists one by one, tač. a) to f), and any other. -/
inductive Subject where
  | standardsAndNorms
  | financingCompulsory
  | register
  | boards
  | documentation
  | programmes
  | other
  deriving DecidableEq

/-- An occasion on which an act of the Srednjobosanski kanton under this law is to be adopted. -/
structure Occasion where
  subject : Subject
  /-- Days since the law entered into force (16. 8. 2017); čl. 77 st. 1 sets the Ministry six months. -/
  daysInForce : Nat

inductive Body where
  | government
  | ministry
  | otherBody
  deriving DecidableEq

/-- How the act is adopted: who adopts ('donosi') it, on whose proposal and with whose consent, if any. -/
structure Adoption where
  adoptedBy : Body
  proposedBy : Option Body
  consentOf : Option Body

def act : String := "Zakon o predškolskom odgoju i obrazovanju"
def gazette : String := "Službene novine Srednjobosanskog kantona 10/17, 11/21"

/-- Čl. 18 st. 3: 'Uvjeti i načini finansiranja obaveznoga predškolskoga odgoja i obrazovanja utvrđuju se kriterijima koje
donosi Vlada Kantona na prijedlog Ministarstva'. St. 1: compulsory is the year before primary school. The situation is
the adoption of the act that sets these conditions and manner. -/
def government : Norm Occasion Adoption :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := act, gazette := gazette
        article := "čl. 18 st. 3" }
    enacted := 20170816
    scope := fun s => s.subject = .financingCompulsory
    deontic := .duty fun _ c => c.adoptedBy = .government ∧ c.proposedBy = some .ministry }

/-- Čl. 77 st. 1 tač. b): 'Ministarstvo će u roku od šest mjeseci od dana stupanja na snagu ovoga zakona donijeti: … b)
pravilnik o uvjetima i načinu finansiranja obaveznog predškolskog odgoja i obrazovanja [stav (3) člana 18. ovoga
zakona]'. St. 2: 'Sve provedbene akte iz stava (1) ovoga člana donosi Ministarstvo uz saglasnost Vlade
Kantona'. The six months are the time limit of the duty, not a condition on who adopts the act: st. 2 names the adopter
without a time limit.
'Kriteriji' and 'pravilnik' are read as one act under two names: the subject is the same in the same words, and the
bracket names čl. 18 st. 3 as the clause the rulebook comes from, where the only act is the Government's. -/
def ministry : Norm Occasion Adoption :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := act, gazette := gazette
        article := "čl. 77 st. 1 tač. b, st. 2" }
    enacted := 20170816
    scope := fun s => s.subject = .financingCompulsory
    deontic := .duty fun _ c => c.adoptedBy = .ministry ∧ c.consentOf = some .government }

/-- The act on the conditions and manner of financing the compulsory year is to be adopted, 100 days after the law
entered into force. The adopter must be the Government and must be the Ministry; a proposal by one and a consent by the other
do not make them the same body. Both clauses stand in one law, cover the same act and name no priority. -/
theorem conflict : GenuineConflict government ministry := by
  refine ⟨⟨.financingCompulsory, 100⟩, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  intro c ⟨h, h'⟩
  have e := h.1.symm.trans h'.1
  cases e

/-- The collision does not depend on the six months of čl. 77 st. 1: it is there on any day. -/
theorem collide_on_any_day (d : Nat) : Collide government ministry ⟨.financingCompulsory, d⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨h, h'⟩
  have e := h.1.symm.trans h'.1
  cases e

end BihLaw.Findings.Bih1084CrossCheck
