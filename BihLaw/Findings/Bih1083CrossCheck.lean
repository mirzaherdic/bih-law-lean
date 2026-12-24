import BihLaw.Defeasible

/-!
# BIH-1083, cross-check: who adopts the standards and norms for preschool education (Srednjobosanski kanton)

Second formalization, written from the claim and the articles only (MH-1226).
-/

namespace BihLaw.Findings.Bih1083CrossCheck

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

/-- Čl. 17 st. 2: 'Standarde i normative iz stava (1) ovoga člana donosi Vlada Srednjobosanskog kantona … na prijedlog
Ministarstva obrazovanja, nauke, kulture i sporta Srednjobosanskog kantona'. St. 1: they are the 'pedagoškim standardima
i normativima za opremu, didaktička, zdravstveno-higijenska, estetska i druga sredstva'. No other condition. -/
def government : Norm Occasion Adoption :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := act, gazette := gazette
        article := "čl. 17 st. 2" }
    enacted := 20170816
    scope := fun s => s.subject = .standardsAndNorms
    deontic := .duty fun _ c => c.adoptedBy = .government ∧ c.proposedBy = some .ministry }

/-- Čl. 77 st. 1 tač. a): 'Ministarstvo će u roku od šest mjeseci od dana stupanja na snagu ovoga zakona donijeti: a)
standarde i normative [stav (2) člana 17. ovoga zakona]': the very act of čl. 17 st. 2, named by its own item, so the scope
is that act and not all six. St. 2: 'Sve provedbene akte iz stava (1) ovoga člana donosi Ministarstvo uz saglasnost Vlade
Kantona'. The six months are the time limit of the duty, not a condition on who adopts the act: st. 2 names the adopter
without a time limit. -/
def ministry : Norm Occasion Adoption :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := act, gazette := gazette
        article := "čl. 77 st. 1 tač. a, st. 2" }
    enacted := 20170816
    scope := fun s => s.subject = .standardsAndNorms
    deontic := .duty fun _ c => c.adoptedBy = .ministry ∧ c.consentOf = some .government }

/-- The standards and norms of čl. 17 are to be adopted, 100 days after the law entered into force. The adopter must be the Government and must be the Ministry; a proposal by one and a consent by the other
do not make them the same body. Both clauses stand in one law, cover the same act and name no priority. -/
theorem conflict : GenuineConflict government ministry := by
  refine ⟨⟨.standardsAndNorms, 100⟩, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  intro c ⟨h, h'⟩
  have e := h.1.symm.trans h'.1
  cases e

/-- The collision does not depend on the six months of čl. 77 st. 1: it is there on any day. -/
theorem collide_on_any_day (d : Nat) : Collide government ministry ⟨.standardsAndNorms, d⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨h, h'⟩
  have e := h.1.symm.trans h'.1
  cases e

end BihLaw.Findings.Bih1083CrossCheck
