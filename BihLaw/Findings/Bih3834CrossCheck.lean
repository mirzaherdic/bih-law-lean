import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-3834, cross-check (MH-2582)

Second formalization, written without reading `BihLaw.Findings.Bih3834` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-2582, the text in `corpus/brcko/zakon-o-porezu-na-dobit/`
(the official consolidated text 17/22 with 38/22 applied by the project) and the Assembly's file of 38/22.

**The texts** (Zakon o porezu na dobit, Brčko):

* čl. 43 st. 1: "Direktor je dužan donijeti pravilnik u roku od 60 dana od dana stupanja na snagu ovog zakona."
* čl. 43 st. 2, added by 38/22 čl. 3 ("U članu 43 iza stava 1 dodaje se novi stav 2 koji glasi"): "Direktor je dužan u
  roku od 60 dana od dana stupanja na snagu ovog zakona izvršiti usklađivanje podzakonskih akata s odredbama ovog
  zakona."
* čl. 45: "Zakon o porezu na dobit je stupio na snagu 28. decembra 2010. godine, a njegove izmjene i dopune 31.
  decembra 2011. godine, 23. augusta 2012. godine i 25. augusta 2020 godine."
* 38/22: adopted on 2 November 2022; its čl. 4: in force on the eighth day after publication, applied from 1 January
  2023.

**Dates.** The 60 days run from 28 December 2010 and end on 26 February 2011 (`periodEnd_eq`), a Saturday; moving the
end to a working day changes nothing (`impossible_of_periodEnd` holds for every end before the duty exists). The
publication day of 38/22 is not recorded in the corpus. `dutyStart` is the day of its adoption, before which st. 2 cannot
exist; the real day is later, which only makes the time longer past.

**What complying means.** The director aligns the bylaws with the act, on a day st. 2 governs and within the 60 days.
Bylaws already in line when st. 2 arises leave nothing to do and count as compliance; the witness excludes them.

**Reading.** St. 2 is a paragraph of the act, beside st. 1, which uses the same words for the act's own entry into force,
and čl. 45 dates "Zakon o porezu na dobit" apart from "njegove izmjene i dopune". So "ovog zakona" is the act. Read as
38/22, which the Assembly very likely meant, the duty can be met (`amending_law_reading_meetable`).
-/

namespace BihLaw.Findings.Bih3834CrossCheck

open BihLaw

/-- čl. 45: "stupio na snagu 28. decembra 2010. godine". -/
def inForce : Date := ⟨2010, 12, 28⟩

/-- "u roku od 60 dana od dana stupanja na snagu ovog zakona". -/
def periodEnd : Date := inForce.addDays 60

theorem periodEnd_eq : periodEnd = ⟨2011, 2, 26⟩ := by decide +kernel

/-- 38/22 was adopted on 2 November 2022: st. 2 cannot exist earlier. -/
def dutyStart : Date := ⟨2022, 11, 2⟩

/-- An official and the bylaws, on the day st. 2 joins the act. -/
structure Situation where
  /-- "Direktor" -/
  director : Bool
  /-- the bylaws already agree with the act as amended -/
  bylawsAligned : Bool

structure Conduct where
  /-- "izvršiti usklađivanje podzakonskih akata s odredbama ovog zakona" -/
  aligns : Bool
  day : Date

def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.bylawsAligned = true ∨ (c.aligns = true ∧ dutyStart ≤ c.day ∧ c.day ≤ p)

/-- čl. 43 st. 2 with the period ending on `p`. Its one condition is the addressee; no exception is written. -/
def alignBylawsBy (p : Date) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .brcko, rank := .law, act := "Zakon o porezu na dobit",
        gazette := "Službeni glasnik Brčko distrikta BiH 17/22 (prečišćeni tekst: 60/10, 57/11, 33/12, 30/20), 38/22",
        article := "čl. 43 st. 2" }
    scope := fun s => s.director = true
    deontic := .duty (CompliantBy p) }

/-- čl. 43 st. 2 as written in the act. -/
def alignBylaws : Norm Situation Conduct := alignBylawsBy periodEnd

theorem impossibleAt_of_periodEnd {p : Date} (hp : p < dutyStart) (s : Situation) (hd : s.director = true)
    (hb : s.bylawsAligned = false) : ImpossibleDutyAt (alignBylawsBy p) s := by
  refine ⟨⟨hd, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, h1, h2⟩
  · rw [hb] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

/-- The director when st. 2 arises, with bylaws not yet aligned. -/
def witness : Situation := { director := true, bylawsAligned := false }

/-- For any end of the period before 38/22 was adopted. -/
theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (alignBylawsBy p) :=
  ⟨witness, impossibleAt_of_periodEnd hp witness rfl rfl⟩

/-- The director with bylaws to align falls under čl. 43 st. 2, whose 60 days ended on 26 February 2011, more than eleven
years before the paragraph was adopted. -/
theorem defect : ImpossibleDuty alignBylaws :=
  impossible_of_periodEnd (by rw [periodEnd_eq]; decide)

/-- The reading not taken: 60 days from 38/22, here counted from its adoption, the earliest possible day. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignBylawsBy (dutyStart.addDays 60)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 60)) rfl
    fun _ _ => ⟨⟨true, dutyStart⟩, Or.inr ⟨rfl, Nat.le_refl _, Date.le_addDays (by decide) 60⟩⟩

end BihLaw.Findings.Bih3834CrossCheck
