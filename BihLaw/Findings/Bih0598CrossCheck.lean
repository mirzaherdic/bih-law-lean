import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0598, cross-check (MH-686)

Second formalization, written without reading `BihLaw.Findings.Bih0598` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-686, the text in
`corpus/fbih/zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine/` (33/02 with the eight amending acts applied,
`meta.json`), the amending law 40/10 as the Government of FBiH's register posts it
(`fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/26bos.html`) and the gazette's act lists (the 2002 register page;
`scripts/corpus/gazette_toc.py --gazette … --from 2010 --to 2010 --match 'POREZNOJ UPRAVI'`).

**The texts** (Zakon o Poreznoj upravi Federacije Bosne i Hercegovine, Službene novine Federacije BiH 33/02, 28/04,
57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22; "XVIII - PODZAKONSKI AKTI I MIŠLJENJA FEDERALNE POREZNE UPRAVE" and
"XIX - PRIJELAZNE I ZAVRŠNE ODREDBE"):

* čl. 96 st. 1: "Porezna uprava dužna je, na zahtjev poreznih obveznika, davati mišljenja i odgovore na pitanja u
  vezi sa primjenom propisa kojima se reguliraju porezi, doprinosi i takse, a za čiju naplatu i kontrolu je
  nadležna."
* čl. 96 st. 2: "Način i postupak davanja mišljenja iz prethodnog stava propisat će ministar podzakonskim aktom u
  roku od šezdeset (60) dana od dana stupanja na snagu ovog zakona."
* čl. 99: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u ''Službenim novinama Federacije BiH'', a
  njegova primjena počinje po isteku trideset dana od dana stupanja na snagu ovog zakona."
* čl. 3 tač. (13) names "Federalnog ministarstva finansija - Federalnog ministarstva financija (u daljem
  tekstu: Ministarstvo)"; čl. 95 st. 1: "Ministarstvo izdaje … podzakonske akte za provedbu ovog ili drugih poreznih
  zakona." "ministar" in čl. 96 st. 2 is read as the minister heading the Ministarstvo, the Federal Minister of
  Finance (the act defines no other minister).
