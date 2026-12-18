import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0534, cross-check (MH-571)

Second formalization, written without reading `BihLaw.Findings.Bih0534` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-571, the text in
`corpus/state/zakon-o-ministarstvima-i-drugim-organima-uprave-bosne-i-hercegovine/` (the Parliamentary Assembly's
unofficial consolidated text of January 2019; `meta.json`, with its `validity`), and the amending law 103/09 as the
Ministry of Justice of BiH's law library posts it (mpr.gov.ba, `Izm i dop Zak o min BJ 103_09.pdf`, read through
the Wayback Machine as `meta.json` describes for the other amending laws; Serbian edition: "Savjet ministara",
"donijeće").

**The texts** (Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine, Službeni glasnik BiH 5/03, 42/03,
26/04, 42/04, 45/06, 88/07, 35/09, 59/09, 103/09, 87/12, 6/13, 19/16, 83/17), "VII - PRIJELAZNE I ZAVRŠNE
ODREDBE":

* čl. 29a: "Stupanjem na snagu ovog zakona, Arhiv Bosne i Hercegovine će, u skladu sa Zakonom o arhivskoj građi i
  Arhivu Bosne i Hercegovine (\"Službeni glasnik BiH\", broj 16/01), preuzeti Arhiv i dokumentaciju Uprave za
  geodetske i imovinskopravne poslove, a odluku o statusu opreme, inventara, sredstava za rad, službenih prostorija i
  zaposlenih u upravi, donijet će Vijeće ministara, na prijedlog Ministarstva civilnih poslova, u roku od 60 dana od
  dana stupanja na snagu ovog zakona."
* čl. 32: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u \"Službenom glasniku BiH\"."
* 103/09 čl. 13: "Iza člana 29. dodaje se novi član 29a. koji glasi: …" (the same words, Serbian edition); its
  čl. 16: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u \"Službenom glasniku BiH\"." Both Houses
  adopted it on 30 December 2009 (its preamble). čl. 29 st. 2 (5/03) is the like duty, 90 days, for the bodies of
  čl. 29 st. 1; čl. 31 (replaced by 103/09 čl. 14) also counts "od dana stupanja na snagu ovog zakona".

**Dates.** 5/03 published 7 March 2003, in force 15 March 2003 (`meta.json` `validity`, čl. 32, `Date.addDays 8`);
60 days end on 14 May 2003 (`periodEnd`). 103/09 published 30 December 2009 (the act list of Službeni glasnik BiH,
as read in MH-543 and recorded in `documentation/screening/mh-543.json`), in force on the eighth day (its čl. 16):
7 January 2010 (`dutyStart`). The proof needs only that the period ends before the day čl. 29a joins the act
(`impossible_of_periodEnd`); 103/09 was adopted on 30 December 2009, so any day of its publication gives that
(`periodEnd_before_adoption`).

**What complying means.** The Council of Ministers decides on the status of the equipment, inventory, means of
work, premises and staff of the Uprava (`decidesStatus`), on the proposal of the Ministry of Civil Affairs
(`onMinistryProposal`), on a day within the period. What is possible: čl. 29a governs from 7 January 2010; a
decision already taken under it on that day would count (left disjunct of `CompliantBy`), so the witness is the
Council with no decision (`decidedAtStart = false`), and any decision falls on that day or later.

**The defect.** The Council, with no decision on 7 January 2010, had to decide by 14 May 2003 and can decide only
from 7 January 2010: no conduct complies (`defect`). The Archive's takeover, due "Stupanjem na snagu ovog zakona"
(15 March 2003 read in the act), is the same shape (`archive_defect`); the finding's duty is the Council's.

**Reading.** čl. 29a is an article *of the act*: 103/09 inserts it after čl. 29 among the act's transitional
provisions, where "ovog zakona" names the act (čl. 29 st. 1 "Shodno odredbama ovog zakona", čl. 31, čl. 32). So
"stupanja na snagu ovog zakona" is the act's entry into force under čl. 32. Read as 103/09's entry into force, the
duty is meetable (`amending_law_reading_meetable`); the legislature very likely meant that. The consolidated text is
unofficial, but čl. 29a in it is word for word the text of 103/09 čl. 13 (Serbian edition aside). No exception is
written.
-/

namespace BihLaw.Findings.Bih0534CrossCheck

open BihLaw

/-- 5/03, published 7 March 2003 (`meta.json`). -/
def published5_03 : Date := ⟨2003, 3, 7⟩

/-- The act's entry into force (čl. 32). -/
def inForce5_03 : Date := published5_03.addDays 8

theorem inForce5_03_eq : inForce5_03 = ⟨2003, 3, 15⟩ := by decide +kernel

/-- 60 days from the act's entry into force. -/
def periodEnd : Date := inForce5_03.addDays 60

theorem periodEnd_eq : periodEnd = ⟨2003, 5, 14⟩ := by decide +kernel

/-- 103/09, published 30 December 2009 (the gazette's act list, MH-543). -/
def published103_09 : Date := ⟨2009, 12, 30⟩

/-- 103/09 in force on the eighth day (its čl. 16): čl. 29a governs from this day. -/
def dutyStart : Date := published103_09.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2010, 1, 7⟩ := by decide +kernel

/-- The Council of Ministers on the day čl. 29a enters into force. -/
structure Situation where
  /-- "Vijeće ministara" -/
  councilOfMinisters : Bool
  /-- a decision on the status of the Uprava's equipment, premises and staff already taken on that day -/
  decidedAtStart : Bool

/-- What the Council does: its decision, and the day. -/
structure Conduct where
  decisionDay : Date
  /-- "odluku o statusu opreme, inventara, sredstava za rad, službenih prostorija i zaposlenih u upravi, donijet će" -/
  decidesStatus : Bool
  /-- "na prijedlog Ministarstva civilnih poslova" -/
  onMinistryProposal : Bool

def zmou (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 5/03, 42/03, 26/04, 42/04, 45/06, 88/07, 35/09, 59/09, 103/09, 87/12, 6/13, 19/16, 83/17",
    article }

/-- Complying with čl. 29a when the period ends on `p`: a decision already taken, or the decision taken on the
Ministry's proposal on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.decidedAtStart = true ∨
    (c.decidesStatus = true ∧ c.onMinistryProposal = true ∧ dutyStart ≤ c.decisionDay ∧ c.decisionDay ≤ p)

/-- čl. 29a (the Council's duty), with the period ending on `p`. Its one condition: the addressee is the Council of
Ministers. No exception. -/
def statusDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zmou "čl. 29a"
    enacted := 20100107
    scope := fun s => s.councilOfMinisters = true
    deontic := .duty (CompliantBy p) }

/-- čl. 29a as written: 60 days from the act's entry into force, 14 May 2003. -/
def statusDuty : Norm Situation Conduct := statusDutyBy periodEnd

/-- The witness: the Council of Ministers on 7 January 2010, with no decision on the Uprava's status. -/
def witness : Situation := { councilOfMinisters := true, decidedAtStart := false }

theorem impossibleAt_of_noDecision {p : Date} (hp : p < dutyStart) (s : Situation)
    (hc : s.councilOfMinisters = true) (hn : s.decidedAtStart = false) :
    ImpossibleDutyAt (statusDutyBy p) s := by
  refine ⟨⟨hc, fun _ h => by cases h⟩, ?_⟩
  intro c hcomp
  rcases hcomp with h | ⟨_, _, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (statusDutyBy p) :=
  ⟨witness, impossibleAt_of_noDecision hp witness rfl rfl⟩

/-- čl. 29a as written is an impossible duty: the 60 days ended on 14 May 2003, the duty arose on 7 January 2010. -/
theorem defect : ImpossibleDuty statusDuty :=
  impossible_of_periodEnd (by decide +kernel)

/-- Whatever the day of publication of 103/09 (adopted 30 December 2009), the period ended years before it. -/
theorem periodEnd_before_adoption : periodEnd < (⟨2009, 12, 30⟩ : Date) := by decide +kernel

/-- The Archive's takeover, due on the act's entry into force (15 March 2003), and possible only from the day
čl. 29a governs: no day is both. -/
theorem archive_defect (d : Date) (h : dutyStart ≤ d) : d ≠ inForce5_03 := by
  intro hd
  rw [hd] at h
  exact absurd h (by decide +kernel)

/-- The reading not taken: 60 days from 103/09's entry into force, 8 March 2010. Read so, the Council complies by
deciding on the Ministry's proposal on 7 January 2010. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (statusDutyBy (dutyStart.addDays 60)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 60)) rfl
    fun _ _ => ⟨⟨dutyStart, true, true⟩, Or.inr ⟨rfl, rfl, Nat.le_refl _, by decide +kernel⟩⟩

theorem amending_law_periodEnd_eq : dutyStart.addDays 60 = ⟨2010, 3, 8⟩ := by decide +kernel

end BihLaw.Findings.Bih0534CrossCheck
