import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2541: monthly allowance of a board member: up to two, one and a half or one average net salary (decision 19/09 čl. 4 st. 1) vs at most one pay base (pay law čl. 39 st. 4)

Formalized in MH-3884. Text of the law: the Parliamentary Assembly's unofficial consolidation to 30/25 with 41/26 applied in `corpus/`.

Decision of the Council of Ministers on allowances for boards (19/09, 10/12):
* čl. 4 st. 1: 'Visina novčane naknade … određuje se na sljedeći način': for the bodies of čl. 1 item a) 'u mjesečnom iznosu koji ne može biti veći
  od dvije prosječne neto plaće isplaćene u BiH u prethodnoj godini', item b) 'jedne i po', items c) and e) 'jedne'; item d) by the number of candidates.
* čl. 6: the Council of Ministers sets the amount 'posebnim aktom'; čl. 7 takes three bodies out.

Pay law čl. 39:
* st. 1: the allowance is set by a bylaw of the Council of Ministers; st. 2: for the working bodies of the Parliamentary Assembly, by its commission.
* st. 4 (88/15): 'Mjesečna naknada za rad u upravnim odborima, nadzornim i drugim radnim tijelima može iznositi maksimalno do visine osnovice za obračun
  plaće zaposlenim u institucijama Bosne i Hercegovine.'

**The decision's rule is a permission.** Čl. 6 gives the power to set the amount and čl. 4 says how far it goes; within that limit the decision lets the
Council of Ministers set any amount. An inference: read as a bare upper limit, both limits are kept by staying under the lower one
(`no_collision_if_bare_limit`).

**The decision is in force.** Čl. 57a of the law orders the institutions to bring their bylaws into line with čl. 39 within 90 days; it ends none. Read as
ended by 88/15, the decision's limits no longer govern and nothing collides (`no_collision_if_lapsed`).
-/

namespace BihLaw.Findings.Bih2541

open BihLaw

/-- The kinds of bodies of čl. 1 of the decision, by its items. -/
inductive Body where
  /-- a) formed and appointed under a law -/
  | byLaw
  /-- b) formed and appointed under a decision of the Council of Ministers -/
  | byCouncil
  /-- c) formed for projects of common interest, members not employed in the institutions -/
  | project
  /-- d) selection commissions for employment -/
  | selection
  /-- e) appointed by the head of an institution under special laws, for continuous tasks -/
  | continuous
  deriving Repr, DecidableEq

/-- The setting of the monthly allowance of a member of a body financed from the budget of the institutions of BiH (law čl. 1, 2 a). The member is not one
whom čl. 39 st. 3 of the law denies any allowance (employed in a public institution and working in the body in working hours). Amounts in fening. -/
structure Setting where
  body : Body
  /-- one of the three bodies of čl. 7 of the decision -/
  exempt : Bool
  /-- a working body of the Parliamentary Assembly (law čl. 39 st. 2) -/
  parliamentary : Bool
  /-- the day for which the allowance is set, YYYYMMDD -/
  day : Nat
  /-- the average net salary paid in BiH in the previous year -/
  average : Nat
  /-- the pay base in force -/
  base : Nat
  deriving Repr

/-- The decision's limit in half average salaries. None for item d), which goes by the number of candidates. -/
def Body.halves : Body → Option Nat
  | .byLaw => some 4
  | .byCouncil => some 3
  | .project | .continuous => some 2
  | .selection => none

/-- The monthly amount set, in fening. -/
abbrev Amount := Nat

/-- The amount keeps within the decision's limit for the body. -/
def withinDecision (s : Setting) (x : Amount) : Prop := ∃ h, s.body.halves = some h ∧ 2 * x ≤ h * s.average

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o kriterijima za utvrđivanje novčane naknade za rad u upravnim odborima, nadzornim i drugim odborima i drugim radnim tijelima iz nadležnosti institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/09, 10/12", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- Čl. 4 st. 1 a) to c) with čl. 6 and 7. Conditions: a body of čl. 1 a), b), c) or e); not one of čl. 7; not a body of the Parliamentary Assembly, for
which the Council of Ministers has no power; a day from 1 January 2009 (čl. 8, 12). Allowed: any amount up to the limit. -/
def decision : Norm Setting Amount :=
  { source := decisionSource "čl. 4 st. 1 tač. a, b, c; čl. 6"
    enacted := 20090205
    scope := fun s => s.body ≠ .selection ∧ s.exempt = false ∧ s.parliamentary = false ∧ 20090101 ≤ s.day
    deontic := .permission withinDecision }

