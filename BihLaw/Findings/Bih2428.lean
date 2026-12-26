import BihLaw.Findings.Bih2426

/-!
# BIH-2428: severe illness of a Posavski police officer: one average net salary, on conditions (Uredba čl. 12) vs two, without them (KU čl. 46 st. 3)

Formalized in MH-1834. Acts, short names and the question 'decree or agreement': `BihLaw/Findings/Bih2426.lean`.

Decree:
* čl. 12 st. 1: 'U slučaju nastanka teške bolesti policijskog službenika ili člana njegove uže obitelji, policijski službenik , ukoliko su sredstva
  predviđena Proračunom Županije Posavske, može, uz prethodnu suglasnost Vlade, ostvariti pravo na jednokratnu novčanu pomoć u visini jedne prosječne neto
  plaće isplaćene u Federaciji Bosne i Hercegovine …'
* čl. 12 st. 2 lists the severe illnesses, 'infakrt (srčani i moždani)' among them.
* čl. 12 st. 3: the officer 'može ostvariti jedanput za vrijeme provedeno na radu u tijelima državne službe u Županiji Posavskoj'.

KU čl. 46 st. 3: 'U slučaju nastanka teške invalidnosti ili teške bolesti uposlenika, isplaćuje se jednokratna novčana pomoć u visini od dvije prosječne neto
plaće isplaćene u Federaciji po posljednjem objavljenom statističkom podatku.' St. 4 gives the same for a member of the immediate family.

Law čl. 101 st. 1 tač. e gives the allowance 'u slučaju teže bolesti policijskog službenika ili člana uže obitelji'; čl. 102 leaves criteria, conditions and
amounts to the Government's bylaw.

Modelling choices.
* `severeIllness` is an illness on the decree's list. KU does not define the words; the witness has one that is on the list, so severe on any reading.
* The decree's conditions (budget, consent, first time) decide whether its sum is paid, so they stand in the amount: one average, or none.
* The scopes are the events the two provisions name. They cross: a family member's illness is in the decree only (KU has it in st. 4), the officer's severe
  disability in KU only. Compared on the officer's illness alone, the scopes are equal and the result is the same (`conflict_illness`).
-/

namespace BihLaw.Findings.Bih2428

open BihLaw BihLaw.Patterns
open BihLaw.Findings.Bih2426 (agreementNorm decreeNorm equalRank unsettled_shared settled_shared)

/-- An event for which a police officer asks for the one-off aid. -/
structure Event where
  /-- The person affected is the officer; otherwise a member of the immediate family. -/
  officer : Bool
  /-- 'nastanak teške bolesti' (decree čl. 12 st. 2) -/
  severeIllness : Bool
  /-- 'nastanak teške invalidnosti' -/
  severeDisability : Bool
  /-- 'sredstva predviđena Proračunom' -/
  budgeted : Bool
  /-- 'prethodna suglasnost Vlade' -/
  consent : Bool
  /-- The officer has already had the aid (decree čl. 12 st. 3). -/
  hadBefore : Bool
  /-- The average net salary in the Federation, as last published, in fening. -/
  federalAverage : Nat
  deriving Repr

/-- What the decree pays: one average if the budget has the money, the Government consents and it is the first time. -/
def decreeAmount (e : Event) : Qty .fening := ⟨if e.budgeted ∧ e.consent ∧ ¬ e.hadBefore then e.federalAverage else 0⟩

def agreementAmount (e : Event) : Qty .fening := ⟨2 * e.federalAverage⟩

/-- Decree čl. 12 st. 1 with st. 2 and 3 (quoted above). Conditions: a severe illness of the officer or a family member. -/
def decree : Norm Event (Qty .fening) :=
  decreeNorm "čl. 12 st. 1" (fun e => e.severeIllness = true) (exactly decreeAmount)

/-- KU čl. 46 st. 3 (quoted above). Conditions: a severe disability or a severe illness of the officer. -/
def agreement : Norm Event (Qty .fening) :=
  agreementNorm "čl. 46 st. 3" (fun e => e.officer = true ∧ (e.severeDisability = true ∨ e.severeIllness = true)) (exactly agreementAmount)

/-- The officer has a heart attack; the budget has the money, the Government consents, and it is the first time. An average of 1.600 KM (illustrative). -/
def witness : Event :=
  { officer := true, severeIllness := true, severeDisability := false, budgeted := true, consent := true, hadBefore := false, federalAverage := 160000 }

theorem not_narrower : ¬ MoreSpecific decree agreement :=
  not_moreSpecific_of (t := { witness with officer := false }) rfl (fun h => by cases h.1)

theorem unsettled : ¬ Settled agreement decree ∧ ¬ Settled decree agreement := unsettled_shared not_narrower

theorem amounts_differ (e : Event) (h : 0 < e.federalAverage) : agreementAmount e ≠ decreeAmount e := by
  apply Qty.ne_of_val_ne
  show 2 * e.federalAverage ≠ if e.budgeted ∧ e.consent ∧ ¬ e.hadBefore then e.federalAverage else 0
  split <;> omega

/-- Every severe illness of the officer, whether or not the decree's conditions are met. -/
theorem collide_always (e : Event) (ho : e.officer = true) (hi : e.severeIllness = true) (h : 0 < e.federalAverage) : Collide agreement decree e :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨ho, Or.inr hi⟩, Norm.applies_of_no_exceptions rfl hi, clash_exactly (amounts_differ e h)⟩

/-- An officer has a heart attack for which every condition of the decree is met: the agreement gives 3.200 KM, the decree 1.600 KM. One aid is paid. The
agreement must accord with the decree, while its clause and later date point to itself: no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement decree :=
  ⟨witness, collide_always witness rfl rfl (by decide), unsettled⟩

/-- The same with both provisions taken on the officer's illness alone. -/
theorem conflict_illness :
    GenuineConflict
      (agreementNorm "čl. 46 st. 3" (fun e : Event => e.officer = true ∧ e.severeIllness = true) (exactly agreementAmount))
      (decreeNorm "čl. 12 st. 1" (fun e : Event => e.officer = true ∧ e.severeIllness = true) (exactly decreeAmount)) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    clash_exactly (amounts_differ _ (by decide))⟩, unsettled_shared fun h => h.2.elim fun _ ht => ht.2 ht.1⟩

/-- Control, the other reading of Zakon o radu čl. 141 st. 1: decree and agreement stand equal, and the agreement prevails. -/
theorem settled_if_equal : Settled agreement (equalRank decree) := settled_shared not_narrower

end BihLaw.Findings.Bih2428
