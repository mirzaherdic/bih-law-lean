import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0423, cross-check (MH-550)

Second formalization, written without reading `BihLaw.Findings.Bih0423` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-550 and the text in
`corpus/rs/zakon-o-zdravstvenoj-zastiti/` (57/22 with 62/25 and 59/26 applied by the project, not an
official consolidation; the dates are those its `meta.json` records from the gazette pages).

**The texts** (Zakon o zdravstvenoj zaštiti, Službeni glasnik Republike Srpske 57/22, 62/25, 59/26),
čl. 147a, inserted into the act by 62/25 čl. 52 ("after čl. 147", in Glava XI "Stručno usavršavanje
zdravstvenog radnika i zdravstvenog saradnika"; heading "Antiejdžing/antiageing estetska medicina"):

* st. 1: "Doktori medicine – specijalisti ili doktori stomatologije – specijalisti i doktori medicine ili
  doktori stomatologije sa najmanje pet godina radnog iskustva mogu pružati usluge iz antiejdžing (engl.
  antiageing) estetske medicine u zdravstvenim ustanovama iz člana 63. t. 8), 9), 12), 13) i 14) ovog
  zakona ukoliko imaju dodatnu edukaciju iz antiejdžing estetske medicine ili ekvivalent dodatne edukacije
  iz antiejdžing estetske medicine."
* st. 2–3: the medical faculty organises the additional education and assesses its equivalent.
* st. 4: "Ministar donosi Program dodatne edukacije iz antiejdžing estetske medicine na prijedlog
  medicinskog fakulteta."
* st. 5: the faculty "je obavezan dostaviti ministru u roku od šest mjeseci, od dana stupanja na snagu
  ovog zakona" its proposal of the Programme.
* st. 6: "Zdravstvena ustanova koja pruža usluge antiejdžing/antiageing estetske medicine obavezna je u
  roku od godinu dana od dana stupanja na snagu ovog zakona ispuniti uslove iz stava 1. ovog člana."
* čl. 226a st. 2 t. 2) (inserted by 62/25 čl. 73): the minister adopts the Programme (čl. 147a st. 4)
  "u roku od dvije godine od dana stupanja na snagu ovog zakona".
* čl. 229: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske“."

**Dates** (`meta.json`, from the gazette mastheads): 57/22 published 16 June 2022, so in force on
24 June 2022 (čl. 229, eighth day, the day of publication not counted); one year from that day ends on
24 June 2023 (`periodEnd`). 62/25 published 18 July 2025 and in force on the eighth day after (its čl. 75),
26 July 2025, the day čl. 147a joins the act (`dutyStart`). The proof holds for any count of the year that
ends before 26 July 2025 (`impossible_of_periodEnd`).

