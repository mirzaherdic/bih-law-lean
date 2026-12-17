import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0201, cross-check (MH-453)

Second formalization, written without reading `BihLaw.Findings.Bih0201` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-453 and the text in
`corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-utvrdjivanja-radnih-mjesta-na-kojima-se-staz-osiguranja-racuna-sa-uvecanim-trajanjem/`.

**The law.** Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11,
82/13, 96/13, 103/15, 111/21, 15/22, 132/22, 43/23, 105/24; čl. 30, 34 and 36 not amended):

* čl. 36 st. 4: "Radna mjesta na kojima se staž osiguranja računa sa uvećanim trajanjem, kao i
  stepen uvećanja staža osiguranja podliježu reviziji najkasnije u roku od pet godina od dana
  utvrđivanja."
* čl. 36 st. 5: "Ukoliko ovlašćeni podnosilac zahtjeva iz člana 34. stav 2. ovog zakona ne pokrene
  postupak revizije u roku iz stava 4. ovog člana, računanje staža osiguranja sa uvećanim trajanjem
  prestaje istekom tog roka."
* čl. 34 st. 1–2: the minister establishes the jobs by a rješenje, on the request of the employer,
  the labour inspector, the union or an interested worker; čl. 30 st. 1: increased duration needs
  the contribution for the increase paid.

**The bylaw.** Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са
увећаним трајањем (Službeni glasnik Republike Srpske 57/13, 45/14; čl. 12a inserted by 45/14):

* čl. 12: a review request may be filed "до истека рока из члана 36. став 4. Закона".
* čl. 12a st. 1: "Уколико је на радним мјестима стаж осигурања рачунат са увећаним трајањем по
  прописима који су важили до 31. децембра 2011. године, а захтјев за ревизију није поднесен, те
  уколико је рјешењем из члана 6. овог правилника утврђено да се на истим радним мјестима стаж
  осигурања рачуна са увећаним трајањем, послодавац и Фонд могу закључити споразум о рачунању стажа
  осигурања са увећаним трајањем на тим радним мјестима."
* čl. 12a st. 2: "Стаж осигурања са увећаним трајањем у смислу става 1. овог члана може се рачунати
  од истека рока за ревизију до ступања на снагу рјешења из члана 6. овог правилника."
* čl. 12a st. 3: the agreement fixes the period, the workers and the employer's contribution.

**The collision.** On a job where staž counted with increased duration under the rules in force until
31 December 2011, nobody asked for a review within the five years of čl. 36 st. 4. Later, a new
rješenje of the minister (bylaw čl. 6) again establishes increased duration on the same job; it
enters into force some time after the review time limit expired. For a day of work between that
expiry and the new rješenje, the law says the counting with increased duration stopped when the time
limit expired (čl. 36 st. 5), and nothing in the law revives it before a new establishment takes
effect. The bylaw allows the employer and the Fund to agree to count that day with increased duration
(čl. 12a st. 1–2). A bylaw against its law, neither yielding: genuine (`conflict`); the law is applied
(`law_prevails`).

**Readings.**

* *The law's stop is a duty on whoever counts staž* (the Fund keeps the records, čl. 35, and decides
  on staž): after the expiry, staž on that job is not counted with increased duration until a new
  establishment. A rješenje of the minister takes effect from its entry into force (it is published
  in the gazette, bylaw čl. 6); the law gives it no effect backwards, and the bylaw's own wording
  ("до ступања на снагу рјешења") treats the period before it as not covered by it.
* *The time limit of čl. 36 st. 4 applies to jobs established under the earlier rules.* The law has
  no transitional rule on them; the bylaw itself counts from "истека рока за ревизију" and ties the
  review request to "рока из члана 36. став 4. Закона" (čl. 12), so both texts read alike here.
* *"захтјев за ревизију није поднесен"* (bylaw) and "ne pokrene postupak revizije u roku" (law) are
  the same fact for this situation: no review was started within the time limit.
* *Days* are whole calendar days counted from a fixed day; the stop takes effect for days after the
  expiry ("istekom tog roka"; "од истека рока"), and the window ends before the new rješenje enters
  into force ("до ступања на снагу").
* *The contribution* (čl. 30 st. 1) is paid under the agreement (čl. 12a st. 3), so the law's own
  condition for counting is not what forbids it; the stop of čl. 36 st. 5 is.
* *No yields:* čl. 34 st. 8 delegates the procedure of establishing and reviewing jobs, not a power
  to count increased duration where čl. 36 st. 5 stops it; neither text says which prevails.
* Both govern from 45/14's entry into force (eighth day after 3 June 2014, its čl. 2); čl. 36 has not
  changed since 134/11. Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0201CrossCheck

open BihLaw

