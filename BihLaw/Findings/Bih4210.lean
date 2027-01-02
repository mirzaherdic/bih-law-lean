import BihLaw.Defeasible

/-!
# BIH-4210: all visits forbidden by the head in an epidemic (RS house rules of the correctional home 31/12 čl. 57 st. 1), and the weekly visit of the family (RS law on children and juveniles in criminal proceedings čl. 151 st. 1 tač. ј)

Formalized in MH-3678.

* **House rules** čl. 57 st. 1: 'У случају појаве епидемије, руководилац Установе може привремено забранити посјете, све док о томе Министарство правде … не донесе коначну одлуку.' St. 2: 'Малољетницима се омогућава да о
  трошку Установе обавијесте чланове уже породице о забрани посјета.'
* **Law** čl. 151 st. 1 tač. ј: a juvenile has the right to 'посјете једном недјељно родитеља, усвојилаца, старалаца, брачног друга, … дјеце и осталих сродника у правој линији, а у побочној линији до четвртог степена
  сродства'. No exception. For other persons tač. л lets the head forbid visits by a reasoned ruling; tač. ј has nothing of the kind.

**Readings**, with a control for the other side:
* `Clause`: house rules čl. 5 allows only limits 'у складу са Законом'. Taken: it does not take the family's visit out of čl. 57, because čl. 57 itself names the limit (all visits) and st. 2 shows that the close family is
  kept out; a ban in an epidemic that let them in every week would lose its purpose. On the other reading nothing collides (`no_collision_if_within_law`).
* An order of the health authorities (RS law on protection from infectious diseases čl. 43, 44) that covers visits is written as an exception of the right, an inference in favour of the rules; the witness has none.
-/

namespace BihLaw.Findings.Bih4210

open BihLaw

/-- One week of a juvenile in the correctional home, and the visit asked for in it. -/
structure Week where
  /-- An epidemic has broken out ('у случају појаве епидемије'). -/
  epidemic : Bool
  /-- The Ministry of Justice has given its final decision on the visits. -/
  ministryDecided : Bool
  /-- The visitor is one of the relatives of tač. ј. -/
  relative : Bool
  /-- The juvenile has already had that week's visit. -/
  visitedThisWeek : Bool
  /-- The health authorities have ordered a measure that covers the visit. -/
  healthOrder : Bool
  deriving Repr

/-- What the head does about visits in that week. -/
inductive Act where
  | letsIn
  | forbids
  deriving Repr, DecidableEq

/-- What house rules čl. 5 does to čl. 57. -/
inductive Clause where
  /-- it repeats that the rules are to keep to the law, and čl. 57 says what it says (taken) -/
  | repeatsHierarchy
  /-- it takes out of the ban every visit the law secures -/
  | boundsBan
  deriving Repr, DecidableEq

/-- The house rules of the correctional home (a bylaw). Read from the page of the prison in Banja Luka, not from the gazette page; paragraphs are counted by position. -/
def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом",
    gazette := "Službeni glasnik Republike Srpske 31/12", article }

/-- The law on children and juveniles in criminal proceedings, 13/10 with 61/13 and 68/20 applied in this project. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- An order under čl. 43 and 44 of the RS law on protection from infectious diseases ('ограничење кретања', 'забране окупљања', measures ordered by the minister or the mayor) that covers the visit. -/
def orderOfHealthAuthorities : Exception Week :=
  { source := { jurisdiction := .rs, rank := .law, act := "Закон о заштити становништва од заразних болести",
                gazette := "Službeni glasnik Republike Srpske 90/17, 42/20, 98/20, 63/22", article := "čl. 43, 44" }
    holds := fun s => s.healthOrder = true }

/-- The visit the law secures: a relative of tač. ј, once a week. -/
def Secured (s : Week) : Prop := s.relative = true ∧ s.visitedThisWeek = false

/-- Law čl. 151 st. 1 tač. ј (quoted above). Conditions encoded: a relative named there; no visit yet in the week. Complying: the visit is let in during the week. -/
def weeklyVisit : Norm Week Act :=
  { source := law "čl. 151 st. 1"
    scope := Secured
    exceptions := [orderOfHealthAuthorities]
    deontic := .duty fun _ c => c = .letsIn }

/-- House rules čl. 57 st. 1 (quoted above). Conditions encoded: an epidemic has broken out; the Ministry has not decided yet. Allowed: forbidding visits, for the whole week. -/
def epidemicBan (cl : Clause) : Norm Week Act :=
  { source := rules "čl. 57 st. 1"
    scope := fun s => s.epidemic = true ∧ s.ministryDecided = false
    deontic := .permission fun s c => c = .forbids ∧ (cl = .boundsBan → ¬ Secured s) }

def witness : Week :=
  { epidemic := true, ministryDecided := false, relative := true, visitedThisWeek := false, healthOrder := false }

/-- An epidemic breaks out in the town. No health authority has ordered a measure that covers visits, and the Ministry has not decided yet. The head forbids all visits for the week, the mother's among them. The house rules
allow it; the law gives the mother's weekly visit without exception. The house rules rank below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict (epidemicBan .repeatsHierarchy) weeklyVisit := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩,
    .forbids, ⟨rfl, fun h => Clause.noConfusion h⟩, fun h => Act.noConfusion h⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro e he hh
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior weeklyVisit (epidemicBan .repeatsHierarchy) :=
  ⟨.inl ⟨rfl, by decide⟩, id⟩

/-- Control: if čl. 5 takes every visit the law secures out of the ban, nothing collides. -/
theorem no_collision_if_within_law (s : Week) : ¬ Collide (epidemicBan .boundsBan) weeklyVisit s := by
  intro ⟨_, hb, _, ⟨_, hp⟩, _⟩
  exact hp rfl hb.1

/-- Control: where the health authorities' order covers the visit, nothing collides. -/
theorem no_collision_under_order (cl : Clause) (s : Week) (h : s.healthOrder = true) : ¬ Collide (epidemicBan cl) weeklyVisit s :=
  not_collide_of_defeated_right ⟨orderOfHealthAuthorities, .head _, h⟩

end BihLaw.Findings.Bih4210
