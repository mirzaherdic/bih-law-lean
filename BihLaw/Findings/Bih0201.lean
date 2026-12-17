import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0201: counting with increased duration stops when the review time limit expires without a review (RS Zakon o PIO čl. 36 st. 5), but the Pravilnik o postupku čl. 12a (45/14) lets the employer and the Fund count it from that expiry until a new decision

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka
Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS);
not an official consolidated text, the corpus's consolidation; čl. 36 the 134/11 text, unchanged) and the Правилник
о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем (Službeni glasnik
Republike Srpske 57/13, 45/14; čl. 12a inserted by the Правилник о допуни 45/14, in force on 11 June 2014), adopted by
the minister of labour under Zakon čl. 34 st. 8. Formalized in MH-134.

The law. 'Radna mjesta na kojima se staž osiguranja računa sa uvećanim trajanjem, kao i stepen uvećanja staža
osiguranja podliježu reviziji najkasnije u roku od pet godina od dana utvrđivanja' (čl. 36 st. 4). 'Ukoliko ovlašćeni
podnosilac zahtjeva iz člana 34. stav 2. ovog zakona ne pokrene postupak revizije u roku iz stava 4. ovog člana,
računanje staža osiguranja sa uvećanim trajanjem prestaje istekom tog roka' (st. 5). The law has no exception to
st. 5 and no transitional provision on jobs established under the regulations before 2012 (čl. 172–185 read).

The bylaw. A review request may be filed 'до истека рока из члана 36. став 4. Закона' (čl. 12). Čl. 12a: where
insurance periods on jobs were counted with increased duration under the regulations in force until 31 December
2011, no review request was filed, and a decision of čl. 6 establishes the same jobs again, 'послодавац и Фонд могу
закључити споразум о рачунању стажа осигурања са увећаним трајањем на тим радним мјестима' (st. 1); 'Стаж осигурања
са увећаним трајањем у смислу става 1. овог члана може се рачунати од истека рока за ревизију до ступања на снагу
рјешења из члана 6. овог правилника' (st. 2), at the degree of the new decision (st. 5), the employer paying the
contributions (st. 3).

Modelling choices.
* Situation: a period of work on a job on which increased duration was counted before; whether the counting rested
  on the regulations before 2012; whether the authorised applicant started (requested) no review within the review
  time limit; whether the period lies after that limit expired and before a new čl. 6 decision for the same job
  entered into force; whether such a decision exists; whether the employer and the Fund concluded a čl. 12a
  agreement.
