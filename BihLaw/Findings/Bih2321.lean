import BihLaw.Defects

/-!
# BIH-2321: naturalisation asks that no expulsion or removal was imposed on the applicant 'and that this decision is still in force' (Zakon o državljanstvu BiH čl. 9 st. 1 tač. d)

Formalized in MH-1757 after its FBiH twin BIH-1950. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16).

* Čl. 9 st. 1: 'Stranac koji je podnio zahtjev za sticanje državljanstva BiH može steći državljanstvo naturalizacijom ako ispunjava slijedeće
  uslove: …'
* Tač. d: 'da mu nije izrečena mjera sigurnosti protjerivanja stranaca iz zemlje ili zaštitna mjera udaljivanja stranaca sa teritorije Bosne i
  Hercegovine od strane organa čiji je legalitet uspostavljen Ustavom i da je ova odluka još uvijek na snazi'.

**How the conditions are joined.** Points a to l are cumulative ('ako ispunjava slijedeće uslove', 'i' before tač. l). Inside tač. d two
clauses beginning with 'da' are joined by 'i', each a condition of its own. 'Ova odluka' can only be the decision imposing the measure:
the point names no other. Čl. 12 to 15, which free some applicants from points of čl. 9, never list tač. d.

**What was meant.** That no such measure is in force; on those words the point has cases (`live_as_meant`). The evidence rulebook (7/14, čl. 2) asks
only for proof that no measure was imposed (`live_without_second_clause`); a bylaw cannot cure the law's text.

Modelling choices.
* An applicant is the list of measures imposed on them; a decision can be in force only if it was made, so it is in the list.
* The other eleven points, some with open terms ('dovoljno poznaje', 'prijetnju po sigurnost'), are a parameter `others`: the rule is dead
  whatever they ask and whoever determines them.
-/

namespace BihLaw.Findings.Bih2321

open BihLaw

/-- The two kinds of measure in tač. d. -/
inductive Kind where
  /-- 'mjera sigurnosti protjerivanja stranaca' -/
  | expulsion
  /-- 'zaštitna mjera udaljivanja stranaca' -/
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

/-- Čl. 9 st. 1 with tač. d as `d` and the other points as `others`. Conduct: whether citizenship is granted. -/
def ruleWith (d others : Applicant → Prop) : Norm Applicant Bool :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article := "čl. 9 st. 1 tač. d" }
    scope := fun s => others s ∧ d s
    deontic := .permission fun _ granted => granted = true }

/-- Tač. d as printed: 'da mu nije izrečena mjera …' and 'da je ova odluka još uvijek na snazi'. -/
def printed (s : Applicant) : Prop := s.measures = [] ∧ ∃ m ∈ s.measures, m.inForce = true

/-- Čl. 9 st. 1 as printed. -/
def rule (others : Applicant → Prop) : Norm Applicant Bool := ruleWith printed others

/-- A decision in force is a decision that was made, so nobody meets tač. d and nobody can be naturalised under čl. 9. -/
theorem defect (others : Applicant → Prop) : DeadRule (rule others) := by
  intro s ⟨_, hnone, m, hm, _⟩
  rw [hnone] at hm
  cases hm

/-- Tač. d as it was meant: no measure that is still in force. -/
def meant (s : Applicant) : Prop := ∀ m ∈ s.measures, m.inForce = false

/-- Control: so read, the point is met by someone whose removal has expired. -/
theorem live_as_meant : ¬ DeadRule (ruleWith meant fun _ => True) :=
  not_deadRule_of_scope (s := ⟨[⟨.removal, false⟩]⟩) ⟨trivial, by intro m hm; cases hm with
    | head => rfl
    | tail _ h => cases h⟩

/-- Control: the first clause alone is met by anyone never expelled; the added second clause kills the rule. -/
theorem live_without_second_clause : ¬ DeadRule (ruleWith (fun s => s.measures = []) fun _ => True) :=
  not_deadRule_of_scope (s := ⟨[]⟩) ⟨trivial, rfl⟩

end BihLaw.Findings.Bih2321
