import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0423: anti-ageing institutions to meet čl. 147a st. 1 "u roku od godinu dana od dana stupanja na snagu ovog zakona", a period that ended two years before the conditions were written

Republika Srpska, Zakon o zdravstvenoj zaštiti (Službeni glasnik Republike Srpske 57/22, 62/25, 59/26; amendments
applied in `corpus/`, no official consolidated text), čl. 147a, inserted by 62/25 čl. 52: doctors may provide
anti-ageing aesthetic medicine in the institutions of čl. 63 t. 8), 9), 12), 13) and 14) only with additional
education in it or its equivalent (st. 1), which the medical faculty organises and assesses (st. 2, 3) on a
programme the minister adopts on the faculty's proposal (st. 4), the proposal due "u roku od šest mjeseci, od dana
stupanja na snagu ovog zakona" (st. 5); and "Zdravstvena ustanova koja pruža usluge antiejdžing/antiageing estetske
medicine obavezna je u roku od godinu dana od dana stupanja na snagu ovog zakona ispuniti uslove iz stava 1. ovog
člana." (st. 6). 62/25 čl. 73 also wrote čl. 226a, whose st. 2 t. 2) has the minister adopt that programme "u roku od
dvije godine od dana stupanja na snagu ovog zakona".

**The reading.** Inside the act, "ovaj zakon" is the Zakon o zdravstvenoj zaštiti, whose entry into force čl. 229
fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“." (57/22
published 16 June 2022, `meta.json` `published`; in force 24 June 2022). Read so (`Reading.act`), the faculty's six
months ended on 24 December 2022, the institutions' year on 24 June 2023 and the minister's two years on 24 June 2024,
all before the National Assembly adopted 62/25 (3 July 2025; published 18 July 2025, in force on the eighth day,
26 July 2025, its čl. 75). Counted from 62/25's entry into force (`Reading.amendingLaw`) each is meetable. The finding
rests on the first reading, as BIH-0409 and BIH-0410 do; BIH-0179 (rejected) took the other in passing.
-/

namespace BihLaw.Findings.Bih0423

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- 57/22: published 16 June 2022 (`meta.json` `published`), in force on the eighth day (čl. 229). -/
def published57 : Date := ⟨2022, 6, 16⟩
def inForce57 : Date := published57.addDays 8
theorem inForce57_eq : inForce57 = ⟨2022, 6, 24⟩ := by decide +kernel

/-- 62/25: adopted by the National Assembly on 3 July 2025 (Broj: 02/1-021-838/25), published on 18 July 2025, in
force on the eighth day after publication (its čl. 75; `meta.json` notes). -/
def adopted62 : Date := ⟨2025, 7, 3⟩
def published62 : Date := ⟨2025, 7, 18⟩
def inForce62 : Date := published62.addDays 8
theorem inForce62_eq : inForce62 = ⟨2025, 7, 26⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce57
  | .amendingLaw => inForce62

/-- The last day of a period of `k` months, counted to the day of the same number in the last month. -/
def deadline (r : Reading) (k : Nat) : Date := plusMonths (start r) k

theorem deadline_act_6 : deadline .act 6 = ⟨2022, 12, 24⟩ := by decide +kernel
theorem deadline_act_12 : deadline .act 12 = ⟨2023, 6, 24⟩ := by decide +kernel
theorem deadline_act_24 : deadline .act 24 = ⟨2024, 6, 24⟩ := by decide +kernel
theorem deadline_amendingLaw_12 : deadline .amendingLaw 12 = ⟨2026, 7, 26⟩ := by decide +kernel

/-- An addressee on a day. -/
structure Situation where
  /-- st. 6: "Zdravstvena ustanova koja pruža usluge antiejdžing/antiageing estetske medicine" -/
  providesAntiageing : Bool
  /-- the services are provided by doctors who meet st. 1 (specialist, or five years' experience, and the additional
  education or its equivalent); an institution already so staffed when the article reaches it needs nothing -/
  meetsSt1 : Bool
  /-- st. 5: "medicinski fakultet" -/
  medicalFaculty : Bool
  /-- čl. 226a st. 2: "Ministar" -/
  minister : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26",
    article }

/-- čl. 147a st. 6 (quoted above).

