import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0424: health institutions to align their general acts "u roku do 30 dana od dana stupanja na snagu ovog zakona", a period that ended four years before the duty was written

Republika Srpska, Zakon o zdravstvenoj zaštiti (Službeni glasnik Republike Srpske 57/22, 62/25, 59/26; amendments
applied in `corpus/`, no official consolidated text), čl. 223a st. 2, inserted into the transitional and final
provisions (Glava XIX) by 59/26 čl. 2: "U roku do 30 dana od dana stupanja na snagu ovog zakona zdravstvena ustanova
će uskladiti svoje opšte akte sa odredbama ovog zakona." 59/26 čl. 3 inserted čl. 227a in the same words for the
minister's bylaws (`defect_227a`).

**The reading.** Inside the act, "ovaj zakon" is the Zakon o zdravstvenoj zaštiti, whose entry into force čl. 229
fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“." (57/22
published 16 June 2022, `meta.json` `published`; in force 24 June 2022). Read so (`Reading.act`), the 30 days ended on
24 July 2022, almost four years before the National Assembly adopted 59/26 (17 June 2026) and before it entered into
force (4 July 2026, the eighth day after publication on 26 June 2026, its čl. 4). 59/26 has four articles: čl. 1
amends čl. 134 st. 1, čl. 2 and 3 insert čl. 223a and 227a, čl. 4 fixes its entry into force; no provision of its own
sets the period (read in the Assembly's adopted text, Broj: 02/1-021-802/26). The other reading
(`Reading.amendingLaw`) counts from 59/26's entry into force; the duty is then meetable (`amendingLaw_meetable`). The
finding rests on the first reading, as BIH-0409, BIH-0410 and BIH-0421 to BIH-0423 do.
-/

namespace BihLaw.Findings.Bih0424

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 57/22: published 16 June 2022 (`meta.json` `published`), in force on the eighth day (čl. 229). -/
def published57 : Date := ⟨2022, 6, 16⟩
def inForce57 : Date := published57.addDays 8
theorem inForce57_eq : inForce57 = ⟨2022, 6, 24⟩ := by decide +kernel

/-- 59/26: adopted by the National Assembly on 17 June 2026 (Broj: 02/1-021-802/26, the adopted text), published on
26 June 2026, in force on the eighth day after publication (its čl. 4; `meta.json` notes). -/
def adopted59 : Date := ⟨2026, 6, 17⟩
def published59 : Date := ⟨2026, 6, 26⟩
def inForce59 : Date := published59.addDays 8
theorem inForce59_eq : inForce59 = ⟨2026, 7, 4⟩ := by decide +kernel

/-- The last day of the 30 days "od dana stupanja na snagu ovog zakona", on each reading. -/
def deadline : Reading → Date
  | .act => inForce57.addDays 30
  | .amendingLaw => inForce59.addDays 30

theorem deadline_act : deadline .act = ⟨2022, 7, 24⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2026, 8, 3⟩ := by decide +kernel

/-- An addressee on a day. -/
structure Situation where
  /-- čl. 223a st. 2: "zdravstvena ustanova" -/
  institution : Bool
  /-- čl. 227a: "ministar" -/
  minister : Bool
  /-- the addressee's general acts (bylaws, for the minister) depart from a provision as 59/26 wrote it: čl. 134
  st. 1 as 59/26 čl. 1 worded it (internship of three months for health workers with secondary education, six months
  after the first cycle of professional studies); acts already in line need nothing -/
  departsFrom59 : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26",
    article }

/-- A duty inserted by 59/26 to align acts "sa odredbama ovog zakona" within 30 days "od dana stupanja na snagu ovog
zakona".

Conditions encoded: the addressee, on a day the article governs (from 59/26's entry into force, 4 July 2026; the
article did not exist before). No exception is written elsewhere (čl. 223a st. 1, on internship procedures begun
before the entry into force, keeps the earlier rules for those procedures; it does not relieve the addressee of
aligning its acts).

Complying (conduct: the day the acts are aligned): acts that depart from no provision 59/26 wrote need nothing
(counting every such addressee as complying only helps compliance); otherwise the aligning act is adopted on a
calendar day no later than the last day of the 30 days, and not before the provision it is aligned with was adopted
by the National Assembly (čl. 134 st. 1 as 59/26 čl. 1 worded it, 17 June 2026): an act cannot be brought into line
with a provision that is not yet a law's. Any later bound (publication, entry into force) only makes compliance
harder. -/
def alignAt (article : String) (addressee : Situation → Prop) (r : Reading) : Norm Situation Date :=
  { source := src article,
    enacted := 20260704,
    scope := fun s => addressee s ∧ inForce59 ≤ s.day,
    deontic := .duty fun s d => s.departsFrom59 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted59 ≤ d) }

/-- čl. 223a st. 2 (quoted above), on each reading. -/
def institutionsAt (r : Reading) : Norm Situation Date :=
  alignAt "čl. 223a st. 2" (fun s => s.institution = true) r

/-- The paragraph on the reading the finding rests on. -/
def institutions : Norm Situation Date := institutionsAt .act

/-- The witness: a health institution on 4 July 2026, the day čl. 223a enters into force, whose general acts still
set the internship durations čl. 134 st. 1 had before 59/26 (six and 12 months). The paragraph governs it; complying
would need the acts aligned by 24 July 2022 and not before 17 June 2026, and no day is both. -/
def witness : Situation := { institution := true, minister := false, departsFrom59 := true, day := ⟨2026, 7, 4⟩ }

/-- The shape proves every such duty impossible on the literal reading, for an addressee whose acts depart from
čl. 134 st. 1 on 4 July 2026. -/
theorem impossible (article : String) (addressee : Situation → Prop) (w : Situation) (hw : addressee w)
    (hdep : w.departsFrom59 = true) (hday : w.day = ⟨2026, 7, 4⟩) :
    ImpossibleDuty (alignAt article addressee .act) := by
  refine (impossibleDuty_iff (n := alignAt article addressee .act) rfl).2
    ⟨w, ⟨⟨hw, by rw [hday]; decide +kernel⟩, by simp [alignAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · rw [hdep] at h; exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted59) (by decide +kernel) ⟨h1, h2⟩

theorem defect : ImpossibleDuty institutions :=
  impossible _ _ witness rfl rfl rfl

/-- Control: counted from 59/26's entry into force (to 3 August 2026), the duty can be met in every situation it
governs (acts aligned on 20 July 2026, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (institutionsAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := institutionsAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2026, 7, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

/-- čl. 227a: "U roku do 30 dana od dana stupanja na snagu ovog zakona ministar će uskladiti podzakonske akte sa
odredbama ovog zakona." The same conditions and compliance, for the minister's bylaws (among them the plan and
programme of the internship of čl. 134 st. 7, čl. 226 st. 1 t. 6). -/
def bylawsAt (r : Reading) : Norm Situation Date :=
  alignAt "čl. 227a" (fun s => s.minister = true) r

/-- čl. 227a on the same reading is impossible too, for the minister on 4 July 2026 with a bylaw that departs from
čl. 134 st. 1 as 59/26 worded it. -/
theorem defect_227a : ImpossibleDuty (bylawsAt .act) :=
  impossible _ _ { witness with institution := false, minister := true } rfl rfl rfl

theorem bylaws_amendingLaw_meetable : ¬ ImpossibleDuty (bylawsAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := bylawsAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2026, 7, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0424
