import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0429, cross-check (MH-565)

Second formalization, written without reading `BihLaw.Findings.Bih0429` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-565, the text in
`corpus/fbih/zakon-o-zdravstvenom-osiguranju/` (30/97 with the five amending acts applied by the project,
not an official consolidation; the dates are those its `meta.json` records) and, for the 1997 wording of
čl. 35 st. 2, the gazette page of 30/97 the corpus was built from (fmoh.gov.ba, decoded with
`scripts/corpus/fbih_health_insurance.py`).

**The texts** (Zakon o zdravstvenom osiguranju, Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11,
36/18, 61/22):

* čl. 35 st. 2, as 7/02 čl. 7 replaced it ("U članu 35. stav 2., mijenja se i glasi"): "Obim prava
  obaveznog zdravstvenog osiguranja iz člana 32. ovog zakona, kao i drugih prava iz obaveznog zdravstvenog
  osiguranja (u daljem tekstu: osnovni paket zdravstvenih prava), će utvrditi Parlament Federacije, na
  prijedlog Vlade Federacije, najkasnije u roku od 90 dana od dana stupanja na snagu ovog zakona,
  uključujući pri tom i: - posebne prioritetne federalne programe zdravstvene zaštite koja će se sprovoditi
  na teritoriji Federacije; - prioritetne najsloženije oblike zdravstvene zaštite iz određenih
  specijalističkih djelatnosti koji će se pružati osiguranim licima na teritoriji Federacije."
* čl. 35 st. 2 as 30/97 printed it: "Obim prava obaveznog zdravstvenog osiguranja iz člana 32. ovog zakona,
  za svaku kalendarsku godinu utvrdit će Parlament Federacije." No period of 90 days, no proposal of the
  Government, no "drugih prava", no programmes: the 90 days, and the package they are set for, are 7/02's.
* čl. 35 st. 3 (inserted by 7/02 čl. 7): "Do donošenja osnovnog paketa zdravstvenih prava, Vlada Federacije
  će privremeno utvrditi prioritetne federalne programe …". A duty of the Government in the meantime; it
  neither exempts the Parliament nor moves the period, so it is no exception of st. 2.
* čl. 129: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u \"Službenim novinama Federacije
  BiH\"."
