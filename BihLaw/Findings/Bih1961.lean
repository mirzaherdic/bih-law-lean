import BihLaw.Defeasible

/-!
# BIH-1961 (rejected): decision on a municipality's temporary financing in Zapadnohercegovački kanton: taken by the council (ŽZH Zakon o lokalnoj samoupravi čl. 26a) vs by the executive (FBiH Zakon o budžetima čl. 35 st. 2 with čl. 38; ŽZH Zakon o proračunima čl. 35 st. 2 with čl. 38)

Formalized in MH-1407, together with BIH-1962 and 1963, on the same reading of 'shodno'.

**Why it is rejected: the canton's own later law has already put čl. 26a aside.** The cantonal budget law (30/20, st. 2 as amended by 12/25) has the
same rule as the federal one, and its čl. 102 says: "U slučaju da su odredbe drugih zakona i propisa u suprotnosti s ovim Zakonom, primjenjivat će
se ovaj Zakon." It is a law of the same canton and rank, later than čl. 26a (18/11), and the clause is aimed at exactly this case. So within the
canton the pair is settled (`settled_within_canton`), čl. 26a second paragraph no longer names the organ, and the rule that is applied in the
canton agrees with the federal law (`applied_rule_agrees`). Unsko-sanski kanton and Kanton Sarajevo have no such law in the corpus, so BIH-1962 and 1963 stand.

Modelling choices.
* 'Vlada', applied 'shodno' to a municipality (čl. 38 of both budget laws), is the mayor, as in BIH-1962 and 1963: čl. 35 to 37 set 'Vlada'
  against the body that adopts the budget, in a municipality the council. If 'shodno' left the organ open, nothing would collide at all
  (`no_collision_if_organ_left_open`), so the candidate falls on either reading.
* Situation: a municipality or city in the canton, for which čl. 38 is written as much as čl. 26a is; the two cantonal rules have the same conditions.
* Čl. 26a second paragraph: the council takes the decision; if it has not by 31 December, the mayor proclaims it.
-/

namespace BihLaw.Findings.Bih1961

open BihLaw

/-- A municipality or city in the canton before a new budget year. -/
structure Unit where
  /-- the budget was adopted before the year began -/
  adoptedInTime : Bool
  /-- 31 December has passed without the council's decision on temporary financing -/
  councilMissedDate : Bool
  deriving Repr

/-- The two organs of a municipality or city. -/
inductive Organ where
  | council
  | mayor
  deriving Repr, DecidableEq

def budget (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17", article }

def cantonBudget (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article }

/-- Federal čl. 35 st. 2 with čl. 38: "Odluku o privremenom finansiranju donosi Vlada." Condition (st. 1): no budget before the year begins. -/
def fbihBudgetLaw : Norm Unit Organ :=
  { source := budget "čl. 35 st. 2, čl. 38"
    enacted := 20250208
    scope := fun u => u.adoptedInTime = false
    deontic := .duty fun _ o => o = .mayor }

/-- Cantonal budget law čl. 35 st. 2 with čl. 38: "Odluku o privremenom financiranju donosi Vlada." Condition (st. 1): no budget before the year begins.
`overrides`: its čl. 102, quoted above. -/
def cantonBudgetLaw : Norm Unit Organ :=
  { source := cantonBudget "čl. 35 st. 2, čl. 38"
    enacted := 20250611
    scope := fun u => u.adoptedInTime = false
    overrides := fun src => src.act = (canton "").act
    deontic := .duty fun _ o => o = .mayor }

/-- Čl. 26a, second paragraph, as written: "Odluku o privremenom financiranju donosi vijeće, a ukoliko vijeće do 31. 12 tekuće godine ne donese odluku
o privremenom financiranju, načelnik istu proglašava." Condition (first paragraph): no budget before the year begins. -/
def cantonAsWritten : Norm Unit Organ :=
  { source := canton "čl. 26a"
    enacted := 20120106
    scope := fun u => u.adoptedInTime = false
    deontic := .duty fun u o => o = if u.councilMissedDate then .mayor else .council }

/-- The two cantonal laws do collide while the council can still decide. -/
theorem cantonal_laws_collide : Collide cantonBudgetLaw cantonAsWritten ⟨false, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ho => Organ.noConfusion (ho.1.symm.trans ho.2)⟩

/-- And the collision is settled for the budget law: it is later and its čl. 102 says so. -/
theorem settled_within_canton : Settled cantonBudgetLaw cantonAsWritten := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨h1, h2⟩ => h2 h1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Čl. 26a with what čl. 102 of the cantonal budget law takes out of it: the cases where the two laws name different organs. -/
def cantonApplied : Norm Unit Organ :=
  { cantonAsWritten with
    exceptions := [{ source := cantonBudget "čl. 102", holds := fun u => u.adoptedInTime = false ∧ u.councilMissedDate = false }] }

/-- **The rejection**: where čl. 26a still applies, it names the mayor, as the federal law does. -/
theorem not_genuine : ¬ GenuineConflict fbihBudgetLaw cantonApplied := by
  intro ⟨u, ⟨hf, hc, hclash⟩, _⟩
  cases hm : u.councilMissedDate with
  | false => exact hc.2 _ (List.Mem.head _) ⟨hf.1, hm⟩
  | true => exact hclash .mayor ⟨rfl, by simp [hm]⟩

/-- The rule applied in the canton is the federal rule. -/
theorem applied_rule_agrees (u : Unit) : ¬ Collide fbihBudgetLaw cantonBudgetLaw u :=
  fun hc => hc.2.2 .mayor ⟨rfl, rfl⟩

/-- Without čl. 102 the federal law and čl. 26a would conflict, as in BIH-1962 and 1963. -/
theorem conflict_without_102 : GenuineConflict fbihBudgetLaw cantonAsWritten :=
  ⟨⟨false, false⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ho => Organ.noConfusion (ho.1.symm.trans ho.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The other reading of 'shodno': the budget law requires a decision and leaves the organ to the law on local self-government. -/
def fbihOrganOpen : Norm Unit Organ :=
  { fbihBudgetLaw with deontic := .duty fun _ _ => True }

theorem no_collision_if_organ_left_open (u : Unit) : ¬ Collide fbihOrganOpen cantonAsWritten u :=
  fun hc => hc.2.2 _ ⟨trivial, rfl⟩

end BihLaw.Findings.Bih1961
