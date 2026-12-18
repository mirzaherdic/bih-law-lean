import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0525, cross-check (MH-570)

Second formalization, written without reading `BihLaw.Findings.Bih0525` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-570 and the text in
`corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/` (6/12 with 110/16, 62/18 and 90/23 applied by the project,
not an official consolidation; `meta.json`, edit list `scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-republike-srpske.json`).

**The texts** (Zakon o premjeru i katastru Republike Srpske, Službeni glasnik Republike Srpske 6/12, 110/16,
22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23):

* čl. 195 st. 2, inserted by 90/23 čl. 46 (edit list: `insert_paragraph` after st. 1) into chapter "XVI PRELAZNE I
  ZAVRŠNE ODREDBE" of the act: "Geodetska organizacija dužna je da uskladi svoje poslovanje sa uslovima propisanim
  ovim zakonom u roku od godinu dana od dana stupanja na snagu ovog zakona, a u protivnom, Uprava poništava rješenje o
  ispunjenosti uslova za rad i briše je iz evidencije geodetskih organizacija." Its only condition is the addressee,
  a geodetic organisation; the second clause is the sanction, not a condition.
* čl. 195 st. 1 (6/12; numbered "(1)" by 90/23 čl. 46): "Geodetska organizacija koja je registrovana do dana stupanja
  na snagu ovog zakona dužna je da uskladi svoje poslovanje sa uslovima propisanim ovim zakonom u roku od pet godina
  od dana stupanja na snagu ovog zakona, a u protivnom …". Read here as the special rule for organisations registered
  by the act's entry into force, and so written as an `Exception` to st. 2 (the reading most favourable to the duty:
  it can only remove cases). The witness is an organisation registered later, so this reading decides nothing.
* The conditions for work: čl. 17 (st. 2 replaced and st. 3 inserted by 90/23 čl. 11, e.g. "Za izvođenje geodetskih
  radova za koje je ovim zakonom predviđena izrada glavnog projekta, geodetska organizacija mora imati najmanje pet
  zaposlenih lica geodetske struke sa punim radnim vremenom …"), and čl. 20 st. 3 t. b) (licence taken away if the
  organisation "ne ispunjava propisane uslove za rad u skladu sa ovim zakonom").
* čl. 201: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske”."

**Dates.** 6/12 published 26 January 2012 (meta.json `published`); in force on 3 February 2012 (čl. 201,
`Date.addDays 8`); one year from that day ends on 3 February 2013 (`periodEnd`, counted by hand; any end before the
duty arose gives the same, `impossible_of_periodEnd`). 90/23 published 9 October 2023, in force on the eighth day
(its čl. 48; meta.json notes): 17 October 2023 (`dutyStart`).

**What complying means.** The organisation's business is in line with the act's conditions for work on a day not later
than the period's end, from then on (`aligns`, `day`). What the legal order makes possible: st. 2 governs only from
17 October 2023; an organisation not in line on that day (`alignedAtStart = false`, the claim's situation: it does
not meet a condition for work as 90/23 worded it) can come into line only on that day or later. That the conditions
it must meet were partly written only in 2023 (čl. 17 st. 2 and 3 as 90/23 worded them) makes the same point: they
could not be met by 2013.

**Reading.** čl. 195 st. 2 is a paragraph *of the act* (90/23 inserts it into the act's čl. 195, whose st. 1 has used
"ovog zakona" for the act of 2012 since 6/12, twice in one sentence). So "stupanja na snagu ovog zakona" is the act's
entry into force under čl. 201. Read as the entry into force of 90/23 the duty is meetable
(`amending_law_reading_meetable`); the legislator very likely meant that.
-/

namespace BihLaw.Findings.Bih0525CrossCheck

open BihLaw

/-- 6/12, published 26 January 2012 (meta.json). -/
def published6_12 : Date := ⟨2012, 1, 26⟩

/-- The act's entry into force (čl. 201). -/
def inForce6_12 : Date := published6_12.addDays 8

theorem inForce6_12_eq : inForce6_12 = ⟨2012, 2, 3⟩ := by decide

/-- One year from 3 February 2012. -/
def periodEnd : Date := ⟨2013, 2, 3⟩

/-- 90/23, published 9 October 2023 (meta.json notes). -/
def published90_23 : Date := ⟨2023, 10, 9⟩

/-- 90/23 in force on the eighth day (its čl. 48): čl. 195 st. 2 governs from this day. -/
def dutyStart : Date := published90_23.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2023, 10, 17⟩ := by decide

/-- An entity on the day čl. 195 st. 2 enters into force. -/
structure Situation where
  /-- it is a geodetic organisation (čl. 16–20) -/
  geodeticOrganisation : Bool
  /-- it was registered by the act's entry into force, 3 February 2012 (st. 1's case) -/
  registeredByInForce : Bool
  /-- on 17 October 2023 it meets every condition for work of the act -/
  alignedAtStart : Bool

/-- Bringing the business into line with the conditions for work, from a day on. -/
structure Conduct where
  aligns : Bool
  day : Date

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

/-- Complying with a period ending on `p`: in line from a day up to `p`; an organisation not in line when the duty arose
comes into line on the duty's first day or later. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  c.aligns = true ∧ c.day ≤ p ∧ (s.alignedAtStart = false → dutyStart ≤ c.day)

/-- čl. 195 st. 1, read as the special rule for organisations "koja je registrovana do dana stupanja na snagu ovog
zakona". -/
def st1 : Exception Situation :=
  { source := zpk "čl. 195 st. 1", holds := fun s => s.registeredByInForce = true }

/-- čl. 195 st. 2 with a period ending on `p`: "Geodetska organizacija dužna je da uskladi svoje poslovanje sa uslovima
propisanim ovim zakonom u roku od godinu dana od dana stupanja na snagu ovog zakona, a u protivnom, Uprava poništava
rješenje …". Condition: a geodetic organisation. Exception (a reading): st. 1's organisations. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zpk "čl. 195 st. 2"
    scope := fun s => s.geodeticOrganisation = true
    exceptions := [st1]
    deontic := .duty (CompliantBy p) }

/-- čl. 195 st. 2 as written: one year from 3 February 2012. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- The witness: a geodetic organisation registered after 3 February 2012 that on 17 October 2023 does not meet a
condition for work. -/
def witness : Situation :=
  { geodeticOrganisation := true, registeredByInForce := false, alignedAtStart := false }

theorem impossibleAt {p : Date} (hp : p < dutyStart) (s : Situation) (hg : s.geodeticOrganisation = true)
    (hr : s.registeredByInForce = false) (ha : s.alignedAtStart = false) : ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨⟨hg, ?_⟩, ?_⟩
  · intro e he
    simp only [dutyBy, List.mem_singleton] at he
    subst he
    simp [st1, hr]
  · intro c ⟨_, h1, h2⟩
    have h3 := h2 ha
    rw [Date.le_def] at h1 h3
    rw [Date.lt_def] at hp
    omega

/-- Any period ending before 17 October 2023 makes the duty impossible. -/
theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt hp witness rfl rfl rfl⟩

/-- čl. 195 st. 2 as written is an impossible duty: the year ended on 3 February 2013, the duty arose on
17 October 2023. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd (by decide)

/-- The reading not taken: one year from 90/23's entry into force, 17 October 2024. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy ⟨2024, 10, 17⟩) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy ⟨2024, 10, 17⟩) rfl
    fun _ _ => ⟨⟨true, ⟨2024, 10, 17⟩⟩, rfl, Nat.le_refl _, fun _ => by decide⟩

end BihLaw.Findings.Bih0525CrossCheck
