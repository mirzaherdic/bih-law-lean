import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0046: time to answer the offer of an amended contract after an internal transfer: not shorter than eight working days from the offer being made (Zakon o radu u institucijama BiH čl. 81 st. 2) vs eight days from the offer being drawn up (Pravilnik o internom premještaju čl. 8 st. 2)

Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10,
32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated text) and the Council
of Ministers' Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i
Hercegovine (Službeni glasnik BiH 19/12), adopted under čl. 9 st. 2 of the law. Formalized in MH-279.

The head of an institution transfers an employee to another post because of the needs of work (Pravilnik
čl. 4 st. 1 tač. a, čl. 5 st. 1, čl. 7 st. 1) and, on the basis of that decision, offers the employee an
amended employment contract in writing (Pravilnik čl. 8 st. 1). That is an offer of the law's čl. 81
st. 1 tač. a ('radi raspoređivanja na drugo radno mjesto zbog potreba procesa rada i organizacije
rada'). The law gives the employee a time to answer that 'ne može biti kraći od osam radnih dana od dana
učinjene ponude' (čl. 81 st. 2); the rulebook obliges the employee to answer 'U roku osam dana od dana
sačinjene ponude' (čl. 8 st. 2), and an employee who does not sign loses the job after the notice period
(st. 3).

Witness: the offer is drawn up on a Monday (day 0) and handed over on the Wednesday (day 2). The employee
answers on the Monday of the third week (day 14), the eighth working day after the offer was made. The law
lets the employee answer then: the time it guarantees has not run out. The rulebook's eight days have run
out, whether they are read as calendar days (14 > 8) or as working days (ten working days from the day
the offer was drawn up).

Modelling choices.
* The situation type is such an offer to an employee of an institution of BiH or its bodies who is not a
  civil servant, or one expressly exempted from the civil service law (law čl. 1 st. 2 tač. a–b,
  Pravilnik čl. 2 st. 1 tač. a–b). Employees of tač. c (public enterprises and other legal persons, each
  provision with its own reservation for another law) are left out for both norms alike.
* Days are counted from a common origin, day 0 a Monday; a working day is Monday to Friday. Public holidays
  are ignored: they only lengthen the law's eight working days, so the witness stays a witness.
* 'učinjene ponude' (law) is read as the day the offer is made to the employee, its delivery in writing
  ('dostavlja se u pisanoj formi', čl. 81 st. 2); 'sačinjene ponude' (rulebook) as the day it is drawn up,
  never later. If both are read as the same day, the calendar reading still collides (`collide_same_day`).
* Conduct: the day the employee answers. The law's minimum is a permission to answer within eight working
  days of the offer; the rulebook's time limit is a duty to answer within it.
-/

namespace BihLaw.Findings.Bih0046

/-- The offer of an amended contract after a decision on internal transfer. Days from one origin, day 0
a Monday. -/
structure Offer where
  /-- The offer follows a decision on internal transfer (Pravilnik čl. 8 st. 1). -/
  afterTransferDecision : Bool
  /-- It is offered 'radi raspoređivanja na drugo radno mjesto zbog potreba procesa rada i organizacije
  rada' (law čl. 81 st. 1 tač. a). -/
  forWorkNeeds : Bool
  /-- Day the offer was drawn up ('dana sačinjene ponude'). -/
  drawnUp : Nat
  /-- Day the offer was made to the employee ('dana učinjene ponude'). -/
  made : Nat
  deriving Repr

/-- Day `d` is a working day (Monday to Friday; day 0 is a Monday). -/
def isWorkingDay (d : Nat) : Bool := d % 7 < 5

/-- Working days after day `a` up to and including day `b`. -/
def workingDays (a b : Nat) : Nat :=
  ((List.range (b - a)).filter fun i => isWorkingDay (a + i + 1)).length

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12", article }

/-- Law čl. 81 st. 1: "Poslodavac i zaposlenik mogu ponuditi izmjenu ugovora o radu: a) radi
raspoređivanja na drugo radno mjesto zbog potreba procesa rada i organizacije rada; …" St. 2: "Ponuda iz
stava 1. ovog člana dostavlja se u pisanoj formi i sadrži razlog za ponudu, rok u kojem druga strana treba
da se izjasni o ponudi i pravne posljedice koje mogu nastati odbijanjem ponude. Ponuđena strana dužna je
izjasniti se o ponudi za zaključivanje izmijenjenog ugovora o radu, koji ne može biti kraći od osam radnih
dana od dana učinjene ponude."

Conditions encoded: an offer of tač. a. Allowed: answering on a day after the offer was made and no more
than eight working days after it. -/
def lawMinimum : Norm Offer Nat :=
  { source := lawSource "čl. 81 st. 1 tač. a, st. 2"
    scope := fun o => o.forWorkNeeds = true
    deontic := .permission fun o day => o.made ≤ day ∧ workingDays o.made day ≤ 8 }

/-- Pravilnik čl. 8 st. 1: "Na osnovu odluke o internom premještaju i raspoređivanju poslodavac
zaposleniku nudi izmijenjeni ugovor o radu, …" St. 2: "U roku osam dana od dana sačinjene ponude iz stava
(1) ovog člana zaposlenik se dužan izjasniti."

Conditions encoded: an offer made on the basis of a transfer decision. Compliant: answering within eight
(calendar) days of the day the offer was drawn up. -/
def rulebookLimit : Norm Offer Nat :=
  { source := rulebookSource "čl. 8 st. 2"
    scope := fun o => o.afterTransferDecision = true
    deontic := .duty fun o day => day ≤ o.drawnUp + 8 }

/-- The rulebook's 'osam dana' read as working days. -/
def rulebookLimitWorking : Norm Offer Nat :=
  { rulebookLimit with deontic := .duty fun o day => workingDays o.drawnUp day ≤ 8 }

/-- Witness: an offer after a transfer for the needs of work, drawn up on Monday (day 0) and made on
Wednesday (day 2). -/
def witness : Offer := { afterTransferDecision := true, forWorkNeeds := true, drawnUp := 0, made := 2 }

/-- The answer on day 14 (Monday of the third week) is the eighth working day after the offer was made,
the fourteenth calendar day and the tenth working day after it was drawn up. -/
theorem day14 : workingDays 2 14 = 8 ∧ workingDays 0 14 = 10 := by decide

theorem collide : Collide lawMinimum rulebookLimit witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    14, ⟨by decide, by decide⟩, by decide⟩

theorem collide_working : Collide lawMinimum rulebookLimitWorking witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    14, ⟨by decide, by decide⟩, by decide⟩

/-- Offer drawn up and made on the same Monday: the answer on Thursday of the second week (day 10) is the
eighth working day, the tenth calendar day. -/
def witnessSameDay : Offer := { afterTransferDecision := true, forWorkNeeds := true, drawnUp := 0, made := 0 }

theorem collide_same_day : Collide lawMinimum rulebookLimit witnessSameDay :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    10, ⟨by decide, by decide⟩, by decide⟩

/-- Neither norm yields to the other and their ranks differ, so neither *lex specialis* nor *lex
posterior* reaches across, and no rule reconciles them: the collision is genuine. (Law čl. 7 adds that
a decision of the Council of Ministers may not set lesser rights than the law.) -/
theorem conflict : GenuineConflict lawMinimum rulebookLimit :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same with the rulebook's eight days read as working days. -/
theorem conflict_working : GenuineConflict lawMinimum rulebookLimitWorking :=
  ⟨witness, collide_working, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which norm to apply: the law over the rulebook, wherever both govern. It does
not reconcile them: the rulebook is unlawful where it collides. -/
theorem law_prevails (o : Offer) (ha : lawMinimum.applies o) (hb : rulebookLimit.applies o) :
    Prevails lawMinimum rulebookLimit o :=
  (superior_beats_posterior (a := lawMinimum) (b := rulebookLimit) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

end BihLaw.Findings.Bih0046
