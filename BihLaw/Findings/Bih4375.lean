import BihLaw.Defects

/-!
# BIH-4375 (rejected): the fine for a family that takes important measures on a child without consent, 'u skladu s članom 41. Zakona', has cases although čl. 41 was deleted

`dead_rule`, refuted. Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom ("the Law"): 10/05 (consolidated text), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26. Decided in MH-3778.

* Čl. 186 st. 2, second sentence: 'Novčanom kaznom u iznosu od 200,00 do 500,00 KM kaznit će se porodica u koju je dijete smješteno ako bez saglasnosti roditelja, usvojitelja ili organa starateljstva poduzme važnije mjere u pogledu
  tretmana djeteta, u skladu s članom 41. Zakona.'
* 3/18 čl. 1 deleted čl. 41.

**The reading.** The sentence itself names the offender, the act and the consent that is missing. The reference adds no condition: an offence is not committed 'in accordance with' an article. It is unlike čl. 184 and čl. 186 st. 1
(BIH-4374, 4373), where the cited article alone says which family is unsuitable and who sets the amount.
An inference, no clause. What supports it: the former text, on the page the corpus took the 10/05 text from, had the ban on important measures without consent in čl. 42; čl. 41 was on the written consent to the placement. So čl. 41 did
not describe the punished act before the deletion either. The theorem does not use that text.

The item also has cases if the reference goes with the consent (`live_if_reference_to_consent`): no consent can then be one under čl. 41, so every important measure is taken without it. Only if the measures must be ones čl. 41 describes is
the rule dead (`dead_if_measures_of_article`).
-/

namespace BihLaw.Findings.Bih4375

open BihLaw

/-- Something a family does with a child since 25 April 2018. -/
structure Measure where
  /-- the child was placed in this family -/
  childPlaced : Bool
  /-- 'važnije mjere u pogledu tretmana djeteta' -/
  important : Bool
  /-- a parent, adoptive parent or the guardianship authority consented -/
  consent : Bool
  deriving DecidableEq, Repr

/-- A provision, as the list of the rules it states on measures or on consent. -/
abbrev Provision := List (Measure → Prop)

/-- Čl. 41 since 3/18: '(brisano)'. -/
def article41 : Provision := []

/-- Čl. 186 st. 2, second sentence, with `M` for the measures meant and `K` for the consent that counts. Conditions: a family in which a child was placed; an important measure; without consent. Conduct: whether a fine is imposed. -/
def itemWith (M K : Measure → Prop) : Norm Measure Bool :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
        gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
        article := "čl. 186 st. 2" }
    scope := fun s => s.childPlaced = true ∧ s.important = true ∧ M s ∧ ¬ K s
    deontic := .duty fun _ fined => fined = true }

/-- The item as read: the sentence describes the whole act. -/
def item : Norm Measure Bool := itemWith (fun _ => True) (fun s => s.consent = true)

/-- The family has the child moved to another school and asks nobody. -/
def witness : Measure := ⟨true, true, false⟩

/-- **No dead rule**: the family of the witness commits the offence. -/
theorem not_dead : ¬ DeadRule item :=
  not_deadRule_of_scope (s := witness) ⟨rfl, rfl, trivial, Bool.false_ne_true⟩

/-- The same if only consent under čl. 41 counts. -/
theorem live_if_reference_to_consent :
    ¬ DeadRule (itemWith (fun _ => True) fun s => s.consent = true ∧ ∃ r ∈ article41, r s) :=
  not_deadRule_of_scope (s := witness) ⟨rfl, rfl, trivial, fun h => Bool.false_ne_true h.1⟩

/-- Control, the reading not taken: if the measure must be one that čl. 41 describes, the rule is dead. -/
theorem dead_if_measures_of_article :
    DeadRule (itemWith (fun s => ∃ r ∈ article41, r s) fun s => s.consent = true) :=
  fun _ ⟨_, _, ⟨_, h, _⟩, _⟩ => nomatch h

end BihLaw.Findings.Bih4375