/-- Čl. 39 st. 4. Conditions: a board, supervisory or other working body, of any kind; a day from 25 November 2015 (88/15). The amount is at most the base. -/
def law : Norm Setting Amount :=
  { source := lawSource "čl. 39 st. 4"
    enacted := 20151125
    scope := fun s => 20151125 ≤ s.day
    deontic := .duty fun s x => x ≤ s.base }

/-- They collide in every case of both rules in which the decision's limit is at least one fening above the base. -/
theorem collide_of_limit_above_base (s : Setting) (hd : decision.scope s) (hl : law.scope s) (x : Amount)
    (hx : withinDecision s x) (hb : s.base < x) : Collide decision law s :=
  ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hl, x, hx, Nat.not_le.2 hb⟩

/-- A management board formed by law, in March 2026: base 690,86 KM (decision 48/25). The average net salary is put at twice the base, 1.381,72 KM, an
assumed figure: by čl. 7 st. 1 of the law the base is at least half of the average of two years before. -/
def witness : Setting :=
  { body := .byLaw, exempt := false, parliamentary := false, day := 20260301, average := 138172, base := 69086 }

theorem collide_witness : Collide decision law witness :=
  collide_of_limit_above_base witness ⟨by decide, rfl, rfl, by decide⟩ (by show 20151125 ≤ 20260301; decide) 100000 ⟨4, rfl, by decide⟩ (by decide)

/-- The Council of Ministers sets 1.000 KM a month for a member. The decision allows up to two average net salaries; the law stops at 690,86 KM. The body
is one of čl. 1 a) of the decision and a management board of čl. 39 of the law. A bylaw and its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_witness, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision under item b) and under items c) and e). -/
theorem collide_other_items : Collide decision law { witness with body := .byCouncil } ∧
    Collide decision law { witness with body := .project } ∧ Collide decision law { witness with body := .continuous } :=
  ⟨collide_of_limit_above_base _ ⟨by decide, rfl, rfl, by decide⟩ (by show 20151125 ≤ 20260301; decide) 100000 ⟨3, rfl, by decide⟩ (by decide),
   collide_of_limit_above_base _ ⟨by decide, rfl, rfl, by decide⟩ (by show 20151125 ≤ 20260301; decide) 100000 ⟨2, rfl, by decide⟩ (by decide),
   collide_of_limit_above_base _ ⟨by decide, rfl, rfl, by decide⟩ (by show 20151125 ≤ 20260301; decide) 100000 ⟨2, rfl, by decide⟩ (by decide)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness :=
  (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) collide_witness.2.1 collide_witness.1).2

/-! ## Controls: the readings not taken -/

/-- The decision read as a bare upper limit. -/
def decisionLimit : Norm Setting Amount := { decision with deontic := .duty withinDecision }

theorem no_collision_if_bare_limit (s : Setting) : ¬ Collide decisionLimit law s := by
  intro ⟨⟨hs, _⟩, _, h⟩
  refine h 0 ⟨?_, Nat.zero_le _⟩
  have hb : s.body ≠ .selection := hs.1
  show withinDecision s 0
  unfold withinDecision
  cases hk : s.body with
  | selection => exact absurd hk hb
  | byLaw => exact ⟨4, rfl, Nat.zero_le _⟩
  | byCouncil => exact ⟨3, rfl, Nat.zero_le _⟩
  | project => exact ⟨2, rfl, Nat.zero_le _⟩
  | continuous => exact ⟨2, rfl, Nat.zero_le _⟩

/-- The decision's limits read as ended by 88/15. -/
def decisionLapsed : Norm Setting Amount :=
  { decision with exceptions := [{ source := lawSource "čl. 39 st. 4, 57a, read as ending the decision's limits", holds := law.scope }] }

theorem no_collision_if_lapsed (s : Setting) : ¬ Collide decisionLapsed law s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

end BihLaw.Findings.Bih2541
