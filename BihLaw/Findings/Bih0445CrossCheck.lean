import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0445, cross-check (MH-555)

Second formalization, written without reading `BihLaw.Findings.Bih0445` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-555 and the text in
`corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/` (6/12 with 110/16, 62/18 and 90/23 applied by the
project, not an official consolidation; see its `meta.json` and the edit list
`scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-republike-srpske.json`).

**The texts** (Zakon o premjeru i katastru Republike Srpske, Službeni glasnik Republike Srpske 6/12, 110/16,
22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23):

* čl. 179v, inserted by 90/23 čl. 43 (edit list: `insert_article` after čl. 179b), in chapter "XIV OVLAŠĆENJE ZA
  DONOŠENJE PODZAKONSKIH AKATA" of the act. St. 1: "Vlada Republike Srpske, u roku od šest mjeseci od dana
  stupanja na snagu ovog zakona, donijeće: a) Uredbu o visini naknade za članove Komisije za polaganje stručnog
  ispita iz člana 10. stav 10. ovog zakona, b) Odluku o visini naknade za rad komisija za izlaganje iz člana 71.
  stav 7. ovog zakona." St. 2: the director of the Uprava, in the same words, seven rulebooks. St. 3: "Do
  usklađivanja podzakonskih akata iz čl. 179, 179a. i 179b. sa odredbama ovog zakona primjenjivaće se važeći
  podzakonski akti." (it keeps older bylaws in use; it removes no case of st. 1 and is no exception to it).
* čl. 10 st. 9–10 and čl. 71 st. 6–7, inserted by 90/23 čl. 5 and čl. 23: the members' right to a fee and
  "Vlada Republike Srpske donosi Uredbu o visini naknade za članove Komisije za polaganje stručnog ispita",
  "Vlada Republike Srpske donosi Odluku o visini naknade za rad komisija za izlaganje". The two acts st. 1 asks for
  have a basis only from 90/23.
* čl. 201: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske”."
* čl. 198 and 200 ("Stupanjem na snagu ovog zakona … prestaje da važi Zakon o katastru Republike Srpske (… 60/11)")
  use "ovog zakona" for the act of 2012.

**Dates.** 6/12 published 26 January 2012 and 90/23 on 9 October 2023 (meta.json, from the act lists). The act is
in force on 3 February 2012 (čl. 201, `Date.addDays 8`); six months end on 3 August 2012 (`periodEnd`, counted by
hand). 90/23 enters into force on the eighth day (its čl. 48, meta.json): 17 October 2023 (`dutyStart`).

**What complying means.** The Government adopts the act (`adopts`) on a day within the period. What is possible:
st. 1 governs only from 17 October 2023, and in the situation the act is not adopted on that day
(`notAdoptedAtStart`, true of every case: the bases čl. 10 st. 10 and čl. 71 st. 7 did not exist before), so any
adoption falls on that day or later.

**The defect.** The Government had to adopt the uredba by 3 August 2012 and can do so only from 17 October 2023
(`defect`); any period end before 17 October 2023 gives the same (`impossible_of_periodEnd`). St. 2 fails in the
same way (`defect_st2`).

**Reading.** čl. 179v is an article *of the act* (90/23 inserts it into the act's chapter XIV, next to čl. 179a
of 110/16 and 179b of 62/18, and "ovog zakona" in its own items, "iz člana 10. stav 10. ovog zakona", is the act).
So "stupanja na snagu ovog zakona" is the act's entry into force under čl. 201. Read as the entry into force of
90/23 the duty is meetable (`amending_law_reading_meetable`); the legislator very likely meant that. No
exception is written.
-/

namespace BihLaw.Findings.Bih0445CrossCheck

open BihLaw

/-- 6/12, published 26 January 2012 (meta.json). -/
def published6_12 : Date := ⟨2012, 1, 26⟩

/-- The act's entry into force (čl. 201). -/
def inForce6_12 : Date := published6_12.addDays 8

theorem inForce6_12_eq : inForce6_12 = ⟨2012, 2, 3⟩ := by decide

/-- Six months from 3 February 2012. -/
def periodEnd : Date := ⟨2012, 8, 3⟩

/-- 90/23, published 9 October 2023 (meta.json). -/
def published90_23 : Date := ⟨2023, 10, 9⟩

/-- 90/23 in force on the eighth day after publication: čl. 179v governs from this day. -/
def dutyStart : Date := published90_23.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2023, 10, 17⟩ := by decide

/-- Who is addressed. -/
inductive Body where
  | government
  | director
  | other
  deriving DecidableEq

/-- A body and one act on the day čl. 179v enters into force. -/
structure Situation where
  body : Body
  /-- the act is one the paragraph lists for that body -/
  listedAct : Bool
  /-- the act is not adopted on the day the article enters into force -/
  notAdoptedAtStart : Bool

structure Conduct where
  adoptDay : Date
  adopts : Bool

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.adopts = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p

/-- čl. 179v st. 1 (or st. 2 with `b = .director`), period ending on `p`: "Vlada Republike Srpske, u roku od šest
mjeseci od dana stupanja na snagu ovog zakona, donijeće: a) Uredbu … b) Odluku …". Conditions: the body named, an
act the paragraph lists, not yet adopted. No exception. -/
def dutyBy (article : String) (b : Body) (p : Date) : Norm Situation Conduct :=
  { source := zpk article
    scope := fun s => s.body = b ∧ s.listedAct = true ∧ s.notAdoptedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 179v st. 1 as written: six months from 3 February 2012. -/
def duty : Norm Situation Conduct := dutyBy "čl. 179v st. 1" .government periodEnd

/-- The witness: the Government on 17 October 2023 without the uredba of čl. 10 st. 10. -/
def witness : Situation := { body := .government, listedAct := true, notAdoptedAtStart := true }

theorem impossibleAt_of_notAdopted {a : String} {b : Body} {p : Date} (hp : p < dutyStart) (s : Situation)
    (hb : s.body = b) (hl : s.listedAct = true) (hn : s.notAdoptedAtStart = true) :
    ImpossibleDutyAt (dutyBy a b p) s := by
  refine ⟨⟨⟨hb, hl, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {a : String} {b : Body} {p : Date} (hp : p < dutyStart) :
    ImpossibleDuty (dutyBy a b p) :=
  ⟨{ body := b, listedAct := true, notAdoptedAtStart := true },
    impossibleAt_of_notAdopted hp _ rfl rfl rfl⟩

/-- čl. 179v st. 1 as written is an impossible duty: the period ended on 3 August 2012, the duty arose on
17 October 2023. -/
theorem defect : ImpossibleDuty duty :=
  ⟨witness, impossibleAt_of_notAdopted (by decide) witness rfl rfl rfl⟩

/-- čl. 179v st. 2 (the director of the Uprava), the same words. -/
theorem defect_st2 : ImpossibleDuty (dutyBy "čl. 179v st. 2" .director periodEnd) :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: six months from 90/23's entry into force, 17 April 2024. -/
theorem amending_law_reading_meetable :
    ¬ ImpossibleDuty (dutyBy "čl. 179v st. 1" .government ⟨2024, 4, 17⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2024, 4, 17⟩) rfl
    fun _ _ => ⟨⟨⟨2024, 4, 17⟩, true⟩, rfl, by decide, Nat.le_refl _⟩

end BihLaw.Findings.Bih0445CrossCheck
