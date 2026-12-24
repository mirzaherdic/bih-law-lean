import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1540: sick pay of a city or municipal attorney in Zapadnohercegovački kanton after 30 days, for an illness caused by pregnancy or childbirth or an occupational disease: 90 % of the previous month's pay (Zakon o pravobraniteljstvu čl. 43 st. 2) vs 100 % (FBiH Zakon o zdravstvenom osiguranju čl. 47 st. 2)

Formalized in MH-1065.

Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj, čl. 43:
* st. 1: the full pay of the previous month 'za prvih 30 dana odsustva sa posla radi bolesti ili ozljede';
* st. 2: 'Pravobranitelj, odnosno njegov zamjenik, ima pravo na naknadu plaće u visini od 90% plaće koju je ostvario za prethodni mjesec
  prije odsustva sa posla zbog bolesti ili ozljede za odsustvo sa posla preko 30 dana.'
* st. 3: 'u punom iznosu … ako je do odsustva sa posla došlo iz razloga ozljede na radu'.
Zakon o plaćama i naknadama korisnika Proračuna ŽZH (14/26) čl. 57 st. 1 d ends these provisions for the cantonal attorney and deputy
from 1. 6. 2026; for the city and municipal ones they stay.

Zakon o zdravstvenom osiguranju (Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22):
* čl. 42 st. 1: insured persons of čl. 19 items 1 to 7 'imaju pravo na nakandu plaće' when 'privremeno spriječeni za rad zbog bolesti ili
  povrede'; čl. 43 st. 1: 'od prvog dana privremene spriječenosti za rad i dok ta spriječenost traje'; čl. 45 st. 1: when there is none.
* čl. 46 st. 1: the base is 'plaća isplaćena osiguraniku za mjesec koji prethodi mjesecu u kojem nastupi slučaj'; st. 2 (no pay in that
  month) and st. 3 (after three months, indexation) give another base.
* čl. 47 st. 2: 'Naknada plaće iznosi 100% od osnovice za naknadu: 1. … zbog povrede na radu ili odoljenja [sic] od profesionalne
  bolesti, 2. … zbog bolesti i komplikacija prouzrokovanih trudnoćom i porođajem, 3. … zbog transplantacije živog tkiva i organa u korist
  druge osobe.'
* čl. 47 st. 3: 'Visinu naknade plaće i najviši iznos naknade plaće koja se isplaćuje na teret kantonalnog zavoda osiguranja utvrđuje
  upravni odbor kantonalnog zavoda osiguranja.'
* čl. 56 st. 1: the employer pays 'na teret svojih sredstava … za prvih 42 dana bolovanja', st. 3: then for the institute's account;
  čl. 58: an injury at work or occupational disease from its own funds until the insured person is fit for work.

Modelling choices.
* Situation: one day of the absence of an attorney or deputy. Conduct: the compensation set, in fening. `basePay` is the pay of the month
  before the absence; the clash needs it to be positive (`percent_clash`).
* **The day.** From day 43 an illness of pregnancy is paid for the institute's account, whose board sets the amount and a ceiling (čl. 47
  st. 3). A set ceiling is an exception here, and the main witness is on day 35, paid by the employer: the full amount is due there
  whatever the board decides. For an occupational disease the employer pays throughout (`conflict_occupational`, day 50).
* **'u visini od 90%'** is read as the amount, not a minimum: st. 1 and 3 give the full pay and st. 2 less than that. Read as a minimum it
  collides with nothing (`no_collision_if_minimum`).
* The donation of tissue or an organ is not used: the donor's absence need not be 'zbog bolesti ili ozljede' (čl. 43 st. 2).
* Čl. 47 st. 1 (at least 80 %, not under the minimum wage) is a floor and is not needed.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1540

inductive Office where
  | cantonal
  | cityOrMunicipal
  deriving Repr, DecidableEq

