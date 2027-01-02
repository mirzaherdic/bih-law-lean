import BihLaw.Findings.Bih4204

/-!
# BIH-4208: the head of the correctional home forbids the visits of a parent who could harm the re-education (RS house rules 31/12 čl. 51 st. 5) vs the parent's weekly visit as a right (RS juvenile law čl. 151 st. 1 tač. j, l)

Formalized in MH-3677.

* **The house rules** čl. 51 st. 5: 'Изузетно, руководилац Одјељења, на приједлог службе третмана, може забранити малољетнику да прима посјете одређених лица, ако би ова лица могла негативно да утичу на процес преваспитања малољетника.'
* **The law** čl. 151 st. 1: 'Малољетник према коме се извршава заводска мјера има права на: … ј) посјете једном недјељно родитеља, усвојилаца, старалаца, брачног друга, …'. Only tač. l, on 'других лица која не ометају извршење васпитне мјере', names
  a ban: 'с тим да забрану посјете **ових** лица може да изрекне руководилац установе'.

**Readings of 'одређених лица'** (`Persons`): `.any`, the theorem's: 'одређених' names no class, and the paragraph follows both the right of the close family (st. 1) and the approval for others (st. 2). For others the head can simply not approve, so a ban
'изузетно' has its main use against those who have the right. `.others`: only the other persons of st. 2 (`no_collision_if_only_others`).

**The child's best interests** (`Interest`). Čl. 1 of the law names 'најбољи интереси дјетета' among the aims of its rules; a child is a person under 18 (čl. 2). `.aimOnly`, the theorem's: it gives the head no power to end a right. `.limit`: it limits
the weekly visit where contact is against the child's interests. The conflict then stays where a bad influence is possible and contact is still not against those interests (`conflict_if_interest_limits`), and for a person who has come of age
(`conflict_of_age`; čl. 125 keeps these rights for them, and the home may hold them until 23, čl. 168 st. 4).

The witnesses suppose that no court has restricted the parent's contact. The power of the law on the execution of sanctions to deny visits (čl. 96 st. 4) is for reasons of security and is not at issue.
-/

namespace BihLaw.Findings.Bih4208

open Bih4204 (houseRules juvenileLaw Clause5 clause5 applies_general defeated_by_clause5)

structure Visit where
  /-- the visitor is a parent or another person of čl. 151 st. 1 tač. j -/
  inCircle : Bool
  /-- visits of such persons already received this week -/
  visitsThisWeek : Nat
  /-- the treatment service has proposed the ban (house rules čl. 51 st. 5) -/
  proposed : Bool
  /-- the resident of the home is under 18 -/
  under18 : Bool
  deriving Repr

inductive Conduct where
  | receive
  | forbid
  deriving Repr, DecidableEq

inductive Persons where
  | any
  | others
  deriving Repr, DecidableEq

def Persons.covers : Persons → Visit → Prop
  | .any, _ => True
  | .others, s => s.inCircle = false

inductive Interest where
  | aimOnly
  | limit
  deriving Repr, DecidableEq

/-- 'ако би ова лица могла негативно да утичу на процес преваспитања малољетника' (house rules čl. 51 st. 5). -/
def badInfluence : OpenTerm Visit :=
  { term := "могла негативно да утичу на процес преваспитања малољетника"
    source := houseRules "čl. 51 st. 5"
    decidedBy := "the head of the unit, on the proposal of the treatment service"
    why := "the house rules do not say what a bad influence on the re-education is" }

/-- The contact is against 'најбољи интереси дјетета' (law čl. 1). -/
def againstInterests : OpenTerm Visit :=
  { term := "најбољи интереси дјетета"
    source := juvenileLaw "čl. 1"
    decidedBy := "the head of the institution, under the supervision of the court"
    why := "the law does not say what the best interests of a child are" }

/-- What the law gives: the week's visit of a parent or another person of tač. j. -/
def lawGives (s : Visit) : Prop := s.inCircle = true ∧ s.visitsThisWeek = 0

/-- House rules čl. 51 st. 5 (quoted above). Conditions: a person the reading covers; a possible bad influence; the treatment service's proposal. Allowed: the ban. -/
def headMayForbid (p : Persons) (r : Clause5) : Norm Visit Conduct :=
  { source := houseRules "čl. 51 st. 5"
    scope := fun s => p.covers s ∧ badInfluence.Holds s ∧ s.proposed = true
    exceptions := [clause5 r lawGives]
    deontic := .permission fun _ _ => True }

