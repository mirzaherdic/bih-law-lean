import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0518, cross-check (MH-568)

Second formalization, written without reading `BihLaw.Findings.Bih0518` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-568, the text in
`corpus/canton-unsko-sanski/zakon-o-univerzitetu-u-bihacu/` (the official consolidated text 24/17, with 25/17 and
19/25 applied by the project; neither touches čl. 50 or 50a) and, for the dates, the issues 16/09 and 11/16 of
Službeni glasnik Unsko-sanskog kantona from the gazette archive (sluzbeniglasnikusk.com, the files MH-557 downloaded:
ids 175 and 18).

**The texts** (Zakon o Univerzitetu u Bihaću, Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni tekst,
25/17, 19/25):

* čl. 50a (11/16 čl. 9, inserted there as "član 49. a."): "Senat Univerziteta je u obavezi u narednih 90 dana od dana
  stupanja na snagu ovog zakona usaglasiti odredbe statuta Univerziteta u Bihaću sa odredbama ovog zakona i isti
  uputiti Skupštini kantona."
* čl. 50: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u „službenom glasniku Unsko sanskog kantona."
  (16/09's čl. 50, kept in the consolidated text.)
* čl. 51: the consolidated text comprises the Zakon 16/09 and the amending laws 4/11, 6/13, 22/13, 2/15 and 11/16,
  "a u kojima je naznačen dan njihovog stupanja na snagu". It says where each act's day of entry into force is
  stated; it does not say which day "ovog zakona" in čl. 50a means.
* čl. 52 (19/25): "Senat Univerziteta u Bihaću je u obavezi u narednih 90 dana od dana stupanja na snagu izmjena i
  dopuna ovog Zakona, usaglasiti odredbe Statuta …". A later duty in other words (from the amendments' entry into
  force); it neither repeals čl. 50a nor moves its period, so it is no exception.
* 16/09 (masthead "Godina XIII - Broj 16 / 16. oktobra 2009."; adopted on 23 September 2009), its čl. 50 as above.
* 11/16 (masthead "Godina XX - Broj 11 / Ponedjeljak, 8. augusta 2016."; adopted on 2 August 2016), its čl. 12:
  "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja …".

**Dates.** The act in force on 24 October 2009 (čl. 50, `Date.addDays 8` of 16 October 2009); the 90 days end on
22 January 2010 (`periodEnd`, `Date.addDays 90`). 11/16 in force on 16 August 2016 (`dutyStart`), the day čl. 50a
joins the act. The proof holds for any period end before 16 August 2016 (`impossible_of_periodEnd`).

**What complying means.** The Senate aligns the statute with the act (`aligns`) and sends it to the cantonal
Assembly (`sendsToAssembly`) on a day within the period. What is possible: čl. 50a governs only from 16 August 2016.
The situation is the Senate on that day with a statute not aligned with the provisions 11/16 changed
(`alignedAtStart = false`); a statute already aligned would count (left disjunct of `CompliantBy`), so the witness
excludes it, and any alignment falls on that day or later.

**The defect.** The Senate, with a statute not aligned on 16 August 2016, had to align it and send it by 22 January
2010 and can do so only from 16 August 2016 (`defect`).

**Reading.** čl. 50a is an article *of the act*: 11/16 čl. 9 inserts it after čl. 49 of the Zakon o Univerzitetu u
Bihaću, and in the same sentence "sa odredbama ovog zakona" is the act's provisions (the statute is aligned with the
whole act). So "stupanja na snagu ovog zakona" is the act's entry into force under čl. 50. Read as 11/16's entry into
force, the duty is meetable (`amending_law_reading_meetable`); the Assembly very likely meant that, and čl. 52 (2025)
shows how it words a period that runs from amendments. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0518CrossCheck

open BihLaw

/-- 16/09, published 16 October 2009 (masthead). -/
def published16_09 : Date := ⟨2009, 10, 16⟩

/-- The act's entry into force (čl. 50). -/
def inForce : Date := published16_09.addDays 8

theorem inForce_eq : inForce = ⟨2009, 10, 24⟩ := by decide

/-- "u narednih 90 dana od dana stupanja na snagu ovog zakona". -/
def periodEnd : Date := inForce.addDays 90

theorem periodEnd_eq : periodEnd = ⟨2010, 1, 22⟩ := by decide +kernel

/-- 11/16, published 8 August 2016 (masthead). -/
def published11_16 : Date := ⟨2016, 8, 8⟩

/-- 11/16's entry into force (its čl. 12): the day čl. 50a joins the act. -/
def dutyStart : Date := published11_16.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2016, 8, 16⟩ := by decide

/-- The body čl. 50a addresses, on the day it enters into force. -/
structure Situation where
  /-- "Senat Univerziteta" -/
  senate : Bool
  /-- the statute already aligned with the act on that day -/
  alignedAtStart : Bool

structure Conduct where
  /-- "usaglasiti odredbe statuta Univerziteta u Bihaću sa odredbama ovog zakona" -/
  aligns : Bool
  /-- "i isti uputiti Skupštini kantona" -/
  sendsToAssembly : Bool
  day : Date

def zub (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o Univerzitetu u Bihaću"
    gazette := "Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni tekst, 25/17, 19/25"
    article }

/-- Complying with čl. 50a, the period ending on `p`: the statute already aligned, or aligned and sent to the
Assembly on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.alignedAtStart = true ∨
    (c.aligns = true ∧ c.sendsToAssembly = true ∧ dutyStart ≤ c.day ∧ c.day ≤ p)

/-- čl. 50a, the period ending on `p`. Its one condition: the Senate of the University ("Senat Univerziteta je u
obavezi"). No exception is written (čl. 52 is a later, separate duty). -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zub "čl. 50a"
    enacted := 20160816
    scope := fun s => s.senate = true
    deontic := .duty (CompliantBy p) }

/-- čl. 50a as written: 90 days from 24 October 2009. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the Senate on 16 August 2016 with a statute not aligned. -/
def witness : Situation := { senate := true, alignedAtStart := false }

theorem impossibleAt_of_notAligned {p : Date} (hp : p < dutyStart) (s : Situation) (hs : s.senate = true)
    (hn : s.alignedAtStart = false) : ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨⟨hs, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, _, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt_of_notAligned hp witness rfl rfl⟩

/-- čl. 50a as written is an impossible duty: the 90 days ended on 22 January 2010, the duty arose on 16 August
2016. -/
theorem defect : ImpossibleDuty duty := by
  show ImpossibleDuty (dutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- The reading not taken: 90 days from 11/16's entry into force, 14 November 2016. Read so, the Senate complies by
aligning the statute and sending it on 16 August 2016. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy (dutyStart.addDays 90)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 90)) rfl
    fun _ _ => ⟨⟨true, true, dutyStart⟩, Or.inr ⟨rfl, rfl, Nat.le_refl _,
      Date.le_addDays (by rw [dutyStart_eq]; decide) 90⟩⟩

theorem amending_law_periodEnd_eq : dutyStart.addDays 90 = ⟨2016, 11, 14⟩ := by
  rw [dutyStart_eq]; decide +kernel

end BihLaw.Findings.Bih0518CrossCheck
