import BihLaw.Defeasible

/-!
# BIH-1540, second formalization (cross-check, MH-1421)

The conduct is the monthly compensation of pay (in fening) for the absence.

* Canton, čl. 43: st. 1, full pay of the previous month "za prvih 30 dana odsustva sa posla radi bolesti ili ozljede"; st. 2,
  "naknadu plaće u visini od 90% plaće koju je ostvario za prethodni mjesec prije odsustva sa posla zbog bolesti ili
  ozljede za odsustvo sa posla preko 30 dana"; st. 3, the full amount "ako je do odsustva sa posla došlo iz razloga ozljede
  na radu". 'Bolest' has no qualifier, so it includes an occupational disease and a complication of pregnancy. St. 2 fixes
  the amount ('u visini od 90%'), as st. 3 shows by giving the full amount for one cause only.
* Federation, čl. 47 st. 2: "Naknada plaće iznosi 100% od osnovice za naknadu" for a work injury or an occupational disease
  (1), an illness or complication caused by pregnancy and childbirth (2) and a transplantation in favour of another (3). The
  base is "plaća isplaćena osiguraniku za mjesec koji prethodi mjesecu u kojem nastupi slučaj" (čl. 46 st. 1).
* The attorney is insured under čl. 19 tač. 1 (employment) or tač. 3 (appointed to a permanent duty, paid for it), both in
  the list of čl. 42 st. 1.

The cantonal attorney and deputy are left out: since 1. 6. 2026 their pay and allowances are in another law (Zakon o plaćama
i naknadama korisnika Proračuna, 14/26, čl. 57 st. 1 d).

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation.
-/

namespace BihLaw.Findings.Bih1540CrossCheck

open BihLaw

inductive Office where
  | cityOrMunicipalAttorney | cityOrMunicipalDeputy
  | cantonalAttorneyOrDeputy
  | otherInsured
  deriving DecidableEq, Repr

inductive Cause where
  | ordinaryIllness | injuryOffWork | workInjury | occupationalDisease | pregnancyOrChildbirth
  /-- transplantation of tissue or an organ in favour of another (čl. 47 st. 2 tač. 3): no 'bolest ili ozljeda' of čl. 43 -/
  | donation
  /-- isolation, accompanying or nursing another (čl. 42 st. 1 tač. 3 to 5) -/
  | other
  deriving DecidableEq, Repr

structure Situation where
  office : Office
  /-- an insured person of čl. 19 tač. 1 to 7, 16 or 17 (čl. 42 st. 1) -/
  insured : Bool
  /-- the service has not ended (čl. 44 has its own rule) -/
  inService : Bool
  /-- the inability to work is established and lasts (čl. 43, 55) -/
  unable : Bool
  cause : Cause
  /-- day of the absence, from 1 -/
  day : Nat
  /-- pay would be due for the days (čl. 42 st. 2, 3) -/
  payWouldBeDue : Bool
  /-- a ground of čl. 45 -/
  forfeits : Bool
  /-- pay earned for the month before the absence (canton, čl. 43 st. 2) -/
  previousPay : Nat
  /-- the base of čl. 46: the pay for the month before the case arose (st. 1), the average where there was none (st. 2),
  raised under st. 3 after more than three months -/
  base : Nat
  /-- the highest amount at the charge of the cantonal institute, where its board has set one (čl. 47 st. 3) -/
  boardMaximum : Option Nat
  deriving Repr

/-- Compensation for the month, in fening. -/
abbrev Amount := Nat

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19", article }

