import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0046, cross-check (MH-281)

Second formalization, written without reading `BihLaw.Findings.Bih0046` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/state/`.

**The law.** Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05,
48/05, 60/10, 32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated
text), čl. 81:

* st. 1: "Poslodavac i zaposlenik mogu ponuditi izmjenu ugovora o radu: a) radi raspoređivanja na
  drugo radno mjesto zbog potreba procesa rada i organizacije rada; …"
* st. 2: "Ponuda iz stava 1. ovog člana dostavlja se u pisanoj formi i sadrži razlog za ponudu, rok u
  kojem druga strana treba da se izjasni o ponudi i pravne posljedice koje mogu nastati odbijanjem
  ponude. Ponuđena strana dužna je izjasniti se o ponudi za zaključivanje izmijenjenog ugovora o
  radu, koji ne može biti kraći od osam radnih dana od dana učinjene ponude. Smatra se da je
  ponuđena strana odbila ponudu ako se ne izjasni u navedenom roku."

The relative clause "koji ne može biti kraći" can only refer to the "rok" of the first sentence: the
time the offered party has to answer is never shorter than eight **working** days from the day the
offer was made. So an answer given by the eighth working day is always in time (a permission of the
offered party); čl. 71 st. 1 tač. f) makes a missed or refused offer "u smislu člana 81" a ground of
dismissal, which is why the day matters.

Scope: čl. 1 st. 2 (employees of the institutions of BiH who are not civil servants, those
expressly exempted from the Zakon o državnoj službi, and employees of public enterprises and other
bodies of tač. c "ako drugim zakonom nije drugačije određeno"); čl. 2 (poslodavac, zaposlenik).
Civil servants (čl. 1 st. 3) are left out: the pravilnik below does not apply to them.

**The pravilnik.** Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama
Bosne i Hercegovine (Službeni glasnik BiH 19/12; Council of Ministers, under the law's čl. 9 st. 2),
čl. 8:

* st. 1: "Na osnovu odluke o internom premještaju i raspoređivanju poslodavac zaposleniku nudi
  izmijenjeni ugovor o radu, u skladu s ponudom u pisanoj formi koja sadrži razloge za ponudu, rok
  u kojem zaposlenik treba da se izjasni o ponudi i pravne posljedice koje mogu nastati odbijanjem
  ponude."
* st. 2: "U roku osam dana od dana sačinjene ponude iz stava (1) ovog člana zaposlenik se dužan
  izjasniti."
* st. 3: "Ukoliko zaposlenik ne potpiše izmijenjeni ugovor o radu, prestaje mu radni odnos, nakon
  isteka otkaznog roka u skladu sa zakonom, …"

Scope: čl. 2 (the same three groups of employees as the law's čl. 1 st. 2, tač. c again "ako zakonom
nije drugačije određeno"); čl. 4 st. 1 tač. a (transfer to a vacant post at the same employer "kada
se u skladu sa zahtjevima rada iskaže potreba premještaja"); čl. 7 st. 1 (the decision on the
transfer). Exception: čl. 14 (procedures started before the pravilnik entered into force follow the
earlier rules where that is more favourable to the employee).

**The collision.** An employee of a BiH institution (not a civil servant) is transferred by a
decision of the head of the body to a vacant post at the same employer because the work requires it
(pravilnik čl. 4 st. 1 tač. a, čl. 7 st. 1), and the employer offers the amended contract in writing
on a Monday, the day the offer was also drawn up. The institution works Monday to Friday and no
public holiday falls in the next two weeks. The employee answers on the Thursday of the following
week, calendar day 10 after the offer. That is the eighth working day, so the law says the answer is
in time; the pravilnik's eight days from the day the offer was drawn up ended on day 8, so it says
the employee answered late (`conflict`). A bylaw against the law it implements: no reconciling rule
decides it, `superior` makes the law prevail.

**Readings.**

* "dana" in the pravilnik is read as calendar days, as unqualified days are; the law says "radnih
  dana". Any eight calendar days hold at least one day off in a week of five or six working days
  (čl. 27 st. 2 speaks of both), so eight working days always end later than eight calendar days.
* "od dana sačinjene ponude" (drawn up) and "od dana učinjene ponude" (made; st. 2 has it delivered,
  "dostavlja se") differ too: where the offer is delivered days after it was drawn up, the gap
  widens. The witness uses the same day for both, so the conflict does not rest on this reading;
  `drawnUpBefore` keeps the gap in the model.
* Days are counted from the day after the offer (the day of the offer is not counted). Holidays are
  not modelled: they only lengthen the law's period, so leaving them out never invents a conflict;
  the witness is a fortnight without one.
* Whether an internal transfer under the pravilnik is an offer "radi raspoređivanja na drugo radno
  mjesto zbog potreba procesa rada i organizacije rada" (čl. 81 st. 1 tač. a) is read as yes for a
  transfer under čl. 4 st. 1 tač. a, which is made "u skladu sa zahtjevima rada". A demotion under
  čl. 4 st. 1 tač. c may fall under another ground; the witness avoids it.
-/

namespace BihLaw.Findings.Bih0046CrossCheck

open BihLaw

/-- The employee's group: the law's čl. 1 st. 2 tač. a–c, which the pravilnik's čl. 2 tač. a–c repeat. -/
inductive Group where
  /-- tač. a: employee of a BiH institution or its body who is not a civil servant. -/
  | institution
  /-- tač. b: employee of a BiH institution expressly exempted from the Zakon o državnoj službi. -/
  | exempt
  /-- tač. c: employee of a public enterprise, association, foundation, inter-entity corporation or
  other body of BiH, or of a legal person founded by a BiH institution. -/
  | publicBody
  deriving Repr, DecidableEq

/-- An offer of an amended contract of employment made by the employer.

* `group`, `otherLawProvides`: the employee's group, and whether another law provides otherwise
  for a tač. c employee (law čl. 1 st. 2 tač. c; pravilnik čl. 2 tač. c).
* `transferDecision`: the offer follows a decision on internal transfer to a vacant post at the
  same employer because the work requires it (pravilnik čl. 4 st. 1 tač. a, čl. 7 st. 1, čl. 8 st. 1).
* `forWorkNeeds`: the offer is made "radi raspoređivanja na drugo radno mjesto zbog potreba procesa
  rada i organizacije rada" (law čl. 81 st. 1 tač. a).
* `written`: the offer is in writing (law čl. 81 st. 2, pravilnik čl. 8 st. 1).
* `drawnUpBefore`: calendar days by which drawing up the offer precedes making (delivering) it.
* `workingDay d`: calendar day `d` after the day the offer was made is a working day of the employer.
* `startedBeforePravilnik`, `earlierRulesMoreFavourable`: the procedure started before the pravilnik
  entered into force, and the earlier rules are more favourable to the employee (pravilnik čl. 14). -/
structure Offer where
  group : Group
  otherLawProvides : Bool
  transferDecision : Bool
  forWorkNeeds : Bool
  written : Bool
  drawnUpBefore : Nat
  workingDay : Nat → Bool
  startedBeforePravilnik : Bool
  earlierRulesMoreFavourable : Bool

/-! The conduct is the calendar day after the day the offer was made on which the employee answers
(`Nat`). -/

/-- Working days among calendar days `1, …, c` after the offer. -/
def workingDaysBy (o : Offer) (c : Nat) : Nat :=
  ((List.range c).filter fun i => o.workingDay (i + 1)).length

/-- The employee is one the law and the pravilnik govern (law čl. 1 st. 2, pravilnik čl. 2). -/
def covered (o : Offer) : Prop :=
  o.group = .institution ∨ o.group = .exempt ∨ (o.group = .publicBody ∧ o.otherLawProvides = false)

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23",
    article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12",
    article }

/-- Law čl. 81 st. 1 tač. a and st. 2. Conditions: an offer of an amended contract "radi raspoređivanja
na drugo radno mjesto zbog potreba procesa rada i organizacije rada", made in writing, to an employee
the law governs (čl. 1 st. 2). Permission: the offered party may answer on any day within "osam radnih
dana od dana učinjene ponude", since the time to answer "ne može biti kraći" than that. -/
def lawAnswerTime : Norm Offer Nat :=
  { source := lawSrc "čl. 81 st. 1 tač. a, st. 2",
    scope := fun o => covered o ∧ o.forWorkNeeds = true ∧ o.written = true,
    deontic := .permission fun o c => workingDaysBy o c ≤ 8 }

/-- Pravilnik čl. 14: "Na postupke internog premještaja i raspoređivanja zaposlenika koji su započeti,
a nisu okončani do dana stupanja na snagu ovog pravilnika, primjenjivat će se odredbe propisa na osnovu
kojih su isti započeti, ukoliko je to povoljnije za zaposlenika." -/
def earlierProcedure : Exception Offer :=
  { source := pravSrc "čl. 14",
    holds := fun o => o.startedBeforePravilnik = true ∧ o.earlierRulesMoreFavourable = true }

/-- Pravilnik čl. 8 st. 1–2. Conditions: an offer of an amended contract made in writing on the basis of
a decision on internal transfer, to an employee the pravilnik governs (čl. 2), unless čl. 14 applies.
Duty: the employee answers "U roku osam dana od dana sačinjene ponude", i.e. by calendar day 8 counted
from the day the offer was drawn up. -/
def pravAnswerTime : Norm Offer Nat :=
  { source := pravSrc "čl. 8 st. 1-2",
    scope := fun o => covered o ∧ o.transferDecision = true ∧ o.written = true,
    exceptions := [earlierProcedure],
    deontic := .duty fun o c => o.drawnUpBefore + c ≤ 8 }

/-- The witness: an employee of a BiH institution, not a civil servant, transferred to a vacant post
because the work requires it; the written offer drawn up and made on a Monday (day 0); the
institution works Monday to Friday; procedure started under the pravilnik. -/
def witness : Offer :=
  { group := .institution, otherLawProvides := false, transferDecision := true, forWorkNeeds := true,
    written := true, drawnUpBefore := 0,
    workingDay := fun d => d % 7 != 5 && d % 7 != 6,
    startedBeforePravilnik := false, earlierRulesMoreFavourable := false }

/-- Calendar day 10 (the Thursday of the next week) is the eighth working day after the offer. -/
theorem day10_eighth_working_day : workingDaysBy witness 10 = 8 := by decide

theorem collide : Collide pravAnswerTime lawAnswerTime witness := by
  refine ⟨⟨⟨Or.inl rfl, rfl, rfl⟩, ?_⟩, ⟨⟨Or.inl rfl, rfl, rfl⟩, fun e he => by cases he⟩, ?_⟩
  · intro e he
    simp [pravAnswerTime] at he
    subst he
    simp [earlierProcedure, witness]
  · exact ⟨10, by decide, by decide⟩

/-- A bylaw and the law it implements, neither yielding to the other: no reconciling rule settles
either (specialis and posterior do not reach across ranks). -/
theorem unsettled : ¬ Settled pravAnswerTime lawAnswerTime ∧ ¬ Settled lawAnswerTime pravAnswerTime :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*); the pravilnik is unlawful there. -/
theorem law_prevails : Prevails lawAnswerTime pravAnswerTime witness :=
  (superior_beats_posterior (a := lawAnswerTime) (b := pravAnswerTime) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- An employee transferred by decision answers on day 10 after a Monday offer, the eighth working
day: in time under the law's čl. 81 st. 2, late under the pravilnik's čl. 8 st. 2 (eight days from
the day the offer was drawn up). -/
theorem conflict : GenuineConflict pravAnswerTime lawAnswerTime :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0046CrossCheck
