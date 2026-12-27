import BihLaw.Defects

/-!
# BIH-3701: a marriage contract concluded later than 60 days after the law entered into force (RS Porodični zakon čl. 316 st. 3)

Porodični zakon (Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25). Formalized in MH-2458.

* Čl. 316 st. 1: 'Bračni ugovor se u elektronskoj formi pohranjuje u Centralni registar bračnih ugovora, koji vodi Notarska komora Republike Srpske.'
* Čl. 316 st. 3: 'Notar pred kojim je zaključen ugovor iz stava 1. ovog člana dužan je da u roku od 60 dana od dana stupanja na snagu ovog zakona dostavi bračni ugovor u Centralni registar
  bračnih ugovora.'
* Čl. 315 st. 1: 'Bračni ugovor zaključuje se u formi notarski obrađene isprave'. So there is no contract to deliver before the notary has drawn up the deed.
* Čl. 349: the law 'stupa na snagu 1. septembra 2023. godine'.

Modelling choices.
* Days are counted from 1 September 2023 (day 0), so the 60 days end on day 60.
* The condition of the duty: a marriage contract concluded before the notary. 'Ugovor iz stava 1.' is any marriage contract: st. 1 makes no difference by date.
* Complying: the contract reaches the register at the earliest on the day it is concluded and at the latest on day 60.

**The readings not taken.** (1) St. 3 may be meant only for contracts that existed when the law entered into force (`possible_if_only_existing`). Those have their own article, čl. 327
st. 2, without a time limit; st. 3 speaks of the contracts of st. 1, and on this reading no article would tell the notary to deliver a new contract. (2) The words may be corrected to 60 days
from the conclusion (`possible_if_from_conclusion`). That is probably what was meant, but the text names another day.
-/

namespace BihLaw.Findings.Bih3701

/-- A marriage contract. -/
structure Contract where
  /-- concluded before the notary who is to deliver it, in the form of čl. 315 st. 1 -/
  beforeNotary : Bool
  /-- the day of conclusion, counted from the law's entry into force; negative for an earlier contract -/
  concluded : Int

/-- Čl. 316 st. 3. The conduct is the day on which the contract reaches the register. -/
def deliver : Norm Contract Int :=
  { source := { jurisdiction := .rs, rank := .law, act := "Porodični zakon",
                gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25", article := "čl. 316 st. 3" }
    enacted := 20230901
    scope := fun s => s.beforeNotary = true
    deontic := .duty fun s day => s.concluded ≤ day ∧ day ≤ 60 }

/-- The duty is impossible for exactly the contracts concluded after the 60 days. -/
theorem impossible_iff (s : Contract) : ImpossibleDutyAt deliver s ↔ s.beforeNotary = true ∧ 60 < s.concluded := by
  constructor
  · intro ⟨ha, hu⟩
    refine ⟨ha.1, Int.not_le.1 fun h => hu s.concluded ⟨Int.le_refl _, h⟩⟩
  · intro ⟨ha, h⟩
    refine ⟨Norm.applies_of_no_exceptions rfl ha, fun day hd => ?_⟩
    have h1 : s.concluded ≤ day := hd.1
    have h2 : day ≤ 60 := hd.2
    omega

/-- A contract concluded three years after the law entered into force. -/
def witness : Contract := { beforeNotary := true, concluded := 1096 }

/-- **The defect.** Two spouses conclude a marriage contract in September 2026. The notary was to deliver it by the end of October 2023, before it existed. -/
theorem defect : ImpossibleDuty deliver :=
  ⟨witness, (impossible_iff witness).2 ⟨rfl, by decide⟩⟩

/-! ## The readings not taken -/

/-- St. 3 if it covered only contracts concluded before the law entered into force. -/
def deliverExisting : Norm Contract Int :=
  { deliver with scope := fun s => s.beforeNotary = true ∧ s.concluded < 0 }

theorem possible_if_only_existing : ¬ ImpossibleDuty deliverExisting :=
  not_impossibleDuty_of_meetable rfl fun s h => ⟨0, Int.le_of_lt h.1.2, by decide⟩

/-- St. 3 if the 60 days ran from the conclusion of the contract. -/
def deliverFromConclusion : Norm Contract Int :=
  { deliver with deontic := .duty fun s day => s.concluded ≤ day ∧ day ≤ s.concluded + 60 }

theorem possible_if_from_conclusion : ¬ ImpossibleDuty deliverFromConclusion :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨s.concluded, Int.le_refl _, by omega⟩

end BihLaw.Findings.Bih3701
