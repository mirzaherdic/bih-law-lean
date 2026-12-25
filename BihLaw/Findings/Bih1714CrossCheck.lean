import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1714, cross-check (MH-1524)

Second formalization, written without reading `BihLaw.Findings.Bih1714` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1524, the act in `corpus/` and the amending laws.

**The texts** (Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine):

* čl. 8a st. 1: "Nadležni organi dužni su, u roku od pet godina od dana stupanja na snagu ovog zakona, za svakog
  državljanina s evidentiranim prebivalištem izvršiti provjeru ispunjenosti uslova iz člana 8. st. 2., 3. i 4. …"
* čl. 5 st. 1: the "nadležni organ" is a cantonal ministry of the interior, the RS Ministry of the Interior or the
  competent body of Brčko.
* čl. 38: "Ovaj zakon stupa na snagu 30 dana od dana objavljivanja u “ Službenom glasniku BiH“ …"
* 58/15 čl. 3: "Član 8a. mijenja se i glasi: …" (the words above); čl. 10: "Ovaj zakon stupa na snagu osmog dana od
  dana objavljivanja u "Službenom glasniku BiH"." (sluzbenilist.ba, reread in this session.) The čl. 8a that 56/08
  čl. 4 had inserted was another rule (annulment of a false registration), so no such check was due before 58/15; the
  conditions to be checked, čl. 8 st. 2 to 4, are also 58/15's (its čl. 2).

**Dates.** 32/01 in force on 27 January 2002; the five years ended on 27 January 2007. 58/15, published 21 July 2015,
in force on 29 July 2015.

**What complying means.** For each citizen with a registered residence: the check of the conditions of čl. 8 st. 2, 3
and 4 is made within the period. One citizen is enough to break it, so the situation is one citizen. A check already
made when the duty begins counts; otherwise it can be made from that day on. Chapter IV (displaced persons and
returnees) has no rule on this check; no exception is written.

**Reading.** The amending law writes the words into the act, where "ovog zakona" names the act throughout; so "stupanja
na snagu ovog zakona" is the entry into force of 32/01. The other reading (the entry into force of the amending law,
which the legislature evidently meant) makes the duty meetable: `amending_law_reading_meetable`. No other article of
the amending law sets a period for this duty; its final articles were read.

-/

namespace BihLaw.Findings.Bih1714CrossCheck

open BihLaw

/-- The act, 32/01, published 28 December 2001 (`meta.json`). -/
def published32_01 : Date := ⟨2001, 12, 28⟩

def zppb (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15", article }

/-- čl. 38: 30 days from publication. -/
def inForce : Date := published32_01.addDays 30

theorem inForce_eq : inForce = ⟨2002, 1, 27⟩ := by decide +kernel

/-- "u roku od pet godina": the same day five years later. -/
def fiveYearsFrom (d : Date) : Date := { d with year := d.year + 5 }

def periodEnd : Date := fiveYearsFrom inForce

theorem periodEnd_eq : periodEnd = ⟨2007, 1, 27⟩ := by decide +kernel

/-- 58/15 (published 21 July 2015) in force on the eighth day: čl. 8a st. 1 governs from this day. -/
def dutyStart : Date := (⟨2015, 7, 21⟩ : Date).addDays 8

theorem dutyStart_eq : dutyStart = ⟨2015, 7, 29⟩ := by decide +kernel

/-- An authority and one citizen, on a day. -/
structure Situation where
  day : Date
  /-- "Nadležni organi" (čl. 5 st. 1) -/
  competentAuthority : Bool
  /-- "državljanina" (čl. 3 tač. 1) -/
  citizen : Bool
  /-- "s evidentiranim prebivalištem" -/
  residenceRegistered : Bool
  /-- the check of this citizen's residence was already made when čl. 8a st. 1 began to govern -/
  alreadyChecked : Bool

/-- What the authority does for that citizen. -/
structure Conduct where
  checkDay : Date
  /-- "izvršiti provjeru ispunjenosti uslova iz člana 8. st. 2., 3. i 4." -/
  checksConditions : Bool

def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.alreadyChecked = true ∨ (c.checksConditions = true ∧ dutyStart ≤ c.checkDay ∧ c.checkDay ≤ p)

/-- čl. 8a st. 1 with the period ending on `p`. Conditions: a competent authority, a citizen, a registered residence,
and a day on which the paragraph is law. -/
def checkDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zppb "čl. 8a st. 1"
    enacted := 20150729
    scope := fun s => dutyStart ≤ s.day ∧ s.competentAuthority = true ∧ s.citizen = true ∧
      s.residenceRegistered = true
    deontic := .duty (CompliantBy p) }

/-- čl. 8a st. 1 as written: five years from the act's entry into force. -/
def checkDuty : Norm Situation Conduct := checkDutyBy periodEnd

/-- The witness: a competent authority on 29 July 2015 and a citizen whose registered residence is not yet checked. -/
def witness : Situation :=
  { day := dutyStart, competentAuthority := true, citizen := true, residenceRegistered := true,
    alreadyChecked := false }

/-- Every unchecked residence is a case, on every day the duty governs, if the period ended before it began. -/
theorem impossibleAt {p : Date} (hp : p < dutyStart) (s : Situation) (hs : (checkDutyBy p).scope s)
    (hn : s.alreadyChecked = false) : ImpossibleDutyAt (checkDutyBy p) s := by
  refine ⟨⟨hs, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

/-- čl. 8a st. 1 as written is an impossible duty: the authority of the witness has to have made by 27 January 2007 a
check it is bound to make, and can make under čl. 8a, only from 29 July 2015. -/
theorem defect : ImpossibleDuty checkDuty :=
  ⟨witness, impossibleAt (by decide +kernel) witness ⟨Nat.le_refl _, rfl, rfl, rfl⟩ rfl⟩

/-- The reading not taken: five years from the entry into force of 58/15, to 29 July 2020. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (checkDutyBy (fiveYearsFrom dutyStart)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (fiveYearsFrom dutyStart)) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by decide +kernel⟩⟩

end BihLaw.Findings.Bih1714CrossCheck
