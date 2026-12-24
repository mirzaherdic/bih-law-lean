import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1544: supplement of a Kanton Sarajevo police officer for special conditions: 45 % for every other officer (KU čl. 30 st. 1 tač. b) vs up to 30 %, and 10 % more for single posts (KS 25/06 čl. 87 st. 3–4)

Formalized in MH-1070.

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26; "KU"), čl. 30:
* st. 1: 'Zbog prirode poslova koje obavljaju, njihove složenosti, rizika, odgovornosti, … policijski službenici imaju pravo na poseban dodatak na
  platu utvrđen od njihove osnovne plate, i to: a) 50% - … raspoređeni u Sektor kriminalističke policije i unutrašnje organizacione jedinice u
  sastavu navedenog sektora i … u Specijalnu policijsku jedinicu, izuzev rukovodioca …; b) 45% - policijski službenici koji su rješenjem
  raspoređeni u odjeljenja kriminalističke policije policijskih uprava, …, policijski komesar i rukovodioci … i ostali policijski službenici.'
* st. 2: 'Dodaci iz stava (1) ovog člana međusobno se isključuju.'

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 25/06, 4/08; "25/06"), čl. 87:
* st. 1: 'Zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima, ministar na prijedlog policijskog
  komesara odlučuje o trajnom određenom dodatku za posebne uvjete rada na takvim radnim mjestima.'
* st. 3: 'Dodatak za posebne uvjete rada iznosi do 30% od osnovne plaće.'
* st. 4: 'Uz dodatak iz stava 3. ovog člana, u posebnim okolnostima i na prijedlog policijskog komesara, ministar će odrediti veći trajni dodatak za
  pojedina radna mjesta. Taj dodatak iznosi 10% od osnovne plaće.'

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; "38/18"): čl. 95 st. 1–2 (every
officer works under special conditions because of the nature, complexity, risk and responsibility of the work, and has the supplement 'u skladu sa
zakonom iz člana 92. ovog zakona'); čl. 133 st. 2 (čl. 84–96 of 25/06 go on applying until that law); čl. 93 (collective agreements apply 'ukoliko nije
drugačije određeno ovim zakonom').

**One supplement.** Both name the same ground (risk, responsibility, complexity, the nature of the work) and the same base (the basic salary). 38/18
čl. 95 speaks of one 'poseban dodatak' and sends it to the pay law. The agreement's supplement is therefore not a second one beside the law's.

**The two clauses.** KU čl. 3 st. 3 (the most favourable right) and 38/18 čl. 93 are decided as in BIH-1543: neither settles the pair. Read as an
exception, čl. 93 would remove it (`not_genuine_if_excluded`).

Modelling choices.
* Situation: a police officer of the canton and a salary for work between 1. 1. 2026 and 31. 12. 2027 (KU čl. 81).
* Conduct: the supplement for special conditions paid, in basis points of the basic salary.
* The law's norm is only the limit. That the minister decides, by posts, is a further difference and not needed. The 10 % of st. 4 is granted by a
  decision, so whether there is one is a fact of the situation.
-/

namespace BihLaw.Findings.Bih1544

open BihLaw BihLaw.Patterns

/-- A police officer of Kanton Sarajevo paid for work in the period of KU čl. 81. -/
structure Officer where
  /-- assigned to the Sektor kriminalističke policije, a unit within it, or the Specijalna policijska jedinica -/
  inUnitsOfPointA : Bool
  /-- the head of that sector, of a unit within it or of the Specijalna policijska jedinica ('izuzev rukovodioca …') -/
  headOfSuchUnit : Bool
  /-- the minister has set the 'veći trajni dodatak' of 25/06 čl. 87 st. 4 for the officer's post -/
  higherSupplementDecided : Bool
  deriving Repr

def lawAct : String := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"

/-- KU čl. 30 st. 1 tač. b (quoted above): 45 % of the basic salary.

Conditions: an officer who does not have the 50 % of tač. a ('ostali policijski službenici', and the heads tač. a leaves out; st. 2). -/
def agreement : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .bylaw,
                act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 13/26", article := "čl. 30 st. 1 tač. b" }
    enacted := 20260325
    scope := fun o => ¬ (o.inUnitsOfPointA = true ∧ o.headOfSuchUnit = false)
    overrides := fun src => src.act = lawAct
    deontic := exactly fun _ => pct 45 }

/-- What 25/06 čl. 87 allows at most: 30 %, and 10 % more where the minister has so decided for the post. -/
def limit (o : Officer) : Qty .basisPoint := if o.higherSupplementDecided then pct 40 else pct 30

/-- 25/06 čl. 87 st. 3–4, kept applied by 38/18 čl. 133 st. 2 (quoted above): the supplement is at most the limit.

Conditions: a police officer of the canton (the situation type; 38/18 čl. 95 st. 1 counts every officer's work as such). -/
def law : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := lawAct,
                gazette := "Službene novine Kantona Sarajevo 25/06, 4/08", article := "čl. 87 st. 3–4" }
    enacted := 20180921
    scope := fun _ => True
    deontic := atMost limit }

/-- A patrol officer outside the units of tač. a, whose post even has the higher supplement of st. 4. -/
def witness : Officer := { inUnitsOfPointA := false, headOfSuchUnit := false, higherSupplementDecided := true }

/-- Every officer of tač. b is a case of the collision: 45 % is above 30 % and above 40 %. -/
theorem collide_all (o : Officer) (h : agreement.scope o) : Collide agreement law o := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h₁, h₂⟩
  have e : c = pct 45 := h₁
  subst e
  have h₃ : (4500 : Nat) ≤ (limit o).val := h₂
  unfold limit at h₃
  cases hb : o.higherSupplementDecided <;> rw [hb] at h₃ <;> revert h₃ <;> decide

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A patrol officer: the agreement gives a supplement of 45 % of the basic salary; the law allows 30 %, or 40 % where the minister has raised it for
the post. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_all witness (by simp [agreement, witness]), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial)
    (Norm.applies_of_no_exceptions rfl (by simp [agreement, witness]))).2

/-- Control, the other reading of 38/18 čl. 93: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm Officer (Qty .basisPoint) :=
  { agreement with exceptions := [
      { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
                    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article := "čl. 93" }
        holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih1544