/-- Law čl. 151 st. 1 tač. j (quoted above), with čl. 1 as an exception on the reading `.limit`. Complying: the visitor is admitted. -/
def weeklyVisit (i : Interest) : Norm Visit Conduct :=
  { source := juvenileLaw "čl. 151 st. 1 tač. j"
    scope := lawGives
    exceptions := [{ source := juvenileLaw "čl. 1", holds := fun s => i = .limit ∧ s.under18 = true ∧ againstInterests.Holds s }]
    deontic := .duty fun _ c => c = .receive }

/-- A juvenile's father; the first visit of the week. -/
def father : Visit := { inCircle := true, visitsThisWeek := 0, proposed := true, under18 := true }

/-- The father of a resident who is nineteen. -/
def fatherOfAdult : Visit := { father with under18 := false }

theorem weekly_applies {i : Interest} {s : Visit} (h : lawGives s) (hi : ¬ (i = .limit ∧ s.under18 = true ∧ againstInterests.Holds s)) :
    (weeklyVisit i).applies s := by
  refine ⟨h, ?_⟩
  intro e hm
  cases List.mem_singleton.mp hm
  exact hi

theorem genuine {i : Interest} {s : Visit} (hp : s.proposed = true) (h : badInfluence.Holds s) (hw : (weeklyVisit i).applies s) :
    GenuineConflict (headMayForbid .any .general) (weeklyVisit i) :=
  ⟨s, ⟨applies_general rfl ⟨trivial, h, hp⟩, hw, .forbid, trivial, fun h => Conduct.noConfusion h⟩, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- The treatment service finds that a juvenile's father could have a bad influence, and the head forbids the father's visits. The house rules allow that; the law gives the juvenile the father's weekly visit and names a ban only for persons outside the
family. The hypothesis is the finding of a possible bad influence. The ranks differ, so no reconciling rule decides. -/
theorem conflict (h : badInfluence.Holds father) : GenuineConflict (headMayForbid .any .general) (weeklyVisit .aimOnly) :=
  genuine rfl h (weekly_applies ⟨rfl, rfl⟩ fun hi => Interest.noConfusion hi.1)

/-- Also if the child's best interests limit the right, where the contact is not against them. -/
theorem conflict_if_interest_limits (h : badInfluence.Holds father) (hi : ¬ againstInterests.Holds father) :
    GenuineConflict (headMayForbid .any .general) (weeklyVisit .limit) :=
  genuine rfl h (weekly_applies ⟨rfl, rfl⟩ fun hc => hi hc.2.2)

/-- And for a resident who has come of age, whom the limit for a child does not reach. -/
theorem conflict_of_age (h : badInfluence.Holds fatherOfAdult) : GenuineConflict (headMayForbid .any .general) (weeklyVisit .limit) :=
  genuine rfl h (weekly_applies ⟨rfl, rfl⟩ fun hc => Bool.noConfusion hc.2.1)

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior (weeklyVisit .aimOnly) (headMayForbid .any .general) := ⟨.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls -/

/-- If 'одређених лица' are only the other persons of st. 2, nothing collides with the weekly visit. -/
theorem no_collision_if_only_others (i : Interest) (r : Clause5) (s : Visit) : ¬ Collide (headMayForbid .others r) (weeklyVisit i) s :=
  fun hc => Bool.noConfusion (hc.1.1.1.symm.trans hc.2.1.1.1)

/-- If the child's best interests limit the right, nothing collides where the contact is against them. -/
theorem no_collision_if_against_interests (p : Persons) (r : Clause5) (s : Visit) (h18 : s.under18 = true) (h : againstInterests.Holds s) :
    ¬ Collide (headMayForbid p r) (weeklyVisit .limit) s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, rfl, h18, h⟩

/-- If čl. 5 takes out every restriction beyond the law, nothing collides. -/
theorem no_collision_if_clause5_limits (p : Persons) (i : Interest) (s : Visit) :
    ¬ Collide (headMayForbid p .limitsEachRule) (weeklyVisit i) s :=
  fun hc => not_collide_of_defeated_left (defeated_by_clause5 rfl hc.2.1.1) hc

end BihLaw.Findings.Bih4208
