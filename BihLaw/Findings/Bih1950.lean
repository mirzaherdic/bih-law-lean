import BihLaw.Defects

/-!
# BIH-1950: naturalisation asks that no expulsion or removal was imposed on the applicant 'and that this decision is still in force' (FBiH Zakon o državljanstvu čl. 8 st. 1 tač. d)

Formalized in MH-1406. Zakon o državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* Čl. 8 st. 1: 'Stranac koji je podnio zahtjev za sticanje državljanstva Federacije može steći državljanstvo Federacije naturalizacijom ako
  ispunjava sljedeće uvjete: …'
* Tač. d: 'da mu nije izrečena mjera sigurnosti protjerivanja stranca iz Bosne i Hercegovine, odnosno Federacije ili zaštitna mjera
  udaljavanja stranca sa teritorije Bosne i Hercegovine, odnosno Federacije od nadležnog organa uspostavljenog Ustavom Bosne i
  Hercegovine ili Ustavom Federacije Bosne i Hercegovine i da je ova odluka još na snazi'.

**How the conditions are joined.** Points a to l are cumulative ('ako ispunjava sljedeće uvjete', 'i' before tač. l). Inside tač. d two
clauses beginning with 'da' are joined by 'i', each a condition of its own. 'Ova odluka' can only be the decision imposing the measure:
the point names no other.

**What was meant.** That no such measure is in force. The rulebook issued under the law says so (85/16 čl. 24 st. 3 tač. b: evidence that no
measure was imposed 'koja je još na snazi'); on those words the point has cases (`live_as_meant`). The state law has the printed fault too
(Zakon o državljanstvu BiH, 22/16, čl. 9 st. 1 tač. d: 'i da je ova odluka još uvijek na snazi'), so it does not cure it.

Modelling choices.
* An applicant is the list of measures imposed on them; a decision can be in force only if it was made, so it is in the list.
* The other eleven points, some with open terms ('dovoljno poznaje', 'prijetnju za sigurnost'), are a parameter `others`: the rule is dead
  whatever they ask and whoever determines them.
-/

namespace BihLaw.Findings.Bih1950

open BihLaw

/-- The two kinds of measure in tač. d. -/
inductive Kind where
  /-- 'mjera sigurnosti protjerivanja stranca' -/
  | expulsion
  /-- 'zaštitna mjera udaljavanja stranca' -/
  | removal
  deriving DecidableEq, Repr

/-- A decision of a competent body imposing such a measure. -/
structure Measure where
  kind : Kind
  /-- The decision is still in force. -/
  inForce : Bool
  deriving DecidableEq, Repr

/-- A foreigner who has applied. -/
structure Applicant where
  /-- Every measure of tač. d ever imposed on them. -/
  measures : List Measure
  deriving Repr

/-- Čl. 8 st. 1 with tač. d as `d` and the other points as `others`. Conduct: whether citizenship is granted. -/
def ruleWith (d others : Applicant → Prop) : Norm Applicant Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 8 st. 1 tač. d" }
    scope := fun s => others s ∧ d s
    deontic := .permission fun _ granted => granted = true }

/-- Tač. d as printed: 'da mu nije izrečena mjera …' and 'da je ova odluka još na snazi'. -/
def printed (s : Applicant) : Prop := s.measures = [] ∧ ∃ m ∈ s.measures, m.inForce = true

/-- Čl. 8 st. 1 as printed. -/
def rule (others : Applicant → Prop) : Norm Applicant Bool := ruleWith printed others

/-- A decision in force is a decision that was made, so nobody meets tač. d and nobody can be naturalised under čl. 8. -/
theorem defect (others : Applicant → Prop) : DeadRule (rule others) := by
  intro s ⟨_, hnone, m, hm, _⟩
  rw [hnone] at hm
  cases hm

/-- Tač. d as the rulebook words it: no measure that is still in force. -/
def meant (s : Applicant) : Prop := ∀ m ∈ s.measures, m.inForce = false

/-- Control: so read, the point is met by someone whose removal has expired. -/
theorem live_as_meant : ¬ DeadRule (ruleWith meant fun _ => True) :=
  not_deadRule_of_scope (s := ⟨[⟨.removal, false⟩]⟩) ⟨trivial, by intro m hm; cases hm with
    | head => rfl
    | tail _ h => cases h⟩

/-- Control: the first clause alone is met by anyone never expelled; the added second clause kills the rule. -/
theorem live_without_second_clause : ¬ DeadRule (ruleWith (fun s => s.measures = []) fun _ => True) :=
  not_deadRule_of_scope (s := ⟨[]⟩) ⟨trivial, rfl⟩

end BihLaw.Findings.Bih1950
