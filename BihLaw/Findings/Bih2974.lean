import BihLaw.Defeasible

/-!
# BIH-2974: the budget's share of an early pension of a veteran with 30 years of service before the general conditions are met: half (FBiH ZPP čl. 16 st. 1) vs the years missing to 40 (čl. 16 st. 2, 5)

Formalized in MH-3082. "ZPP": Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata (41/13, 90/17, 29/22, 6/26); čl. 16 st. 1 to 8 are of 41/13.

* St. 1: '… isplata penzija će se finansirati u omjeru 50% iz sredstava podračuna …, a 50% iz budžeta Federacije Bosne i Hercegovine sve dok korisnik penzije ne ispuni uvjete za starosnu penziju prema
  Zakonu o PIO, a nakon čega će se refundirati iz budžeta … samo razlika između iznosa penzije koja se ispaćuje i penzije obračunate prema Zakonu o PIO.' St. 3 has each decision name the two halves.
* St. 2: 'Izračun potrebnih sredstava za finansiranje prava prema ovom zakonu, koja se isplaćuju iz budžeta Federacije BiH, … vršit će na način što će za svakog korisnika povoljne penzije iskazivati samo
  razliku između ostvarenog staža osiguranja, posebnog staža priznatog u penzijski staž i staža osiguranja potrebnog za ostvarivanje prava na starosnu penziju prema Zakonu o PIO (40 godina penzijskog
  staža), prema godinama, u procentima i novčanim sredstvima.'
* St. 5: the institute makes 'mjesečni obračun sredstava za svakog korisnika …, koja se osiguravaju u budžetu Federacije BiH na način utvrđen stavom (2)'; the ministries approve it and pay.
* St. 6: once the general conditions are met, the budget bears the difference between the two pensions. St. 8: without any insurance period the budget bears the whole.

**Which difference** (`Service`). 'Razlika između' names three figures: the insurance period, the special period (war service) and 40 years. Either both periods count as attained, or the special one, for
which nobody paid contributions, is left to the budget. The witness gives 25 % or 40 %, never 50 %.

**Priority.** One act. St. 1 taken as the whole rule (half until the general conditions, the difference after) is on every beneficiary, as st. 2 is ('za svakog korisnika'); st. 6 and 8 are exceptions.
Equal conditions, no clause: `unsettled_within_act`.

**Readings not taken**, each of which no words exclude:
* the first limb of st. 1 alone is the narrower rule and prevails (`settled_if_first_limb_alone`). St. 2 would then have no case left: before the general conditions half is due, after them the difference of
  st. 1 and 6, and st. 8 covers the rest.
* st. 2 asks only for a figure to be shown beside the half (`no_collision_if_shown_only`). St. 5 has the money paid on that calculation.
-/

namespace BihLaw.Findings.Bih2974

open BihLaw

/-- A beneficiary in a month. -/
structure Beneficiary where
  /-- draws a pension under the ZPP -/
  underLaw : Bool
  /-- 'ostvareni staž osiguranja', in years -/
  insurance : Nat
  /-- 'poseban staž priznat u penzijski staž', in years -/
  special : Nat
  /-- meets the conditions of the PIO for an old-age pension (65 years of age, or 40 of insurance) -/
  generalMet : Bool
  /-- the share of this pension above the one calculated under the PIO, in hundredths of a percent (st. 1 second limb, st. 6) -/
  excess : Nat
  deriving DecidableEq, Repr

/-- What the institute charges to the budget, and what it shows in the calculation, in hundredths of a percent of the pension. -/
structure Charge where
  share : Nat
  shown : Nat
  deriving DecidableEq, Repr

inductive Service where
  /-- insurance and special period both count as attained -/
  | both
  /-- the special period is left to the budget -/
  | insuranceOnly
  deriving DecidableEq, Repr

def missing (r : Service) (s : Beneficiary) : Nat :=
  match r with
  | .both => 40 - (s.insurance + s.special)
  | .insuranceOnly => 40 - s.insurance

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata",
    gazette := "Službene novine Federacije BiH 41/13, 90/17, 29/22, 6/26", article }

