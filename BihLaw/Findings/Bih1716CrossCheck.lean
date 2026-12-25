import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1716, cross-check (MH-1524)

Second formalization, written without reading `BihLaw.Findings.Bih1716` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1524, the act in `corpus/` and the amending laws.

**The texts** (Zakon o ličnoj karti državljana Bosne i Hercegovine):

* čl. 40 st. 4: "U roku od 90 dana od dana stupanja na snagu ovog zakona, Vijeće ministara Bosne i Hercegovine, na
  prijedlog Agencije, donosi propis o cijeni lične karte."
* čl. 40 st. 3: "U roku od 90 dana od dana stupanja na snagu ovog zakona, Agencija u skladu sa zakonom koji reguliše
  oblast centralne evidencije i razmjene podataka u BiH donosi propise o: a) … e) provođenju čl. 6. stav 4., 20. stav 2.
  i 23. stav 1. …"
* čl. 42: "Ovaj zakon stupa na snagu 30 dana od dana objavljivanja u “ Službenom glasniku BiH“ …"
* 18/12 čl. 12: "Iza stava 3. dodaje se novi stav 4. koji glasi: …" (st. 4 above); it also added item e) to st. 3, which
  56/08 čl. 11 had inserted. 18/12 čl. 13 and 56/08 čl. 13: in force "osmog dana od dana objavljivanja". (IDDEEA's
  copies, reread in this session.)

**Dates.** 32/01 in force on 27 January 2002; the 90 days ended on 27 April 2002. 18/12, published 6 March 2012, in
force on 14 March 2012; 56/08, published 14 July 2008, in force on 22 July 2008 (the gazette's act lists).

**What complying means.** The Council of Ministers adopts, on the Agency's proposal, the regulation on the price within
the period. A regulation that already stands when st. 4 becomes law counts; otherwise it can be adopted under st. 4 from
that day on. No exception is written; chapter VIII (displaced persons, returnees) has none on the price.

**Reading.** The amending law writes the words into the act, where "ovog zakona" names the act throughout; so "stupanja
na snagu ovog zakona" is the entry into force of 32/01. The other reading (the entry into force of the amending law,
which the legislature evidently meant) makes the duty meetable: `amending_law_reading_meetable`. No other article of
the amending law sets a period for this duty; its final articles were read.

-/

namespace BihLaw.Findings.Bih1716CrossCheck

open BihLaw

/-- The act, 32/01, published 28 December 2001 (`meta.json`). -/
def published32_01 : Date := ⟨2001, 12, 28⟩

def zlk (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article }

/-- čl. 42: 30 days from publication. -/
def inForce : Date := published32_01.addDays 30

theorem inForce_eq : inForce = ⟨2002, 1, 27⟩ := by decide +kernel

/-- "U roku od 90 dana". -/
def periodEnd : Date := inForce.addDays 90

theorem periodEnd_eq : periodEnd = ⟨2002, 4, 27⟩ := by decide +kernel

/-- 18/12 (published 6 March 2012) in force on the eighth day: st. 4, and item e) of st. 3. -/
def start18_12 : Date := (⟨2012, 3, 6⟩ : Date).addDays 8

theorem start18_12_eq : start18_12 = ⟨2012, 3, 14⟩ := by decide +kernel

/-- 56/08 (published 14 July 2008) in force on the eighth day: st. 3 with items a) to d). -/
def start56_08 : Date := (⟨2008, 7, 14⟩ : Date).addDays 8

theorem start56_08_eq : start56_08 = ⟨2008, 7, 22⟩ := by decide +kernel

/-- The bodies čl. 40 st. 3 and 4 address. -/
inductive Body where
  /-- "Vijeće ministara Bosne i Hercegovine" -/
  | councilOfMinisters
  /-- "Agencija" -/
  | agency
  | other
  deriving DecidableEq

/-- A body on a day. -/
structure Situation where
  day : Date
  body : Body
  /-- the regulation due already stood when the paragraph became law -/
  alreadyRegulated : Bool

/-- What the body does. -/
structure Conduct where
  adoptionDay : Date
  /-- "donosi propis o cijeni lične karte" (st. 4); "donosi propise o: …" (st. 3) -/
  adopts : Bool
  /-- "na prijedlog Agencije" (st. 4) -/
  onAgencyProposal : Bool

/-- Adopted before, or adopted on the Agency's proposal between the day st. 4 is law and the end of the period. -/
def PriceCompliant (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.alreadyRegulated = true ∨
    (c.adopts = true ∧ c.onAgencyProposal = true ∧ start18_12 ≤ c.adoptionDay ∧ c.adoptionDay ≤ p)

/-- čl. 40 st. 4 with the period ending on `p`. Conditions: the Council of Ministers, on a day st. 4 is law. -/
def priceDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zlk "čl. 40 st. 4"
    enacted := 20120314
    scope := fun s => start18_12 ≤ s.day ∧ s.body = .councilOfMinisters
    deontic := .duty (PriceCompliant p) }

/-- čl. 40 st. 4 as written: 90 days from the act's entry into force. -/
def priceDuty : Norm Situation Conduct := priceDutyBy periodEnd

/-- The witness: the Council of Ministers on 14 March 2012, with no regulation on the price of the identity card. -/
def witness : Situation := { day := start18_12, body := .councilOfMinisters, alreadyRegulated := false }

theorem impossibleAt {p : Date} (hp : p < start18_12) (s : Situation) (hs : (priceDutyBy p).scope s)
    (hn : s.alreadyRegulated = false) : ImpossibleDutyAt (priceDutyBy p) s := by
  refine ⟨⟨hs, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, _, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

/-- čl. 40 st. 4 as written is an impossible duty: the regulation was due by 27 April 2002 and could be adopted under
st. 4 only from 14 March 2012. -/
theorem defect : ImpossibleDuty priceDuty :=
  ⟨witness, impossibleAt (by decide +kernel) witness ⟨Nat.le_refl _, rfl⟩ rfl⟩

/-- čl. 40 st. 3 as 56/08 inserted it: the Agency's regulations, due by the same day. `alreadyRegulated` and `adopts`
speak here of the regulations of st. 3. -/
def agencyDuty : Norm Situation Conduct :=
  { source := zlk "čl. 40 st. 3"
    enacted := 20080722
    scope := fun s => start56_08 ≤ s.day ∧ s.body = .agency
    deontic := .duty fun s c => s.alreadyRegulated = true ∨
      (c.adopts = true ∧ start56_08 ≤ c.adoptionDay ∧ c.adoptionDay ≤ periodEnd) }

/-- st. 3 fails in the same way ("likewise st. 3"). -/
theorem agency_defect : ImpossibleDuty agencyDuty := by
  refine ⟨{ day := start18_12, body := .agency, alreadyRegulated := false },
    ⟨⟨by decide +kernel, rfl⟩, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, h1, h2⟩
  · cases h
  · have hp : periodEnd < start56_08 := by decide +kernel
    rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

/-- The reading not taken: 90 days from the entry into force of 18/12, to 12 June 2012. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (priceDutyBy (start18_12.addDays 90)) :=
  not_impossibleDuty_of_meetable (compliant := PriceCompliant (start18_12.addDays 90)) rfl
    fun _ _ => ⟨⟨start18_12, true, true⟩, Or.inr ⟨rfl, rfl, Nat.le_refl _, by decide +kernel⟩⟩

theorem amending_law_periodEnd_eq : start18_12.addDays 90 = ⟨2012, 6, 12⟩ := by decide +kernel

end BihLaw.Findings.Bih1716CrossCheck