Conditions encoded: the addressee is a health institution that provides anti-ageing aesthetic medicine, on a day the
paragraph governs (from 62/25's entry into force, 26 July 2025; it did not exist before). No exception is written
elsewhere.

Complying (conduct: the day the institution meets st. 1): an institution whose doctors already meet st. 1 needs
nothing (counting it as complying only helps compliance); otherwise it meets st. 1 on a calendar day no later than
the last day of the year, and not before 62/25, which wrote st. 1, was adopted by the National Assembly (3 July
2025): the additional education "iz antiejdžing estetske medicine" and its equivalent are those st. 2 and 3 have the
medical faculty organise and assess, on the programme of st. 4, provisions that did not exist before; any later bound
(entry into force, the programme's adoption) only makes compliance harder. Ceasing to provide the services is not
meeting the conditions of st. 1; it takes the institution out of the paragraph from then on, but the witness is the
day the paragraph reaches an institution that provides them. -/
def institutionsAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 147a st. 6",
    enacted := 20250726,
    scope := fun s => s.providesAntiageing = true ∧ inForce62 ≤ s.day,
    deontic := .duty fun s d => s.meetsSt1 = true ∨ (d.Valid ∧ d ≤ deadline r 12 ∧ adopted62 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def institutions : Norm Situation Date := institutionsAt .act

/-- The witness: a health institution that provides anti-ageing aesthetic medicine on 26 July 2025, the day 62/25
enters into force, through doctors without the additional education or its equivalent. The paragraph governs it;
complying would need st. 1 met by 24 June 2023 and not before 3 July 2025, and no day is both. -/
def witness : Situation :=
  { providesAntiageing := true, meetsSt1 := false, medicalFaculty := false, minister := false, day := ⟨2025, 7, 26⟩ }

theorem defect : ImpossibleDuty institutions := by
  refine (impossibleDuty_iff (n := institutions) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [institutions, institutionsAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act 12) (b := adopted62) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 62/25's entry into force (to 26 July 2026), the duty can be met in every situation it
governs (st. 1 met on 1 March 2026, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (institutionsAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := institutionsAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2026, 3, 1⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

/-- A duty inserted by 62/25 to act on the programme of čl. 147a st. 4 within `k` months "od dana stupanja na snagu
ovog zakona".

Complying (conduct: the day the act is done): a calendar day no later than the last day of the period, and not before
62/25, which wrote čl. 147a st. 4, was adopted (3 July 2025): a proposal of, or the adoption of, "Program iz stava
4." is one made on that paragraph. -/
def programmeAt (article : String) (addressee : Situation → Prop) (k : Nat) (r : Reading) : Norm Situation Date :=
  { source := src article,
    enacted := 20250726,
    scope := fun s => addressee s ∧ inForce62 ≤ s.day,
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r k ∧ adopted62 ≤ d }

/-- čl. 147a st. 5: "Prijedlog Programa iz stava 4. ovog člana, medicinski fakultet je obavezan dostaviti ministru u
roku od šest mjeseci, od dana stupanja na snagu ovog zakona." -/
def proposal (r : Reading) : Norm Situation Date :=
  programmeAt "čl. 147a st. 5" (fun s => s.medicalFaculty = true) 6 r

/-- čl. 226a st. 2, lead-in and t. 2): "Ministar će u roku od dvije godine od dana stupanja na snagu ovog zakona
donijeti: … 2) Program dodatne edukacije iz antiejdžing estetske medicine (član 147a. stav 4)," -/
def programme (r : Reading) : Norm Situation Date :=
  programmeAt "čl. 226a st. 2" (fun s => s.minister = true) 24 r

theorem impossible_programme (article : String) (addressee : Situation → Prop) (k : Nat)
    (hk : deadline .act k < adopted62) (w : Situation) (hw : addressee w) (hday : w.day = ⟨2025, 7, 26⟩) :
    ImpossibleDuty (programmeAt article addressee k .act) := by
  refine (impossibleDuty_iff (n := programmeAt article addressee k .act) rfl).2
    ⟨w, ⟨⟨hw, by rw [hday]; decide +kernel⟩, by simp [programmeAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act k) (b := adopted62) hk ⟨h1, h2⟩

/-- st. 5 on the same reading: the faculty's proposal was due by 24 December 2022. -/
theorem defect_st5 : ImpossibleDuty (proposal .act) :=
  impossible_programme _ _ 6 (by decide +kernel)
    { witness with providesAntiageing := false, medicalFaculty := true } rfl rfl

/-- čl. 226a st. 2 t. 2) on the same reading: the programme was due by 24 June 2024. -/
theorem defect_226a : ImpossibleDuty (programme .act) :=
  impossible_programme _ _ 24 (by decide +kernel)
    { witness with providesAntiageing := false, minister := true } rfl rfl

theorem proposal_amendingLaw_meetable : ¬ ImpossibleDuty (proposal .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := proposal .amendingLaw) rfl
    fun _ _ => ⟨⟨2025, 12, 1⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

theorem programme_amendingLaw_meetable : ¬ ImpossibleDuty (programme .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := programme .amendingLaw) rfl
    fun _ _ => ⟨⟨2025, 12, 1⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

end BihLaw.Findings.Bih0423
