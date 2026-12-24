import BihLaw.Defeasible

/-!
# BIH-1033, cross-check: educators without higher education, 15 or 20 years of service (Goražde)

Second formalization, written from the claim and the articles only (MH-1212).
-/

namespace BihLaw.Findings.Bih1033CrossCheck

/-- Where the institution works. The state law binds every education authority and every registered
institution in BiH (čl. 3), the cantonal law the area of the canton (čl. 1 st. 1). -/
inductive Place where
  | bpkGorazde
  | elsewhereInBiH
  | abroad
  deriving DecidableEq

inductive Education where
  /-- 'visoka stručna sprema u oblasti predškolskog odgoja' -/
  | higherPreschool
  /-- higher education in another field -/
  | higherOther
  /-- 'viša' -/
  | visa
  /-- 'srednja' -/
  | secondary
  | lower
  deriving DecidableEq

/-- A person on a given day, with completed months of service ('staž') counted on two days, since the articles do not say
in the same words when the years are counted. -/
structure Person where
  place : Place
  /-- an educator ('odgajatelj', 'odgajatelj-učitelj') working with children in the educational process -/
  educator : Bool
  education : Education
  /-- the day considered, YYYYMMDD -/
  day : Nat
  /-- service on 30. 12. 2009, when the cantonal law entered into force -/
  serviceAtCantonLaw : Nat
  /-- service on `day` -/
  serviceNow : Nat
  /-- not yet retired -/
  beforeRetirement : Bool

inductive Conduct where
  /-- keeps working as an educator in the educational process -/
  | stay
  | leave
  deriving DecidableEq

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07"
    article }

/-- Cantonal law čl. 78 st. 3 (7/14 čl. 6 put 15 for 20 years, in force 8. 5. 2014): 'Odgajatelji-učitelji koji imaju
više od 15 godina staža sa višom ili srednjom stručnom spremom stupanjem na snagu ovog Zakona mogu ostati u
odgojno-obrazovnom procesu do odlaska u penziju.' The years are taken at the law's entry into force, its narrowest
reading (service on a later day is only longer). -/
def canton : Norm Person Conduct :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
        act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14"
        article := "čl. 78 st. 3" }
    enacted := 20140508
    scope := fun s => s.place = .bpkGorazde ∧ s.educator = true ∧ 20140508 ≤ s.day ∧
      (s.education = .visa ∨ s.education = .secondary) ∧ 15 * 12 < s.serviceAtCantonLaw ∧
      s.beforeRetirement = true
    deontic := .permission fun _ c => c = .stay }

/-- State law čl. 54 st. 1: 'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu
moraju imati visoku stručnu spremu u oblasti predškolskog odgoja.' Čl. 3 binds the cantons' authorities and the
institutions; čl. 51 had the cantons align their laws.

Exceptions:
* st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati u
  odgojno-obrazovnom procesu do odlaska u penziju.' 'Višom i srednjom' is read as either; the years are taken on the day
  considered, the reading widest for the exception.
* st. 3: 'Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne
  obrazovne vlasti.' A cantonal law may thus set a transitional period. The canton set it in čl. 78 st. 4: 'najkasnije do
  31.08.2014. godine'. Leave to stay until retirement is no transitional period; st. 2 itself regulates that leave. -/
def state : Norm Person Conduct :=
  { source := stateSource "čl. 54 st. 1"
    enacted := 20071121
    scope := fun s => s.place ≠ .abroad ∧ s.educator = true ∧ 20071121 ≤ s.day
    exceptions :=
      [{ source := stateSource "čl. 54 st. 2"
         holds := fun s => (s.education = .visa ∨ s.education = .secondary) ∧ 20 * 12 < s.serviceNow ∧
           s.beforeRetirement = true },
       { source := stateSource "čl. 54 st. 3"
         holds := fun s => s.place = .bpkGorazde ∧ s.education ≠ .higherPreschool ∧ s.day ≤ 20140831 }]
    deontic := .duty fun s c => c = .stay → s.education = .higherPreschool }

/-- An educator with secondary education, 181 months (15 years and a month) of service on 30. 12. 2009, still working on
1. 9. 2014 with 237 months (19 years and 9 months). -/
def witness : Person :=
  { place := .bpkGorazde, educator := true, education := .secondary, day := 20140901
    serviceAtCantonLaw := 181, serviceNow := 237, beforeRetirement := true }

/-- The educator of `witness` may stay under the cantonal law, having had more than 15 years when it entered into force.
Under the state law they may not: no higher education, at most 20 years of service on whichever day it is counted, and
the canton's transitional period ended the day before. -/
theorem conflict : GenuineConflict canton state := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, Or.inr rfl, by decide, rfl⟩
  · refine ⟨⟨by decide, rfl, by decide⟩, ?_⟩
    intro e he hh
    rcases List.mem_cons.1 he with rfl | he
    · exact absurd hh.2.1 (by decide)
    · cases List.mem_singleton.1 he
      exact absurd hh.2.2 (by decide)
  · exact ⟨.stay, rfl, fun hd => absurd (hd rfl) (by decide)⟩

end BihLaw.Findings.Bih1033CrossCheck
