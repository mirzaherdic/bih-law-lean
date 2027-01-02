import BihLaw.Defeasible

/-!
# BIH-2973: yearly increase of an early pension of a veteran when wages grow faster than prices: at most the inflation of the previous year (FBiH ZPP čl. 16 st. 7) vs as the pension insurance law adjusts (ZPP čl. 16a)

Formalized in MH-3082. "ZPP": Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata (41/13, 90/17, 29/22, 6/26). "PIO": Zakon o penzijskom i invalidskom
osiguranju (13/18 to 6/26).

* ZPP čl. 16 st. 7 (41/13): 'Nivo godišnjeg povećanja individualnih penzija prema ovom zakonu neće premašiti stopu inflacije mjerene indeksom potrošačkih cijena iz prethodne godine, uzimajući u obzir
  da iznos pojedinačnih penzija ne može biti manji od najniže penzije … dok će biti ostavljena mogućnost upotrebe obračunskih koeficijenata kako bi se garantiralo da se iznos planiran budžetom … neće premašiti'
* ZPP čl. 16a (29/22): 'Korisnicima prava iz ovog Zakona penzije se usklađuju i povećavaju svake godine prema odredbama Zakona o penzijskom i invalidskom osiguranju.'
* PIO čl. 79 st. 1 (6/26): twice a year, on 1 January and 1 July, by 60 % of the growth of prices and 40 % of that of gross wages where prices grew more or the same, by 40 % and 60 % where wages grew more.
  St. 4: on 1 January 2026 by the rates 'ostvarenih u prethodnoj godini u odnosu na godinu koja joj prethodi'. St. 6: pensions first obtained in a year are not adjusted in it.

**The situation** is the year 2026. St. 4 then measures the same year as the ceiling, so the two figures are on one base. Growth is not negative (st. 3 has no adjustment otherwise).

**Priority.** One act, and both provisions are on the yearly increase of every pension under it: `unsettled_within_act`. A pension lifted to the lowest one is an exception of the ceiling, a pension first
obtained in the year one of the adjustment.

**Readings not taken**, each of which no words exclude:
* st. 7 speaks to the planning of the budget, not to the single adjustment (`no_collision_if_plan_only`). It names 'individualnih penzija' and their yearly increase.
* čl. 16a brings in the PIO only within the ceiling (`no_collision_if_within_ceiling`), as čl. 22 applies the PIO where it is not contrary to this law. Čl. 22 is about matters this law does not
  regulate; čl. 16a regulates this one itself.
* čl. 16a, written nine years later, displaced the ceiling (`settled_if_amendment_later`). Provisions of one act are not ordered by date, and 29/22 left st. 7 as it was.
-/

namespace BihLaw.Findings.Bih2973

open BihLaw

/-- A pension under the ZPP and the figures of 2026. Growth in hundredths of a percent. -/
structure Pension where
  /-- a pension under the ZPP -/
  underLaw : Bool
  /-- first obtained in 2026 (PIO čl. 79 st. 6) -/
  obtainedThisYear : Bool
  /-- its amount is lifted to the lowest pension (ZPP čl. 16 st. 7, second limb) -/
  liftedToLowest : Bool
  /-- growth of consumer prices, 2025 over 2024: also 'inflacija … iz prethodne godine' -/
  prices : Nat
  /-- growth of gross wages, 2025 over 2024 -/
  wages : Nat
  /-- growth of prices and wages from half-year to half-year, for 1 July 2026 -/
  julyPrices : Nat
  julyWages : Nat
  deriving DecidableEq, Repr

/-- The increases made, in fifths of a hundredth of a percent, so that 40 % and 60 % stay whole numbers, and the level planned in the budget. The two are added; compounded the yearly increase is
higher still. -/
structure Increase where
  january : Nat
  july : Nat
  planned : Nat
  deriving DecidableEq, Repr

/-- PIO čl. 79 st. 1, in fifths of a hundredth of a percent. -/
def rate (p w : Nat) : Nat := if p < w then 2 * p + 3 * w else 3 * p + 2 * w

def act : String := "Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata"

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := act, gazette := "Službene novine Federacije BiH 41/13, 90/17, 29/22, 6/26", article }

/-- ZPP čl. 16 st. 7 (quoted above). Condition: a pension under the ZPP; exception: one lifted to the lowest pension. Compliant: the increases of the year stay within the inflation. -/
def ceiling : Norm Pension Increase :=
  { source := src "čl. 16 st. 7"
    enacted := 20130530
    scope := fun s => s.underLaw = true
    exceptions := [{ source := src "čl. 16 st. 7", holds := fun s => s.liftedToLowest = true }]
    deontic := .duty fun s c => c.january + c.july ≤ 5 * s.prices }

