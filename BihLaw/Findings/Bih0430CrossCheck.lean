import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0430, cross-check (MH-575)

Second formalization, written without reading `BihLaw.Findings.Bih0430` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-575, the text in `corpus/fbih/zakon-o-radu/`
(26/16 with 89/18, 44/22 and 39/24 applied by the project from the texts as adopted, not an official
consolidation), `corpus/fbih/ustav-federacije-bosne-i-hercegovine/` and the act lists of Službene novine
Federacije BiH (`scripts/corpus/gazette_toc.py --gazette fbih`, re-run in MH-575 for 2016, 2018 and 2019).

**The texts** (Zakon o radu, Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH),
44/22, 39/24):

* čl. 20a, inserted into the act after čl. 20 by 89/18 čl. 2 (the corpus edit list), with no title:
  st. 2 "U zavodima, agencijama, direkcijama i upravnim organizacijama pod drugim nazivom, pravnim licima sa
  javnim ovlaštenjima na teritoriji Federacije Bosne i Hercegovine (u daljnjem tekstu: Federacija), kao i u
  javnim ustanovama i javnim preduzećima čiji je osnivač Federacija, kanton, grad ili općina, te u privrednim
  društvima u kojima Federacija, kanton, grad ili općina učestvuje sa više od 50% ukupnog kapitala, prijem u
  radni odnos vrši se nakon provedene procedure obaveznog javnog oglašavanja za prijem u radni odnos."
  st. 3 "Vlada Federacije Bosne i Hercegovine (u daljnjem tekstu: Vlada Federacije), će u roku od 90 dana od
  dana stupanja na snagu ovog zakona, donijeti propis kojim će propisati postupak prijema u radni odnos iz
  stava (2) ovog člana u zavodima, agencijama, direkcijama i upravnim organizacijama, pravnim licima s javnim
  ovlaštenjima na teritoriji Federacije, u javnim ustanovama i javnim preduzećima čiji je osnivač Federacija,
  te u privrednim društvima u kojima Federacija učestvuje sa više od 50% ukupnog kapitala."
  st. 4 the same duty for "Vlade kantona", for the cantonal, city and municipal bodies (not this finding).
* čl. 184: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u ”Službenim novinama Federacije BiH”."
* Ustav Federacije BiH čl. IV.A.20 st. 1 tač. d): "Zakoni stupaju na snagu kako je u njima utvrđeno, ali ne
  ranije nego što budu objavljeni u službenom glasilu Federacije".

**Dates** (act lists of Službene novine Federacije BiH): 26/16 of 6 April 2016, "UKAZ O PROGLAŠENJU ZAKONA O
RADU", so the act is in force on 14 April 2016 (čl. 184, eighth day, the day of publication not counted:
`Date.addDays 8`). Ninety days from that day end on 13 July 2016 (`addDays 90`; any way of counting the 90
days, from publication or from entry into force, with or without the first day, ends in July 2016). 89/18 of
9 November 2018, "UKAZ O PROGLAŠENJU ZAKONA O IZMJENAMA I DOPUNAMA ZAKONA O RADU". The entry-into-force clause
of 89/18 is not in `corpus/` (only its edits are); the claim puts its entry into force on 17 November 2018,
the eighth day after publication, which `dutyStart` takes. The proof does not rest on that day: by čl.
IV.A.20 of the Constitution, 89/18 (and with it čl. 20a) enters into force no earlier than 9 November 2018,
and the duty is impossible for every such day (`defect_of_inForce`).

**The scope** (čl. 20a st. 3): the Government of the Federation ("Vlada Federacije"), and a regulation of the
hiring procedure of st. 2 in the bodies st. 3 lists (federal institutes, agencies, directorates and
administrative organisations, legal persons with public powers on the territory of the Federation, public
institutions and public companies founded by the Federation, companies in which the Federation holds more than
50% of the capital). No exception is written in čl. 20a, and none elsewhere in the act removes the
Government's duty. čl. 1 ("ako drugim zakonom … nije drugačije određeno") is no exception here: no other act
read sets another time limit for this regulation. The situation is the Government on the day čl. 20a enters
into force with no regulation of that procedure adopted (`pending`); the regulation was in fact published in
13/19 of 27 February 2019 ("UREDBU O POSTUPKU PRIJEMA U RADNI ODNOS U JAVNOM SEKTORU U FEDERACIJI BOSNE I
HERCEGOVINE", act list of 2019; `corpus/fbih/uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-federaciji-bosne-i-hercegovine/`,
listed in `corpus/SOURCES.md` as the bylaw under čl. 20a st. 3), so on that day it was pending.

**What complying means.** The Government adopts the regulation (`adopts`) on a day `adoptDay` within the 90
days. What is possible: the regulation is one "kojim će propisati postupak prijema u radni odnos iz stava (2)
ovog člana", a procedure that is in the act only from the day 89/18 inserts čl. 20a, and st. 3 is the
provision that calls for it; in the situation none was adopted before that day. So it is adopted on that day
or later (`dutyStart ≤ adoptDay`).

**The defect.** The regulation must be adopted by 13 July 2016 and can be adopted only from 17 November 2018
(in any case from 9 November 2018): no conduct complies (`defect`, `defect_of_inForce`).

**Reading.** čl. 20a is an article *of the act* (89/18 inserts it into the Zakon o radu), so "stupanja na
snagu ovog zakona" is the act's entry into force under čl. 184, as "ovog člana" in the same sentence is čl.
20a of the act. Read as the entry into force of 89/18, the duty is meetable
(`amending_law_reading_meetable`): the legislator very likely meant that. The finding rests on the text as
written in the act; st. 4 has the same defect for the cantonal governments.
-/

