import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0043: an unpaid coercive fine goes to the Tax Administration (čl. 269 st. 5) vs judicial enforcement of monetary obligations (čl. 260 st. 2) and fines enforced by the bodies competent for fines (čl. 266 st. 1)

Zakon o opštem upravnom postupku of Republika Srpska (Službeni glasnik Republike Srpske 13/02,
87/07 ispravka, 50/10, 66/18; čl. 269 st. 5 added by 50/10 čl. 30; the amendments applied by hand in
`corpus/`, as its `meta.json` says; RS numbers no paragraphs, so 'st. N' is the N-th paragraph).
Rejected candidate, proved here (MH-272).

A coercive fine under čl. 269 (imposed to force a non-monetary obligation) is left unpaid. It is a
monetary obligation of the obligor, and the rules on enforcing decisions apply to conclusions (čl.
256 st. 5): čl. 260 st. 2 sends monetary obligations to the courts, čl. 266 st. 1 sends fines imposed
under the act to 'organi nadležni za izvršavanje novčanih kazni', and čl. 269 st. 5 has the
enforcing body propose compulsory collection to the Tax Administration. Against čl. 260 st. 2 they
collide (`collide_260`); against čl. 266 st. 1 only if the bodies competent for fines are not the
Tax Administration (`collide_266`), which the RS law on enforcing fines would say and the corpus
does not hold.

The cases are nested: a coercive fine of čl. 269 is a fine imposed under this act (čl. 266 st. 1),
and every such fine is a monetary obligation (čl. 260 st. 2). čl. 269 st. 5 is strictly narrower
than both, in the same act, so *lex specialis* settles both collisions for it (`settled_260`, the
theorem the finding names, and `settled_266`). That st. 5 came with 50/10 counts for nothing in Lean:
provisions of one consolidated act are never ordered by *lex posterior*.

