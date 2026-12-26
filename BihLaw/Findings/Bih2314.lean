import BihLaw.Defeasible

/-!
# BIH-2314: decision on a request posted without the fee in Zapadnohercegovački kanton: not served before the fee is paid (ŽZH Zakon o upravnim pristojbama čl. 15 st. 4) vs made and served within 60 days (FBiH Zakon o upravnom postupku čl. 216 st. 2)

ŽZH Zakon o upravnim pristojbama s Tarifom (8/14, 25/19, 29/21, 23/25), "Z":
* čl. 1: fees for 'spise i radnje županijskih tijela uprave, upravnih organizacija, kao i pravnih osoba kojima je županijskim zakonom povjereno
  obavljanje javnih ovlasti'. Čl. 8: cities and municipalities charge under their own rules. Čl. 9, 10: persons and matters free of the fee.
* čl. 15 st. 2: 'Ako podnesak za koji nije plaćena pristojba ili nije plaćena u dostatnom iznosu stigne poštom, tijelo će pozvati pristojbenog
  obveznika pismenom opomenom da u roku od pet dana … plati redovnu pristojbu i pristojbu na opomenu.'
* čl. 15 st. 4: 'Tijelo može pokrenuti postupak i po podnescima … za koje pristojba nije plaćena ili nije plaćena u dostatnom iznosu u slučaju iz
  stavka (2) ovog članka, ali rješenje ili drugi akt ne može biti uručen stranci prije nego što bude plaćena redovna pristojba i pristojba po
  opomeni.' No end date. Čl. 20 st. 2 fines the responsible person who serves it earlier.

FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22), "ZUP":
* čl. 1 st. 1: binds 'organi uprave kantona' in administrative matters; st. 2: cantonal supplementary rules 'moraju biti sukladna ovom zakonu';
  čl. 2: only a special federal law may regulate a question of procedure otherwise.
* čl. 216 st. 1: where no special examination is needed and no other reason prevents a decision without delay, 30 days 'od dana predaje urednog
  zahtjeva'. St. 2: 'U ostalim slučajevima kad se postupak pokreće povodom zahtjeva stranke … nadležni organ je dužan donijeti rješenje i
  dostaviti ga stranci najkasnije u roku od 60 dana, ako posebnim propisom nije određen kraći rok.' St. 4: 15 days in the cases of čl. 139.
* čl. 298 st. 1 tač. 9 and st. 2 fine the responsible person who does not serve in time.
* čl. 142 st. 1: the body may stay the proceeding for a preliminary question.

**Is a request without the fee orderly?** St. 1 counts from an 'uredan' request; st. 2 does not repeat the word, but may be read with it. What makes a
submission disorderly is a formal defect 'koji sprečava postupanje po podnesku', or one that leaves it unintelligible or incomplete (čl. 67 st. 1). The fee is
not among the contents čl. 66 asks for; ZUP treats it as a cost of the party (čl. 112 st. 1); and čl. 15 st. 4 of Z itself lets the body act on the request, so
the unpaid fee does not prevent that. The period therefore runs. A real formal defect is left out of the federal norm (`formalDefect`). Čl. 15 st. 3 of Z
(what is paid after the reminder counts as paid from the start) concerns the fee, not the request. On the reading **not** taken, that the period runs
only from payment, nothing collides (`apart_if_period_runs_from_payment`).

**No way out.** Čl. 15 st. 4 covers 'rješenje ili drugi akt', so another act ending the proceeding could not be served either. Collection by force presupposes
that the act was done (čl. 16). Čl. 216 st. 3 of ZUP lets the party appeal against silence; it does not release the body.

**Priority.** Two legal orders. Z does not say it gives way (čl. 5 st. 2 refers to ZUP only on the moment of receipt); čl. 216 st. 2 gives way only to a
*shorter* period. Dates are left at their defaults: across two orders they decide nothing.
-/

namespace BihLaw.Findings.Bih2314

open BihLaw

/-- A request to a body in the canton. Days are counted from the day it is filed (day 0; ZUP čl. 98 st. 2, 100 st. 2). -/
structure Request where
  /-- The body is one the fee law governs (Z čl. 1), not a city or municipality (čl. 8). -/
  cantonalBody : Bool
  /-- Decided in an administrative matter, on the party's request (ZUP čl. 1, 216). -/
  administrativeMatter : Bool
  /-- It came by post (Z čl. 15 st. 2). -/
  byPost : Bool
  /-- The Tariff sets a fee for it (Z čl. 4 st. 2). -/
  feePrescribed : Bool
  /-- The party or the matter is free of the fee (Z čl. 9, 10). -/
  exempt : Bool
  /-- The fee was paid in full when it came. -/
  paidAtFiling : Bool
  /-- The day by which both the fee and the reminder fee are paid; `none` if they never are. -/
  paidDay : Option Nat
  /-- A special examination is needed, or another reason prevents a decision without delay (ZUP čl. 216 st. 1 and 2). -/
  needsExamination : Bool
  /-- A case of the shortened procedure (ZUP čl. 139, 216 st. 4). -/
  shortened : Bool
  /-- A special regulation sets a shorter period. -/
  shorterPeriod : Bool
  /-- A formal defect that prevents acting on it, or it is unintelligible or incomplete (ZUP čl. 67). -/
  formalDefect : Bool
  /-- The proceeding is stayed for a preliminary question (ZUP čl. 142). -/
  stayed : Bool
  deriving DecidableEq, Repr