* Conduct: whether the period is counted with increased duration (the Fund's records, Zakon čl. 35).
* The bylaw's 'рок за ревизију' is the time limit of Zakon čl. 36 st. 4: the bylaw names no other, and its čl. 12,
  just before, ties the review request to 'рок из члана 36. став 4. Закона'. Whether that limit runs from the old
  establishment or from 1 January 2012 changes the dates, not the collision. (If it were a limit of the pre-2012
  regulations, which are not in corpus, čl. 36 st. 5 would not govern, and the bylaw would collide instead with
  čl. 30 and 34, under which counting after 2011 rests on the minister's decision; that pair is not modelled.)
* The law's stop concerns counting on the lapsed establishment: after a new decision enters into force, counting
  rests on that decision (čl. 34 st. 1). So the law's duty is encoded for periods before a new decision's entry into
  force (or with no new decision), the period čl. 12a st. 2 names.
* Čl. 12a st. 2 'може се рачунати' is a permission, conditional on the agreement of st. 1.
* No priority clause: neither text yields to the other; čl. 34 st. 8 empowers the minister to regulate procedure,
  not to keep counting the law stops.
-/

namespace BihLaw.Findings.Bih0201

/-- A period of work on a job on which insurance periods were counted with increased duration. -/
structure Period where
  /-- Insurance periods on the job were counted with increased duration on the basis of an establishment
  ('utvrđivanje'; Zakon čl. 34 st. 1, čl. 36 st. 4). -/
  establishedJob : Bool
  /-- That counting rested on the regulations in force until 31 December 2011 (bylaw čl. 12a st. 1). -/
  countedUnderPre2012Rules : Bool
  /-- The authorised applicant started no review, filed no review request, within the time limit of Zakon čl. 36
  st. 4 (Zakon čl. 36 st. 5; bylaw čl. 12, čl. 12a st. 1). -/
  noReviewInTime : Bool
  /-- The period lies after that time limit expired. -/
  afterLimitExpiry : Bool
  /-- A decision of bylaw čl. 6 (Zakon čl. 34 st. 1) establishes increased duration on the same job again. -/
  newDecisionSameJob : Bool
  /-- The period lies before that decision entered into force, or there is no such decision. -/
  beforeNewDecision : Bool
  /-- The employer and the Fund concluded an agreement on counting increased duration on the job (bylaw čl. 12a
  st. 1). -/
  agreement : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

def bylawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем",
    gazette := "Službeni glasnik Republike Srpske 57/13, 45/14", article }

/-- Zakon čl. 36 st. 5: "Ukoliko ovlašćeni podnosilac zahtjeva iz člana 34. stav 2. ovog zakona ne pokrene postupak
revizije u roku iz stava 4. ovog člana, računanje staža osiguranja sa uvećanim trajanjem prestaje istekom tog roka.",
with st. 4: "Radna mjesta na kojima se staž osiguranja računa sa uvećanim trajanjem, kao i stepen uvećanja staža
osiguranja podliježu reviziji najkasnije u roku od pet godina od dana utvrđivanja."

Conditions encoded: a job on which increased duration was counted on an establishment; no review started within
the st. 4 time limit; the period after the limit expired and before any new establishment entered into force.
Compliant: the period is not counted with increased duration. -/
def lawStops : Norm Period Bool :=
  { source := lawSource "čl. 36 st. 5"
    enacted := 20120101
    scope := fun p => p.establishedJob = true ∧ p.noReviewInTime = true ∧ p.afterLimitExpiry = true ∧
      p.beforeNewDecision = true
    deontic := .duty fun _ counted => counted = false }

/-- Bylaw čl. 12a st. 1: "Уколико је на радним мјестима стаж осигурања рачунат са увећаним трајањем по прописима
који су важили до 31. децембра 2011. године, а захтјев за ревизију није поднесен, те уколико је рјешењем из члана 6.
овог правилника утврђено да се на истим радним мјестима стаж осигурања рачуна са увећаним трајањем, послодавац и
Фонд могу закључити споразум о рачунању стажа осигурања са увећаним трајањем на тим радним мјестима."; st. 2: "Стаж
осигурања са увећаним трајањем у смислу става 1. овог члана може се рачунати од истека рока за ревизију до ступања
на снагу рјешења из члана 6. овог правилника."

Conditions encoded: a job on which increased duration was counted on an establishment under the regulations before
2012; no review request filed; a new čl. 6 decision for the same job; an agreement of the employer and the Fund; the
period after the review time limit expired and before the new decision entered into force. Allows: counting the
period with increased duration. -/
def bylawMayCount : Norm Period Bool :=
  { source := bylawSource "čl. 12a st. 1, 2"
    enacted := 20140611
    scope := fun p => p.establishedJob = true ∧ p.countedUnderPre2012Rules = true ∧ p.noReviewInTime = true ∧
      p.newDecisionSameJob = true ∧ p.agreement = true ∧ p.afterLimitExpiry = true ∧ p.beforeNewDecision = true
    deontic := .permission fun _ counted => counted = true }

/-- Witness: a job on which periods counted 18 for 12 months under a decision made under the regulations before
2012; nobody requested a review within the time limit of čl. 36 st. 4, which expired; a new čl. 6 decision later
established the same job at 16 for 12 months; the employer and the Fund signed a čl. 12a agreement. The period is a
month worked full-time on the job between the expiry and the new decision's entry into force. -/
def witness : Period :=
  { establishedJob := true, countedUnderPre2012Rules := true, noReviewInTime := true, afterLimitExpiry := true,
    newDecisionSameJob := true, beforeNewDecision := true, agreement := true }

theorem collide : Collide bylawMayCount lawStops witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    true, rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: no review was started within the time limit of Zakon čl. 36 st. 4, so under st. 5 the
counting with increased duration on the job stopped when the limit expired, and a month worked after that and before
the new decision is counted with effective duration only. Bylaw čl. 12a st. 2 lets the employer and the Fund count
exactly that month with increased duration, 'од истека рока за ревизију до ступања на снагу рјешења'. Counting it
honours the bylaw's permission and breaks the law. The bylaw is the law's implementing act; neither yields to the
other, and specialis and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict bylawMayCount lawStops :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the bylaw, wherever both govern. -/
theorem law_prevails (p : Period) (ha : lawStops.applies p) (hb : bylawMayCount.applies p) :
    Prevails lawStops bylawMayCount p :=
  (superior_beats_posterior (a := lawStops) (b := bylawMayCount) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

/-- Wherever čl. 12a governs, čl. 36 st. 5 governs too: the bylaw's permission collides with the law in every case
it reaches, so it has no case of its own. -/
theorem every_case_collides (p : Period) (h : bylawMayCount.applies p) : Collide bylawMayCount lawStops p :=
  have ⟨⟨h₁, _, h₃, _, _, h₆, h₇⟩, _⟩ := h
  ⟨h, Norm.applies_of_no_exceptions rfl ⟨h₁, h₃, h₆, h₇⟩, true, rfl, fun e => Bool.noConfusion e⟩

end BihLaw.Findings.Bih0201
