import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0501, cross-check (MH-594)

Second formalization, written without reading `BihLaw.Findings.Bih0501` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25), čl. 52 (paragraphs cited by position):

* st. 1: "Ako je iznos ulaznog poreza u poreskom periodu veći od iznosa izlazne poreske obaveze za isti period,
  obveznik ima pravo na povrat razlike."
* st. 4: "Svaki dospjeli povrat iz stava 1. ovog člana, na zahtjev obveznika, vrši se najkasnije u roku od 60
  dana po isteku roka za predaju prijave za PDV."
* st. 6: an exporter "ima pravo na povrat u roku od 30 dana od podnošenja prijave za PDV" (a separate route).
* st. 7: "Obveznik, koji ne primi razliku u PDV-u u roku iz st. 3. i 4. ovog člana, ima pravo na kamatu po stopi
  propisanoj zakonom kojim se regulira stopa zatezne kamate, počevši od prvog dana nakon isteka roka od 30 dana
  od dana podnošenja prijave za PDV."
* čl. 39 st. 2: the return is filed "do 10-og u mjesecu po isteku poreskog perioda".

*Reading.* A taxpayer who asked for a general refund (st. 4) and did not receive it within 60 days after the
filing deadline is owed default interest from the first day after the 30 days from the day the return was filed:
day `filed + 31`, counting the 30 days from the day after filing. The Authority complies only if it pays interest
from that day (or earlier).

**Rulebook.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 … 45/26),
čl. 92 st. 5: "Ako Uprava ne izvrši povrat razlike ulaznog poreza u propisanim rokovima, obveznik PDV-a ima pravo
na propisanu kamatu koja počinje teći prvog dana po isteku rokova za povrat do dana prenosa sredstava na račun PDV
obveznika." Čl. 90 st. 2: marking field 80 of the return is the request for a refund.

*Reading.* Interest runs from the first day after the refund deadline; for a general refund that deadline is the
law's st. 4, 60 days after the filing deadline, so interest runs from day `deadline + 61`. The rulebook thereby
allows the Authority to pay interest only from that day.

**Witness.** Tax period January 2026, filing deadline 10 February 2026 (day 41 of 2026), return with a refund
request filed on that day, refund not paid by 11 April (day 101). The law: interest from 13 March (day 72). The
rulebook: from 12 April (day 102). Paying from 12 April is allowed by the rulebook and short of the law. Any return
filed on time gives the same clash (`filed + 31 < deadline + 61`). For an exporter (st. 6, 30 days from filing)
the two days coincide (control below).

**Priority.** A law and a bylaw of one legal order, neither yielding (čl. 52 st. 9 "Propise kojima se obuhvataju
detaljni uslovi i način povrata ulaznog poreza donosi UIO" delegates detail; it does not let the rulebook move the
start of interest): genuine.

**Units.** Calendar days of 2026 (1 = 1 January 2026).
-/

namespace BihLaw.Findings.Bih0501CrossCheck

open BihLaw

structure Situation where
  /-- input tax exceeds output tax in the period and the taxpayer asked for the refund (st. 1, st. 4 "na zahtjev
  obveznika"; Pravilnik čl. 90 st. 2) -/
  refundRequested : Bool
  /-- the taxpayer is on the exporters' 30-day route (st. 6), not the general one (st. 4) -/
  exporterRoute : Bool
  /-- the day the return was filed -/
  filedDay : Nat
  /-- the last day for filing the return (čl. 39 st. 2: the 10th of the next month) -/
  filingDeadline : Nat
  /-- the refund was not received within the deadline of st. 4 (Pravilnik: "u propisanim rokovima") -/
  notRefundedInTime : Bool
  deriving Repr, DecidableEq

/-- The first day for which the Authority pays default interest. -/
abbrev Conduct := Nat

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The refund deadline of the general route (Zakon čl. 52 st. 4): the 60th day after the filing deadline; for
an exporter (st. 6) the 30th day after filing. -/
def refundDeadline (s : Situation) : Nat :=
  if s.exporterRoute then s.filedDay + 30 else s.filingDeadline + 60

/-- Zakon čl. 52 st. 7: "ima pravo na kamatu … počevši od prvog dana nakon isteka roka od 30 dana od dana
podnošenja prijave za PDV". Conditions: a requested refund not received in time. Duty (of the Authority): interest
from day `filedDay + 31` at the latest. -/
def lawInterest : Norm Situation Conduct :=
  { source := zakon "čl. 52 st. 7",
    scope := fun s => s.refundRequested = true ∧ s.notRefundedInTime = true,
    deontic := .duty fun s c => c ≤ s.filedDay + 31 }

/-- Pravilnik čl. 92 st. 5: "… ima pravo na propisanu kamatu koja počinje teći prvog dana po isteku rokova za
povrat …". Conditions: a requested refund not paid in time. Permission (to the Authority): interest from the first
day after the refund deadline. -/
def bylawInterest : Norm Situation Conduct :=
  { source := pravilnik "čl. 92 st. 5",
    scope := fun s => s.refundRequested = true ∧ s.notRefundedInTime = true,
    deontic := .permission fun s c => c = refundDeadline s + 1 }

/-- A general refund requested in the January 2026 return, filed on the deadline 10 February (day 41), not paid
by 11 April. -/
def witness : Situation :=
  { refundRequested := true, exporterRoute := false, filedDay := 41, filingDeadline := 41,
    notRefundedInTime := true }

theorem law_applies : lawInterest.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem bylaw_applies : bylawInterest.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- Interest from day 102 is what the rulebook allows and is later than the law's day 72. -/
theorem clash : Deontic.Clash bylawInterest.deontic lawInterest.deontic witness :=
  ⟨102, by decide, by decide⟩

/-- Law and bylaw, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled bylawInterest lawInterest ∧ ¬ Settled lawInterest bylawInterest :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A general refund requested on time and not paid within 60 days after the filing deadline: the law owes
interest from the 31st day after filing (čl. 52 st. 7), the rulebook lets it run only from the day after the
refund deadline (čl. 92 st. 5 with čl. 52 st. 4), 30 days later. Law against bylaw: genuine. -/
theorem conflict : GenuineConflict bylawInterest lawInterest :=
  ⟨witness, ⟨bylaw_applies, law_applies, clash⟩, unsettled⟩

/-- Every general refund requested in a return filed on time collides. -/
theorem collide_of_on_time (s : Situation) (hr : s.refundRequested = true) (hn : s.notRefundedInTime = true)
    (he : s.exporterRoute = false) (ht : s.filedDay ≤ s.filingDeadline) :
    Collide bylawInterest lawInterest s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hn⟩, Norm.applies_of_no_exceptions rfl ⟨hr, hn⟩,
    refundDeadline s + 1, rfl, ?_⟩
  show ¬ refundDeadline s + 1 ≤ s.filedDay + 31
  simp only [refundDeadline, he, Bool.false_eq_true, if_false]
  omega

/-! ## Controls -/

/-- On the exporters' route the rulebook's day is the law's day: no collision. -/
theorem no_collision_exporter :
    ¬ Collide bylawInterest lawInterest { witness with exporterRoute := true } := by
  intro ⟨_, _, c, hc, hn⟩
  subst hc
  exact hn (by decide)

end BihLaw.Findings.Bih0501CrossCheck
