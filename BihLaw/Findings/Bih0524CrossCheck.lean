import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0524, cross-check (MH-570)

Second formalization, written without reading `BihLaw.Findings.Bih0524` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-570 and the text in
`corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/` (6/12 with 110/16, 62/18 and 90/23 applied by the project,
not an official consolidation; `meta.json`, edit list `scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-republike-srpske.json`).

**The texts** (Zakon o premjeru i katastru Republike Srpske, Službeni glasnik Republike Srpske 6/12, 110/16,
22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23):

* čl. 179b st. 1, inserted by 62/18 čl. 20 (edit list: `insert_article` after čl. 179a) into chapter "XIV OVLAŠĆENJE
  ZA DONOŠENJE PODZAKONSKIH AKATA" of the act: "U roku od tri mjeseca od dana stupanja na snagu ovog zakona Vlada
  Republike Srpske donijeće Program uspostavljanja infrastrukture geoprostornih podataka Republike Srpske (IGPRS)."
  No condition but the addressee; no exception is written anywhere in the act. čl. 179v st. 3 (90/23: "Do
  usklađivanja podzakonskih akata iz čl. 179, 179a. i 179b. … primjenjivaće se važeći podzakonski akti") keeps
  older bylaws in use and removes no case of the duty.
* čl. 166 t. a), as replaced by 62/18 čl. 17: the Savjet IGPRS "predlaže Vladi Program uspostavljanja infrastrukture
  geoprostornih podataka Republike Srpske (IGPRS), kojim se uređuje pitanje subjekata, kriterijumi i norme …". Before
  62/18 the item spoke of "subjekte, kriterijume i norme …, srednjoročni program radova" (edit list `old`): the
  "Program uspostavljanja" as an act appears only with 62/18.
* čl. 201: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske”."

**Dates.** 6/12 published 26 January 2012 (meta.json `published`, the masthead); the act is in force on
3 February 2012 (čl. 201, eighth day, the day of publication not counted: `Date.addDays 8`); three months from that
day end on 3 May 2012 (`periodEnd`, counted by hand as the same day three months later; the act gives no rule for
months, and any end before the duty arose gives the same, `impossible_of_periodEnd`). 62/18 published 10 July 2018,
in force on the eighth day (its čl. 22; meta.json notes): 18 July 2018 (`dutyStart`).

**What complying means.** The Government adopts the Programme (`adopts`) on a day not later than the period's end.
What the legal order makes possible: čl. 179b governs only from 18 July 2018; a Programme not adopted on that day
(`notAdoptedAtStart`, the claim's situation) can be adopted only on that day or later.

**Reading.** čl. 179b is an article *of the act*: 62/18 inserts it into the act's chapter XIV, between čl. 179a (110/16)
and the bylaw provisions, and the act's own articles use "ovog zakona" for the act of 2012 (čl. 198, 200, 201). So
"stupanja na snagu ovog zakona" is the act's entry into force under čl. 201. Read as the entry into force of 62/18 the
duty is meetable (`amending_law_reading_meetable`); the legislator very likely meant that, which is why this is a
drafting defect and not a deliberate impossibility.
-/

namespace BihLaw.Findings.Bih0524CrossCheck

open BihLaw

/-- 6/12, published 26 January 2012 (meta.json). -/
def published6_12 : Date := ⟨2012, 1, 26⟩

/-- The act's entry into force (čl. 201). -/
def inForce6_12 : Date := published6_12.addDays 8

theorem inForce6_12_eq : inForce6_12 = ⟨2012, 2, 3⟩ := by decide

/-- Three months from 3 February 2012. -/
def periodEnd : Date := ⟨2012, 5, 3⟩

/-- 62/18, published 10 July 2018 (meta.json notes). -/
def published62_18 : Date := ⟨2018, 7, 10⟩

/-- 62/18 in force on the eighth day (its čl. 22): čl. 179b governs from this day. -/
def dutyStart : Date := published62_18.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2018, 7, 18⟩ := by decide

/-- Who is addressed. -/
inductive Body where
  | government
  | other
  deriving DecidableEq

/-- A body on the day čl. 179b enters into force. -/
structure Situation where
  body : Body
  /-- no Programme uspostavljanja IGPRS is adopted on 18 July 2018 -/
  notAdoptedAtStart : Bool

/-- Adopting the Programme on a day. -/
structure Conduct where
  adopts : Bool
  day : Date

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

/-- Complying with a period ending on `p`: the Programme is adopted on a day up to `p`; if it was not adopted when the
duty arose, that day is the duty's first day or later. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  c.adopts = true ∧ c.day ≤ p ∧ (s.notAdoptedAtStart = true → dutyStart ≤ c.day)

/-- čl. 179b st. 1 with a period ending on `p`: "U roku od tri mjeseca od dana stupanja na snagu ovog zakona Vlada
Republike Srpske donijeće Program uspostavljanja infrastrukture geoprostornih podataka Republike Srpske (IGPRS)."
Condition: the addressee is the Government. No exception. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpk "čl. 179b st. 1"
    scope := fun s => s.body = .government
    deontic := .duty (CompliantBy p) }

/-- čl. 179b st. 1 as written: three months from 3 February 2012. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: the Government on 18 July 2018 with no IGPRS Programme. -/
def witness : Situation := { body := .government, notAdoptedAtStart := true }

theorem impossibleAt {p : Date} (hp : p < dutyStart) (s : Situation) (hb : s.body = .government)
    (hn : s.notAdoptedAtStart = true) : ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨⟨hb, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  have h3 := h2 hn
  rw [Date.le_def] at h1 h3
  rw [Date.lt_def] at hp
  omega

/-- Any period ending before 18 July 2018 makes the duty impossible. -/
theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt hp witness rfl rfl⟩

/-- čl. 179b st. 1 as written is an impossible duty: the period ended on 3 May 2012, the duty arose on 18 July 2018. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: three months from 62/18's entry into force, 18 October 2018. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy ⟨2018, 10, 18⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2018, 10, 18⟩) rfl
    fun _ _ => ⟨⟨true, ⟨2018, 10, 18⟩⟩, rfl, Nat.le_refl _, fun _ => by decide⟩

end BihLaw.Findings.Bih0524CrossCheck
