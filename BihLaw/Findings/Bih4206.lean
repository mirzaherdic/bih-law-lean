import BihLaw.Findings.Bih4204

/-!
# BIH-4206: the weekly visit of an aunt or a cousin to a juvenile in the correctional home: only if the head approves (RS house rules 31/12 čl. 51 st. 1, 2) vs a right once a week to the fourth degree (RS juvenile law čl. 151 st. 1 tač. j)

Formalized in MH-3677.

* **The house rules** čl. 51: st. 1 'Малољетници имају право да једном седмично примају посјете чланова уже породице.' St. 2 'Руководилац Одјељења, на основу приједлога и процјене службе третмана, може одобрити посјете малољетницима и од стране
  других лица, а из оправданих разлога може одобрити и ванредне посјете чланова уже породице.'
* **The law** čl. 151 st. 1: 'Малољетник према коме се извршава заводска мјера има права на: … ј) посјете једном недјељно родитеља, усвојилаца, старалаца, брачног друга, лица са којим је засновао ванбрачну заједницу, усвојеника, дјеце и осталих
  сродника у правој линији, а у побочној линији до четвртог степена сродства'.

**'Ужа породица'** is an `OpenTerm`: the house rules do not define it, and RS laws define it for their own purposes only. The theorem's hypothesis is that an aunt is outside it. The RS law on health care (čl. 16) puts blood relatives in the collateral line
to the fourth degree in the 'šira porodica', and the juvenile law itself writes 'уже породице' (čl. 151 st. 1 tač. s) where it does not mean the circle of tač. j. If the term took in the whole circle, nothing would collide
(`no_collision_if_close_family_is_law_circle`).
-/

namespace BihLaw.Findings.Bih4206

open Bih4204 (houseRules juvenileLaw Clause5 clause5 applies_general defeated_by_clause5)

/-- The visitor's relation to the juvenile. -/
inductive Relation where
  /-- parent, adopter, guardian, spouse, common-law partner, adoptee, child or another relative in the direct line -/
  | direct
  /-- blood relative in the collateral line, with the degree (aunt or uncle 3, first cousin 4) -/
  | collateral (degree : Nat)
  /-- anyone else -/
  | other
  deriving Repr, DecidableEq

structure Visit where
  relation : Relation
  /-- visits of such relatives already received this week -/
  visitsThisWeek : Nat
  deriving Repr

inductive Conduct where
  | receive
  | turnAway
  deriving Repr, DecidableEq

/-- The persons of čl. 151 st. 1 tač. j. -/
def inCircle : Relation → Prop
  | .direct => True
  | .collateral d => d ≤ 4
  | .other => False

/-- What the law gives: the week's visit of a person in the circle. -/
def lawGives (s : Visit) : Prop := inCircle s.relation ∧ s.visitsThisWeek = 0

/-- 'чланова уже породице' (house rules čl. 51 st. 1). -/
def closeFamily : OpenTerm Visit :=
  { term := "чланова уже породице"
    source := houseRules "čl. 51 st. 1"
    decidedBy := "the head of the unit, under the supervision of the Ministry and the court"
    why := "the house rules do not define the close family" }

/-- House rules čl. 51 st. 2 (quoted above). Condition: 'друга лица', so nobody of the close family. Allowed: to receive the visitor, or to leave the visit unapproved and turn the visitor away ('може одобрити'). -/
def headMayApprove (r : Clause5) : Norm Visit Conduct :=
  { source := houseRules "čl. 51 st. 2"
    scope := fun s => ¬ closeFamily.Holds s
    exceptions := [clause5 r lawGives]
    deontic := .permission fun _ _ => True }

/-- Law čl. 151 st. 1 tač. j (quoted above). Complying: the visitor is admitted. -/
def weeklyVisit : Norm Visit Conduct :=
  { source := juvenileLaw "čl. 151 st. 1 tač. j"
    scope := lawGives
    deontic := .duty fun _ c => c = .receive }

/-- An aunt, third degree in the collateral line; the first visit of the week. -/
def aunt : Visit := { relation := .collateral 3, visitsThisWeek := 0 }

/-- Every relative of the law's circle who is outside the close family meets both norms. -/
theorem collides (s : Visit) (hl : lawGives s) (hc : ¬ closeFamily.Holds s) : Collide (headMayApprove .general) weeklyVisit s :=
  ⟨applies_general rfl hc, Norm.applies_of_no_exceptions rfl hl, .turnAway, trivial, fun h => Conduct.noConfusion h⟩

/-- An aunt comes for the week's first visit; the head has not approved it. Under the house rules the head need not approve visits of persons outside the close family; the law gives the juvenile the weekly visit of collateral relatives to the fourth degree.
The hypothesis is that an aunt is not 'ужа породица'. The ranks differ, so no reconciling rule decides. -/
theorem conflict (h : ¬ closeFamily.Holds aunt) : GenuineConflict (headMayApprove .general) weeklyVisit :=
  ⟨aunt, collides aunt ⟨(by decide : 3 ≤ 4), rfl⟩ h, unsettled_of_rank_ne (by decide) id id⟩

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior weeklyVisit (headMayApprove .general) := ⟨.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls -/

/-- If the close family is the law's whole circle, nothing collides. -/
theorem no_collision_if_close_family_is_law_circle (r : Clause5) (s : Visit) (h : inCircle s.relation → closeFamily.Holds s) :
    ¬ Collide (headMayApprove r) weeklyVisit s :=
  fun hc => hc.1.1 (h hc.2.1.1.1)

/-- If čl. 5 binds the head to approve what the law gives, nothing collides. -/
theorem no_collision_if_clause5_limits (s : Visit) : ¬ Collide (headMayApprove .limitsEachRule) weeklyVisit s :=
  fun hc => not_collide_of_defeated_left (defeated_by_clause5 rfl hc.2.1.1) hc

end BihLaw.Findings.Bih4206
