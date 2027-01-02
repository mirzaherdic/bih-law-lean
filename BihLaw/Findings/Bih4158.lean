import BihLaw.Defects

/-!
# BIH-4158 (rejected): KS Zakon o javnom okupljanju čl. 34, rules for other forms of gathering that aim at financial benefit, is no dead rule

Formalized in MH-3664 (Službene novine Kantona Sarajevo 32/09, 11/11).

* čl. 34: 'Odredbe od člana 17. od člana 24. ovog Zakona, shodno se primjenjuju i na druge oblike javnih okupljanja ako im je cilj ostvarivanje finansijske koristi.'
* čl. 32 st. 1: 'Pod drugim oblicima okupljanja podrazumijevaju se okupljanja kojima je svrha ostvarivanje privrednih, vjerskih, kulturnih, humanitarnih, sportskih, zabavnih i drugih interesa koja nemaju za cilj ostvarivanje prihoda.'
* čl. 25 st. 1: an event is held 'radi ostvarivanja prihoda u okviru registrovane djelatnosti'.

**The reading.** The rule is dead only if every financial benefit is income. The act does not say so, and its words speak against it: it writes 'prihod' in čl. 25 and 32 and another word, 'finansijska korist', in čl. 34; and čl. 32 itself counts 'privredni' interests among
those pursued without aiming at income, so it supposes an economic advantage that is no income. A saving is one. The state customs law uses the word so too: čl. 239 st. 4: interest is charged to prevent 'nezakonitog sticanja finansijske koristi' from a later day of the customs debt,
which is money kept, not earned. This is an inference from the words, not a definition; the other reading is `dead_if_benefit_is_income`.
-/

namespace BihLaw.Findings.Bih4158

open BihLaw

/-- The money side of what a gathering aims at. -/
inductive MoneyAim where
  | none
  /-- money coming in for the organiser: tickets, sales, fees ('prihod') -/
  | income
  /-- money the participants or others keep or are spared -/
  | saving
  deriving Repr, DecidableEq

/-- A public gathering that is neither a peaceful assembly nor a public event. -/
structure Gathering where
  /-- its purpose is an economic, religious, cultural, humanitarian, sports, entertainment or other interest (čl. 32 st. 1) -/
  interest : Bool
  aim : MoneyAim
  deriving Repr

/-- Whether čl. 17 to 24 are applied to it. -/
abbrev Applied := Bool

/-- Čl. 32 st. 1 (quoted above): for an interest, not aiming at income. -/
def OtherForm (s : Gathering) : Prop := s.interest = true ∧ s.aim ≠ .income

/-- 'Cilj ostvarivanje finansijske koristi': income or any other advantage in money. -/
def FinancialBenefit (s : Gathering) : Prop := s.aim ≠ .none

/-- Čl. 34 (quoted above). Conditions: another form of gathering as čl. 32 st. 1 defines it; it aims at financial benefit. Compliant: čl. 17 to 24 are applied. -/
def rule : Norm Gathering Applied :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju",
                gazette := "Službene novine Kantona Sarajevo 32/09, 11/11", article := "čl. 34, čl. 32 st. 1" }
    scope := fun s => OtherForm s ∧ FinancialBenefit s
    deontic := .duty fun _ c => c = true }

/-- Fruit growers of a district meet in a hall to order their boxes together at a lower price. Nobody pays to come in and nothing is sold. -/
def witness : Gathering := { interest := true, aim := .saving }

/-- The witness meets both conditions: an economic interest, no income, and a financial benefit, the money saved. So čl. 34 has cases. -/
theorem not_dead : ¬ DeadRule rule :=
  not_deadRule_of_scope (s := witness) ⟨⟨rfl, fun h => MoneyAim.noConfusion h⟩, fun h => MoneyAim.noConfusion h⟩

/-! ## Control -/

/-- The reading not taken: 'finansijska korist' is another word for 'prihod'. -/
def ruleIfBenefitIsIncome : Norm Gathering Applied := { rule with scope := fun s => OtherForm s ∧ s.aim = .income }

/-- On that reading the rule would be dead. -/
theorem dead_if_benefit_is_income : DeadRule ruleIfBenefitIsIncome := fun _ h => h.1.2 h.2

end BihLaw.Findings.Bih4158