* 40/10 čl. 46: "Član 96. mijenja se i glasi:" st. 1 and 2 in the words above; its čl. 48: "Ovaj zakon stupa na
  snagu osmog dana od dana objavljivanja u “Službenim novinama Federacije BiH“." Its čl. 47 asks for a consolidated
  text of the act. Before 40/10, čl. 96 began "Porezna uprava može izdavati" (the amendment file's `expect`): st. 1's
  duty to give opinions, and the bylaw st. 2 asks for on giving them, are 40/10's.

**Dates.** The 2002 register lists 33/02 as of 19.07.2002; the act is in force on the eighth day (čl. 99,
`Date.addDays 8`): 27 July 2002, and the 60 days end on 25 September 2002 (`periodEnd`). Counted from the act's
application (30 days after entry into force), they end on 25 October 2002 (`periodEnd_from_application_before`).
The 2010 act list gives 40/10 in the issue of 14.7.2010; in force on the eighth day (its čl. 48): 22 July 2010
(`inForce40_10`). The rewritten čl. 96 is in the act from that day.

**What complying means.** The minister adopts a bylaw ("podzakonskim aktom") prescribing the manner and procedure of
giving the opinions of st. 1 ("način i postupak davanja mišljenja iz prethodnog stava", `adoptsBylaw`) on a day
within the period. What is possible: st. 2 asks for that bylaw only from the day it is in the act, so the adoption
falls on that day or later; a bylaw already adopted under the rewritten st. 2 on that day would count (left disjunct
of `CompliantBy`). The witness is the minister with none (`bylawAtStart = false`), as the claim's situation states.
čl. 97 ("Podzakonski akti iz ovog zakona donijet će se u roku od 30 dana") names no body and no subject; it does not
make an earlier act the bylaw st. 2 asks for.

**The defect.** The minister, with no such bylaw on 22 July 2010, had to adopt it by 25 September 2002 and can adopt
it only from 22 July 2010: no conduct complies (`defect`).

**Reading.** St. 2 is a paragraph *of the act*: 40/10 čl. 46 replaces čl. 96 of the act and its čl. 47 has the
amended act consolidated. In the act "ovog zakona" names the act: čl. 95 st. 1 ("provedbu ovog ili drugih poreznih
zakona"), čl. 97 uses the same words "od dana stupanja na snagu ovog zakona" for the act's own date, and other words
40/10 writes into the act read so too (čl. 66 st. 7, as 40/10 čl. 32 wrote it: "Nezakonito poslovanje u smislu ovog
zakona"). So "stupanja na snagu ovog zakona" is the act's entry into force under čl. 99. Read as 40/10's entry into
force, the 60 days end on 20 September 2010 and the duty is meetable (`amending_law_reading_meetable`); the
legislature very likely meant that. No exception to st. 2 is written in the act.
-/

namespace BihLaw.Findings.Bih0598CrossCheck

open BihLaw

/-- 33/02, in the issue of 19 July 2002 (the 2002 register). -/
def published33_02 : Date := ⟨2002, 7, 19⟩

/-- The act's entry into force (čl. 99). -/
def inForce33_02 : Date := published33_02.addDays 8

theorem inForce33_02_eq : inForce33_02 = ⟨2002, 7, 27⟩ := by decide +kernel

/-- 60 days from the act's entry into force. -/
def periodEnd : Date := inForce33_02.addDays 60

theorem periodEnd_eq : periodEnd = ⟨2002, 9, 25⟩ := by decide +kernel

/-- 40/10, in the issue of 14 July 2010 (the 2010 act list). -/
def published40_10 : Date := ⟨2010, 7, 14⟩

/-- 40/10 in force on the eighth day (its čl. 48): the rewritten čl. 96 is in the act from this day. -/
def inForce40_10 : Date := published40_10.addDays 8

theorem inForce40_10_eq : inForce40_10 = ⟨2010, 7, 22⟩ := by decide +kernel

/-- The minister on the day the rewritten čl. 96 st. 2 starts to govern. -/
structure Situation where
  /-- "ministar": the Federal Minister of Finance, who heads the Ministarstvo (čl. 3 tač. (13)) -/
  minister : Bool
  /-- a bylaw on "način i postupak davanja mišljenja iz prethodnog stava" already adopted under the rewritten st. 2
  on that day -/
  bylawAtStart : Bool

/-- What the minister does: the act adopted, and the day. -/
structure Conduct where
  adoptionDay : Date
  /-- "propisat će ministar podzakonskim aktom" the manner and procedure of giving the opinions -/
  adoptsBylaw : Bool

def zpu (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
    article }

/-- Complying with čl. 96 st. 2 when the duty governs from `start` and the period ends on `p`: a bylaw already
adopted, or the bylaw adopted on a day the duty governs and within the period. -/
def CompliantBy (start p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.bylawAtStart = true ∨ (c.adoptsBylaw = true ∧ start ≤ c.adoptionDay ∧ c.adoptionDay ≤ p)

/-- čl. 96 st. 2, governing from `start`, the period ending on `p`. Its one condition: the addressee is the minister
("propisat će ministar"). No exception. -/
def bylawDutyBy (start p : Date) : Norm Situation Conduct :=
  { source := zpu "čl. 96 st. 2"
    enacted := 20100722
    scope := fun s => s.minister = true
    deontic := .duty (CompliantBy start p) }

/-- čl. 96 st. 2 as written, read in the act: governing from 40/10's entry into force, the 60 days ending on
25 September 2002. -/
def bylawDuty : Norm Situation Conduct := bylawDutyBy inForce40_10 periodEnd

/-- The witness: the minister on 22 July 2010 with no bylaw under the rewritten st. 2. -/
def witness : Situation := { minister := true, bylawAtStart := false }

theorem impossibleAt_of_noBylaw {start p : Date} (hp : p < start) (s : Situation)
    (hg : s.minister = true) (hn : s.bylawAtStart = false) :
    ImpossibleDutyAt (bylawDutyBy start p) s := by
  refine ⟨⟨hg, fun _ h => by cases h⟩, ?_⟩
  intro c hcomp
  rcases hcomp with h | ⟨_, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_start {start p : Date} (hp : p < start) : ImpossibleDuty (bylawDutyBy start p) :=
  ⟨witness, impossibleAt_of_noBylaw hp witness rfl rfl⟩

/-- The minister, with no bylaw on 22 July 2010 (40/10 in force), had to adopt it by 25 September 2002 and can adopt
it only from 22 July 2010: čl. 96 st. 2 as written is an impossible duty. -/
theorem defect : ImpossibleDuty bylawDuty :=
  impossible_of_start (by decide +kernel)

/-- Counted from the act's application (30 days after entry into force, čl. 99), the period still ends in 2002. -/
theorem periodEnd_from_application_before :
    (inForce33_02.addDays 30).addDays 60 = ⟨2002, 10, 25⟩ ∧
      ImpossibleDuty (bylawDutyBy inForce40_10 ((inForce33_02.addDays 30).addDays 60)) :=
  ⟨by decide +kernel, impossible_of_start (by decide +kernel)⟩

/-- The reading not taken: 60 days from 40/10's entry into force, 20 September 2010. Read so, the minister
complies by adopting the bylaw on 22 July 2010. -/
theorem amending_law_reading_meetable :
    ¬ ImpossibleDuty (bylawDutyBy inForce40_10 (inForce40_10.addDays 60)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy inForce40_10 (inForce40_10.addDays 60)) rfl
    fun _ _ => ⟨⟨inForce40_10, true⟩, Or.inr ⟨rfl, Nat.le_refl _, by decide +kernel⟩⟩

theorem amending_law_periodEnd_eq : inForce40_10.addDays 60 = ⟨2010, 9, 20⟩ := by decide +kernel

end BihLaw.Findings.Bih0598CrossCheck
