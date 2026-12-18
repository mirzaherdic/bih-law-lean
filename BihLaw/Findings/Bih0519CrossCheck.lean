import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0519, cross-check (MH-569)

Second formalization, written without reading `BihLaw.Findings.Bih0519`, the finding's explanation, its
`FINDINGS.md` entry or the certifying PR (docs/method.md, "Cross-check"). Written from the claim in MH-569
and the text in `corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/`
(2/06 with the amending laws applied by the project, not an official consolidation), its edit list
`scripts/corpus/amendments/fbih-zakon-o-prostornom-planiranju-…json`, and the Government register's copy of
4/10 (fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/3bos.htm, read for this session).

**The texts** (Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i
Hercegovine, Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24):

* čl. 111 st. 5: "Federalni ministar donijet će propise iz člana 29. stav 4 čl. 30. stav 2.; čl. 76. stav
  2.; čl. 81. stav 5. i čl. 83. stav 5. ovog Zakona u roku tri mjeseca od dana stupanja na snagu ovog
  Zakona." The words "člana 29. stav 4" were added by 4/10 čl. 41 ("U članu 111. stav 5. iza riječi \"iz\"
  dodaju se riječi: \"člana 29. stav 4\""); the period was in st. 5 as 2/06 printed it and 4/10 left it.
* čl. 29 st. 4, inserted by 4/10 čl. 9 ("U članu 29. iza stava 3. dodaje se novi stav 4."): "Evidencija,
  arhiviranje i uvid u planske dokumente iz nadležnosti Federacije uredit će se pravilnikom kojeg donosi
  Ministar." The act names the Federal Ministry of Spatial Planning "Ministarstvo" (čl. 8 st. 3);
  "Ministar" and "Federalni ministar" are its minister, one person, the addressee of both provisions.
* čl. 118: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u ”Službenim novinama Federacije
  BiH”."
* 4/10 čl. 46 (an article of the amending law, not part of the act): "Ovaj zakon stupa na snagu osmog dana
  od dana objavljivanja u \"Službenim novinama Federacije BiH\"."

**Dates.** 2/06 published 18 January 2006 (`meta.json`, act list of 2/06), so the act is in force on
26 January 2006 (čl. 118, eighth day, day of publication not counted: `Date.addDays 8`); three months from
that day end on 26 April 2006 (`periodEnd`, the same day number three months on). 4/10 published
27 January 2010 (act list of Službene novine FBiH 4/10 on sluzbenilist.ba, `gazette_toc.py --gazette fbih
--from 2010 --to 2010 --match 'PROSTORNOM PLANIRANJU'`, read 2026-12-18: "4/10 [27.1.2010.]"), in force on
4 February 2010 (`dutyStart`), the day čl. 29 st. 4 and the item "člana 29. stav 4" of čl. 111 st. 5 join
the act. The proof holds for any count of the period that ends before 4 February 2010
(`impossible_of_periodEnd`), also any count up to a year (`defect_any_count_within_year`), so it rests
neither on how months are counted nor on the exact day 4/10 entered into force.

**What complying means.** The Federal minister adopts the rulebook on records, archiving and inspection of
the planning documents of Federation competence (`adoptsRulebook`), on a day within the period. What is
possible: the duty, and the rulebook's legal basis, exist only from 4 February 2010. The situation is the
minister on that day with no such rulebook (`rulebookAtStart = false`); a rulebook already adopted would
count as compliance (left disjunct of `CompliantBy`), so the witness excludes it, and any adoption is then
made on 4 February 2010 or later (`dutyStart ≤ adoptDay`).

**Scope.** One condition: the addressee is the Federal minister. No exception is written in čl. 111 or
čl. 29; the other rulebooks of st. 5 (čl. 30 st. 2, 76 st. 2, 81 st. 5, 83 st. 5) are separate items with a
2/06 basis and are not part of this duty.

**Reading.** St. 5 is a paragraph of the act, so "stupanja na snagu ovog Zakona" is the act's entry into
force under čl. 118, as "ovog Zakona" earlier in the same sentence names the act. Read instead as 4/10's
entry into force, the duty is meetable (`amending_law_reading_meetable`, to 4 May 2010); the legislature
very likely meant that, but the words stand in the act. The finding rests on the literal reading.
-/

namespace BihLaw.Findings.Bih0519CrossCheck

