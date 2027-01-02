import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2487, cross-check (MH-2290)

Second formalization, written without reading `BihLaw.Findings.Bih2487` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2290 and the text in
`corpus/state/zakon-o-drzavnoj-sluzbi-u-institucijama-bosne-i-hercegovine/` (unofficial consolidation to
93/17, with 18/24 applied by the project; dates from its `meta.json` and `corpus/notes/state.md`).

**The texts:**
* čl. 62a, inserted by 18/24 čl. 18 into POGLAVLJE IX of the act. St. 8: "Registar zaposlenih bit će
  uspostavljen najkasnije u roku od dvije godine od dana stupanja na snagu ovog zakona." St. 1: the register
  is kept by the Agency with the institutions, as a module of the information system; st. 3 and 4: its
  contents; st. 7: the Council of Ministers regulates how it is set up and kept.
* čl. 70: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenom glasniku BiH"."

**Dates.** 19/02 published 25 July 2002, in force on 2 August 2002 (the day of publication not counted); two
years end on 2 August 2004. 18/24 published 15 March 2024, in force on 23 March 2024: the day čl. 62a joins
the act. The High Representative's text of the law (12/02, 6 June 2002) would end the two years earlier
still. The proof needs only an end before 23 March 2024 (`impossible_of_periodEnd`).

**Reading.** čl. 62a is an article of the act, not of the amending law's own final provisions, and the act
says 'ovaj zakon' of itself throughout (čl. 1, 70), also in čl. 62 st. 2, which refers to "člana 62a. ovog
zakona". So the time runs from the act's entry into force. Read as the entry into force of 18/24, as the
legislator very likely meant, the duty can be met until 23 March 2026 (`amending_law_reading_meetable`). The
finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih2487CrossCheck

open BihLaw

/-- 19/02, published 25 July 2002 (`meta.json`, "published"). -/
def published19_02 : Date := ⟨2002, 7, 25⟩

/-- The act's entry into force (čl. 70). -/
def actInForce : Date := published19_02.addDays 8

theorem actInForce_eq : actInForce = ⟨2002, 8, 2⟩ := by decide

/-- "dvije godine od dana": the same day two years later. -/
def twoYearsFrom (d : Date) : Date := { d with year := d.year + 2 }

def periodEnd : Date := twoYearsFrom actInForce

theorem periodEnd_eq : periodEnd = ⟨2004, 8, 2⟩ := by decide

/-- 18/24, published 15 March 2024, in force on the eighth day after: čl. 62a joins the act. -/
def dutyStart : Date := (⟨2024, 3, 15⟩ : Date).addDays 8

theorem dutyStart_eq : dutyStart = ⟨2024, 3, 23⟩ := by decide

/-- The state of things on a day. -/
structure Situation where
  today : Date
  /-- the register of čl. 62a had been set up before the article existed -/
  setUpBefore : Bool

/-- Setting up the register of čl. 62a. -/
structure Conduct where
  setUp : Bool
  day : Date

def zds (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    article }

/-- Complying when the period ends on `p`: the register is set up, on a day the duty governs or later, and
within the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  c.setUp = true ∧ s.today ≤ c.day ∧ c.day ≤ p

/-- čl. 62a st. 8 with the period ending on `p`: from the day the article is in force, while the register is
still to be set up. The paragraph has no other condition and the act no exception. -/
def registerDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zds "čl. 62a st. 8"
    enacted := 20240323
    scope := fun s => dutyStart ≤ s.today ∧ s.setUpBefore = false
    deontic := .duty (CompliantBy p) }

/-- čl. 62a st. 8 as written in the act: two years from 2 August 2002. -/
def registerDuty : Norm Situation Conduct := registerDutyBy periodEnd

/-- Every day from 23 March 2024 is a case, for any count that ends the period before that day. -/
theorem impossibleAt_any_day {p : Date} (hp : p < dutyStart) (s : Situation) (h : dutyStart ≤ s.today)
    (hn : s.setUpBefore = false) : ImpossibleDutyAt (registerDutyBy p) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h, hn⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h h1 h2
  rw [Date.lt_def] at hp
  omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (registerDutyBy p) :=
  ⟨⟨dutyStart, false⟩, impossibleAt_any_day hp _ (Nat.le_refl _) rfl⟩

/-- čl. 62a st. 8 as written is an impossible duty: the two years ended on 2 August 2004, the duty arose on
23 March 2024. -/
theorem defect : ImpossibleDuty registerDuty :=
  impossible_of_periodEnd (by rw [periodEnd_eq, dutyStart_eq]; decide)

/-- The reading not taken: two years from the entry into force of 18/24. On the day the article came into force
the register could be set up in time. -/
theorem amending_law_reading_meetable :
    ¬ ImpossibleDutyAt (registerDutyBy (twoYearsFrom dutyStart)) ⟨dutyStart, false⟩ := by
  intro h
  exact h.2 ⟨true, dutyStart⟩ ⟨rfl, Nat.le_refl _, by decide⟩

end BihLaw.Findings.Bih2487CrossCheck
