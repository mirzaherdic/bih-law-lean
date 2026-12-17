import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0440, cross-check (MH-554)

Second formalization, written without reading `BihLaw.Findings.Bih0440` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-554 and the text in
`corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/`
(2/06 with the eight amending laws applied by the project, not an official consolidation; see its
`meta.json` and the edit list `scripts/corpus/amendments/fbih-zakon-o-prostornom-planiranju-…json`).

**The texts** (Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i
Hercegovine, Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24):

* čl. 116a, inserted into the act by 4/10 čl. 44 (the edit list: `insert_article`, "after čl. 116"), in
  chapter "IX. PRIJELAZNE I ZAVRŠNE ODREDBE" of the act: "Skupštine kantona dužne su uskladiti kantonalne
  zakone iz oblasti prostornog uređenja sa odredbama ovog zakona u roku od šest mjeseci od dana stupanja na
  snagu ovoga zakona".
* čl. 118: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u ”Službenim novinama Federacije
  BiH”."
* čl. 116 and 117, the other transitional articles of the same chapter, use "ovog Zakona" for the act
  (čl. 117: "Danom stupanja na snagu ovog Zakona prestaje da važi Zakon o prostornom uređenju … 52/02",
  which can only be the act of 2006).

**Dates.** 2/06 published 18 January 2006 (`meta.json` `published`, from the act list of Službene novine
FBiH 2/06), so in force on 26 January 2006 (čl. 118, eighth day, the day of publication not counted:
`Date.addDays 8`). Six months from that day end on 26 July 2006 (`periodEnd`, counted by hand: the act gives
no rule for months, and any count of six months from January 2006 ends in 2006). 4/10 is an issue of 2010
and enters into force on the eighth day after its publication (`meta.json` notes); the corpus records no
publication day for it, so the duty is taken to arise no earlier than 1 January 2010 (`dutyFloor`), a
weaker condition than the true day (the claim says 4 February 2010, not checked here). The proof holds for
any period end before 1 January 2010 (`impossible_of_periodEnd`), so it rests neither on the count of the
months nor on the exact day 4/10 entered into force.

**What complying means.** The cantonal assembly brings its spatial-planning law in line with the act
(`aligns`), on a day `alignDay` within the period. What is possible: čl. 116a governs only from 4/10's entry
into force, and "sa odredbama ovog zakona" names the provisions as they stand then, including those 4/10
added (zoning plan, location information: čl. 6, 22a–22c, 46a). The situation is an assembly whose law is
not in line with them on that day (`notAlignedAtStart`): an alignment of that law is made on that day or
later (`dutyFloor ≤ alignDay`).

**The defect.** Such an assembly must align its law by 26 July 2006 and can do so only from 2010: no
conduct complies (`defect`). Every such assembly is a case (`impossibleAt_of_notAligned`).

**Reading.** čl. 116a is an article *of the act*: 4/10 inserts it among the act's transitional and final
provisions and does not keep it as an article of its own, and "sa odredbama ovog zakona" in the same
sentence is the act (a cantonal law is aligned with the framework law, not with the amending law alone). So
"stupanja na snagu ovoga zakona" is the act's entry into force under čl. 118. Read instead as the entry into
force of 4/10, the duty is meetable (`amending_law_reading_meetable`); the legislator very likely meant that.
The finding rests on the text as written. The duty has no sanction or exception in the act.
-/

namespace BihLaw.Findings.Bih0440CrossCheck

open BihLaw

/-- 2/06, published 18 January 2006 (`meta.json` `published`). -/
def published2_06 : Date := ⟨2006, 1, 18⟩

/-- The act's entry into force (čl. 118): the eighth day after publication. -/
def inForce2_06 : Date := published2_06.addDays 8

theorem inForce2_06_eq : inForce2_06 = ⟨2006, 1, 26⟩ := by decide

/-- Six months from 26 January 2006 (counted by hand, the same day six months later). -/
def periodEnd : Date := ⟨2006, 7, 26⟩

/-- No earlier than the duty's start: 4/10 is an issue of 2010, in force after its publication. -/
def dutyFloor : Date := ⟨2010, 1, 1⟩

/-- A cantonal assembly under čl. 116a, on the day the article enters into force. -/
structure Situation where
  /-- "Skupštine kantona" -/
  cantonalAssembly : Bool
  /-- it has "kantonalne zakone iz oblasti prostornog uređenja" -/
  hasSpatialLaw : Bool
  /-- that law is not in line with "odredbama ovog zakona" (as 4/10 left them) on the day čl. 116a
  enters into force -/
  notAlignedAtStart : Bool

/-- What the assembly does: the day it amends its law, and whether the amendment brings it in line. -/
structure Conduct where
  alignDay : Date
  aligns : Bool

def zppkz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
    article }

/-- Complying with čl. 116a when the period ends on `p`: the law is brought in line, on a day the duty
governs (no earlier than 2010) and within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.aligns = true ∧ dutyFloor ≤ c.alignDay ∧ c.alignDay ≤ p

/-- čl. 116a, with the period ending on `p`. Conditions: a cantonal assembly, with a cantonal law in the
field of spatial planning ("Skupštine kantona dužne su uskladiti kantonalne zakone iz oblasti prostornog
uređenja"), not yet in line (an aligned law needs no alignment). No exception is written. -/
def alignDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zppkz "čl. 116a"
    scope := fun s => s.cantonalAssembly = true ∧ s.hasSpatialLaw = true ∧ s.notAlignedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 116a as written: six months from the act's entry into force, 26 July 2006. -/
def alignDuty : Norm Situation Conduct := alignDutyBy periodEnd

/-- The witness: a cantonal assembly whose spatial-planning law is not in line with the act as 4/10 left it. -/
def witness : Situation := { cantonalAssembly := true, hasSpatialLaw := true, notAlignedAtStart := true }

/-- Every such assembly is a case, for any period end before 2010. -/
theorem impossibleAt_of_notAligned {p : Date} (hp : p < dutyFloor) (s : Situation)
    (ha : s.cantonalAssembly = true) (hl : s.hasSpatialLaw = true) (hn : s.notAlignedAtStart = true) :
    ImpossibleDutyAt (alignDutyBy p) s := by
  refine ⟨⟨⟨ha, hl, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyFloor) : ImpossibleDuty (alignDutyBy p) :=
  ⟨witness, impossibleAt_of_notAligned hp witness rfl rfl rfl⟩

/-- čl. 116a as written is an impossible duty: the period ended on 26 July 2006, the duty arose in 2010. -/
theorem defect : ImpossibleDuty alignDuty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: six months from 4/10's entry into force, which ends in 2010. Read with any period
end in 2010 (here 31 December 2010), the duty is meetable: an assembly that aligns its law on the last day of
the period complies. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (alignDutyBy ⟨2010, 12, 31⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2010, 12, 31⟩) rfl
    fun _ _ => ⟨⟨⟨2010, 12, 31⟩, true⟩, rfl, by decide, Nat.le_refl _⟩

end BihLaw.Findings.Bih0440CrossCheck
