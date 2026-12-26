import BihLaw.Defeasible

/-!
# BIH-2351: foreigner who can support himself or herself from savings: proof only by a constant source of income (state evidence rulebook 7/14 čl. 6) vs reliable proof of financial resources suffices (Zakon o državljanstvu BiH čl. 9 st. 1 tač. i)

Formalized in MH-1771. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16); Pravilnik o preciziranju dokaza … (7/14).

* Law čl. 9 st. 1 tač. i: 'da ima osiguran stalni izvor prihoda u iznosu koji omogućava egzistenciju **ili** da je u stanju da osigura pouzdan dokaz o
  finansijskim izvorima za sopstveno izdržavanje'.
* Rulebook čl. 6: 'Dokaz da ima osiguran stalni izvor prihoda u iznosu koji omogućava egzistenciju ili da je u stanju da osigura pouzdan dokaz o
  finansijskim izvorima za sopstveno izdržavanje, stranac osigurava potvrdom o radnom odnosu na neodređeno vrijeme i visini plaće, ili dokazom o
  visini penzije, ili dokazom o drugim stalnim izvorima prihoda.'

**The law has two ways, the rulebook proofs of one.** The rulebook repeats both ways and then names the proofs. All three show a constant source of
income (`list_proves_constant_income_only`): 'drugim' puts employment and pension among the 'stalni izvori prihoda'. For the second way, resources
without a constant income, it names none. The list is closed: three members joined by 'ili', without 'i drugo' or 'naročito'.

**The readings not taken.**
* The rulebook, issued to specify the proof (law čl. 49), says what 'pouzdan dokaz' is. Then savings are no reliable proof and nothing collides
  (`no_collision_if_rulebook_defines_reliable`). But the second way of the law would then have no case of its own, and to specify the proof of a
  condition is not to remove one of its alternatives.
* Savings are an 'other constant source of income', for their interest or for regular withdrawals (`no_collision_if_savings_count_as_income`). Money
  spent down is not income.

**Priority.** A bylaw against the law it executes; neither gives way in its text.

Modelling choices.
* An application is seen by the one means of support it relies on. Conduct: whether the body accepts tač. i as met.
* 'Pouzdan dokaz' is an `OpenTerm`; the theorem takes as given that the body finds the bank's proof reliable and the savings enough.
* Refugees and stateless persons are outside: čl. 12 frees them from tač. i.
-/

namespace BihLaw.Findings.Bih2351

open BihLaw

/-- What the applicant lives on and has a paper for. -/
inductive Support where
  /-- 'radni odnos na neodređeno vrijeme' -/
  | permanentJob
  | pension
  /-- 'drugi stalni izvori prihoda' -/
  | otherConstantIncome
  /-- money in a bank, no income -/
  | savings
  deriving DecidableEq, Repr

structure Application where
  /-- the ground of the application keeps tač. i among its conditions -/
  conditionIApplies : Bool
  support : Support
  /-- a constant income is large enough to live on -/
  incomeSuffices : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva Bosne i Hercegovine naturalizacijom i olakšanom naturalizacijom",
    gazette := "Službeni glasnik BiH 7/14", article }

/-- A constant source of income. -/
def Constant : Support → Prop
  | .savings => False
  | _ => True

/-- The proofs named in rulebook čl. 6. -/
def Listed (p : Support) : Prop := p = .permanentJob ∨ p = .pension ∨ p = .otherConstantIncome

/-- Law čl. 9 st. 1 tač. i, second way. -/
def reliableProof : OpenTerm Application :=
  { term := "pouzdan dokaz o finansijskim izvorima za sopstveno izdržavanje"
    source := law "čl. 9 st. 1 tač. i"
    decidedBy := "the entity authority that decides on the application (čl. 31 st. 2), with the Ministry of Civil Affairs (čl. 32), under review by the court"
    why := "the law does not say which proof is reliable or how much is enough for one's own support" }

/-- Tač. i, with `reliable` for its second way. Conditions encoded: tač. i applies; a constant income that suffices, or the second way.
Allowed: the body accepts tač. i as met. -/
def twoWaysWith (reliable : Application → Prop) : Norm Application Bool :=
  { source := law "čl. 9 st. 1 tač. i"
    scope := fun s => s.conditionIApplies = true ∧ ((Constant s.support ∧ s.incomeSuffices = true) ∨ reliable s)
    deontic := .permission fun _ accepts => accepts = true }

def twoWays : Norm Application Bool := twoWaysWith reliableProof.Holds

/-- Rulebook čl. 6 (quoted above). Condition encoded: tač. i applies. Compliant: tač. i is accepted only on a listed proof. -/
def listedProofOnly : Norm Application Bool :=
  { source := rulebook "čl. 6"
    scope := fun s => s.conditionIApplies = true
    deontic := .duty fun s accepts => accepts = true → Listed s.support }

/-- A foreigner with permanent residence in Tuzla, without job or pension, and with large savings in a bank. -/
def witness : Application := ⟨true, .savings, false⟩

/-- `witness`: on the bank's proof, found reliable, the law lets the body accept tač. i; the rulebook names no proof they could bring. -/
theorem conflict (h : reliableProof.Holds witness) : GenuineConflict twoWays listedProofOnly :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr h⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl,
      fun hd => by rcases hd rfl with h | h | h <;> cases h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Every proof on the list is of the law's first way. -/
theorem list_proves_constant_income_only (p : Support) (h : Listed p) : Constant p := by
  rcases h with h | h | h <;> subst h <;> trivial

/-- Control: if the list says what 'reliable proof' is, nothing collides. -/
theorem no_collision_if_rulebook_defines_reliable (s : Application) :
    ¬ Collide (twoWaysWith fun s => Listed s.support) listedProofOnly s := by
  intro ⟨⟨⟨_, hs⟩, _⟩, _, _, _, hn⟩
  apply hn
  intro _
  rcases hs with ⟨hc, _⟩ | hl
  · cases hp : s.support with
    | permanentJob => exact Or.inl rfl
    | pension => exact Or.inr (Or.inl rfl)
    | otherConstantIncome => exact Or.inr (Or.inr rfl)
    | savings => rw [hp] at hc; exact hc.elim
  · exact hl

/-- Control: nor if the means of support counts as another constant source of income. -/
theorem no_collision_if_savings_count_as_income (s : Application) (h : s.support = .otherConstantIncome) :
    ¬ Collide twoWays listedProofOnly s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr (Or.inr h)

end BihLaw.Findings.Bih2351