/-- Why the attorney or deputy is absent. -/
inductive Cause where
  | otherIllnessOrInjury
  | injuryAtWork
  | occupationalDisease
  | pregnancyOrChildbirth
  | donation
  deriving Repr, DecidableEq

/-- A day of absence of an attorney or deputy of the canton. -/
structure Absence where
  office : Office
  /-- The day falls on or after 1. 6. 2026 (14/26 čl. 57). -/
  since2026 : Bool
  /-- The day of the absence, from 1. -/
  day : Nat
  cause : Cause
  /-- Pay of the month before the absence, in fening. -/
  basePay : Nat
  /-- Insured under čl. 19 items 1 to 7. -/
  insured : Bool
  /-- A ground of čl. 45 st. 1 (no right to compensation). -/
  excluded : Bool
  /-- Another base applies: no pay in the previous month, or indexation after three months (čl. 46 st. 2, 3). -/
  otherBase : Bool
  /-- The institute's board has set the amount or a ceiling (čl. 47 st. 3). -/
  boardCeiling : Bool
  deriving Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19", article }

def insuranceSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- Paid for the account of the cantonal institute: after day 42 (čl. 56 st. 1, 3), but never for an injury at work or an occupational
disease (čl. 58). -/
def onInstituteAccount (a : Absence) : Prop :=
  42 < a.day ∧ a.cause ≠ .injuryAtWork ∧ a.cause ≠ .occupationalDisease

/-- čl. 43 st. 3: an injury at work, full pay. -/
def injuryAtWork : Exception Absence :=
  { source := cantonSource "čl. 43 st. 3", holds := fun a => a.cause = .injuryAtWork }

/-- 14/26 čl. 57 st. 1 d: ended for the cantonal attorney and deputy from 1. 6. 2026. -/
def endedForCantonal : Exception Absence :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke",
        gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article := "čl. 57 st. 1" }
    holds := fun a => a.office = .cantonal ∧ a.since2026 = true }

/-- čl. 43 st. 2 (quoted above). Conditions encoded: absence for illness or injury, over 30 days. Exceptions: čl. 43 st. 3, and 14/26
čl. 57. Compliant: 90 % of the pay of the month before. -/
def ninetyPercent : Norm Absence Nat :=
  { source := cantonSource "čl. 43 st. 2"
    enacted := 20071013
    scope := fun a => 30 < a.day ∧ a.cause ≠ .donation
    exceptions := [injuryAtWork, endedForCantonal]
    deontic := .duty fun a amount => 100 * amount = 90 * a.basePay }

/-- čl. 45 st. 1: 'Osiguranik nema pravo na naknadu plaće ako …'. -/
def noRight : Exception Absence :=
  { source := insuranceSource "čl. 45 st. 1", holds := fun a => a.excluded = true }

/-- čl. 47 st. 3: the board's amount or ceiling, for what is paid for the institute's account. -/
def boardSets : Exception Absence :=
  { source := insuranceSource "čl. 47 st. 3", holds := fun a => a.boardCeiling = true ∧ onInstituteAccount a }

/-- čl. 47 st. 2 with čl. 42, 43 st. 1 and 46 st. 1 (quoted above). Conditions encoded: an insured person of čl. 19 items 1 to 7; one of
the causes of items 1 to 3; the base is the pay of the month before. Exceptions: čl. 45 st. 1 and 47 st. 3. Compliant: 100 % of it. -/
def fullPay : Norm Absence Nat :=
  { source := insuranceSource "čl. 47 st. 2"
    scope := fun a => a.insured = true ∧ a.otherBase = false ∧
      (a.cause = .injuryAtWork ∨ a.cause = .occupationalDisease ∨ a.cause = .pregnancyOrChildbirth ∨ a.cause = .donation)
    exceptions := [noRight, boardSets]
    deontic := .duty fun a amount => 100 * amount = 100 * a.basePay }

