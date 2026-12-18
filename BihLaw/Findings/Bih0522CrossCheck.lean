import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0522, cross-check (MH-569)

Second formalization, written without reading `BihLaw.Findings.Bih0522`, the finding's explanation, its
`FINDINGS.md` entry or the certifying PR (docs/method.md, "Cross-check"). Written from the claim in MH-569
and the text in `corpus/rs/zakon-o-predskolskom-vaspitanju-i-obrazovanju/` (100/25 with 59/26 applied by
the project from the Assembly's adopted texts, not an official consolidation; dates from its `meta.json`)
and the edit list `scripts/corpus/amendments/rs-zakon-o-predskolskom-vaspitanju-i-obrazovanju.json`.

**The texts** (Zakon o predškolskom vaspitanju i obrazovanju, Službeni glasnik Republike Srpske 100/25,
59/26):

* čl. 112a, inserted by 59/26 čl. 5: "U roku do 30 dana od dana stupanja na snagu ovog zakona ministar će
  uskladiti podzakonske akte sa odredbama ovog zakona." The act names the minister of education and
  culture "ministar" (čl. 11 st. 1 t. 6).
* čl. 114a st. 2, inserted by 59/26 čl. 6: "U roku do 30 dana od dana stupanja na snagu ovog zakona
  predškolske ustanove su dužne svoje opšte akte uskladiti sa odredbama ovog zakona."
* 59/26 čl. 1–4 replace "godinu dana" with "šest mjeseci" in čl. 65 st. 3, čl. 66 st. 1, čl. 67 st. 2
  ("Pripravnički staž … traje šest mjeseci") and čl. 69 st. 1: what a bylaw or general act out of line with
  the act would still state. čl. 112 st. 1 t. 15 lists the minister's "Pravilnik o polaganju stručnog ispita
  za vaspitno-obrazovne radnike u predškolskoj ustanovi (član 68. stav 15)"; čl. 112 st. 2 keeps bylaws under
  the 2015 law in use until the new ones are adopted.
* čl. 116: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske“."

**Dates** (`meta.json`). 100/25 published 18 November 2025, in force on 26 November 2025 (čl. 116:
`Date.addDays 8`); 30 days from that day, the day itself not counted, end on 26 December 2025
(`periodEnd = inForce100_25.addDays 30`). 59/26 adopted 17 June 2026, published 26 June 2026, in force on the
eighth day (its čl. 7), 4 July 2026 (`dutyStart`), the day čl. 112a and 114a join the act. The proof holds for
any count of the period that ends before that day (`impossible_of_periodEnd`), so neither the count nor the
exact day of 59/26's entry into force matters, only that 59/26 came after 26 December 2025.

**What complying means.** The minister aligns the bylaws with the act (`alignsActs`) on a day within the
period; bylaws already aligned on the day the duty arises are compliance (left disjunct). What is possible:
the duty, and the provisions the bylaws must be aligned with (the six-month periods), exist only from
4 July 2026. The witness class: the minister on that day with a bylaw under the act out of line with it
(`actsAlignedAtStart = false`, for instance a rulebook that still states the one-year internship). The same
proof gives čl. 114a st. 2 for a preschool institution whose general acts are out of line
(`defect_114a`).

**Scope.** čl. 112a: the addressee is the minister; čl. 114a st. 2: a preschool institution. No exception is
written; čl. 112 st. 2 (old bylaws applied meanwhile), čl. 114 st. 1 (one year for institutions founded under
the earlier law) and čl. 114a st. 1 (internship procedures already started) are separate provisions and
remove neither duty.

**Reading.** čl. 112a and 114a are articles of the act (59/26 inserts them after čl. 112 and 114), so
"stupanja na snagu ovog zakona" is the act's entry into force under čl. 116, as "sa odredbama ovog zakona" in
the same sentence is the act. The corpus `meta.json` (MH-423) notes that the words mean 59/26; read so, both
duties are meetable (`amending_law_reading_meetable`, `amending_law_reading_meetable_114a`, to 3 August 2026).
The finding rests on the literal reading.
-/

namespace BihLaw.Findings.Bih0522CrossCheck

open BihLaw

/-- 100/25, published 18 November 2025 (`meta.json`, masthead). -/
def published100_25 : Date := ⟨2025, 11, 18⟩

/-- The act's entry into force (čl. 116): the eighth day after publication. -/
def inForce100_25 : Date := published100_25.addDays 8

theorem inForce100_25_eq : inForce100_25 = ⟨2025, 11, 26⟩ := by decide

/-- "U roku do 30 dana od dana stupanja na snagu ovog zakona". -/
def periodEnd : Date := inForce100_25.addDays 30

theorem periodEnd_eq : periodEnd = ⟨2025, 12, 26⟩ := by decide +kernel

/-- 59/26, published 26 June 2026 (`meta.json`). -/
def published59_26 : Date := ⟨2026, 6, 26⟩

/-- 59/26's entry into force (its čl. 7, eighth day). -/
def dutyStart : Date := published59_26.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2026, 7, 4⟩ := by decide

inductive Addressee where
  /-- "ministar" (čl. 112a) -/
  | minister
  /-- "predškolske ustanove" (čl. 114a st. 2) -/
  | preschoolInstitution
  | other
  deriving DecidableEq

structure Situation where
  addressee : Addressee
  /-- the addressee's acts (the minister's bylaws, the institution's general acts) already in line with the
  act on the day the duty arises -/
  actsAlignedAtStart : Bool

structure Conduct where
  alignDay : Date
  /-- "uskladiti … sa odredbama ovog zakona" -/
  alignsActs : Bool

def zpvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.actsAlignedAtStart = true ∨
    (c.alignsActs = true ∧ dutyStart ≤ c.alignDay ∧ c.alignDay ≤ p)

/-- čl. 112a, with the period ending on `p`: the minister aligns the bylaws. -/
def bylawsDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpvo "čl. 112a"
    enacted := 20260704
    scope := fun s => s.addressee = .minister
    deontic := .duty (CompliantBy p) }

