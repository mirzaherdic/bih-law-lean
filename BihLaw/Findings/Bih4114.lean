import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4114: a combined class of two grades in a primary school of Kanton 10: 16 to 24 pupils (Government's decision 9/02 čl. 4 st. 2) against at most 14 (minister's rulebook 5/21 čl. 4 st. 1, čl. 5 st. 2)

Formalized in MH-3651. Proved on one reading of the priority between the two bylaws, which no words decide; see "Priority".

**The decision.** Odluka o pedagoškim standardima osnovnog školstva u Hercegbosanskoj županiji (Narodne novine Hercegbosanske županije 9/02), adopted by the Government; in force on the eighth day after its publication on
22. 10. 2002 (čl. 34).
* čl. 2: "Pedagoškim standardom … se u tu svrhu određuju osnove za propisivanje: … 2. Mjerila za broj učenika u razrednom odjelu i odgojnoobrazovnoj skupini".
* čl. 4 st. 2: "Kombinirani razredni odjel od dva razreda može imati najmanje 16 učenika, a najviše 24 učenika."

**The rulebook.** Pravilnik o broju učenika u razrednom odjelu u osnovnoj školi (5/21), issued by the minister under the law, čl. 17; in force on 9. 6. 2021, the day it was adopted (čl. 10).
* čl. 4 st. 1: "U petero razrednim područnim školama gdje se nastava organizira u kombinacijama, u pravilu se vrši kombinacija svih razrednih odjela: … - kombinacija od dva odjela s najviše 14 učenika."
* čl. 5 st. 1: "U planinskim i drugim manjim sredinama iz objektivnih razloga mogu se organizirati kombinirani razredni odjeli od učenika od VI. do IX. razreda." St. 2: "Kombinirani odjel - dva razreda predmetne nastave može
  imati najviše 14učenika".

**The law.** Zakon o osnovnom školstvu (12/04, 12/08).
* čl. 8 st. 1: "Odluku o Pedagoškom standardu donosi Vlada Kantona na prijedlog Ministarstva znanosti, prosvjete, kulture i športa." St. 2 tač. f counts among the matters of the standards and norms "broj učenika u razredu i
  obrazovnoj skupini".
* čl. 17: "Broj učenika 1 razrednih odjela u osnovnoj školi utvrđuje se Pedagoškim standardima i normativima".
* čl. 36: combined classes are formed of grades I to V; of grades VI to IX by a decision of the Ministry in each case.

**Priority (shared with BIH-4115, which imports this module).** Two bylaws of one canton, the rulebook not issued under the decision in so many words: its preamble names the law only. As equals, the later and narrower rulebook
prevails and there is no defect (`settled_without_hierarchy`, `settled_without_hierarchy_upper`). The decision's norms get `outranks` here on two grounds: the law leaves the number of pupils in a class to the standard and the standard
to the Government (čl. 8, 17), and the standard calls itself the basis on which the measures for that number are prescribed (čl. 2). Then the minister may fill in the standard but not depart from it. This is an inference. Against it: čl. 8 and
17 say who sets the number, not which text prevails; 'normativi' may be acts of their own whose author the law does not name; the rulebook does not mention the decision. Whether the minister could issue the rulebook at all is
BIH-4116, a question of competence this framework does not prove.

**Other choices.** 'Može imati najmanje … a najviše' sets limits for a combined class that is formed; that a class is combined is a choice (rulebook čl. 2). Read as a mere permission of 16 to 24 pupils it still allows what the rulebook forbids
(`collide_if_permission`). The decision is read as still in force: no act repeals it, and the law of 2004 orders the older implementing rules to be aligned (čl. 97), which assumes that they live on.
-/

namespace BihLaw.Findings.Bih4114

open BihLaw BihLaw.Patterns

/-! ## Shared by BIH-4114 and 4115 -/

def decisionAct : String := "Odluka o pedagoškim standardima osnovnog školstva u Hercegbosanskoj županiji"

def rulebookAct : String := "Pravilnik o broju učenika u razrednom odjelu u osnovnoj školi"

/-- A norm of the decision, in force 30. 10. 2002, above the minister's rulebook on the number of pupils (module doc, "Priority"). -/
def decisionNorm {S C : Type} (article : String) (scope : S → Prop) (d : Deontic S C) : Norm S C :=
  { source := { jurisdiction := .canton "10", rank := .bylaw, act := decisionAct, gazette := "Narodne novine Hercegbosanske županije 9/02", article }
    enacted := 20021030, scope := scope, outranks := fun src => src.act = rulebookAct, deontic := d }

/-- A norm of the rulebook, in force 9. 6. 2021. -/
def rulebookNorm {S C : Type} (article : String) (scope : S → Prop) (d : Deontic S C) : Norm S C :=
  { source := { jurisdiction := .canton "10", rank := .bylaw, act := rulebookAct, gazette := "Narodne novine Hercegbosanske županije 5/21", article }
    enacted := 20210609, scope := scope, deontic := d }

/-- The decision's norm on the other reading: no priority over the rulebook. -/
def equalRank {S C : Type} (n : Norm S C) : Norm S C := { n with outranks := fun _ => False }

section Shared

variable {S C : Type} {x y : String} {p q : S → Prop} {d e : Deontic S C}

