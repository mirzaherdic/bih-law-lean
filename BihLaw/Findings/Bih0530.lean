import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0530: the CEC's regulations due within 30, 15 or 10 days "od dana stupanja na snagu ovog zakona" or "od usvajanja ovog zakona", periods that ended in 2001 when read in the act

Izborni zakon Bosne i Hercegovine (Službeni glasnik BiH 23/01 … 24/24; the technical consolidated text of May 2024 in
`corpus/`, put in gazette wording; findings cite the gazette numbers). The High Representative's Decision Br. 17/24
of 26 March 2024 enacted the Zakon o izmjenama i dopunama Izbornog zakona Bosne i Hercegovine (Službeni glasnik BiH
24/24, read on sluzbenilist.ba, act page sC6t1HFl2Bg=), whose čl. 113 inserted čl. 20.16b–20.16e into chapter 20 ("U
Poglavlju 20 (PRIJELAZNE I ZAVRŠNE ODREDBE), iza člana 20.16а dodaju se novi članovi 20.16b, 20.16c, 20.16d i 20.16.e,
koji glase:") and whose čl. 7 inserted čl. 1.8a–1.8c ("Iza člana 1.8 dodaju se novi članovi 1.8а, 1.8b i 1.8с, koji
glase:"). Its čl. 114 fixes only its own entry into force and states no period for the CEC.

* čl. 20.16d st. 3: "U roku od 30 dana od dana stupanja na snagu ovog zakona, Centralna izborna komisija će donijeti
  detaljnije propise u vezi s provođenjem odredbi stavova (1) i (2) ovog člana." (`pilot`, the finding's norm 1)
* čl. 20.16c st. 2: "Centralna izborna komisija BiH će u roku od 15 dana od stupanja na snagu ovog zakona donijeti
  propise kojima će utvrditi kriterije i postupak imenovanja predsjednikâ i zamjenika predsjednikâ biračkih odbora u
  skladu sa stavom (1) ovog člana." (`chairs`, norm 3)
* čl. 1.8a st. 6: "U roku od deset dana od usvajanja ovog zakona, Centralna izborna komisija BiH će podzakonskim aktom
  urediti pitanja iz stavova (1) i (2) ovog člana." (`dormancy`, norm 5)

**The reading.** Inside the act, "ovaj zakon" is the Izborni zakon Bosne i Hercegovine. Its entry into force is
23/01 čl. 18.17, which the consolidation leaves out and which was read in the Central Election Commission's copy of
23/01 (izbori.ba, ZAKONI/Sl_gl_BiH_23_01/IZ-Sl_gl_23-01-bos.pdf, the copy `meta.json` names for the 23/01 wording):
"Izborni zakon Bosne i Hercegovine stupa na snagu osmog (8) dana od dana objavljivanja u “Službenom glasniku BiH“
…". The copy is headed "„Službeni glasnik BiH“, broj: 23/01 od 19.09.2001.g", and the act list of Službeni glasnik
BiH dates issue 23/01 19 September 2001 (sluzbenilist.ba, `gazette_toc.py --gazette bih --from 2001`), so the act was
in force from 27 September 2001. Its adoption ('usvajanje') closes the copy: "PS BiH broj 51/01 23. augusta 2001.godine" (the House
of Peoples' sitting of 23 August 2001, the preamble). Read so (`Reading.act`) the 30 days ran to 27 October 2001,
the 15 days to 12 October 2001 and the ten days to 2 September 2001, all 22 years before the duties existed.

Inside the same articles st. 1 names the amending law expressly ("ovih izmjena i dopuna Izbornog zakona Bosne i
Hercegovine", čl. 20.16d st. 1; "ovog Zakona o izmjenama i dopunama Izbornog zakona", čl. 20.16c st. 1), and čl.
20.16d st. 1 uses "ovog zakona" in the same sentence for the act itself ("u skladu sa relevantnim odredbama ovog
zakona"). The drafter told the two apart in one paragraph; that supports the literal reading of st. 2 and 3, while
the equal fifteen days of čl. 20.16c st. 1 and 2 show what was meant. Counted from 24/24's entry into force
(`Reading.amendingLaw`) the duties of čl. 20.16d st. 3 and 20.16c st. 2 are meetable. The finding rests on the first
reading.

**Dates of 24/24.** čl. 114 st. 1: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja na službenoj
internetskoj stranici Ureda visokog predstavnika, ili prvog dana od dana objavljivanja u "Službenom glasniku Bosne i
Hercegovine", koji god od tih dana nastupi ranije." The Decision (26 March 2024) "odmah se objavljuje na službenoj
internetskoj stranici Ureda visokog predstavnika i u "Službenom glasniku BiH"" (its point 1); the gazette issue 24/24
appeared on 5 April 2024 (`meta.json` notes). So 24/24 was in force on 6 April 2024 whatever day the website posted
it, and not before 3 April 2024 (the eighth day after the Decision). The norms below govern from 6 April 2024 (a
narrower window than the true one, which leaves the witness inside it), and the amending-law control counts from 3
April 2024 (the earliest start, the hardest for compliance). čl. 114 st. 2 defers other articles, not these.
-/

namespace BihLaw.Findings.Bih0530

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 23/01: adopted by the Parliamentary Assembly on 23 August 2001 (PS BiH broj 51/01), published on 19 September
2001 (the CEC's copy and the gazette's act list), in force on the eighth day (čl. 18.17 of 23/01). -/
def adopted23 : Date := ⟨2001, 8, 23⟩
def published23 : Date := ⟨2001, 9, 19⟩
def inForce23 : Date := published23.addDays 8
theorem inForce23_eq : inForce23 = ⟨2001, 9, 27⟩ := by decide +kernel

/-- 24/24: enacted by the High Representative's Decision Br. 17/24 of 26 March 2024; in force not before the eighth
day after it (3 April 2024) and not after the first day after the gazette issue of 5 April 2024 (čl. 114 st. 1). -/
def enacted24 : Date := ⟨2024, 3, 26⟩
def published24 : Date := ⟨2024, 4, 5⟩
def inForce24Earliest : Date := enacted24.addDays 8
def inForce24Latest : Date := published24.addDays 1
theorem inForce24Earliest_eq : inForce24Earliest = ⟨2024, 4, 3⟩ := by decide +kernel
theorem inForce24Latest_eq : inForce24Latest = ⟨2024, 4, 6⟩ := by decide +kernel

/-- The entry into force "ovog zakona" names, on each reading (for 24/24 the earliest day it can be). -/
def start : Reading → Date
  | .act => inForce23
  | .amendingLaw => inForce24Earliest

/-- The adoption "ovog zakona" names, on each reading. -/
def adoption : Reading → Date
  | .act => adopted23
  | .amendingLaw => enacted24

def pilotDeadline (r : Reading) : Date := (start r).addDays 30
def chairsDeadline (r : Reading) : Date := (start r).addDays 15
def dormancyDeadline (r : Reading) : Date := (adoption r).addDays 10

theorem pilotDeadline_act : pilotDeadline .act = ⟨2001, 10, 27⟩ := by decide +kernel
theorem chairsDeadline_act : chairsDeadline .act = ⟨2001, 10, 12⟩ := by decide +kernel
theorem dormancyDeadline_act : dormancyDeadline .act = ⟨2001, 9, 2⟩ := by decide +kernel
theorem pilotDeadline_amendingLaw : pilotDeadline .amendingLaw = ⟨2024, 5, 3⟩ := by decide +kernel
theorem chairsDeadline_amendingLaw : chairsDeadline .amendingLaw = ⟨2024, 4, 18⟩ := by decide +kernel

/-- The Central Election Commission of BiH on a day, and the regulations it already has. -/
structure Situation where
  /-- the addressee is the Central Election Commission of BiH -/
  cec : Bool
  /-- the day of the situation -/
  day : Date
  /-- it has adopted the detailed regulations on carrying out čl. 20.16d st. 1 and 2 (pilot projects for specific
  election technologies) -/
  hasPilotRegs : Bool
  /-- it has adopted the regulations on the criteria and procedure for appointing chairs and deputy chairs of polling
  station committees under čl. 20.16c st. 1 -/
  hasChairRegs : Bool
  /-- it has adopted the bylaw on the matters of čl. 1.8a st. 1 and 2 (dormant mandates) -/
  hasDormancyBylaw : Bool

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- čl. 20.16d st. 3 (quoted above; "će donijeti", the future of the act's transitional provisions stating a duty).

Conditions encoded: the addressee is the CEC, on a day the paragraph governs (from 6 April 2024, by which 24/24 was
in force; the paragraph did not exist before). No exception is written elsewhere.

Complying (conduct: the day the CEC adopts the regulations): a CEC that already has them needs nothing (counting it
as complying only helps compliance); otherwise they are adopted on a calendar day no later than the last day of the
30 days, and not before the High Representative enacted the provisions they carry out (26 March 2024): regulations
cannot carry out provisions that are not yet a law's. -/
def pilotAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 20.16d st. 3",
    enacted := 20240406,
    scope := fun s => s.cec = true ∧ inForce24Latest ≤ s.day,
    deontic := .duty fun s d =>
      s.hasPilotRegs = true ∨ (d.Valid ∧ d ≤ pilotDeadline r ∧ enacted24 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def pilot : Norm Situation Date := pilotAt .act

/-- The witness: the CEC on 6 April 2024 with none of the three regulations yet. Each article governs it;
complying would need the regulations adopted in 2001 and not before 26 March 2024. -/
def witness : Situation :=
  { cec := true, day := ⟨2024, 4, 6⟩, hasPilotRegs := false, hasChairRegs := false, hasDormancyBylaw := false }

theorem defect : ImpossibleDuty pilot := by
  refine (impossibleDuty_iff (n := pilot) rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [pilot, pilotAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := pilotDeadline .act) (b := enacted24) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 24/24's entry into force (to 3 May 2024 at the earliest), the duty can be met in every
situation it governs (regulations adopted on 10 April 2024, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (pilotAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := pilotAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2024, 4, 10⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

/-- čl. 20.16c st. 2 (quoted above). Conditions and complying as for `pilotAt`, with the 15 days. -/
def chairsAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 20.16c st. 2",
    enacted := 20240406,
    scope := fun s => s.cec = true ∧ inForce24Latest ≤ s.day,
    deontic := .duty fun s d =>
      s.hasChairRegs = true ∨ (d.Valid ∧ d ≤ chairsDeadline r ∧ enacted24 ≤ d) }

theorem defect_2016c : ImpossibleDuty (chairsAt .act) := by
  refine (impossibleDuty_iff (n := chairsAt .act) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [chairsAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := chairsDeadline .act) (b := enacted24) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 24/24's entry into force (to 18 April 2024 at the earliest) it can be met. -/
theorem chairs_amendingLaw_meetable : ¬ ImpossibleDuty (chairsAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := chairsAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2024, 4, 10⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

/-- čl. 1.8a st. 6 (quoted above): the ten days run from the adoption ("usvajanja") of the law. Conditions and
complying as for `pilotAt`. On the amending-law reading the ten days run from the Decision (26 March 2024) to 5
April 2024, which may end before 24/24 was in force; that is not proved here. -/
def dormancyAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 1.8a st. 6",
    enacted := 20240406,
    scope := fun s => s.cec = true ∧ inForce24Latest ≤ s.day,
    deontic := .duty fun s d =>
      s.hasDormancyBylaw = true ∨ (d.Valid ∧ d ≤ dormancyDeadline r ∧ enacted24 ≤ d) }

theorem defect_18a : ImpossibleDuty (dormancyAt .act) := by
  refine (impossibleDuty_iff (n := dormancyAt .act) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [dormancyAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := dormancyDeadline .act) (b := enacted24) (by decide +kernel) ⟨h1, h2⟩

end BihLaw.Findings.Bih0530
