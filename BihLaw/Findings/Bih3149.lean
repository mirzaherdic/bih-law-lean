import BihLaw.Defeasible

/-!
# BIH-3149: foreigner who can support himself or herself from savings: proof only by employment or a constant source of income (RS evidence rulebook 86/14 čl. 6) vs reliable proof of financial resources suffices (Zakon o državljanstvu RS čl. 11 st. 1 tač. z)

Formalized in MH-2174. Zakon o državljanstvu Republike Srpske (59/14); Правилник о начину прибављања доказа … (86/14).

* Law čl. 11 st. 1 tač. z: 'da ima obezbijeđen stalni izvor prihoda u iznosu koji omogućava egzistenciju **ili** da je u stanju da obezbijedi pouzdan dokaz o
  finansijskim izvorima za sopstveno izdržavanje'.
* Rulebook čl. 6: 'Доказ да има обезбијеђен стални извор прихода у износу који омогућава егзистенцију или да је у стању да обезбиједи поуздан доказ о финансијским
  изворима за сопствено издржавање, странац обезбјеђује потврдом о радном односу и висини плате или доказом о другим сталним изворима прихода.'

**The law has two ways, the rulebook proofs of one.** The rulebook repeats both ways and then names the proofs. Both show a constant source of income
(`list_proves_constant_income_only`): 'другим' puts employment among the 'стални извори прихода'. For the second way it names none. The list is closed: two members
joined by 'или', without 'и друго' or 'нарочито'. The state twin is BIH-2351; there the list also names a pension, and employment for an indefinite time.

**The readings not taken.**
* The rulebook, issued to regulate how the proof is obtained (law čl. 11 st. 3), says what 'pouzdan dokaz' is. Then nothing collides
  (`no_collision_if_rulebook_defines_reliable`). But the second way of the law would have no case of its own.
* Savings are an 'other constant source of income', for their interest or for regular withdrawals (`no_collision_if_savings_count_as_income`). Money spent
  down is not income.

**Priority.** A bylaw against the law it executes (its preamble names čl. 11 st. 3, 12 st. 2, 16 and 28 st. 2): ranks differ, neither gives way in its
text. Those articles let the minister regulate 'pribavljanje dokaza' in detail, not change a condition.

Modelling choices.
* An application is seen by the one means of support it relies on. Conduct: whether the body accepts tač. z as met.
* 'Pouzdan dokaz' is an `OpenTerm`; the theorem takes as given that the body finds the bank's proof reliable and the savings enough.
* Refugees and stateless persons are outside: čl. 16 frees them from tač. z.
-/

namespace BihLaw.Findings.Bih3149

open BihLaw

/-- What the applicant lives on and has a paper for. -/
inductive Support where
  /-- 'радни однос' -/
  | employment
  /-- 'други стални извори прихода', a pension among them -/
  | otherConstantIncome
  /-- money in a bank, no income -/
  | savings
  deriving DecidableEq, Repr

structure Application where
  /-- the ground of the application keeps tač. z among its conditions (čl. 11, 13, 17, 28) -/
  conditionZApplies : Bool
  support : Support
  /-- a constant income is large enough to live on -/
  incomeSuffices : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- A constant source of income. -/
def Constant : Support → Prop
  | .savings => False
  | _ => True

/-- The proofs named in rulebook čl. 6. -/
def Listed (p : Support) : Prop := p = .employment ∨ p = .otherConstantIncome

/-- Law tač. z, second way. -/
def reliableProof : OpenTerm Application :=
  { term := "pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje"
    source := law "čl. 11 st. 1 tač. z"
    decidedBy := "the Ministry of Administration and Local Self-Government, which decides on the application (čl. 31 st. 1), under review by the court"
    why := "the law does not say which proof is reliable or how much is enough for one's own support" }

/-- Tač. z, with `reliable` for its second way. Conditions encoded: tač. z applies; a constant income that suffices, or the second way. Allowed: the body
accepts tač. z as met. -/
def twoWaysWith (reliable : Application → Prop) : Norm Application Bool :=
  { source := law "čl. 11 st. 1 tač. z"
    scope := fun s => s.conditionZApplies = true ∧ ((Constant s.support ∧ s.incomeSuffices = true) ∨ reliable s)
    deontic := .permission fun _ accepts => accepts = true }

def twoWays : Norm Application Bool := twoWaysWith reliableProof.Holds

/-- Rulebook čl. 6 (quoted above). Condition encoded: tač. z applies. Compliant: tač. z is accepted only on a listed proof. -/
def listedProofOnly : Norm Application Bool :=
  { source := rulebook "čl. 6"
    scope := fun s => s.conditionZApplies = true
    deontic := .duty fun s accepts => accepts = true → Listed s.support }

/-- A foreigner with permanent residence in Trebinje, without job or pension, and with large savings in a bank. -/
def witness : Application := ⟨true, .savings, false⟩

/-- `witness`: on the bank's proof, found reliable, the law lets the body accept tač. z; the rulebook names no proof the applicant could bring. -/
theorem conflict (h : reliableProof.Holds witness) : GenuineConflict twoWays listedProofOnly :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr h⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl,
      fun hd => by rcases hd rfl with h | h <;> cases h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Every proof on the list is of the law's first way. -/
theorem list_proves_constant_income_only (p : Support) (h : Listed p) : Constant p := by
  rcases h with h | h <;> subst h <;> trivial

/-- Control: if the list says what 'reliable proof' is, nothing collides. -/
theorem no_collision_if_rulebook_defines_reliable (s : Application) :
    ¬ Collide (twoWaysWith fun s => Listed s.support) listedProofOnly s := by
  intro ⟨⟨⟨_, hs⟩, _⟩, _, _, _, hn⟩
  apply hn
  intro _
  rcases hs with ⟨hc, _⟩ | hl
  · cases hp : s.support with
    | employment => exact Or.inl rfl
    | otherConstantIncome => exact Or.inr rfl
    | savings => rw [hp] at hc; exact hc.elim
  · exact hl

/-- Control: nor if the means of support counts as another constant source of income. -/
theorem no_collision_if_savings_count_as_income (s : Application) (h : s.support = .otherConstantIncome) :
    ¬ Collide twoWays listedProofOnly s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr h

end BihLaw.Findings.Bih3149
