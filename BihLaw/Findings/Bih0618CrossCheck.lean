import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0618, cross-check (MH-702)

Second formalization, written without reading `BihLaw.Findings.Bih0618` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-702 and the text in
`corpus/fbih/zakon-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-hercegovine/` (22/06 with 22/09, 35/14,
94/15 and 17/22 applied by the project, not an official consolidation; the dates are those its `meta.json` and
`corpus/sources/fbih.md` record).

**The texts** (Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine
Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22):

* čl. 22, as 35/14 čl. 10 replaced it (`scripts/corpus/amendments/…json`: "replace_article", by "35/14 čl.
  10"; the 22/06 article it replaced began "Federacija će utvrditi"): "Federalno ministarstvo finansija donijet
  će propis kojim će se urediti sadržaj, način i rokovi izvještavanja o prikupljenim i raspoređenim prihodima
  budžeta, vanbudžetskih fondova i ostalih korisnika javnih prihoda na teritoriji Federacije Bosne i
  Hercegovine u roku tri mjeseca od dana stupanja na snagu ovog zakona."
* čl. 26 (22/06): "Ovaj zakon stupa na snagu narednog dana od dana objavljivanja u \"Službenim novinama
  Federacije BiH\", a primjenjuje se od januara 2006. godine."
* čl. 19 st. 2 (inserted by 35/14): the Ministry adopts bylaws on "izvještavanje o ukupno prikupljenim i
  raspoređenim javnim prihodima", with no time limit. A general mandate; it neither exempts the Ministry from
  čl. 22 nor moves its time limit, so it is no exception of čl. 22.
* čl. 7 (22/06) is the act's own model of the phrase: the minister adopts the regulation on payment accounts
  "u roku od 30 dana od dana stupanja na snagu ovog Zakona", a period plainly counted from the act's 2006
  entry into force.

**Dates.** 22/06 was published on 8 May 2006 (`meta.json` "published", the Government's register of 2006), so
the act is in force on 9 May 2006 (čl. 26, "narednog dana": `Date.addDays 1`). Three months from that day end
on 9 August 2006 (`periodEnd`; any count of three months ends within 92 days, `periodEnd_le`). 35/14 was
published on 9 May 2014 (the act lists of Službene novine FBiH, `meta.json` notes; `corpus/sources/fbih.md`).
The present čl. 22 joins the act only when 35/14 is in force, which is no earlier than its publication; the
claim gives 17 May 2014 under 35/14's čl. 13, an article of the amending act that is not in the corpus and was
not read here. The proof does not need it: `dutyStart` is put at the publication day, the earliest day the duty
can exist, and `impossible_of_periodEnd` holds for any end of the period before that day. So the defect rests
neither on how three months are counted nor on the exact day 35/14 entered into force.

**What complying means.** The Federal Ministry of Finance adopts a regulation (`adoptsRegulation`) that
regulates the content (`content`), the manner (`manner`) and the deadlines (`deadlines`) of reporting on
collected and distributed revenues of budgets, extra-budgetary funds and other users of public revenues in the
Federation, on a day `adoptDay` within the period. What is possible: the present čl. 22 governs only from
35/14; a regulation adopted under it is adopted on or after `dutyStart`. The situation is the Ministry on the
day the duty arises with no such regulation in place (`regulationInPlaceAtStart = false`); a regulation already
in place would count as compliance (`CompliantBy`, left disjunct), so the witness excludes it.

**The defect.** The Ministry, with no reporting regulation when 35/14 brings in the present čl. 22, must adopt
it by 9 August 2006 and can adopt it under that article only from May 2014: no conduct complies (`defect`).

**Reading.** čl. 22 is an article *of the act*: 35/14 čl. 10 replaces čl. 22 of the Zakon o pripadnosti javnih
prihoda ("Član 22. mijenja se i glasi", the claim; the corpus records the replacement), it is not an article of
35/14 kept on its own. So "stupanja na snagu ovog zakona" is the act's entry into force under its čl. 26, as in
čl. 7 and čl. 25 of the same act. Read instead as 35/14's entry into force, the duty is meetable
(`amending_law_reading_meetable`), and the legislature very likely meant that; the finding rests on the text as
written.
-/

namespace BihLaw.Findings.Bih0618CrossCheck

open BihLaw

/-- 22/06, published 8 May 2006 (`meta.json` "published"). -/
def published22_06 : Date := ⟨2006, 5, 8⟩

/-- The act's entry into force (čl. 26): the day after publication. -/
def inForce22_06 : Date := published22_06.addDays 1

theorem inForce22_06_eq : inForce22_06 = ⟨2006, 5, 9⟩ := by decide

/-- Three months from the act's entry into force ("u roku tri mjeseca"): 9 August 2006. -/
def periodEnd : Date := ⟨2006, 8, 9⟩

/-- However three months are counted, they end within 92 days of 9 May 2006; `periodEnd` is within that. -/
theorem periodEnd_le : periodEnd ≤ inForce22_06.addDays 92 := by decide +kernel

/-- 35/14, published 9 May 2014 (the gazette's act list, `meta.json` notes): the earliest day the present
čl. 22 can be part of the act. -/
def dutyStart : Date := ⟨2014, 5, 9⟩

/-- The Ministry on the day the present čl. 22 joins the act. -/
structure Situation where
  /-- "Federalno ministarstvo finansija" -/
  ministry : Bool
  /-- a regulation on the content, manner and deadlines of the reporting already in place on that day -/
  regulationInPlaceAtStart : Bool
  deriving Repr, DecidableEq

/-- What the Ministry does: the regulation it adopts and the day. -/
structure Conduct where
  adoptDay : Date
  /-- "donijet će propis" -/
  adoptsRegulation : Bool
  /-- "kojim će se urediti sadržaj" -/
  content : Bool
  /-- "način" -/
  manner : Bool
  /-- "i rokovi izvještavanja o prikupljenim i raspoređenim prihodima budžeta, vanbudžetskih fondova i ostalih
  korisnika javnih prihoda" -/
  deadlines : Bool

def zpjp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22", article }

/-- Complying with čl. 22 when the period ends on `p`: a regulation already in place, or one adopted that
regulates the content, manner and deadlines of the reporting, on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.regulationInPlaceAtStart = true ∨
    (c.adoptsRegulation = true ∧ c.content = true ∧ c.manner = true ∧ c.deadlines = true ∧
      dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ p)

/-- čl. 22 (35/14), with the period ending on `p`. Its one condition: the addressee is the Federal Ministry of
Finance. No exception is written. -/
def reportingRegulationDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpjp "čl. 22"
    scope := fun s => s.ministry = true
    deontic := .duty (CompliantBy p) }

/-- čl. 22 as written: three months from the act's entry into force, 9 August 2006. -/
def reportingRegulationDuty : Norm Situation Conduct := reportingRegulationDutyBy periodEnd

/-- The witness: the Ministry when the present čl. 22 joins the act, with no reporting regulation in place. -/
def witness : Situation := { ministry := true, regulationInPlaceAtStart := false }

/-- The Ministry with no regulation in place is a case, for any end of the period before the duty arises. -/
theorem impossibleAt_of_noRegulation {p : Date} (hp : p < dutyStart) (s : Situation)
    (hm : s.ministry = true) (hno : s.regulationInPlaceAtStart = false) :
    ImpossibleDutyAt (reportingRegulationDutyBy p) s := by
  refine ⟨⟨hm, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, _, _, _, h1, h2⟩
  · rw [hno] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) :
    ImpossibleDuty (reportingRegulationDutyBy p) :=
  ⟨witness, impossibleAt_of_noRegulation hp witness rfl rfl⟩

/-- čl. 22 as written is an impossible duty: the three months ended on 9 August 2006, the duty arose in May
2014. -/
theorem defect : ImpossibleDuty reportingRegulationDuty :=
  impossible_of_periodEnd (by decide)

/-- Any count of the three months from 9 May 2006 (up to 92 days) ends before the duty arises. -/
theorem defect_any_count {p : Date} (hp : p ≤ inForce22_06.addDays 92) :
    ImpossibleDuty (reportingRegulationDutyBy p) := by
  refine impossible_of_periodEnd ?_
  have h : inForce22_06.addDays 92 < dutyStart := by decide +kernel
  rw [Date.le_def] at hp
  rw [Date.lt_def] at h ⊢
  omega

/-- The reading not taken: three months from 35/14's entry into force. Even counting from its publication
day the period runs to 9 August 2014, and the Ministry complies by adopting the regulation on the first day. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (reportingRegulationDutyBy ⟨2014, 8, 9⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2014, 8, 9⟩) rfl
    fun _ _ => ⟨⟨dutyStart, true, true, true, true⟩, Or.inr ⟨rfl, rfl, rfl, rfl, Nat.le_refl _,
      by decide⟩⟩

end BihLaw.Findings.Bih0618CrossCheck
