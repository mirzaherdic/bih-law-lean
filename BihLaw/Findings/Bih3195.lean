import BihLaw.Findings.Bih3194

/-!
# BIH-3195: limitation for an indirect tax misdemeanour suspended without an outer limit (state Zakon o postupku indirektnog oporezivanja čl. 113 st. 2, čl. 105 st. 4) vs always complete after twice the period (state Zakon o prekršajima čl. 25 st. 3)

Formalized in MH-2200. Situation type, dates, scope of both laws, exceptions and priority: `BihLaw/Findings/Bih3194.lean`.

**The procedure law** ("ZPIO"), Službeni glasnik BiH 89/05, 100/13:
* čl. 113 st. 2: 'Zastarjelost za izricanje sankcija indirektnih poreza obustavit će se: … b) podnošenjem predmeta organu nadležnom za postupanje u krivičnim
  predmetima …'
* čl. 105 st. 4: 'Dostavljanje predmeta tužilaštvu obustavit će rok zastarjelosti koji će se nastaviti ako i kada se predmet vrati UIO.' After the return the
  misdemeanour procedure goes on (st. 1 tač. c, st. 3). Neither article names a time after which the period runs out in any case; čl. 39 (ten years) is about
  the debts of čl. 36, and the witness is within ten years anyway.

**The misdemeanour law** ("ZP"), Službeni glasnik BiH 41/07 to 65/20, čl. 25 st. 3: 'Svakim prekidom zastarjelost počinje ponovo teći, ali bez obzira na
prekide, zastarjelost u svakom slučaju nastaje kada protekne dva puta onoliko vremena koliko je predviđeno u čl. 22. i 23. ovog Zakona.'

Modelling choices.
* The time a period is suspended does not count under the ZPIO: a sanction while `elapsed` without `suspended` is under five years.
* **The outer limit of the ZP is twice the period of its čl. 22**, whichever that is (at most three years, so at most six). The result does not depend on
  which (`conflict_for_any_period`), nor on BIH-3194.
* **Suspension and čl. 25.** The ZP knows interruption only. Read here: 'u svakom slučaju' counts from the act and leaves no room for time that does not count.
  The customs misdemeanour law (28/22) čl. 40 st. 2 puts the same limit as six years 'od dana kada je prekršaj počinjen'. If time suspended by a special law did
  not count under čl. 25 either, nothing would collide with the longest period (`no_conflict_if_suspension_not_counted`).
* **Five years as a fixed end.** If čl. 113 st. 1 ended the liability after five years whatever st. 2 suspends, nothing would collide with the longest period
  (`no_conflict_if_five_years_fixed`). Read here otherwise: the law has no other period for imposing sanctions that st. 2 and čl. 105 st. 4 could suspend.
-/

namespace BihLaw.Findings.Bih3195

open BihLaw BihLaw.Findings.Bih3194

/-- ZPIO čl. 113 st. 2 and 105 st. 4 (quoted above) with čl. 113 st. 1: a sanction while the five years, without the suspended time, have not run out. -/
def suspension : Norm Case Step := zpioPower "čl. 113 st. 2, čl. 105 st. 4" fun c => c.elapsed < 60 + c.suspended

/-- ZP čl. 25 st. 3 (quoted above), for a period `p` of čl. 22: no sanction once twice the period has passed since the act. -/
def outerLimit (p : Case → Nat) : Norm Case Step := zpBar "čl. 25 st. 3" fun c => c.elapsed < 2 * p c

/-- A year after the act the Authority sends the case to the prosecutor, who returns it six years later for lack of grounds. -/
def witness : Case :=
  { field := .indirectTax, above3000 := true, elapsed := 84, running := 72, suspended := 72, offenderAlive := true, responsible := true,
    notAMisdemeanour := false,
    corrected := false, withProsecutor := false, alreadySanctioned := false, convicted := false, procedureLate := false }

theorem witness_applies (a : String) (f : Case → Prop) : (zpioPower a f).applies witness :=
  ⟨⟨rfl, rfl, rfl⟩, by simp [zpioPower, zpioExceptions, witness]⟩

/-- The conflict for every period of at most three years. -/
theorem conflict_for_any_period (p : Case → Nat) (hp : ∀ c, p c ≤ 36) : GenuineConflict suspension (outerLimit p) :=
  genuine _ _ _ _ witness (witness_applies _ _) (by simp [witness])
    (by have := hp witness; simp only [witness] at *; omega)

/-- The witness in words: seven years have passed since the act, six of them with the prosecutor. Under the ZPIO one year of five has run and the
misdemeanour procedure goes on to a sanction; under ZP čl. 25 st. 3 the time ran out in every case after six years at the latest. -/
theorem conflict : GenuineConflict suspension (outerLimit longest) := conflict_for_any_period longest longest_le

/-- The clause of ZPIO čl. 2 st. 2, if it counted against the later law, would not settle the pair. -/
theorem conflict_with_clause : GenuineConflict (withClause suspension) (outerLimit longest) :=
  genuine_with_clause _ _ _ _ witness (witness_applies _ _) (by simp [witness]) (by simp [witness, longest])

/-- The reading not taken: čl. 25 st. 3 leaves out time suspended by a special law. -/
def outerLimitWithoutSuspended : Norm Case Step := zpBar "čl. 25 st. 3" fun c => c.elapsed < 2 * longest c + c.suspended

theorem no_conflict_if_suspension_not_counted : ¬ GenuineConflict suspension outerLimitWithoutSuspended := by
  intro ⟨c, ⟨ha, _, s, hs, hn⟩, _⟩
  apply hn
  intro _
  have h1 : c.elapsed < 60 + c.suspended := hs.2
  have h2 : c.field = .indirectTax := ha.1.1
  show c.elapsed < 2 * longest c + c.suspended
  simp only [longest, h2]
  simp
  omega

/-- The reading not taken: the liability ends five years after the act whatever is suspended (`liability` of BIH-3194). -/
theorem no_conflict_if_five_years_fixed : ¬ GenuineConflict liability (outerLimit longest) := by
  intro ⟨c, ⟨ha, _, s, hs, hn⟩, _⟩
  apply hn
  intro _
  have h1 : c.elapsed < 60 := hs.2
  have h2 : c.field = .indirectTax := ha.1.1
  show c.elapsed < 2 * longest c
  simp only [longest, h2]
  simp
  omega

end BihLaw.Findings.Bih3195