**What complying means.** "uslove iz stava 1.": the institution provides the services through doctors who
have the qualification of st. 1 (specialist, or doctor with at least five years' experience) **and** the
additional education or its equivalent, in an institution of a kind čl. 63 t. 8), 9), 12), 13) or 14)
lists. Complying is meeting them on a day `meetDay` within the period. What is possible: the conditions
exist only from 26 July 2025 (62/25 wrote st. 1 with st. 6), and the education is organised on a Programme
the minister adopts under st. 4 on a proposal due under st. 5, all written by 62/25. The situation is an
institution that provides the services on 26 July 2025 without meeting the conditions then
(`meetsSt1AtStart = false`, as the claim's witness: through doctors without the additional education), so
it can meet them only on that day or later (`dutyStart ≤ meetDay`). An institution that meets them already
on that day complies (`meetsSt1AtStart`).

**The defect.** Such an institution must meet the conditions by 24 June 2023 and can meet them only from
26 July 2025: no conduct complies (`defect`). Every such institution is a case
(`impossibleAt_of_not_meeting`).

**Reading.** čl. 147a is an article *of the act* (62/25 inserts it into Glava XI of the Zakon o
zdravstvenoj zaštiti), so "stupanja na snagu ovog zakona" is the act's entry into force under čl. 229, as
"člana 63. … ovog zakona" in st. 1 is the act. Read instead as the entry into force of 62/25, the duty is
meetable on its time limit (`amending_law_reading_meetable`), whether the Programme is ready in time is
then a question of fact, not of the text. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0423CrossCheck

open BihLaw

/-- 57/22, published 16 June 2022 (`meta.json` `published`, the gazette masthead). -/
def published57_22 : Date := ⟨2022, 6, 16⟩

/-- The act's entry into force (čl. 229): the eighth day after publication. -/
def inForce57_22 : Date := published57_22.addDays 8

theorem inForce57_22_eq : inForce57_22 = ⟨2022, 6, 24⟩ := by decide

/-- One year from the act's entry into force. -/
def periodEnd : Date := ⟨2023, 6, 24⟩

/-- 62/25, published 18 July 2025 (`meta.json` notes). -/
def published62_25 : Date := ⟨2025, 7, 18⟩

/-- 62/25's entry into force, the eighth day after publication (its čl. 75): the day čl. 147a joins the
act. -/
def dutyStart : Date := published62_25.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2025, 7, 26⟩ := by decide

/-- A health institution under čl. 147a st. 6, on the day the article enters into force. -/
structure Situation where
  /-- "Zdravstvena ustanova" -/
  healthInstitution : Bool
  /-- "koja pruža usluge antiejdžing/antiageing estetske medicine" -/
  providesAntiageing : Bool
  /-- it meets the conditions of st. 1 (qualified doctors with the additional education or its equivalent,
  an institution of čl. 63 t. 8), 9), 12), 13) or 14)) on the day čl. 147a enters into force -/
  meetsSt1AtStart : Bool

/-- The day the institution meets the conditions of st. 1. -/
structure Conduct where
  meetDay : Date

def zzz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26", article }

/-- Complying with čl. 147a st. 6 when the period ends on `p`: the conditions of st. 1 are met already, or
they are met within the period on a day the duty governs. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.meetsSt1AtStart = true ∨ (dutyStart ≤ c.meetDay ∧ c.meetDay ≤ p)

/-- čl. 147a st. 6, with the period ending on `p`. Conditions: a health institution that provides
anti-ageing aesthetic medicine. No exception is written. -/
def meetDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zzz "čl. 147a st. 6"
    enacted := 20250726
    scope := fun s => s.healthInstitution = true ∧ s.providesAntiageing = true
    deontic := .duty (CompliantBy p) }

/-- čl. 147a st. 6 as written: one year from the act's entry into force, 24 June 2023. -/
def meetDuty : Norm Situation Conduct := meetDutyBy periodEnd

/-- The witness: an institution that provides the services on 26 July 2025 through doctors without the
additional education. -/
def witness : Situation :=
  { healthInstitution := true, providesAntiageing := true, meetsSt1AtStart := false }

/-- Every institution that provides the services without meeting st. 1 when čl. 147a enters into force is
a case, for any count of the year that ends before that day. -/
theorem impossibleAt_of_not_meeting {p : Date} (hp : p < dutyStart) (s : Situation)
    (hh : s.healthInstitution = true) (ha : s.providesAntiageing = true)
    (hn : s.meetsSt1AtStart = false) :
    ImpossibleDutyAt (meetDutyBy p) s := by
  refine ⟨⟨⟨hh, ha⟩, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (meetDutyBy p) :=
  ⟨witness, impossibleAt_of_not_meeting hp witness rfl rfl rfl⟩

/-- čl. 147a st. 6 as written is an impossible duty: the year ended on 24 June 2023, the duty arose on
26 July 2025. -/
theorem defect : ImpossibleDuty meetDuty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: one year from 62/25's entry into force, 26 July 2026. Read so, an institution
complies by meeting the conditions on 26 July 2025 (or any day of that year). -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (meetDutyBy ⟨2026, 7, 26⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2026, 7, 26⟩) rfl
    fun _ _ => ⟨⟨dutyStart⟩, Or.inr ⟨Nat.le_refl _, by decide⟩⟩

end BihLaw.Findings.Bih0423CrossCheck
