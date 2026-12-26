import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2424: supplement for special conditions in the Bosansko-podrinjski Support Unit and counter-sabotage work: always 40 % (decree čl. 9 st. 3) vs at most 30 %, and 10 % more by the minister's decision (police officials law čl. 99 st. 3–4)

Formalized in MH-1833.

Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23; "decree"), čl. 9:
* st. 1: the minister, on the commissioner's proposal and with the Government's consent, decides on the supplement for special conditions, by posts.
* st. 2: it is set 'u iznosu do 30% od osnovne plaće policijskog službenika' and is permanently tied to the post.
* st. 3: 'Izuzetno od stava (1) ovog člana, zbog posebnih okolnosti rada, policijskom službeniku raspoređenom u Jedinici za podršku i policijskom službeniku
  koji radi na poslovima kontradiverzione zaštite pripada dodatak za posebne uvjete rada u iznosu od 40% od osnovne plaće policijskog službenika.'

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21; "ZPS"), čl. 99:
* st. 1: the minister decides on the supplement, on the commissioner's proposal and with the Government's consent.
* st. 3: 'Dodatak za posebne uvjete rada određuje se u iznosu do 30% od osnovne plaće.'
* st. 4: 'U posebnim okolnostima i na prijedlog policijskog komesara, ministar će uz saglasnost Vlade, za pojedina radna mjesta odredit veći dodatak za posebne
  uvjete rada od procenta određenog u skladu sa stavom (3) ovog člana u iznosu od 10% od osnovne plaće policijskog službenika, a koji traje dok traju okolnosti
  zbog kojih je određen.'

**Is the decree the decision of ZPS čl. 99 st. 4?** No.
* St. 4 names who decides (the minister), on whose proposal (the commissioner) and the Government's part (consent). The decree is an act of the Government.
* Decree st. 3 opens 'Izuzetno od stava (1) ovog člana', and st. 1 is the way of the minister's decision: the 40 % is due without one.
* A supplement under st. 4 lasts while the circumstances last. The decree ties the 40 % to nothing that can end.
* The Government's power (ZPS čl. 141 tač. f with čl. 107) names the coefficients and the allowances of čl. 103 and 106, not the supplement of čl. 99.
On the other reading 30 % and 10 % make 40 % and nothing collides (`no_collision_if_decree_is_decision`).

Modelling choices.
* Situation: a police officer of the canton; whether the officer is in the Support Unit or on counter-sabotage work; and whether a decision of the minister under
  st. 4 is in force for the post, a fact of the case.
* Conduct: the supplement set and paid for the post, in basis points of the basic salary. Both acts name one supplement, 'dodatak za posebne uvjete rada'.
* The law's norm is only its limit. That the law leaves the decision to the minister is a further difference and not needed.
* The collective agreement (2/26 čl. 38: up to 30 %, up to 10 % more) is another norm and is left out.
-/

namespace BihLaw.Findings.Bih2424

open BihLaw BihLaw.Patterns

/-- A police officer of the canton. -/
structure Officer where
  /-- 'raspoređen u Jedinici za podršku' -/
  inSupportUnit : Bool
  /-- 'radi na poslovima kontradiverzione zaštite' -/
  onCounterSabotage : Bool
  /-- the minister's decision of ZPS čl. 99 st. 4 on a higher supplement for the officer's post is in force -/
  higherSupplementDecided : Bool
  deriving Repr

/-- Decree čl. 9 st. 3 (quoted above): 40 % of the basic salary.

Conditions encoded: the Support Unit or counter-sabotage work. -/
def decree : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
                act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article := "čl. 9 st. 3" }
    enacted := 20220716
    scope := fun o => o.inSupportUnit = true ∨ o.onCounterSabotage = true
    deontic := exactly fun _ => pct 40 }

/-- What ZPS čl. 99 allows at most: 30 %, and 10 % more where the minister has so decided for the post. -/
def limit (o : Officer) : Qty .basisPoint := if o.higherSupplementDecided then pct 40 else pct 30

/-- ZPS čl. 99 st. 3–4 (quoted above): the supplement is at most the limit.

Conditions: a police officer of the canton (the situation type). -/
def law : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
                act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
                article := "čl. 99 st. 3–4" }
    enacted := 20191113
    scope := fun _ => True
    deontic := atMost limit }

/-- An officer of the Support Unit for whose post the minister has made no decision under st. 4. -/
def witness : Officer := { inSupportUnit := true, onCounterSabotage := false, higherSupplementDecided := false }

/-- The two collide for every such officer without a decision under st. 4. -/
theorem collide_of_no_decision (o : Officer) (h : decree.scope o) (hd : o.higherSupplementDecided = false) : Collide decree law o := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h₁, h₂⟩
  have e : c = pct 40 := h₁
  subst e
  have h₃ : (4000 : Nat) ≤ (limit o).val := h₂
  unfold limit at h₃
  rw [hd] at h₃
  revert h₃
  decide

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An officer of the Support Unit, no decision of the minister under st. 4: the decree gives a supplement of 40 % of the basic salary, the law allows at most
30 %. The decree stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decree law :=
  ⟨witness, collide_of_no_decision witness (Or.inl rfl) rfl, unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decree witness :=
  (superior_beats_posterior (a := law) (b := decree) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl (Or.inl rfl))).2

/-- Control: with the minister's decision in force the law allows 40 % and nothing collides. -/
theorem no_collision_with_decision (o : Officer) (hd : o.higherSupplementDecided = true) : ¬ Collide decree law o := by
  intro ⟨_, _, hc⟩
  refine hc (pct 40) ⟨rfl, ?_⟩
  show (4000 : Nat) ≤ (limit o).val
  unfold limit
  rw [hd]
  decide

/-- The reading not taken: the decree is itself the decision of st. 4 for these posts, so the limit is 40 %. -/
def lawDecreeAsDecision : Norm Officer (Qty .basisPoint) :=
  { law with deontic := atMost fun _ => pct 40 }

theorem no_collision_if_decree_is_decision (o : Officer) : ¬ Collide decree lawDecreeAsDecision o :=
  fun ⟨_, _, hc⟩ => hc (pct 40) ⟨rfl, Nat.le_refl 4000⟩

end BihLaw.Findings.Bih2424