/-- *Superior* points to the decision, *posterior* to the rulebook: nothing settles the pair unless the decision's rule is strictly narrower. -/
theorem unsettled_shared (h : ¬ MoreSpecific (decisionNorm x p d) (rulebookNorm y q e)) :
    ¬ Settled (decisionNorm x p d) (rulebookNorm y q e) ∧ ¬ Settled (rulebookNorm y q e) (decisionNorm x p d) :=
  unsettled_of_outranks (a := decisionNorm x p d) (b := rulebookNorm y q e) rfl (fun h => h)
    (show 20021030 ≤ 20210609 by decide) h (fun h => h) (fun h => h)

/-- Were the two bylaws equal, the later rulebook would prevail. -/
theorem settled_equalRank (h : ¬ MoreSpecific (decisionNorm x p d) (rulebookNorm y q e)) :
    Settled (rulebookNorm y q e) (equalRank (decisionNorm x p d)) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, (by decide : rulebookAct ≠ decisionAct), (by decide : 0 < 20021030), (by decide : 20021030 < 20210609)⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact h hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ 20210609 < 20021030)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩ <;> exact h

end Shared

/-! ## The combined class of two grades -/

/-- A class of a primary school of the canton that has been formed. -/
structure SchoolClass where
  /-- 'kombinirani razredni odjel' (rulebook čl. 2) -/
  combined : Bool
  /-- how many grades it joins -/
  grades : Nat
  /-- a five-grade branch school that teaches in combinations (rulebook čl. 4 st. 1) -/
  fiveGradeBranch : Bool
  /-- of pupils of grades VI to IX (rulebook čl. 5) -/
  upperGrades : Bool
  /-- a highland or other small community, objective reasons (rulebook čl. 5 st. 1), and the Ministry's decision (law čl. 36 st. 2) -/
  upperAllowed : Bool
  deriving Repr

/-- Decision čl. 4 st. 2 (quoted above). Conditions: a combined class, of two grades. Conduct: the number of pupils in the class. -/
def standard : Norm SchoolClass (Qty .count) :=
  decisionNorm "čl. 4 st. 2" (fun s => s.combined = true ∧ s.grades = 2) (within (fun _ => ⟨16⟩) (fun _ => ⟨24⟩))

/-- Rulebook čl. 4 st. 1, the last item (quoted above). Conditions: a five-grade branch school with teaching in combinations; a combination of two. -/
def branch : Norm SchoolClass (Qty .count) :=
  rulebookNorm "čl. 4 st. 1" (fun s => s.combined = true ∧ s.grades = 2 ∧ s.fiveGradeBranch = true) (atMost fun _ => ⟨14⟩)

/-- Rulebook čl. 5 st. 2 with st. 1 (quoted above). Conditions: a combined class of two of the grades VI to IX, formed where st. 1 and the law allow it. -/
def upper : Norm SchoolClass (Qty .count) :=
  rulebookNorm "čl. 5 st. 2" (fun s => s.combined = true ∧ s.grades = 2 ∧ s.upperGrades = true ∧ s.upperAllowed = true) (atMost fun _ => ⟨14⟩)

/-- Grades III and IV together in a five-grade branch school. -/
def lowerClass : SchoolClass := ⟨true, 2, true, false, false⟩

/-- Grades VI and VII together in a highland school, by the Ministry's decision. -/
def upperClass : SchoolClass := ⟨true, 2, false, true, true⟩

theorem clash (s : SchoolClass) : Deontic.Clash (within (fun _ => ⟨16⟩) (fun _ => ⟨24⟩)) (atMost fun _ => (⟨14⟩ : Qty .count)) s := by
  intro c h
  have h1 : 16 ≤ c.val := h.1.1
  have h2 : c.val ≤ 14 := h.2
  omega

theorem collide_branch : Collide standard branch lowerClass :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, clash _⟩

theorem collide_upper : Collide standard upper upperClass :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash _⟩

theorem standard_not_narrower_branch : ¬ MoreSpecific standard branch :=
  not_moreSpecific_of (t := upperClass) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion (show false = true from h.2.2))

theorem standard_not_narrower_upper : ¬ MoreSpecific standard upper :=
  not_moreSpecific_of (t := lowerClass) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion (show false = true from h.2.2.1))

/-- The witness: a five-grade branch school joins grades III and IV in one class. The decision wants at least 16 pupils in it, the rulebook at most 14; no number is both. The rulebook is later and narrower, but on the reading taken
it may not depart from the Government's standard: no reconciling rule decides. -/
theorem conflict : GenuineConflict standard branch :=
  ⟨lowerClass, collide_branch, unsettled_shared standard_not_narrower_branch⟩

/-- The same for two of the grades VI to IX (rulebook čl. 5 st. 2). -/
theorem conflict_upper : GenuineConflict standard upper :=
  ⟨upperClass, collide_upper, unsettled_shared standard_not_narrower_upper⟩

/-! ## The other readings -/

/-- The two bylaws as equals: the rulebook prevails and there is no defect. -/
theorem settled_without_hierarchy : Settled branch (equalRank standard) := settled_equalRank standard_not_narrower_branch

theorem settled_without_hierarchy_upper : Settled upper (equalRank standard) := settled_equalRank standard_not_narrower_upper

/-- Decision čl. 4 st. 2 read as a mere permission of 16 to 24 pupils. -/
def standardAsPermission : Norm SchoolClass (Qty .count) :=
  { standard with deontic := .permission fun _ c => 16 ≤ c.val ∧ c.val ≤ 24 }

/-- It still allows 20 pupils, which the rulebook forbids. -/
theorem collide_if_permission : Collide standardAsPermission branch lowerClass :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨20⟩, ⟨by decide, by decide⟩, (by decide : ¬ (20 ≤ 14))⟩

end BihLaw.Findings.Bih4114