/-- St. 8: no insurance period, the budget bears all. -/
def noInsurance : Exception Beneficiary := { source := src "čl. 16 st. 8", holds := fun s => s.insurance = 0 }

/-- St. 6: the general conditions are met. -/
def conditionsMet : Exception Beneficiary := { source := src "čl. 16 st. 6", holds := fun s => s.generalMet = true }

/-- St. 1 (quoted above), whole. Condition: a beneficiary. Compliant: half until the general conditions are met, then the difference. -/
def half : Norm Beneficiary Charge :=
  { source := src "čl. 16 st. 1"
    enacted := 20130530
    scope := fun s => s.underLaw = true
    exceptions := [noInsurance]
    deontic := .duty fun s c => c.share = if s.generalMet then s.excess else 5000 }

/-- St. 2 with st. 5 (quoted above). Condition: a beneficiary. Compliant: the share of the missing years in 40. -/
def byYears (r : Service) : Norm Beneficiary Charge :=
  { source := src "čl. 16 st. 2, 5"
    enacted := 20130530
    scope := fun s => s.underLaw = true
    exceptions := [noInsurance, conditionsMet]
    deontic := .duty fun s c => c.share * 40 = missing r s * 10000 }

/-- 24 years of insurance, 3 years in the defence counted twice, 58 years old. -/
def witness : Beneficiary := { underLaw := true, insurance := 24, special := 6, generalMet := false, excess := 0 }

theorem collide (r : Service) : Collide half (byYears r) witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he hh
    cases List.mem_singleton.1 he
    exact Nat.noConfusion (show (24 : Nat) = 0 from hh)
  · intro e he hh
    rcases List.mem_cons.1 he with rfl | he
    · exact Nat.noConfusion (show (24 : Nat) = 0 from hh)
    · cases List.mem_singleton.1 he
      exact Bool.noConfusion (show false = true from hh)
  · intro c ⟨h1, h2⟩
    have h1' : c.share = 5000 := h1
    have h2' : c.share * 40 = missing r witness * 10000 := h2
    cases r <;> simp [missing, witness] at h2' <;> omega

/-- The same on either reading of the difference. -/
theorem conflict_on (r : Service) : GenuineConflict half (byYears r) :=
  ⟨witness, collide r, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The witness in words: a beneficiary with 24 years of insurance and 6 of war service, not yet 65. St. 1 charges the budget with 50 % of the pension; st. 2 and 5 with the 10 years missing to 40, 25 %
(40 % if the war service is left to the budget). The pensioner receives the same; the clash is on who pays. One law, the same beneficiaries, no clause: no rule decides. -/
theorem conflict : GenuineConflict half (byYears .both) := conflict_on .both

/-! ## The readings not taken, and a control -/

/-- The first limb of st. 1 as a rule of its own. -/
def halfAlone : Norm Beneficiary Charge :=
  { half with
    scope := fun s => s.underLaw = true ∧ s.generalMet = false
    deontic := .duty fun _ c => c.share = 5000 }

theorem settled_if_first_limb_alone (r : Service) : Settled halfAlone (byYears r) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨{ witness with generalMet := true }, rfl, fun h => Bool.noConfusion h.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 as a figure to be shown. -/
def shownByYears (r : Service) : Norm Beneficiary Charge :=
  { byYears r with deontic := .duty fun s c => c.shown * 40 = missing r s * 10000 }

theorem no_collision_if_shown_only (r : Service) (s : Beneficiary) : ¬ Collide half (shownByYears r) s := by
  intro ⟨_, _, h⟩
  refine h ⟨if s.generalMet then s.excess else 5000, missing r s * 250⟩ ⟨rfl, ?_⟩
  show missing r s * 250 * 40 = missing r s * 10000
  omega

/-- Control: at 20 years of service the two agree. -/
theorem no_collision_at_twenty (s : Beneficiary) (h : s.insurance + s.special = 20) (hg : s.generalMet = false) : ¬ Collide half (byYears .both) s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨5000, 0⟩ ⟨?_, ?_⟩
  · show 5000 = if s.generalMet then s.excess else 5000
    simp [hg]
  · show 5000 * 40 = (40 - (s.insurance + s.special)) * 10000
    omega

end BihLaw.Findings.Bih2974
