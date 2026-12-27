import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-3836: notice of the opening or closing of any bank account "u roku od pet dana od dana registracije"

Republika Srpska, Zakon o poreskom postupku Republike Srpske, Službeni glasnik Republike Srpske 78/20, 37/22. Formalized in MH-2580.

* čl. 19 t. 7: "Poreski obveznik ima pravo i obavezu da: … kao pravno lice ili organizacija sa sjedištem u Republici, odnosno kao strano pravno lice ili
  organizacija koji ostvaruju prihode u Republici, u roku od pet dana od dana registracije, obavijesti Poresku upravu o otvaranju ili zatvaranju bilo
  kojeg računa u banci u zemlji ili inostranstvu,"
* čl. 40: a bank may open an account for a taxpayer "samo ako poreski obveznik dostavi dokaz o registraciji u Poreskoj upravi". So accounts at such a bank
  come after registration, and nothing ties them to its first five days.

**The reading** (`Reading`). The defect rests on `taxpayer`: "registracija" is the registration of the taxpayer. Chapter V is called "Postupak registracije
poreskih obveznika" (čl. 28, 35), čl. 40 uses the word so for the very matter of accounts, and čl. 19 t. 1 begins the list with "se registruje u Poreskoj
upravi". The act nowhere speaks of an account being registered, least of all one that is closed. "Bilo kojeg računa" sets no limit in time. Two other readings
are controls, and on both the duty can be met: `account` (the five days run from the opening or closing itself, which the National Assembly probably meant)
and `firstDays` (only accounts opened or closed by the fifth day are meant, against "bilo kojeg").
-/

namespace BihLaw.Findings.Bih3836

open BihLaw

inductive Reading where
  /-- the registration of the taxpayer, any account of its life (the finding's reading) -/
  | taxpayer
  /-- the opening or closing of the account itself -/
  | account
  /-- the registration of the taxpayer, only accounts opened or closed by the fifth day after it -/
  | firstDays
  deriving DecidableEq, Repr

/-- A taxpayer and one opening or closing of an account in its name. -/
structure Situation where
  /-- "pravno lice ili organizacija" -/
  legalPersonOrOrganisation : Bool
  /-- "sa sjedištem u Republici" -/
  seatInRepublic : Bool
  /-- a foreign person "koji ostvaruju prihode u Republici" -/
  foreignWithIncome : Bool
  /-- the day of its registration -/
  registered : Date
  /-- the day the account was opened or closed, at home or abroad -/
  event : Date
  eventValid : event.Valid

/-- The last of the five days, the first day not counted. -/
def deadline : Reading → Situation → Date
  | .account, s => s.event.addDays 5
  | _, s => s.registered.addDays 5

/-- Čl. 19 t. 7 (quoted above). Conditions: a legal person or organisation with its seat in the Republic, or a foreign one with income there. The opening or
closing is part of the situation. Complying (conduct: the day of the notice): by the last of the five days and not before the account was opened or closed,
since the notice is "o otvaranju ili zatvaranju", of what has happened. -/
def notify (r : Reading) : Norm Situation Date :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o poreskom postupku Republike Srpske",
                gazette := "Službeni glasnik Republike Srpske 78/20, 37/22", article := "čl. 19 tač. 7" }
    enacted := 20200813
    scope := fun s => s.legalPersonOrOrganisation = true ∧ (s.seatInRepublic = true ∨ s.foreignWithIncome = true) ∧
      (r = .firstDays → s.event ≤ s.registered.addDays 5)
    deontic := .duty fun s d => s.event ≤ d ∧ d ≤ deadline r s }

/-- A company with its seat in Banja Luka, registered on 1 March 2021, that closes one of its accounts on 2 March 2026. -/
def witness : Situation :=
  { legalPersonOrOrganisation := true, seatInRepublic := true, foreignWithIncome := false,
    registered := ⟨2021, 3, 1⟩, event := ⟨2026, 3, 2⟩, eventValid := by decide }

/-- **The defect.** Čl. 19 t. 7 governs the closing ("zatvaranju bilo kojeg računa"). The five days ended on 6 March 2021 and the closing took place five years
later, so no day of notice is in time. The gap is so long that a rule moving a last day from a holiday to the next working day changes nothing. -/
theorem defect : ImpossibleDuty (notify .taxpayer) := by
  refine (impossibleDuty_iff (n := notify .taxpayer) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, fun h => by cases h⟩, ?_⟩
  intro d ⟨h1, h2⟩
  have h : witness.event ≤ deadline .taxpayer witness := Nat.le_trans h1 h2
  exact absurd h (by decide)

/-- The same for every account opened or closed after the fifth day, whoever the taxpayer is. -/
theorem always_late (s : Situation) (h : s.registered.addDays 5 < s.event) (d : Date) :
    ¬ (s.event ≤ d ∧ d ≤ deadline .taxpayer s) := by
  intro ⟨h1, h2⟩
  have h3 : s.event ≤ s.registered.addDays 5 := Nat.le_trans h1 h2
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h3)

/-! ## The readings not taken -/

/-- Counted from the opening or closing itself, the duty can always be met. -/
theorem account_meetable : ¬ ImpossibleDuty (notify .account) :=
  not_impossibleDuty_of_meetable (n := notify .account) rfl
    fun s _ => ⟨s.event, Nat.le_refl _, Date.le_addDays s.eventValid 5⟩

/-- Limited to accounts opened or closed by the fifth day, too. -/
theorem firstDays_meetable : ¬ ImpossibleDuty (notify .firstDays) :=
  not_impossibleDuty_of_meetable (n := notify .firstDays) rfl
    fun s h => ⟨s.event, Nat.le_refl _, h.1.2.2 rfl⟩

end BihLaw.Findings.Bih3836