def health (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- Čl. 43 st. 3: full pay where the absence comes from a work injury ('ozljeda na radu'). -/
def workInjury : Exception Situation := { source := zzh "čl. 43 st. 3", holds := fun s => s.cause = .workInjury }

/-- Čl. 43 st. 2. Conditions: a city or municipal attorney or deputy in service, absent for an illness or injury, for more
than 30 days. Duty: 90 % of the previous month's pay. -/
def ninety : Norm Situation Amount where
  source := zzh "čl. 43 st. 2"
  enacted := 20071013
  scope s := (s.office = .cityOrMunicipalAttorney ∨ s.office = .cityOrMunicipalDeputy) ∧ s.inService = true ∧
    s.unable = true ∧ 30 < s.day ∧
    (s.cause = .ordinaryIllness ∨ s.cause = .injuryOffWork ∨ s.cause = .workInjury ∨ s.cause = .occupationalDisease ∨
      s.cause = .pregnancyOrChildbirth)
  exceptions := [workInjury]
  deontic := .duty fun s c => c * 100 = 90 * s.previousPay

def forfeited : Exception Situation := { source := health "čl. 45", holds := fun s => s.forfeits = true }

/-- Čl. 44: the end of the employment has its own rule. -/
def ended : Exception Situation := { source := health "čl. 44", holds := fun s => s.inService = false }

/-- Čl. 47 st. 3: the board sets the highest amount paid at the institute's charge. Taken in favour of harmony as limiting
the compensation itself wherever a maximum below the base is set. -/
def capped : Exception Situation :=
  { source := health "čl. 47 st. 3", holds := fun s => ∃ m, s.boardMaximum = some m ∧ m < s.base }

/-- Čl. 47 st. 2 with čl. 42, 43 and 46. Conditions: an insured person unable to work for one of the listed causes, with pay
otherwise due. Duty: 100 % of the base, from the first day while the inability lasts. -/
def hundred : Norm Situation Amount where
  source := health "čl. 47 st. 2 tač. 1, 2; čl. 46 st. 1"
  enacted := 0
  scope s := s.insured = true ∧ s.unable = true ∧ s.payWouldBeDue = true ∧
    (s.cause = .workInjury ∨ s.cause = .occupationalDisease ∨ s.cause = .pregnancyOrChildbirth ∨ s.cause = .donation)
  exceptions := [forfeited, ended, capped]
  deontic := .duty fun s c => c = s.base

/-- Two legal orders, and neither text gives way to the other. -/
theorem unsettled : ¬ Settled ninety hundred ∧ ¬ Settled hundred ninety :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both govern and the base is at least the pay of the previous month (it is that pay, or that pay raised under
čl. 46 st. 3), no amount satisfies both. -/
theorem conflict_at {s : Situation} (ha : ninety.applies s) (hb : hundred.applies s) (hle : s.previousPay ≤ s.base)
    (hpos : 0 < s.base) : GenuineConflictAt ninety hundred s := by
  refine ⟨⟨ha, hb, ?_⟩, unsettled⟩
  intro (c : Nat) ⟨h1, h2⟩
  have h1' : @Eq Nat (c * 100) (90 * s.previousPay) := h1
  have h2' : @Eq Nat c s.base := h2
  omega

/-- The 45th day of an absence of a municipal attorney who earned 3.000 KM for the month before. -/
def situation (k : Cause) : Situation :=
  { office := .cityOrMunicipalAttorney, insured := true, inService := true, unable := true, cause := k, day := 45
    payWouldBeDue := true, forfeits := false, previousPay := 300000, base := 300000, boardMaximum := none }

theorem conflict_each {k : Cause} (h : k = .occupationalDisease ∨ k = .pregnancyOrChildbirth) :
    GenuineConflictAt ninety hundred (situation k) := by
  rcases h with rfl | rfl <;>
    exact conflict_at (by simp [Norm.applies, ninety, workInjury, situation])
      (by simp [Norm.applies, hundred, forfeited, ended, capped, situation]) (by decide) (by decide)

/-- Witness: a municipal attorney on the 45th day of an absence for a complication of pregnancy. Čl. 43 st. 2 gives 2.700 KM,
čl. 47 st. 2 tač. 2 gives 3.000 KM. The witness does not depend on whether an occupational disease could count as an 'ozljeda
na radu' (čl. 43 st. 3); `conflict_each` has that case too. -/
theorem conflict : GenuineConflict ninety hundred :=
  ⟨situation .pregnancyOrChildbirth, conflict_each (.inr rfl)⟩

/-- A work injury is no case of the conflict: čl. 43 st. 3 gives the full amount. -/
theorem no_collision_work_injury {s : Situation} (h : s.cause = .workInjury) : ¬ Collide ninety hundred s :=
  not_collide_of_defeated_left ⟨workInjury, by simp [ninety], h⟩

end BihLaw.Findings.Bih1540CrossCheck
