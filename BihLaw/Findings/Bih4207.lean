import BihLaw.Findings.Bih4204

/-!
# BIH-4207: the visit of a friend to a juvenile in the correctional home: only with the head's approval (RS house rules 31/12 čl. 51 st. 2) vs a right twice a month unless the head forbids it by a reasoned ruling (RS juvenile law čl. 151 st. 1 tač. l)

Formalized in MH-3677.

* **The house rules** čl. 51 st. 2: 'Руководилац Одјељења, на основу приједлога и процјене службе третмана, може одобрити посјете малољетницима и од стране других лица'.
* **The law** čl. 151 st. 1: 'Малољетник према коме се извршава заводска мјера има права на: … л) посјете два пута мјесечно и других лица која не ометају извршење васпитне мјере, с тим да забрану посјете ових лица може да изрекне руководилац
  установе који ће рјешењем дати образложење за доношење такве одлуке'.

**'Која не ометају извршење васпитне мјере'** is an `OpenTerm`; the theorem's hypothesis is that the friend does not.

**Readings of the approval** (`Approval`): `.choice`, the theorem's: 'може одобрити' leaves it to the head, without a ruling or reasons. `.judgment`: the approval is only the finding that the person does not disturb the measure, and has to be given then
(`no_collision_if_judgment`). The house rules do not name that test.
-/

namespace BihLaw.Findings.Bih4207

open Bih4204 (houseRules juvenileLaw Clause5 clause5 applies_general defeated_by_clause5)

structure Visit where
  /-- the visitor is neither family nor a relative: one of the 'друга лица' of both texts -/
  otherPerson : Bool
  /-- visits of such persons already received this month -/
  visitsThisMonth : Nat
  deriving Repr

inductive Conduct where
  | receive
  /-- the visit is not approved; there is no ruling and no reasons are given -/
  | leaveUnapproved
  /-- the head forbids the visits by a ruling with reasons -/
  | banByRuling
  deriving Repr, DecidableEq

inductive Approval where
  | choice
  | judgment
  deriving Repr, DecidableEq

/-- 'која не ометају извршење васпитне мјере' (law čl. 151 st. 1 tač. l). -/
def notDisturbing : OpenTerm Visit :=
  { term := "која не ометају извршење васпитне мјере"
    source := juvenileLaw "čl. 151 st. 1 tač. l"
    decidedBy := "the head of the institution, by a ruling with reasons"
    why := "the law does not say when a visitor disturbs the execution of the measure" }

/-- What the law gives: one of the month's two visits, of a person who does not disturb the measure. -/
def lawGives (s : Visit) : Prop := s.otherPerson = true ∧ s.visitsThisMonth < 2 ∧ notDisturbing.Holds s

/-- What the head may do on each reading. -/
def Approval.allows : Approval → Visit → Conduct → Prop
  | .choice, _, c => c = .receive ∨ c = .leaveUnapproved
  | .judgment, s, c => c = .receive ∨ (c = .leaveUnapproved ∧ ¬ notDisturbing.Holds s)

/-- House rules čl. 51 st. 2 (quoted above). Condition: another person. -/
def headMayApprove (a : Approval) (r : Clause5) : Norm Visit Conduct :=
  { source := houseRules "čl. 51 st. 2"
    scope := fun s => s.otherPerson = true
    exceptions := [clause5 r lawGives]
    deontic := .permission a.allows }

/-- Law čl. 151 st. 1 tač. l (quoted above). Complying: the visitor is admitted, or the head forbids the visits by a ruling with reasons. -/
def twiceAMonth : Norm Visit Conduct :=
  { source := juvenileLaw "čl. 151 st. 1 tač. l"
    scope := lawGives
    deontic := .duty fun _ c => c = .receive ∨ c = .banByRuling }

/-- A friend; the first visit of the month. -/
def friend : Visit := { otherPerson := true, visitsThisMonth := 0 }

/-- A friend who does not disturb the measure comes for the month's first visit; the treatment service has proposed nothing and the head leaves the visit unapproved. The house rules allow that; under the law the visit takes place unless the head forbids it by a
ruling with reasons. The hypothesis is that the friend does not disturb the measure. The ranks differ, so no reconciling rule decides. -/
theorem conflict (h : notDisturbing.Holds friend) : GenuineConflict (headMayApprove .choice .general) twiceAMonth :=
  ⟨friend, ⟨applies_general rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, h⟩, .leaveUnapproved, .inr rfl,
    fun hc => hc.elim (fun h => Conduct.noConfusion h) (fun h => Conduct.noConfusion h)⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior twiceAMonth (headMayApprove .choice .general) := ⟨.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls -/

/-- If the approval is only the finding that the person does not disturb the measure, nothing collides. -/
theorem no_collision_if_judgment (r : Clause5) (s : Visit) : ¬ Collide (headMayApprove .judgment r) twiceAMonth s := by
  rintro ⟨_, hl, c, hc, hn⟩
  rcases hc with hc | ⟨_, hd⟩
  · exact hn (.inl hc)
  · exact hd hl.1.2.2

/-- If čl. 5 binds the head to approve what the law gives, nothing collides. -/
theorem no_collision_if_clause5_limits (a : Approval) (s : Visit) : ¬ Collide (headMayApprove a .limitsEachRule) twiceAMonth s :=
  fun hc => not_collide_of_defeated_left (defeated_by_clause5 rfl hc.2.1.1) hc

end BihLaw.Findings.Bih4207