namespace BihLaw.Findings.Bih0430CrossCheck

open BihLaw

/-- 26/16, published 6 April 2016 (act list of Službene novine Federacije BiH, issue 26/16). -/
def published26_16 : Date := ⟨2016, 4, 6⟩

/-- The act's entry into force (čl. 184): the eighth day after publication. -/
def inForce26_16 : Date := published26_16.addDays 8

theorem inForce26_16_eq : inForce26_16 = ⟨2016, 4, 14⟩ := by decide

/-- "u roku od 90 dana od dana stupanja na snagu ovog zakona", read in the act: 13 July 2016. -/
def periodEnd : Date := inForce26_16.addDays 90

set_option maxRecDepth 8000 in
theorem periodEnd_eq : periodEnd = ⟨2016, 7, 13⟩ := by decide

/-- 89/18, published 9 November 2018 (act list, issue 89/18). By čl. IV.A.20 st. 1 tač. d) of the
Constitution, no law enters into force before it is published. -/
def published89_18 : Date := ⟨2018, 11, 9⟩

/-- 89/18's entry into force as the claim states it (the eighth day after publication; the clause itself is
not in `corpus/`): the day čl. 20a joins the act. -/
def dutyStart : Date := published89_18.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2018, 11, 17⟩ := by decide

/-- The Government and the regulation of čl. 20a st. 3, on the day čl. 20a enters into force. -/
structure Situation where
  /-- "Vlada Federacije Bosne i Hercegovine" -/
  government : Bool
  /-- the regulation is the one on the procedure of st. 2 in the bodies st. 3 lists (federal level) -/
  federalBodies : Bool
  /-- no regulation of that procedure is adopted on the day čl. 20a enters into force -/
  pending : Bool

/-- What the Government does: the day it adopts the regulation, and whether it adopts it. -/
structure Conduct where
  adoptDay : Date
  adopts : Bool

def zor (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article }

/-- Complying with čl. 20a st. 3 when čl. 20a governs from `start` and the 90 days end on `p`: the regulation
is adopted on a day the provision that calls for it governs, within the period. -/
def CompliantBy (start p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.adopts = true ∧ start ≤ c.adoptDay ∧ c.adoptDay ≤ p

/-- čl. 20a st. 3, in the act from `start`, with the 90 days ending on `p`. Conditions: the Government of the
Federation; the regulation of the st. 2 procedure in the federal bodies of st. 3; none adopted when čl. 20a
enters into force. No exception is written. -/
def adoptDutyBy (start p : Date) : Norm Situation Conduct :=
  { source := zor "čl. 20a st. 3"
    enacted := 20181117
    scope := fun s => s.government = true ∧ s.federalBodies = true ∧ s.pending = true
    deontic := .duty (CompliantBy start p) }

/-- čl. 20a st. 3 as written: in the act from 17 November 2018, 90 days from the act's entry into force,
13 July 2016. -/
def adoptDuty : Norm Situation Conduct := adoptDutyBy dutyStart periodEnd

/-- The witness: the Government on the day čl. 20a enters into force, with no regulation of the hiring
procedure of st. 2 adopted (it came in 13/19). -/
def witness : Situation := { government := true, federalBodies := true, pending := true }

theorem impossibleAt_of_pending {start p : Date} (hp : p < start) (s : Situation)
    (hg : s.government = true) (hf : s.federalBodies = true) (hn : s.pending = true) :
    ImpossibleDutyAt (adoptDutyBy start p) s := by
  refine ⟨⟨⟨hg, hf, hn⟩, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

/-- For any end of the 90 days before the day čl. 20a joins the act. -/
theorem impossible_of_periodEnd {start p : Date} (hp : p < start) :
    ImpossibleDuty (adoptDutyBy start p) :=
  ⟨witness, impossibleAt_of_pending hp witness rfl rfl rfl⟩

/-- Whatever day 89/18 entered into force, it was no earlier than its publication on 9 November 2018
(Constitution čl. IV.A.20), and the 90 days had ended on 13 July 2016. -/
theorem defect_of_inForce {start : Date} (h : published89_18 ≤ start) :
    ImpossibleDuty (adoptDutyBy start periodEnd) := by
  apply impossible_of_periodEnd
  rw [Date.le_def] at h
  rw [Date.lt_def, periodEnd_eq]
  exact Nat.lt_of_lt_of_le (by decide) h

/-- čl. 20a st. 3 as written is an impossible duty: the 90 days ended on 13 July 2016, the duty arose on
17 November 2018. -/
theorem defect : ImpossibleDuty adoptDuty :=
  impossible_of_periodEnd (by rw [dutyStart_eq, periodEnd_eq]; decide)

set_option maxRecDepth 8000 in
theorem amending_law_periodEnd_eq : dutyStart.addDays 90 = ⟨2019, 2, 15⟩ := by decide

/-- The reading not taken: 90 days from 89/18's entry into force, 15 February 2019. Read so, the Government
complies by adopting the regulation on 17 November 2018. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (adoptDutyBy dutyStart (dutyStart.addDays 90)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy dutyStart (dutyStart.addDays 90)) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by rw [amending_law_periodEnd_eq, dutyStart_eq]; decide⟩

end BihLaw.Findings.Bih0430CrossCheck
