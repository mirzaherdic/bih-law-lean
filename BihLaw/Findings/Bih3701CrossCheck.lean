import BihLaw.Defects

/-!
# BIH-3701, cross-check (MH-2540)

RS Porodični zakon čl. 316 st. 3: the notary's time limit for delivering a marriage contract to the Central
Register runs from the day the law entered into force, also for contracts concluded later.
Written from the articles and the claim only, before the first formalization was opened.

Days are counted from the day the law entered into force (day 0 = 1 September 2023, čl. 349); a contract concluded
earlier has a negative day.
-/

namespace BihLaw.Findings.Bih3701CrossCheck

def art (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Porodični zakon",
    gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25", article }

/-- A contract and a notary. -/
structure Contract where
  /-- It is a marriage contract (čl. 314 st. 1), the contract čl. 316 st. 1 has stored in the Register. -/
  marriageContract : Bool
  /-- It was concluded before this notary, as a notarial deed (čl. 315 st. 1). -/
  beforeNotary : Bool
  /-- The day it was concluded, from the law's entry into force. -/
  concluded : Int

/-- When the notary delivers the contract to the Register: a day, or never. -/
abbrev Delivery := Option Int

/-- What the duty asks and what can be done. The time limit: 'u roku od 60 dana od dana stupanja na snagu ovog
zakona' (čl. 316 st. 3). What is delivered is the 'bračni ugovor' itself, which exists as such only once it is
concluded 'u formi notarski obrađene isprave' (čl. 315 st. 1); so no delivery comes before the conclusion. -/
def inTime (s : Contract) : Delivery → Prop
  | none => False
  | some d => s.concluded ≤ d ∧ d ≤ 60

/-- Čl. 316 st. 3: 'Notar pred kojim je zaključen ugovor iz stava 1. ovog člana dužan je da u roku od 60 dana od dana
stupanja na snagu ovog zakona dostavi bračni ugovor u Centralni registar bračnih ugovora.' The contract of st. 1 is
any marriage contract: 'Bračni ugovor se u elektronskoj formi pohranjuje u Centralni registar bračnih ugovora'.
Neither paragraph limits it to contracts concluded before the law; those have their own article, čl. 327 st. 2
('Notari pred kojima su zaključeni bračni ugovori prije stupanja na snagu ovog zakona dužni su dostaviti te
ugovore …'), which sets no time limit. No exception was found in the act. -/
def deliver : Norm Contract Delivery :=
  { source := art "čl. 316 st. 3", enacted := 20230901,
    scope := fun s => s.marriageContract = true ∧ s.beforeNotary = true,
    deontic := .duty inTime }

/-- Every marriage contract concluded after the sixtieth day, not only one. -/
theorem impossible_after_60 (s : Contract) (hm : s.marriageContract = true) (hn : s.beforeNotary = true)
    (h : 60 < s.concluded) : ImpossibleDutyAt deliver s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hn⟩, ?_⟩
  intro c hc
  cases c with
  | none => exact hc
  | some d => have h₁ := hc.1; have h₂ := hc.2; omega

/-- Spouses conclude a marriage contract before a notary on 1 September 2026, day 1096. The time for delivering it
ended on day 60, 31 October 2023, before there was a contract to deliver. -/
theorem defect : ImpossibleDuty deliver :=
  ⟨⟨true, true, 1096⟩, impossible_after_60 _ rfl rfl (by decide)⟩

/-- Control: a contract concluded by the sixtieth day can be delivered in time. -/
theorem meetable_by_60 (s : Contract) (h : s.concluded ≤ 60) : ∃ c, inTime s c :=
  ⟨some 60, h, Int.le_refl _⟩

/-- The other reading: st. 3 meant only for contracts from before the law, as the time limit of čl. 327 st. 2. -/
def deliverOldOnly : Norm Contract Delivery :=
  { deliver with scope := fun s => s.marriageContract = true ∧ s.beforeNotary = true ∧ s.concluded < 0 }

/-- Control: on that reading the duty can be met. It needs a limit that čl. 316 does not write, against its
reference to 'ugovor iz stava 1', and would leave nobody bound to deliver the contracts made under the law. -/
theorem old_only_not_impossible : ¬ ImpossibleDuty deliverOldOnly :=
  not_impossibleDuty_of_meetable (compliant := inTime) rfl fun s ha =>
    meetable_by_60 s (by have := ha.1.2.2; omega)

/-- Control: with a time limit from the conclusion of the contract every delivery is possible. -/
theorem repaired_not_impossible :
    ¬ ImpossibleDuty { deliver with
      deontic := .duty fun s (c : Delivery) => ∃ d, c = some d ∧ s.concluded ≤ d ∧ d ≤ s.concluded + 60 } :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨some s.concluded, s.concluded, rfl, by omega, by omega⟩

end BihLaw.Findings.Bih3701CrossCheck