/-- čl. 114a st. 2, with the period ending on `p`: a preschool institution aligns its general acts. -/
def generalActsDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpvo "čl. 114a st. 2"
    enacted := 20260704
    scope := fun s => s.addressee = .preschoolInstitution
    deontic := .duty (CompliantBy p) }

def bylawsDuty : Norm Situation Conduct := bylawsDutyBy periodEnd
def generalActsDuty : Norm Situation Conduct := generalActsDutyBy periodEnd

/-- The witness: the minister on 4 July 2026 with a bylaw out of line with the act. -/
def witness : Situation := { addressee := .minister, actsAlignedAtStart := false }

/-- The witness for čl. 114a st. 2: a preschool institution with a general act out of line. -/
def witness114a : Situation := { addressee := .preschoolInstitution, actsAlignedAtStart := false }

theorem not_compliant {p : Date} (hp : p < dutyStart) (s : Situation)
    (hno : s.actsAlignedAtStart = false) (c : Conduct) : ¬ CompliantBy p s c := by
  intro hc
  rcases hc with h | ⟨_, h1, h2⟩
  · rw [hno] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossibleAt_of_unaligned {p : Date} (hp : p < dutyStart) (s : Situation)
    (hmin : s.addressee = .minister) (hno : s.actsAlignedAtStart = false) :
    ImpossibleDutyAt (bylawsDutyBy p) s :=
  ⟨⟨hmin, fun _ h => by cases h⟩, not_compliant hp s hno⟩

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (bylawsDutyBy p) :=
  ⟨witness, impossibleAt_of_unaligned hp witness rfl rfl⟩

/-- čl. 112a as written is an impossible duty: the 30 days ended on 26 December 2025, the duty arose on
4 July 2026. -/
theorem defect : ImpossibleDuty bylawsDuty :=
  impossible_of_periodEnd (by rw [periodEnd_eq, dutyStart_eq]; decide)

/-- čl. 114a st. 2 as written, alike, for a preschool institution. -/
theorem defect_114a : ImpossibleDuty generalActsDuty :=
  ⟨witness114a, ⟨rfl, fun _ h => by cases h⟩,
    not_compliant (by rw [periodEnd_eq, dutyStart_eq]; decide) witness114a rfl⟩

/-- The reading not taken: 30 days from 59/26's entry into force, 3 August 2026: meetable. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (bylawsDutyBy (dutyStart.addDays 30)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 30)) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by rw [dutyStart_eq]; decide +kernel⟩⟩

theorem amending_law_reading_meetable_114a :
    ¬ ImpossibleDuty (generalActsDutyBy (dutyStart.addDays 30)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 30)) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by rw [dutyStart_eq]; decide +kernel⟩⟩

theorem amending_law_periodEnd_eq : dutyStart.addDays 30 = ⟨2026, 8, 3⟩ := by
  rw [dutyStart_eq]; decide +kernel

end BihLaw.Findings.Bih0522CrossCheck