open BihLaw

/-- 2/06, published 18 January 2006 (`meta.json`). -/
def published2_06 : Date := ⟨2006, 1, 18⟩

/-- The act's entry into force (čl. 118): the eighth day after publication. -/
def inForce2_06 : Date := published2_06.addDays 8

theorem inForce2_06_eq : inForce2_06 = ⟨2006, 1, 26⟩ := by decide

/-- "u roku tri mjeseca od dana stupanja na snagu ovog Zakona": 26 April 2006. -/
def periodEnd : Date := ⟨2006, 4, 26⟩

theorem periodEnd_valid : periodEnd.Valid := by decide

/-- 4/10, published 27 January 2010 (act list of the issue). -/
def published4_10 : Date := ⟨2010, 1, 27⟩

/-- 4/10's entry into force (its čl. 46, eighth day): the day čl. 29 st. 4 and the duty exist. -/
def dutyStart : Date := published4_10.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2010, 2, 4⟩ := by decide

/-- The addressee on the day the duty arises. -/
structure Situation where
  /-- "Federalni ministar" (čl. 111 st. 5), "Ministar" (čl. 29 st. 4) -/
  federalMinister : Bool
  /-- a rulebook on "Evidencija, arhiviranje i uvid u planske dokumente iz nadležnosti Federacije" already
  adopted on the day the duty arises -/
  rulebookAtStart : Bool

/-- What the minister does: the rulebook adopted and the day. -/
structure Conduct where
  adoptDay : Date
  /-- "propise iz člana 29. stav 4": the rulebook on records, archiving and inspection of planning
  documents of Federation competence -/
  adoptsRulebook : Bool

def zppkz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
    article }

/-- Complying with čl. 111 st. 5 (item čl. 29 st. 4) when the period ends on `p`: the rulebook already
adopted, or adopted on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.rulebookAtStart = true ∨
    (c.adoptsRulebook = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p)

/-- čl. 111 st. 5, the item "člana 29. stav 4", with the period ending on `p`. Its one condition: the
addressee is the Federal minister. No exception. -/
def rulebookDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zppkz "čl. 111 st. 5"
    enacted := 20100204
    scope := fun s => s.federalMinister = true
    deontic := .duty (CompliantBy p) }

/-- čl. 111 st. 5 as written: three months from the act's entry into force, 26 April 2006. -/
def rulebookDuty : Norm Situation Conduct := rulebookDutyBy periodEnd

/-- The witness: the Federal minister on 4 February 2010 with no rulebook under čl. 29 st. 4. -/
def witness : Situation := { federalMinister := true, rulebookAtStart := false }

/-- The minister with no rulebook on the day the duty arises is a case, for any period that ends before
that day. -/
theorem impossibleAt_of_noRulebook {p : Date} (hp : p < dutyStart) (s : Situation)
    (hmin : s.federalMinister = true) (hno : s.rulebookAtStart = false) :
    ImpossibleDutyAt (rulebookDutyBy p) s := by
  refine ⟨⟨hmin, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, h1, h2⟩
  · rw [hno] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (rulebookDutyBy p) :=
  ⟨witness, impossibleAt_of_noRulebook hp witness rfl rfl⟩

/-- čl. 111 st. 5 (item čl. 29 st. 4) as written is an impossible duty: the period ended on 26 April 2006,
the duty arose on 4 February 2010. -/
theorem defect : ImpossibleDuty rulebookDuty :=
  impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- However the three months are counted, a period of at most a year from the act's entry into force ends
before 4 February 2010. -/
theorem defect_any_count_within_year {p : Date} (hp : p ≤ inForce2_06.addDays 366) :
    ImpossibleDuty (rulebookDutyBy p) := by
  apply impossible_of_periodEnd
  have h : inForce2_06.addDays 366 < dutyStart := by rw [inForce2_06_eq, dutyStart_eq]; decide +kernel
  rw [Date.le_def] at hp
  rw [Date.lt_def] at h ⊢
  omega

/-- The reading not taken: three months from 4/10's entry into force, 4 May 2010. Read so, the minister
complies by adopting the rulebook on 4 February 2010. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (rulebookDutyBy ⟨2010, 5, 4⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2010, 5, 4⟩) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by rw [dutyStart_eq]; decide⟩⟩

end BihLaw.Findings.Bih0519CrossCheck