/-- A day of an insured person's work on a job, and the job's history. Days are whole calendar days
counted from a fixed day. -/
structure WorkDay where
  /-- on the job, staž counted with increased duration under the rules in force until 31 December
  2011 (an established job) -/
  establishedBefore2012 : Bool
  /-- a review was requested (started) within the time limit of čl. 36 st. 4 -/
  reviewStarted : Bool
  /-- the last day of the review time limit (five years from establishment) -/
  reviewLimitEnds : Nat
  /-- a later rješenje of the minister (bylaw čl. 6) established increased duration on the same job -/
  newRuling : Bool
  /-- the day that rješenje entered into force -/
  newRulingInForce : Nat
  /-- the contribution for the increase is paid for the day (čl. 30 st. 1; under the agreement,
  bylaw čl. 12a st. 3) -/
  contributionPaid : Bool
  /-- the day of work -/
  day : Nat
  deriving Repr, DecidableEq

/-- Whether that day of work is counted with increased duration. -/
structure Counting where
  increased : Bool
  deriving Repr, DecidableEq

def zpio (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем",
    gazette := "Službeni glasnik Republike Srpske 57/13, 45/14", article }

/-- Law čl. 36 st. 5 with st. 4. Conditions: an established job, no review started within the time
limit, a day after its expiry and before any new establishment takes effect. Duty: the day is not
counted with increased duration ("računanje … prestaje istekom tog roka"). -/
def lawStops : Norm WorkDay Counting :=
  { source := zpio "čl. 36 st. 5; čl. 36 st. 4"
    scope := fun w => w.establishedBefore2012 = true ∧ w.reviewStarted = false ∧
      w.reviewLimitEnds < w.day ∧ (w.newRuling = true → w.day < w.newRulingInForce)
    deontic := .duty fun _ c => c.increased = false }

/-- Bylaw čl. 12a st. 1 and 2. Conditions: staž counted with increased duration under the rules in
force until 31 December 2011, "захтјев за ревизију није поднесен", a rješenje of čl. 6 establishing
increased duration on the same jobs, a day "од истека рока за ревизију до ступања на снагу рјешења".
Permission: the employer and the Fund may agree to count it with increased duration. -/
def bylawAllows : Norm WorkDay Counting :=
  { source := pravilnik "čl. 12a st. 1; čl. 12a st. 2"
    scope := fun w => w.establishedBefore2012 = true ∧ w.reviewStarted = false ∧
      w.newRuling = true ∧ w.reviewLimitEnds < w.day ∧ w.day < w.newRulingInForce
    deontic := .permission fun _ c => c.increased = true }

/-- The witness: the review time limit ended on day 1000, a new rješenje for the same job entered into
force on day 1400, and the day of work is day 1200; the contribution is paid under the agreement. -/
def witness : WorkDay :=
  { establishedBefore2012 := true, reviewStarted := false, reviewLimitEnds := 1000,
    newRuling := true, newRulingInForce := 1400, contributionPaid := true, day := 1200 }

/-- A law and its bylaw, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled bylawAllows lawStops ∧ ¬ Settled lawStops bylawAllows :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide bylawAllows lawStops witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, fun _ => by decide⟩,
    ⟨⟨true⟩, rfl, fun h => by cases h⟩⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawStops bylawAllows witness :=
  (superior_beats_posterior (a := lawStops) (b := bylawAllows) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- A day of work between the expiry of the review time limit and a new rješenje for the same job:
the law has stopped counting it with increased duration (čl. 36 st. 5); the bylaw lets the employer
and the Fund agree to count it so (čl. 12a st. 1–2). -/
theorem conflict : GenuineConflict bylawAllows lawStops :=
  ⟨witness, collide, unsettled⟩

/-- Every case of the bylaw's permission collides with the law: čl. 12a has no case the law allows. -/
theorem collide_of_bylaw (w : WorkDay) (h : bylawAllows.scope w) : Collide bylawAllows lawStops w := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  exact ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2, h3, h4, h5⟩,
    Norm.applies_of_no_exceptions rfl ⟨h1, h2, h4, fun _ => h5⟩, ⟨true⟩, rfl, fun h => by cases h⟩

/-- Control: a day after the new rješenje entered into force is outside both. -/
theorem outside_after_new_ruling (w : WorkDay) (hn : w.newRuling = true)
    (hd : w.newRulingInForce ≤ w.day) : ¬ lawStops.applies w ∧ ¬ bylawAllows.applies w :=
  ⟨fun ⟨⟨_, _, _, h⟩, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (h hn) hd),
    fun ⟨⟨_, _, _, _, h⟩, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hd)⟩

end BihLaw.Findings.Bih0201CrossCheck
