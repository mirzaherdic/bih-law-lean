import BihLaw.Defeasible

/-!
# BIH-3862 (rejected): RS Закон о кривичном поступку: eight days (čl. 46b st. 1) and three days (čl. 224 st. 5) to tell the injured party that no investigation will be conducted

* Čl. 46b st. 1: 'Ако тужилац донесе наредбу о неспровођењу истраге, обустави истрагу, или одустане од кривичног гоњења до потврђивања оптужнице, дужан је да у року од осам дана од дана
  доношења наредбе о томе обавијести оштећеног и поучи оштећеног да може поднијети притужбу главном окружном тужиоцу.'
* Čl. 224 st. 5: 'О неспровођењу истраге, као и о разлозима за то, тужилац ће обавијестити оштећеног и подносиоца пријаве у року од три дана.'

Rejected in MH-97. Both are duties to act within a maximum time, and the shorter meets both: a notice within three days of the order, with the reasons and the instruction on the complaint, honours
čl. 46b and čl. 224 (`met_together`), so no situation makes them collide (`not_genuine`). Čl. 224 st. 5 does not say from when its three days run; whenever that is, on the day of the order or later,
such a notice is in time (`start`).

**The reading not taken.** If čl. 46b gave the prosecutor a right to use all eight days, a notice on the sixth day would be allowed by one and late under the other, and the conditions cross
(`conflict_if_window_is_a_right`). Its words are 'дужан је': it orders, and grants the prosecutor nothing. The two time limits for one notice remain a drafting slip.
-/

namespace BihLaw.Findings.Bih3862

open BihLaw

/-- An article of the code; čl. 46b was added by 15/21, the sentence of čl. 224 st. 5 is of 53/12 (then st. 4). -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- What the prosecutor decided (čl. 46b st. 1). -/
inductive Act where
  /-- 'наредба о неспровођењу истраге' (čl. 224 st. 4) -/
  | noInvestigation
  /-- 'обустави истрагу' -/
  | investigationStopped
  /-- 'одустане од кривичног гоњења до потврђивања оптужнице' -/
  | prosecutionAbandoned
  deriving DecidableEq, Repr

inductive Addressee where
  | injuredParty
  /-- 'подносилац пријаве' who is not the injured party -/
  | reporter
  deriving DecidableEq, Repr

/-- The prosecutor has decided and is to tell one person. -/
structure Situation where
  act : Act
  addressee : Addressee
  /-- the day from which the three days of čl. 224 st. 5 run, counted from the order: it names none -/
  start : Nat
  deriving Repr

/-- The notice given. -/
structure Notice where
  /-- days after the order -/
  day : Nat
  /-- with the reasons -/
  reasons : Bool
  /-- with the instruction on the complaint to the chief district prosecutor -/
  instruction : Bool
  deriving Repr

/-- Čl. 46b st. 1 (quoted above): any of the three acts, the injured party. Within eight days, with the instruction. -/
def eightDays : Norm Situation Notice :=
  { source := law "čl. 46b st. 1"
    scope := fun s => s.addressee = .injuredParty
    deontic := .duty fun _ n => n.day ≤ 8 ∧ n.instruction = true }

/-- Čl. 224 st. 5 (quoted above): the order not to investigate, the injured party or the person who reported. Within three days, with the reasons. -/
def threeDays : Norm Situation Notice :=
  { source := law "čl. 224 st. 5"
    scope := fun s => s.act = .noInvestigation
    deontic := .duty fun s n => n.day ≤ s.start + 3 ∧ n.reasons = true }

/-- A full notice within three days of the order meets both duties in every situation. -/
theorem met_together (s : Situation) (d : Nat) (h : d ≤ 3) :
    (d ≤ 8 ∧ true = true) ∧ (d ≤ s.start + 3 ∧ true = true) :=
  ⟨⟨by omega, rfl⟩, by omega, rfl⟩

/-- **BIH-3862 is no conflict**: the two duties never collide. -/
theorem not_genuine : ¬ GenuineConflict eightDays threeDays :=
  fun ⟨s, ⟨_, _, h⟩, _⟩ => h ⟨3, true, true⟩ (met_together s 3 (Nat.le_refl 3))

/-! ## The reading not taken -/

/-- Čl. 46b st. 1 as a right to wait up to eight days. -/
def mayWait : Norm Situation Notice :=
  { eightDays with deontic := .permission fun _ n => n.day ≤ 8 ∧ n.instruction = true }

/-- An order not to investigate; the three days run from it; the injured party is to be told. -/
def order : Situation := ⟨.noInvestigation, .injuredParty, 0⟩

theorem conflict_if_window_is_a_right : GenuineConflict mayWait threeDays :=
  ⟨order,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ⟨6, true, true⟩, ⟨by decide, rfl⟩,
      fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.investigationStopped, .injuredParty, 0⟩) rfl (fun h => Act.noConfusion h))
      (not_moreSpecific_of (t := ⟨.noInvestigation, .reporter, 0⟩) rfl (fun h => Addressee.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3862
