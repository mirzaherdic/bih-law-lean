import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0530, cross-check (MH-571)

Second formalization, written without reading `BihLaw.Findings.Bih0530` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-571, the text in
`corpus/state/izborni-zakon-bosne-i-hercegovine/` (the Parliamentary Assembly's technical consolidated text of
May 2024, put in gazette wording by the project; `meta.json`), and two official texts named in its `meta.json`
`source_urls`: the Central Election Commission's copy of 23/01 (izbori.ba, `IZ-Sl_gl_23-01-bos.pdf`), for the act's
date, adoption and entry into force (its čl. 18.17 is left out of the consolidation), and the act page of
Službeni glasnik BiH 24/24 on sluzbenilist.ba (`sC6t1HFl2Bg=`), for the High Representative's decision and its
čl. 113 and 114.

**The texts** (Izborni zakon Bosne i Hercegovine, Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04,
20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22,
51/22, 67/22, 24/24), "POGLAVLJE 20 - PRIJELAZNE I ZAVRŠNE ODREDBE":

* čl. 20.16d st. 1: "Danom stupanja na snagu ovih izmjena i dopuna Izbornog zakona Bosne i Hercegovine, Centralna
  izborna komisija BiH će u skladu sa relevantnim odredbama ovog zakona definisati djelokrug primjene pilot projekata
  za uvođenje specifičnih izbornih tehnologija i utvrditi lokacije …". St. 2: the CEC "nadležna je za realizaciju
  pilot projekata iz stava (1) ovog člana …".
* čl. 20.16d st. 3 (the duty): "U roku od 30 dana od dana stupanja na snagu ovog zakona, Centralna izborna komisija
  će donijeti detaljnije propise u vezi s provođenjem odredbi stavova (1) i (2) ovog člana. To će podrazumijevati i
  utvrđivanje odgovornosti nadležnih organa zaduženih za provođenje izbora i drugih nadležnih organa u Bosni i
  Hercegovini."
* čl. 20.16c st. 2: "Centralna izborna komisija BiH će u roku od 15 dana od stupanja na snagu ovog zakona donijeti
  propise kojima će utvrditi kriterije i postupak imenovanja predsjednikâ i zamjenika predsjednikâ biračkih odbora u
  skladu sa stavom (1) ovog člana." (St. 1 counts its own period "od dana stupanja na snagu ovog Zakona o izmjenama
  i dopunama Izbornog zakona".)
* čl. 1.8a st. 6: "U roku od deset dana od usvajanja ovog zakona, Centralna izborna komisija BiH će podzakonskim
  aktom urediti pitanja iz stavova (1) i (2) ovog člana."