/-- Witness: a deputy municipal attorney, on the 35th day of absence because of an illness caused by pregnancy, after a month's pay of
2.000 KM. -/
def witness : Absence :=
  { office := .cityOrMunicipal, since2026 := true, day := 35, cause := .pregnancyOrChildbirth, basePay := 200000,
    insured := true, excluded := false, otherBase := false, boardCeiling := true }

theorem canton_applies {a : Absence} (hd : 30 < a.day) (hc : a.cause ≠ .donation) (hi : a.cause ≠ .injuryAtWork)
    (ho : a.office = .cityOrMunicipal) : ninetyPercent.applies a := by
  refine ⟨⟨hd, hc⟩, ?_⟩
  intro e he
  simp only [ninetyPercent, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact hi
  · simp [endedForCantonal, ho]

theorem federal_applies {a : Absence} (hs : fullPay.scope a) (he : a.excluded = false)
    (hb : ¬ (a.boardCeiling = true ∧ onInstituteAccount a)) : fullPay.applies a := by
  refine ⟨hs, ?_⟩
  intro e hm
  simp only [fullPay, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl
  · simp [noRight, he]
  · exact hb

/-- No amount is both 90 % and 100 % of a pay above zero. -/
theorem percent_clash {a : Absence} (hp : 0 < a.basePay) :
    Deontic.Clash ninetyPercent.deontic fullPay.deontic a := by
  intro amount h
  have h1 : 100 * amount = 90 * a.basePay := h.1
  have h2 : 100 * amount = 100 * a.basePay := h.2
  omega

theorem unsettled : ¬ Settled ninetyPercent fullPay ∧ ¬ Settled fullPay ninetyPercent :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- On the 35th day the municipality pays from its own funds: 1.800 KM by the cantonal law, 2.000 KM by the federal one. -/
theorem conflict : GenuineConflict ninetyPercent fullPay :=
  ⟨witness, ⟨canton_applies (by decide) (by decide) (by decide) rfl,
    federal_applies ⟨rfl, rfl, Or.inr (Or.inr (Or.inl rfl))⟩ rfl (fun h => absurd h.2.1 (by decide)),
    percent_clash (by decide)⟩, unsettled⟩

/-- An occupational disease, day 50: still paid by the employer (čl. 58), whatever the institute's board has set. -/
theorem conflict_occupational :
    GenuineConflictAt ninetyPercent fullPay { witness with day := 50, cause := .occupationalDisease } :=
  ⟨⟨canton_applies (by decide) (by decide) (by decide) rfl,
    federal_applies ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩ rfl (fun h => h.2.2.2 rfl),
    percent_clash (by decide)⟩, unsettled⟩

/-- Control: for any other illness or injury the federal rule of 100 % does not apply. -/
theorem no_collision_other_illness (a : Absence) (h : a.cause = .otherIllnessOrInjury) :
    ¬ Collide ninetyPercent fullPay a := by
  intro ⟨_, hf, _⟩
  have := hf.1.2.2
  simp [h] at this

/-- Control: for the cantonal attorney and deputy nothing collides from 1. 6. 2026. -/
theorem no_collision_cantonal (a : Absence) (ho : a.office = .cantonal) (hs : a.since2026 = true) :
    ¬ Collide ninetyPercent fullPay a :=
  not_collide_of_defeated_left ⟨endedForCantonal, by simp [ninetyPercent], ho, hs⟩

/-- Čl. 43 st. 2 read as a minimum. -/
def atLeastNinety : Norm Absence Nat :=
  { ninetyPercent with deontic := .duty fun a amount => 90 * a.basePay ≤ 100 * amount }

/-- Control: on that reading full pay honours both. The finding rests on 'u visini od 90%' being the amount. -/
theorem no_collision_if_minimum (a : Absence) : ¬ Collide atLeastNinety fullPay a := by
  intro ⟨_, _, h⟩
  refine h a.basePay ⟨?_, rfl⟩
  show 90 * a.basePay ≤ 100 * a.basePay
  omega

end BihLaw.Findings.Bih1540