/-- ZPP čl. 16a with PIO čl. 79 st. 1, 4 (quoted above). Condition: a pension under the ZPP; exception: PIO čl. 79 st. 6. Compliant: both adjustments at the rate of the PIO.
`enacted` is the day 29/22 was published (14 April 2022); its day of entry into force was not read. Only the control `settled_if_amendment_later` uses it, and it is later than 2013 either way. -/
def adjustment : Norm Pension Increase :=
  { source := src "čl. 16a"
    enacted := 20220414
    scope := fun s => s.underLaw = true
    exceptions := [{ source := { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
                                 gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article := "čl. 79 st. 6" },
                     holds := fun s => s.obtainedThisYear = true }]
    deontic := .duty fun s c => c.january = rate s.prices s.wages ∧ c.july = rate s.julyPrices s.julyWages }

/-- Prices grew by 2 %, wages by 10 %; nothing changed in the next half-year. -/
def witness : Pension :=
  { underLaw := true, obtainedThisYear := false, liftedToLowest := false, prices := 200, wages := 1000, julyPrices := 0, julyWages := 0 }

/-- In every such year in which wages grew more than prices the two collide. -/
theorem collide_of_wages (s : Pension) (hl : s.underLaw = true) (ho : s.obtainedThisYear = false) (hm : s.liftedToLowest = false) (h : s.prices < s.wages) :
    Collide ceiling adjustment s := by
  refine ⟨⟨hl, ?_⟩, ⟨hl, ?_⟩, ?_⟩
  · intro e he hh
    cases List.mem_singleton.1 he
    exact Bool.noConfusion (hm.symm.trans hh)
  · intro e he hh
    cases List.mem_singleton.1 he
    exact Bool.noConfusion (ho.symm.trans hh)
  · intro c ⟨h1, h2, _⟩
    have h1' : c.january + c.july ≤ 5 * s.prices := h1
    simp only [rate, h, if_true] at h2
    omega

/-- The witness in words: a former brigadier (coefficient 2,4) has drawn a pension under this law since 2014, well above the lowest one. In 2025 prices grew by 2 % and gross wages by 10 %. On 1 January 2026 čl. 16a has the
institute raise the pension by 0,4 × 2 + 0,6 × 10 = 6,8 %; čl. 16 st. 7 forbids more than 2 % for the year. One law, the same pensions, no clause: no rule decides. -/
theorem conflict : GenuineConflict ceiling adjustment :=
  ⟨witness, collide_of_wages witness rfl rfl rfl (by decide),
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken, and a control -/

/-- The ceiling as a rule for the budget plan only. -/
def planCeiling : Norm Pension Increase :=
  { ceiling with deontic := .duty fun s c => c.planned ≤ 5 * s.prices }

theorem no_collision_if_plan_only (s : Pension) : ¬ Collide planCeiling adjustment s :=
  fun ⟨_, _, h⟩ => h ⟨rate s.prices s.wages, rate s.julyPrices s.julyWages, 0⟩ ⟨Nat.zero_le _, rfl, rfl⟩

/-- Čl. 16a within the ceiling: as the PIO adjusts, or up to the ceiling where that is less. -/
def adjustmentWithin : Norm Pension Increase :=
  { adjustment with
    deontic := .duty fun s c => c.january = min (rate s.prices s.wages) (5 * s.prices) ∧
      c.july = min (rate s.julyPrices s.julyWages) (5 * s.prices - c.january) }

theorem no_collision_if_within_ceiling (s : Pension) : ¬ Collide ceiling adjustmentWithin s := by
  intro ⟨_, _, h⟩
  refine h ⟨min (rate s.prices s.wages) (5 * s.prices), min (rate s.julyPrices s.julyWages) (5 * s.prices - min (rate s.prices s.wages) (5 * s.prices)), 0⟩ ⟨?_, rfl, rfl⟩
  show min (rate s.prices s.wages) (5 * s.prices) + min (rate s.julyPrices s.julyWages) (5 * s.prices - min (rate s.prices s.wages) (5 * s.prices)) ≤ 5 * s.prices
  omega

/-- Čl. 16a dated and named by the amending law of 2022, as if that were an act of its own. -/
def adjustmentAsLaterAct : Norm Pension Increase :=
  { adjustment with source := { src "čl. 1" with act := "Zakon o izmjenama i dopuni (29/22)", gazette := "Službene novine Federacije BiH 29/22" } }

/-- Were the amendment ordered against the older text by date, čl. 16a would prevail. -/
theorem settled_if_amendment_later : Settled adjustmentAsLaterAct ceiling := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Control: where prices grew at least as much as wages and July brings nothing, the rate is within the ceiling. -/
theorem no_collision_if_prices_lead (s : Pension) (h : s.wages ≤ s.prices) (hp : s.julyPrices = 0) (hw : s.julyWages = 0) : ¬ Collide ceiling adjustment s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨rate s.prices s.wages, rate s.julyPrices s.julyWages, 0⟩ ⟨?_, rfl, rfl⟩
  show rate s.prices s.wages + rate s.julyPrices s.julyWages ≤ 5 * s.prices
  have hn : ¬ s.prices < s.wages := by omega
  simp only [rate, hn, hp, hw, if_false]
  simp
  omega

end BihLaw.Findings.Bih2973
