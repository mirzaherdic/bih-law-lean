import BihLaw.Defeasible

/-!
# BIH-1915, cross-check (MH-1741)

Second formalization, written without reading `BihLaw.Findings.Bih1915` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1741 and the text in `corpus/`.

**The rulebook** (Pravilnik o kancelarijskom poslovanju u Federaciji BiH). Čl. 11 st. 7: "Ovlašteni zaposlenik pisarnice
koji prima poštu neposredno od stranke ne smije odbiti njen prijem, osim ako je podnesak netaksiran ili nedovoljno
taksiran, a utvrđeno je da podliježe plaćanju takse. U ovom slučaju zaposlenik je dužan postupiti na način da ukaže
stranci na te nedostatke i da joj objasni kako će ih otkloniti. O tome je dužan da sačini službenu zabilješku."
A ban on refusing with an exception: in the excepted case refusing is allowed. For other formal defects čl. 12 st. 1 says
that the submission is received if the party insists; čl. 11 st. 7 has no such sentence. Čl. 20 st. 2 sends unpaid
submissions to 'važećim propisima o taksama'. Čl. 1: federal, cantonal, city and municipal bodies and persons with public powers.

**The law** (Zakon o upravnom postupku). Čl. 65 st. 1: "Organ koji je nadležan za prijem podneska, odnosno usmenog
priopćenja, dužan je primiti podnesak koji mu se predaje, odnosno uzeti na zapisnik usmeno priopćenje." No exception for
the fee. Čl. 67 st. 1: a formal defect or an incomplete submission "ne može se samo zbog toga odbaciti", and the body that
received it sets a time limit for repair. Čl. 1 st. 1 and 3: the bodies bound, when they decide in administrative matters.
Čl. 64 st. 1: handed in on a working day in working hours; for oral submissions not tied to a time limit certain hours may
be set (left out of the model: the situation is a written submission).

**Other rules looked at.** The federal law on administrative fees (6/98 to 98/17) has no rule that an unpaid submission is
not received: the fee falls due when it is handed in (čl. 3, 4), and an unpaid one is collected by force (čl. 11). So no law
stands behind the rulebook's exception. Čl. 2 and 3 of the Zakon o upravnom postupku let only a special federal law depart
from it, not a rulebook.
-/

namespace BihLaw.Findings.Bih1915CrossCheck

open BihLaw

/-- A written submission brought to a body in the Federation. -/
structure Situation where
  /-- the body is one of čl. 1 of the rulebook and of čl. 1 st. 1 or 3 of the law -/
  boundBody : Bool
  /-- the submission is made in an administrative matter ('u upravnim stvarima', law čl. 1) -/
  administrativeMatter : Bool
  /-- the body is competent to receive it (law čl. 65 st. 1) -/
  competentToReceive : Bool
  /-- the party hands it over directly ('neposredno od stranke'; 'koji mu se predaje') -/
  handedInDirectly : Bool
  /-- on a working day in working hours (law čl. 64 st. 1; rulebook čl. 11 st. 3) -/
  workingHours : Bool
  /-- it is established that it is subject to the fee, no exemption applying -/
  feeEstablished : Bool
  /-- the fee due, in fening -/
  feeDue : Nat
  /-- the fee paid, in fening -/
  feePaid : Nat
  deriving DecidableEq, Repr

inductive Conduct where
  /-- the clerk takes the submission (and may ask for the fee) -/
  | receive
  /-- the clerk refuses it, points out the missing fee, explains, and makes the official note -/
  | refuseWithExplanation
  /-- the clerk refuses it without more -/
  | refuseOnly
  deriving DecidableEq, Repr

/-- Čl. 11 st. 7, 'osim ako': the clerk who takes post directly from a party may refuse a submission without the fee or with too
little of it, when it is established that the fee is due; the clerk must then point it out, explain and note it. -/
def rulebook : Permission Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 96/19, 91/23"
      article := "čl. 11 st. 7" }
  applies s := s.boundBody = true ∧ s.handedInDirectly = true ∧ s.workingHours = true ∧
    s.feeEstablished = true ∧ s.feePaid < s.feeDue
  allows _ c := c = .receive ∨ c = .refuseWithExplanation

/-- Čl. 65 st. 1 with čl. 1 and 64 st. 1: the body competent to receive a submission must receive the one handed to it. -/
def law : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o upravnom postupku"
      gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
      article := "čl. 65 st. 1" }
  applies s := s.boundBody = true ∧ s.administrativeMatter = true ∧ s.competentToReceive = true ∧
    s.handedInDirectly = true ∧ s.workingHours = true
  compliant _ c := c = .receive

def witness : Situation :=
  { boundBody := true, administrativeMatter := true, competentToReceive := true, handedInDirectly := true
    workingHours := true, feeEstablished := true, feeDue := 500, feePaid := 0 }

/-- A party hands a federal ministry, in working hours, a request for a decision that ministry is competent for. The request
is subject to the general fee of 5 KM and none is paid. The rulebook lets the clerk refuse it after explaining why; the law
obliges the ministry to receive it. A bylaw against a law: no reconciling rule applies. -/
theorem conflict : GenuineConflict rulebook.toNorm law.toNorm := by
  refine ⟨witness, ⟨?_, ?_, .refuseWithExplanation, Or.inr rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Permission.toNorm, rulebook, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, law, witness])
  · intro h; cases h

/-- *Lex superior*: in the witness the law is the norm to apply. -/
theorem law_prevails : Prevails law.toNorm rulebook.toNorm witness :=
  (superior_beats_posterior (a := law.toNorm) (b := rulebook.toNorm) (s := witness) rfl (by decide)
    (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, law, witness]))
    (Norm.applies_of_no_exceptions rfl (by simp [Permission.toNorm, rulebook, witness]))).2

/-- Control: once the fee is paid in full the rulebook's exception is gone and nothing collides. -/
theorem no_collision_if_paid (s : Situation) (h : s.feeDue ≤ s.feePaid) :
    ¬ Collide rulebook.toNorm law.toNorm s :=
  fun hc => Nat.not_lt_of_le h hc.1.1.2.2.2.2

end BihLaw.Findings.Bih1915CrossCheck