* 7/02 čl. 24 (an article of the amending act, not applied to the text; `meta.json` notes, and the
  Government register's text of 7/02): "Ovaj zakon stupa na snagu narednog dana od dana objavljivanja".

**Dates** (`meta.json`): 30/97 published 25 December 1997, so the act is in force on 2 January 1998
(čl. 129, eighth day, the day of publication not counted: `Date.addDays 8`); 90 days from that day end on
2 April 1998 (`periodEnd`). 7/02 published 20 February 2002, in force the next day, 21 February 2002
(`dutyStart`), the day the present st. 2 joins the act. The proof holds for any count of the 90 days that
ends before 21 February 2002 (`impossible_of_periodEnd`), so it rests neither on the count nor on the exact
day 7/02 entered into force, only on its being after 2 April 1998. The days the two Houses voted 7/02 are
not needed and not used.

**What complying means.** The Parliament of the Federation fixes the basic package (`fixesPackage`: the
scope of the rights of čl. 32 and of the other rights of compulsory insurance), on the Government's proposal
(`onGovernmentProposal`), including the priority federal programmes and the priority most complex forms of
care (`includesPrograms`, `includesComplexCare`), on a day `adoptDay` within the period. What is possible:
st. 2 in this wording governs only from 21 February 2002. The situation is the Parliament on that day with
no basic package of health rights adopted (`packageAdoptedAtStart = false`); a package adopted before would
count as compliance (`CompliantBy`, left disjunct), so the witness excludes it, and any adoption is made on
21 February 2002 or later (`dutyStart ≤ adoptDay`).

**The defect.** The Parliament, with no package on 21 February 2002, must adopt it by 2 April 1998 and can
adopt it only from 21 February 2002: no conduct complies (`defect`). The Parliament in that state is a case
whatever the count (`impossibleAt_of_noPackage`).

**Reading.** St. 2 is a paragraph *of the act* (7/02 čl. 7 replaces st. 2 of čl. 35 of the Zakon o
zdravstvenom osiguranju; it is not an article of 7/02 kept on its own), so "stupanja na snagu ovog zakona"
is the act's entry into force under its čl. 129, as "ovog zakona" in "iz člana 32. ovog zakona" in the same
sentence is the act. Read instead as 7/02's entry into force, the duty is meetable
(`amending_law_reading_meetable`): the legislature very likely meant that. The duty's bearer is the
legislature itself; a duty the act lays on the Parliament is still a duty of the text, and nothing in the
act makes it otherwise. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0429CrossCheck

open BihLaw

/-- 30/97, published 25 December 1997 (`meta.json`, the issue's masthead). -/
def published30_97 : Date := ⟨1997, 12, 25⟩

/-- The act's entry into force (čl. 129): the eighth day after publication. -/
def inForce30_97 : Date := published30_97.addDays 8

theorem inForce30_97_eq : inForce30_97 = ⟨1998, 1, 2⟩ := by decide

/-- 90 days from the act's entry into force ("najkasnije u roku od 90 dana"). -/
def periodEnd : Date := inForce30_97.addDays 90

theorem periodEnd_eq : periodEnd = ⟨1998, 4, 2⟩ := by decide +kernel

/-- 7/02, published 20 February 2002 (`meta.json` notes). -/
def published7_02 : Date := ⟨2002, 2, 20⟩

/-- 7/02's entry into force (its čl. 24, "narednog dana od dana objavljivanja"): the day st. 2 in its
present wording joins the act. -/
def dutyStart : Date := published7_02.addDays 1

theorem dutyStart_eq : dutyStart = ⟨2002, 2, 21⟩ := by decide

/-- The body st. 2 addresses, on the day st. 2 in its present wording enters into force. -/
structure Situation where
  /-- "Parlament Federacije" -/
  parliament : Bool
  /-- a basic package of health rights ("osnovni paket zdravstvenih prava") already adopted on the day the
  duty arises -/
  packageAdoptedAtStart : Bool

/-- What the Parliament does: the act it adopts and the day. -/
structure Conduct where
  adoptDay : Date
  /-- "Obim prava obaveznog zdravstvenog osiguranja iz člana 32. ovog zakona, kao i drugih prava iz
  obaveznog zdravstvenog osiguranja … će utvrditi" -/
  fixesPackage : Bool
  /-- "na prijedlog Vlade Federacije" -/
  onGovernmentProposal : Bool
  /-- "posebne prioritetne federalne programe zdravstvene zaštite" -/
  includesPrograms : Bool
  /-- "prioritetne najsloženije oblike zdravstvene zaštite iz određenih specijalističkih djelatnosti" -/
  includesComplexCare : Bool

def zzo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22",
    article }

/-- Complying with čl. 35 st. 2 when the period ends on `p`: a package already adopted, or the package
fixed, on the Government's proposal and with both priority items, on a day the duty governs and within the
period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.packageAdoptedAtStart = true ∨
    (c.fixesPackage = true ∧ c.onGovernmentProposal = true ∧ c.includesPrograms = true ∧
      c.includesComplexCare = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p)

/-- čl. 35 st. 2 (7/02), with the period ending on `p`. Its one condition: the addressee is the Parliament
of the Federation ("će utvrditi Parlament Federacije"). No exception is written (st. 3 is a separate,
interim duty of the Government). -/
def packageDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zzo "čl. 35 st. 2"
    enacted := 20020221
    scope := fun s => s.parliament = true
    deontic := .duty (CompliantBy p) }

/-- čl. 35 st. 2 as written: 90 days from the act's entry into force, 2 April 1998. -/
def packageDuty : Norm Situation Conduct := packageDutyBy periodEnd

/-- The witness: the Parliament on 21 February 2002, with no basic package adopted. -/
def witness : Situation := { parliament := true, packageAdoptedAtStart := false }

/-- The Parliament with no package on the day the duty arises is a case, for any count of the 90 days that
ends before that day. -/
theorem impossibleAt_of_noPackage {p : Date} (hp : p < dutyStart) (s : Situation)
    (hpar : s.parliament = true) (hno : s.packageAdoptedAtStart = false) :
    ImpossibleDutyAt (packageDutyBy p) s := by
  refine ⟨⟨hpar, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, _, _, _, h1, h2⟩
  · rw [hno] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (packageDutyBy p) :=
  ⟨witness, impossibleAt_of_noPackage hp witness rfl rfl⟩

/-- čl. 35 st. 2 as written is an impossible duty: the period ended on 2 April 1998, the duty arose on
21 February 2002. -/
theorem defect : ImpossibleDuty packageDuty := by
  show ImpossibleDuty (packageDutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- The reading not taken: 90 days from 7/02's entry into force, 22 May 2002. Read so, the Parliament
complies by fixing the package on the Government's proposal on 21 February 2002. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (packageDutyBy (dutyStart.addDays 90)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 90)) rfl
    fun _ _ => ⟨⟨dutyStart, true, true, true, true⟩, Or.inr ⟨rfl, rfl, rfl, rfl, Nat.le_refl _,
      by rw [dutyStart_eq]; decide +kernel⟩⟩

theorem amending_law_periodEnd_eq : dutyStart.addDays 90 = ⟨2002, 5, 22⟩ := by
  rw [dutyStart_eq]; decide +kernel

end BihLaw.Findings.Bih0429CrossCheck