Modelling choices. The situation type is a monetary obligation of the obligor arising in the
administrative procedure that is to be enforced (it was not paid); what it is (`kind`) is the only
thing the three provisions distinguish. The exception of čl. 260 st. 2 sentence 2 (income from
employment, with the obligor's consent) is an `Exception`; it narrows čl. 260 st. 2 and plays no
part in the comparison of scopes.
-/

namespace BihLaw.Findings.Bih0043

/-- What the unpaid monetary obligation is. -/
inductive Kind where
  /-- A monetary obligation imposed by a decision in the matter itself. -/
  | decisionObligation
  /-- A fine imposed under this act other than a coercive fine of čl. 269 (e.g. for disturbing
  order). -/
  | otherFine
  /-- 'novčana kazna iz stava 3' of čl. 269: a coercive fine. -/
  | coerciveFine
  deriving Repr, DecidableEq

/-- Who collects it. -/
inductive Enforcer where
  /-- 'sudskim putem' -/
  | court
  /-- 'administrativnim putem' -/
  | administrative
  /-- 'Poreska uprava', on the enforcing body's proposal. -/
  | taxAdministration
  /-- Another body. -/
  | otherBody
  deriving Repr, DecidableEq

/-- An unpaid monetary obligation of the obligor arising in an administrative procedure, to be
enforced. -/
structure Debt where
  kind : Kind
  /-- 'iz primanja na osnovu radnog odnosa' (čl. 260 st. 2 sentence 2). -/
  fromEmploymentIncome : Bool
  /-- 'po pristanku izvršenika' (čl. 260 st. 2 sentence 2). -/
  consent : Bool
  /-- The bodies competent for enforcing fines ('organi nadležni za izvršavanje novčanih kazni',
  čl. 266 st. 1), named by another law. -/
  finesBody : Enforcer
  deriving Repr

/-- 'Novčane kazne izrečene po ovom zakonu' (čl. 266 st. 1). -/
def fineUnderAct : Kind → Bool
  | .decisionObligation => false
  | .otherFine => true
  | .coerciveFine => true

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- čl. 260 st. 2 sentence 2: "Izuzetno, izvršenje radi ispunjenja novčanih obaveza iz primanja na
osnovu radnog odnosa može se sprovesti administrativnim putem po pristanku izvršenika." -/
def employmentException : Exception Debt :=
  { source := source "čl. 260 st. 2", holds := fun s => s.fromEmploymentIncome = true ∧ s.consent = true }

/-- čl. 260 st. 2 sentence 1: "Izvršenje radi ispunjenja novčanih obaveza sprovodi se sudskim
putem."

Conditions encoded: enforcement of a monetary obligation of the obligor (every `Debt`); exception:
sentence 2. Compliant: the court enforces. -/
def judicialRoute : Norm Debt Enforcer :=
  { source := source "čl. 260 st. 2"
    scope := fun _ => True
    exceptions := [employmentException]
    deontic := .duty fun _ e => e = .court }

/-- čl. 266 st. 1: "Novčane kazne izrečene po ovom zakonu izvršavaju organi nadležni za izvršavanje
novčanih kazni."

Conditions encoded: a fine imposed under this act. Compliant: the bodies competent for enforcing
fines enforce it. -/
def finesBodies : Norm Debt Enforcer :=
  { source := source "čl. 266 st. 1"
    scope := fun s => fineUnderAct s.kind = true
    deontic := .duty fun s e => e = s.finesBody }

/-- čl. 269 st. 5 (added by 50/10): "Ukoliko izvršenik ne plati novčanu kaznu iz stava 3. ovog
člana, ovlašćeni organ podnosi prijedlog Poreskoj upravi radi prinudne naplate."

Conditions encoded: an unpaid coercive fine of čl. 269 (unpaid: every `Debt`). Compliant: the Tax
Administration collects it, on the enforcing body's proposal. -/
def taxCollection : Norm Debt Enforcer :=
  { source := source "čl. 269 st. 5"
    scope := fun s => s.kind = .coerciveFine
    deontic := .duty fun _ e => e = .taxAdministration }

/-- Witness: an unpaid coercive fine, not from employment income. čl. 269 st. 5 sends it to the
Tax Administration, čl. 260 st. 2 to the court. -/
theorem collide_260 : Collide taxCollection judicialRoute ⟨.coerciveFine, false, false, .otherBody⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    ⟨trivial, fun e he hs => by
      have he' : e = employmentException := List.mem_singleton.mp he
      subst he'
      exact Bool.false_ne_true hs.1⟩,
    fun e h => by
      have h₁ : e = .taxAdministration := h.1
      have h₂ : e = .court := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- Witness, on the assumption that the bodies competent for fines are not the Tax
Administration. -/
theorem collide_266 : Collide taxCollection finesBodies ⟨.coerciveFine, false, false, .otherBody⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun e h => by
      have h₁ : e = .taxAdministration := h.1
      have h₂ : e = .otherBody := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- čl. 269 st. 5 is strictly narrower than čl. 260 st. 2: a monetary obligation imposed by the
decision falls under čl. 260 only. -/
theorem more_specific_260 : MoreSpecific taxCollection judicialRoute :=
  ⟨fun _ _ => trivial, ⟨⟨.decisionObligation, false, false, .otherBody⟩, trivial, fun h => by cases h⟩⟩

/-- čl. 269 st. 5 is strictly narrower than čl. 266 st. 1: every coercive fine is a fine imposed
under this act, and a fine for disturbing order falls under čl. 266 only. -/
theorem more_specific_266 : MoreSpecific taxCollection finesBodies :=
  ⟨fun t h => by
      show fineUnderAct t.kind = true
      rw [show t.kind = .coerciveFine from h]
      rfl,
    ⟨⟨.otherFine, false, false, .otherBody⟩, rfl, fun h => by cases h⟩⟩

/-- Same act, rank and legal order, čl. 269 st. 5 strictly narrower, no clause on priority:
*lex specialis* settles the collision with čl. 260 st. 2 for čl. 269 st. 5. The rejection of
BIH-0043, proved. -/
theorem settled_260 : Settled taxCollection judicialRoute :=
  settled_specialis_within_act rfl rfl rfl more_specific_260 (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Likewise against čl. 266 st. 1. -/
theorem settled_266 : Settled taxCollection finesBodies :=
  settled_specialis_within_act rfl rfl rfl more_specific_266 (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_260 : ∀ s, ¬ GenuineConflictAt taxCollection judicialRoute s :=
  fun _ => not_genuine_of_settled (.inl settled_260)

theorem not_genuine_266 : ∀ s, ¬ GenuineConflictAt taxCollection finesBodies s :=
  fun _ => not_genuine_of_settled (.inl settled_266)

end BihLaw.Findings.Bih0043
