import BihLaw.Defeasible

/-!
# BIH-1597, cross-check (MH-1474)

Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 75/21). Written from
the claim and the corpus text, before the first module was opened.

* čl. 7 st. 2: 'Fizičko lice koje ispunjava opšte uslove i ima zasnovan radni odnos, može obavljati obrt kao dopunsko
  zanimanje, isključivo samostalnim radom i to najduže 20 sati sedmično.'
* čl. 78 st. 1 tač. a: a fine for a craftsman who 'ne obavlja obrt ili srodnu djelatnost kao dopunsko zanimanje isključivo
  svojim radom (član 7.)'.
* čl. 23 st. 1: 'Članovi zajedničkog domaćinstva mogu u obavljanju obrta pomagati obrtniku bez zasnivanja radnog odnosa na
  način da rade u njegovom prisustvu.' St. 2 lists the members.

**What 'samostalnim radom' means.** Čl. 2 tač. a calls every craft 'samostalno … obavljanje', also one with workers, so
'samostalno' alone could mean 'on one's own account'. Two texts exclude that here: čl. 78 st. 1 tač. a restates the rule as
'isključivo svojim radom', and čl. 39 st. 2 sets 'samostalno' beside 'ili uz pomoć članova zajedničkog domaćinstva u skladu
sa članom 23. stav (1)'. Čl. 23 st. 1 speaks of any craft and makes no exception for a supplementary one.

**Why neither is special.** Čl. 7 st. 2 bars the work of every other person, in one kind of craft; čl. 23 st. 1 admits the
work of one kind of person, in every craft. The conditions cross.
-/

namespace BihLaw.Findings.Bih1597CrossCheck

open BihLaw

/-- As what the person performs the craft (čl. 7 and 8). -/
inductive Occupation where
  /-- 'osnovno zanimanje' -/
  | main
  /-- 'dopunsko zanimanje' -/
  | supplementary
  /-- 'dodatno zanimanje' (through a manager) -/
  | additional
  deriving DecidableEq, Repr

/-- Who the other person offering to work in the craft is to the craftsman (čl. 23 st. 2). -/
inductive Relation where
  | spouse | child | parent | adoptive | stepchildOrDependant
  /-- Nobody čl. 23 st. 2 lists. -/
  | outsider
  deriving DecidableEq, Repr

/-- A natural person performing a craft, and another person who could work in it. -/
structure Situation where
  /-- 'ispunjava opšte uslove' (čl. 5) -/
  generalConditions : Bool
  /-- 'ima zasnovan radni odnos' -/
  employed : Bool
  occupation : Occupation
  other : Relation
  deriving DecidableEq, Repr

/-- How the craft is worked in one week. -/
structure Conduct where
  /-- The craftsman's own hours. -/
  ownHours : Nat
  /-- The other person's hours in the craft. -/
  otherHours : Nat
  /-- The other person works in the craftsman's presence. -/
  inPresence : Bool
  /-- An employment relationship with the other person is established. -/
  otherEmployed : Bool
  deriving DecidableEq, Repr

def act : String := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine"

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := act
    gazette := "Službene novine Federacije BiH 75/21", article := article }

/-- Čl. 7 st. 2 with čl. 78 st. 1 tač. a. Conditions: the general conditions, an employment relationship, a craft as
'dopunsko zanimanje'. Compliant: 'isključivo samostalnim radom' (nobody else works), at most 20 hours a week. -/
def ownWorkOnly : Norm Situation Conduct :=
  { source := src "čl. 7 st. 2"
    enacted := 20210930
    scope := fun s => s.generalConditions = true ∧ s.employed = true ∧ s.occupation = .supplementary
    deontic := .duty fun _ c => c.otherHours = 0 ∧ c.ownHours ≤ 20 }

/-- Čl. 23 st. 1. Condition: the other person is a member of the common household (st. 2). Allowed: help without an
employment relationship, in the craftsman's presence (so never more hours than the craftsman's own). The craftsman's own
hours are not its subject: it allows only weeks within the 20 hours, so that the collision cannot come from them. -/
def householdHelp : Norm Situation Conduct :=
  { source := src "čl. 23 st. 1"
    enacted := 20210930
    scope := fun s => s.other ≠ .outsider
    deontic := .permission fun _ c =>
      c.otherEmployed = false ∧ c.inPresence = true ∧ c.otherHours ≤ c.ownHours ∧ c.ownHours ≤ 20 }

/-- An employed person with a supplementary craft whose spouse could help. -/
def witness : Situation := ⟨true, true, .supplementary, .spouse⟩

/-- The spouse helps for 5 of the craftsman's 15 hours, in the craftsman's presence. -/
def help : Conduct := ⟨15, 5, true, false⟩

theorem unsettled : ¬ Settled ownWorkOnly householdHelp ∧ ¬ Settled householdHelp ownWorkOnly :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, true, .supplementary, .outsider⟩) (by simp [ownWorkOnly]) (by simp [householdHelp]))
    (not_moreSpecific_of (t := ⟨true, false, .main, .spouse⟩) (by simp [householdHelp]) (by simp [ownWorkOnly]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Witness: a person employed elsewhere performs a craft as a supplementary occupation 15 hours a week. The spouse helps for
5 of them, unpaid and in the craftsman's presence. Čl. 23 st. 1 allows it; čl. 7 st. 2 forbids it and čl. 78 st. 1 tač. a
fines the craftsman. -/
theorem conflict : GenuineConflict ownWorkOnly householdHelp :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [ownWorkOnly, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [householdHelp, witness]),
      help, by simp [help], by simp [help]⟩,
    unsettled⟩

/-- Control: in a craft that is not a supplementary occupation of an employed person čl. 7 st. 2 bars nothing. -/
theorem no_collision_in_main (s : Situation) (h : s.occupation ≠ .supplementary) :
    ¬ Collide ownWorkOnly householdHelp s :=
  fun hc => h hc.1.1.2.2

/-- Control: čl. 23 st. 1 gives an outsider nothing, so there čl. 7 st. 2 stands alone. -/
theorem no_collision_for_outsider (s : Situation) (h : s.other = .outsider) :
    ¬ Collide ownWorkOnly householdHelp s :=
  fun hc => hc.2.1.1 h

end BihLaw.Findings.Bih1597CrossCheck