/-- What the body does: the day it serves the decision, if it does. -/
structure Handling where
  servedDay : Option Nat
  deriving DecidableEq, Repr

def feeLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o upravnim pristojbama s Tarifom upravnih pristojbi Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/14, 25/19, 29/21, 23/25", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Z čl. 15 st. 4 with st. 2 and čl. 1 (quoted above). Conditions: a body the law governs; a request that came by post; a fee prescribed and not paid, or not
in full, when it came. Exception: čl. 9 and 10. Compliant: if the decision is served, both fees are paid by then. -/
def notBeforePayment : Norm Request Handling :=
  { source := feeLaw "čl. 15 st. 4"
    scope := fun s => s.cantonalBody = true ∧ s.byPost = true ∧ s.feePrescribed = true ∧ s.paidAtFiling = false
    exceptions := [⟨feeLaw "čl. 9, 10", fun s => s.exempt = true⟩]
    deontic := .duty fun s h => ∀ d, h.servedDay = some d → ∃ p, s.paidDay = some p ∧ p ≤ d }

/-- ZUP čl. 216 st. 2 with čl. 1 st. 1 (quoted above). Conditions: an administrative matter on the party's request; one of the 'ostali slučajevi', where an
examination is needed or another reason prevents deciding at once. Exceptions: a shorter period in a special regulation; the shortened procedure (st. 4); a
formal defect (čl. 67); a stay (čl. 142). Compliant: the decision is served by the 60th day. -/
def within60 : Norm Request Handling :=
  { source := zup "čl. 216 st. 2"
    scope := fun s => s.administrativeMatter = true ∧ s.needsExamination = true
    exceptions := [⟨zup "čl. 216 st. 2", fun s => s.shorterPeriod = true⟩, ⟨zup "čl. 216 st. 4", fun s => s.shortened = true⟩,
      ⟨zup "čl. 67", fun s => s.formalDefect = true⟩, ⟨zup "čl. 142 st. 1", fun s => s.stayed = true⟩]
    deontic := .duty fun _ h => ∃ d, h.servedDay = some d ∧ d ≤ 60 }

/-- Wherever both norms govern and the fees are not paid by the 60th day, they collide. -/
theorem collide_of (s : Request) (ha : notBeforePayment.applies s) (hb : within60.applies s)
    (hp : ∀ p, s.paidDay = some p → 60 < p) : Collide notBeforePayment within60 s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h1, d, hd, hle⟩
  obtain ⟨p, hs, hpd⟩ := h1 d hd
  have := hp p hs
  omega

/-- A request that needs an examination, posted to a cantonal ministry without the fee, paid on the day given. -/
def posted (paid : Option Nat) : Request :=
  { cantonalBody := true, administrativeMatter := true, byPost := true, feePrescribed := true, exempt := false, paidAtFiling := false,
    paidDay := paid, needsExamination := true, shortened := false, shorterPeriod := false, formalDefect := false, stayed := false }

theorem first_applies (paid : Option Nat) : notBeforePayment.applies (posted paid) :=
  ⟨⟨rfl, rfl, rfl, rfl⟩, by simp [notBeforePayment, posted]⟩

theorem second_applies (paid : Option Nat) : within60.applies (posted paid) :=
  ⟨⟨rfl, rfl⟩, by simp [within60, posted]⟩

/-- Witness: on Monday 9 March 2026 a party sends a cantonal ministry, by registered post, a request that is complete and needs an examination, without the fee.
The ministry sends the reminder, opens the proceeding and decides; the party never pays. On Friday 8 May 2026, the 60th day, ZUP čl. 216 st. 2 commands that the
decision be served and čl. 15 st. 4 of the fee law forbids it. Two legal orders, neither norm yielding. -/
theorem conflict : GenuineConflict notBeforePayment within60 :=
  ⟨posted none, collide_of _ (first_applies _) (second_applies _) (fun _ h => Option.noConfusion h),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: fees paid by the 60th day; the decision can be served on that day. -/
theorem apart_if_paid_in_time (s : Request) {p : Nat} (h : s.paidDay = some p) (hp : p ≤ 60) :
    ¬ Collide notBeforePayment within60 s :=
  fun ⟨_, _, hc⟩ => hc ⟨some 60⟩ ⟨fun d hd => ⟨p, h, by cases hd; exact hp⟩, 60, rfl, Nat.le_refl 60⟩

/-- Čl. 216 st. 2 on the reading **not** taken: a request without the fee is not orderly, so the 60 days run from payment, and not at all without it. -/
def within60FromPayment : Norm Request Handling :=
  { within60 with
    scope := fun s => s.administrativeMatter = true ∧ s.needsExamination = true ∧ ∃ p, s.paidDay = some p
    deontic := .duty fun s h => ∃ p d, s.paidDay = some p ∧ h.servedDay = some d ∧ d ≤ p + 60 }

/-- On that reading nothing collides: the body serves on the day of payment. -/
theorem apart_if_period_runs_from_payment (s : Request) : ¬ Collide notBeforePayment within60FromPayment s := by
  intro ⟨_, hb, hc⟩
  obtain ⟨_, _, p, hp⟩ := hb.1
  exact hc ⟨some p⟩ ⟨fun d hd => ⟨p, hp, by cases hd; exact Nat.le_refl p⟩, p, p, hp, rfl, Nat.le_add_right p 60⟩

end BihLaw.Findings.Bih2314