* 24/24: the High Representative's decision "Br. 17/24, 26. marta 2024. godine" enacts the Zakon o izmjenama i
  dopunama Izbornog zakona BiH; its čl. 113 ("U Poglavlju 20 …, iza člana 20.16а dodaju se novi članovi 20.16b,
  20.16c, 20.16d i 20.16.e, koji glase") inserts čl. 20.16c and 20.16d, its čl. 7 inserts čl. 1.8a; its čl. 114
  st. 1: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja na službenoj internetskoj stranici Ureda visokog
  predstavnika, ili prvog dana od dana objavljivanja u \"Službenom glasniku Bosne i Hercegovine\", koji god od tih
  dana nastupi ranije." (St. 2's later day, 19 April 2024, is for čl. 76–81, 84–105, 111 and 112 only.)
* 23/01 (CEC copy): masthead "„Službeni glasnik BiH“, broj: 23/01 od 19.09.2001.g"; adopted by the House of
  Peoples "23. augusta 2001. godine" (the later of the two Houses, 21 and 23 August); čl. 18.17: "Izborni zakon Bosne
  i Hercegovine stupa na snagu osmog (8) dana od dana objavljivanja u “Službenom glasniku BiH“ …".

**Dates.** 23/01 published 19 September 2001, so the act is in force on 27 September 2001 (`Date.addDays 8`); 30 days
end on 27 October 2001 (`periodEnd`), 15 days on 12 October 2001; ten days from adoption (23 August 2001) end on
2 September 2001. The duties exist only from the day 24/24's law enters into force; it was enacted on 26 March 2024
(`enacted24_24`) and cannot be in force before, and 24/24 appeared on 5 April 2024, so it is in force on a day from
26 March to 6 April 2024. The formal version takes the earliest, 26 March 2024, as the first day of the duty
(`dutyStart`): a later first day only makes compliance harder, so the proof holds for the true day, whichever it is
(`impossible_of_periodEnd` needs only that the period ends before it).

**What complying means.** The CEC adopts the detailed regulations on carrying out st. 1 and 2 (`adoptsRegulations`),
including the responsibilities of the bodies conducting elections and of the other competent bodies
(`fixesResponsibilities`, st. 3 second sentence), on a day within the period. What is possible: st. 3 exists only
from 24/24, and the pilot projects it regulates (st. 1–2) too; regulations already adopted under it on the first
day would count (left disjunct of `CompliantBy`), so the witness is the CEC with none adopted
(`regulationsAtStart = false`), and any adoption falls on the first day or later.

**The defect.** The CEC, without such regulations when st. 3 arose, had to adopt them by 27 October 2001 and can do
so only from 26 March 2024 at the earliest: no conduct complies (`defect`). The same shape for čl. 20.16c st. 2
(`defect_20_16c`) and čl. 1.8a st. 6 (`defect_1_8a`), recorded in the finding as further norms.

**Reading.** St. 3 is a paragraph *of the act*: 24/24 čl. 113 inserts čl. 20.16d into chapter 20 of the Izborni
zakon, and "ovog zakona" in st. 1 ("u skladu sa relevantnim odredbama ovog zakona") names the act. So "stupanja na
snagu ovog zakona" is the Izborni zakon's entry into force under its čl. 18.17. The article itself says
"ovih izmjena i dopuna" in st. 1 where it means the amending law, and čl. 20.16c st. 1 "ovog Zakona o izmjenama i
dopunama": strong signs that st. 3 was meant to count from 24/24. Read so, the duty is meetable
(`amending_law_reading_meetable`). The finding rests on the text as written, as the project's earlier findings of
this shape do. No exception is written.
-/

namespace BihLaw.Findings.Bih0530CrossCheck

open BihLaw

/-- 23/01, published 19 September 2001 (masthead of the CEC's copy). -/
def published23_01 : Date := ⟨2001, 9, 19⟩

/-- The act's entry into force (23/01 čl. 18.17): the eighth day after publication. -/
def inForce23_01 : Date := published23_01.addDays 8

theorem inForce23_01_eq : inForce23_01 = ⟨2001, 9, 27⟩ := by decide +kernel

/-- 30 days from the act's entry into force (čl. 20.16d st. 3). -/
def periodEnd : Date := inForce23_01.addDays 30

theorem periodEnd_eq : periodEnd = ⟨2001, 10, 27⟩ := by decide +kernel

/-- The High Representative's decision enacting the 2024 amendments (Br. 17/24, 26 March 2024). -/
def enacted24_24 : Date := ⟨2024, 3, 26⟩

/-- The earliest day čl. 20.16c, 20.16d and 1.8a can govern. -/
def dutyStart : Date := enacted24_24

/-- 24/24 appeared on 5 April 2024: the first day after it is the latest day of entry into force (čl. 114 st. 1). -/
def latestStart : Date := (⟨2024, 4, 5⟩ : Date).addDays 1

theorem latestStart_eq : latestStart = ⟨2024, 4, 6⟩ := by decide +kernel

theorem dutyStart_le_latest : dutyStart ≤ latestStart := by decide +kernel

/-- The CEC on the day the 2024 amendments enter into force. -/
structure Situation where
  /-- "Centralna izborna komisija" -/
  cec : Bool
  /-- the regulations the duty asks for are already adopted on that day -/
  regulationsAtStart : Bool

/-- What the CEC does: the regulations it adopts, and the day. -/
structure Conduct where
  adoptDay : Date
  /-- "donijeti detaljnije propise u vezi s provođenjem odredbi stavova (1) i (2) ovog člana" -/
  adoptsRegulations : Bool
  /-- "utvrđivanje odgovornosti nadležnih organa zaduženih za provođenje izbora i drugih nadležnih organa" -/
  fixesResponsibilities : Bool

def iz (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- Complying with čl. 20.16d st. 3 when the period ends on `p`: the regulations already adopted, or adopted with
the responsibilities fixed, on a day the duty can govern and within the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.regulationsAtStart = true ∨
    (c.adoptsRegulations = true ∧ c.fixesResponsibilities = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p)

/-- čl. 20.16d st. 3, with the period ending on `p`. Its one condition: the addressee is the Central Election
Commission ("Centralna izborna komisija će donijeti"). No exception. -/
def pilotDutyBy (p : Date) : Norm Situation Conduct :=
  { source := iz "čl. 20.16d st. 3"
    enacted := 20240326
    scope := fun s => s.cec = true
    deontic := .duty (CompliantBy p) }

/-- čl. 20.16d st. 3 as written: 30 days from the act's entry into force, 27 October 2001. -/
def pilotDuty : Norm Situation Conduct := pilotDutyBy periodEnd

/-- The witness: the CEC when the 2024 amendments enter into force, with no regulations on the pilot projects. -/
def witness : Situation := { cec := true, regulationsAtStart := false }

theorem impossibleAt_of_noRegulations {p : Date} (hp : p < dutyStart) (s : Situation)
    (hc : s.cec = true) (hn : s.regulationsAtStart = false) :
    ImpossibleDutyAt (pilotDutyBy p) s := by
  refine ⟨⟨hc, fun _ h => by cases h⟩, ?_⟩
  intro c hcomp
  rcases hcomp with h | ⟨_, _, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (pilotDutyBy p) :=
  ⟨witness, impossibleAt_of_noRegulations hp witness rfl rfl⟩

/-- čl. 20.16d st. 3 as written is an impossible duty: the 30 days ended on 27 October 2001, the duty arose in
2024. -/
theorem defect : ImpossibleDuty pilotDuty :=
  impossible_of_periodEnd (by decide +kernel)

/-- On any day of 2001 or early 2002 for the end of the period (any day of issue 23/01 in 2001), still
impossible. -/
theorem defect_any_2001_issue : ImpossibleDuty (pilotDutyBy ((⟨2001, 12, 31⟩ : Date).addDays 38)) :=
  impossible_of_periodEnd (by decide +kernel)

/-! ## The two further norms of the finding -/

/-- Complying with a duty to adopt a regulation (`adoptsRegulations`), period ending on `p`. -/
def AdoptsBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.regulationsAtStart = true ∨ (c.adoptsRegulations = true ∧ dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p)

/-- čl. 20.16c st. 2: regulations on the criteria and procedure for appointing polling-station chairs and deputies
"u roku od 15 dana od stupanja na snagu ovog zakona": 12 October 2001 read in the act. -/
def chairsDuty : Norm Situation Conduct :=
  { source := iz "čl. 20.16c st. 2"
    enacted := 20240326
    scope := fun s => s.cec = true
    deontic := .duty (AdoptsBy (inForce23_01.addDays 15)) }

/-- čl. 1.8a st. 6: a bylaw on the matters of st. 1 and 2 "u roku od deset dana od usvajanja ovog zakona":
2 September 2001 read in the act (adopted 23 August 2001). -/
def dormantDuty : Norm Situation Conduct :=
  { source := iz "čl. 1.8a st. 6"
    enacted := 20240326
    scope := fun s => s.cec = true
    deontic := .duty (AdoptsBy ((⟨2001, 8, 23⟩ : Date).addDays 10)) }

theorem adopts_impossible {p : Date} (hp : p < dutyStart) (n : Norm Situation Conduct)
    (hd : n.deontic = .duty (AdoptsBy p)) (hs : n.scope witness) (he : n.exceptions = []) :
    ImpossibleDuty n := by
  rw [impossibleDuty_iff hd]
  refine ⟨witness, Norm.applies_of_no_exceptions he hs, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, h1, h2⟩
  · cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem defect_20_16c : ImpossibleDuty chairsDuty :=
  adopts_impossible (p := inForce23_01.addDays 15) (by decide +kernel) chairsDuty rfl rfl rfl

theorem defect_1_8a : ImpossibleDuty dormantDuty :=
  adopts_impossible (p := (⟨2001, 8, 23⟩ : Date).addDays 10) (by decide +kernel) dormantDuty rfl rfl rfl

/-- The reading not taken: 30 days from the 2024 amendments' entry into force (at the latest 6 April 2024, so to
6 May 2024 at the latest; the earliest count, from 26 March, ends on 25 April 2024). Read so, the CEC complies by
adopting the regulations with the responsibilities on the first day. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (pilotDutyBy (dutyStart.addDays 30)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 30)) rfl
    fun _ _ => ⟨⟨dutyStart, true, true⟩, Or.inr ⟨rfl, rfl, Nat.le_refl _, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0530CrossCheck
