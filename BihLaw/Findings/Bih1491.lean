import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1491: sick pay of a person suspended during the sick leave in Tuzlanski kanton: half of the basic pay (TK pay law čl. 27 st. 3 with TK Zakon o državnoj službi čl. 67 st. 1) vs at least 80 % of the earlier pay (FBiH Zakon o zdravstvenom osiguranju čl. 47 st. 1, 46 st. 1)

Formalized in MH-1050.

TK Zakon o plaćama i naknadama u organima vlasti čl. 27 st. 3: 'U slučaju da, za vrijeme privremene spriječenosti za rad (bolovanje) do i
preko 42 kalendarska dana, rukovoditelj organa donese rješenje o suspenziji državnog službenika i namještenika u smislu članaka 65. i 66.
Zakona o državnoj službi … naknada plaće će se obračunavati sukladno odredbama članka 67. Zakona o državnoj službi.'

TK Zakon o državnoj službi čl. 67:
* st. 1: 'У случају суспензије у смислу чланова 65. и 66. овог закона државном службенику припада накнада плате у висини ½ основне плате
  исплаћене у мјесецу који је претходио суспензији.'
* st. 2: the difference to the full basic pay is owed if the criminal proceedings are discontinued or end in an acquittal or a rejected
  charge, or the disciplinary proceedings establish no liability.

FBiH Zakon o zdravstvenom osiguranju:
* čl. 42 st. 1: insured persons of čl. 19 tač. 1 to 7, 16 and 17 have the right to compensation while temporarily unfit for work on one of
  five grounds (tač. 1: illness or injury). Čl. 19 tač. 1: persons in an employment relationship. Čl. 43 st. 1: from the first day and as
  long as the unfitness lasts.
* čl. 42 st. 2: 'Naknada plaće pripada osiguraniku samo za dane za koje bi mu pripadala plata ili naknada plaće u smislu propisa o radnim
  odnosima.' St. 3: during unpaid leave the compensation is due only after the leave ends.
* čl. 45: the grounds on which the right is lost (causing the unfitness knowingly, hindering recovery, receiving pay or working elsewhere,
  not coming to an examination, not following the treatment, not reporting the illness). Suspension is not one of them.
* čl. 46 st. 1: the base is the pay paid for the month before the month in which the case arose.
* čl. 47 st. 1: 'Naknada plaće određuje se u visini od najmanje 80% osnovice za naknadu s tim da ne može biti niža od iznosa minimalne plaće
  važeće za mjesec za koji se utvrđuje naknada.' St. 2: 100 % in three cases.
* čl. 56 st. 1 tač. 1, st. 3: the employer calculates and pays it, for the first 42 days from its own funds, then at the charge of the
  cantonal institute.

**Čl. 42 st. 2.** It speaks of days ('samo za dane za koje'), and decides *for which days* the compensation is due. The amount is set by
čl. 46 and 47, which have no exception for a person whose pay is reduced. A suspended person is due 'накнада плате' for each day of the
suspension (čl. 67 st. 1; the civil service law is one of the 'propisi o radnim odnosima', its čl. 1), so the condition is met. The other
reading, that the amount due under the employment rules is also a ceiling, is `federalCapped`; on it nothing collides
(`no_conflict_if_capped`).

Modelling choices.
* Situation: a full month of the sick leave after the suspension. Conduct: the compensation for that month, net, in fening.
* The cantonal rule sets the amount and is no floor: čl. 67 st. 2 adds the rest only later and only in the cases it names, which would be
  pointless if the body could pay it at once. Those cases are an exception (`cleared`), so the conflict does not rest on when the
  difference is paid: the witness is a person who is not cleared.
* The three cases of 100 % (čl. 47 st. 2) are an exception to st. 1; the clash there is only wider.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms; neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih1491

/-- A full month of a person's sick leave. -/
structure Month where
  /-- 'državni službenik' or 'namještenik' of a civil service body of the canton (pay law čl. 1, 2 tač. e). -/
  cantonalStaff : Bool
  /-- Temporarily unfit for work on a ground of čl. 42 st. 1 of the health insurance law (illness, injury, …). -/
  unfit : Bool
  /-- During the sick leave the head decided on a suspension under čl. 65 or 66 of the civil service law, and it lasts. -/
  suspendedDuringLeave : Bool
  /-- The proceedings ended in one of the ways of čl. 67 st. 2, so the difference is owed. -/
  cleared : Bool
  /-- One of the grounds of čl. 45 of the health insurance law on which the right is lost. -/
  rightLost : Bool
  /-- On unpaid leave (čl. 42 st. 3). -/
  unpaidLeave : Bool
  /-- One of the cases of 100 % (čl. 47 st. 2). -/
  fullRateCase : Bool
  /-- 'osnovica za naknadu': the pay paid for the month before the illness began, in fening. -/
  earlierPay : Nat
  /-- Half of the basic pay paid in the month before the suspension, in fening. -/
  halfBasicPay : Nat
  /-- The minimum pay valid for the month, in fening. -/
  minimumPay : Nat
  deriving Repr

/-- The compensation paid for the month, in fening. -/
structure Payment where
  paid : Nat
  deriving DecidableEq, Repr

def healthSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- Čl. 67 st. 2 of the TK civil service law (quoted above). -/
def difference : Exception Month :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону",
        gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article := "čl. 67 st. 2" }
    holds := fun m => m.cleared = true }

/-- TK pay law čl. 27 st. 3 with čl. 67 st. 1 of the TK civil service law (quoted above).

Conditions encoded: a civil servant or employee of a cantonal body; on sick leave, up to or over 42 days; suspended by a decision made
during it. Compliant: half of the basic pay paid in the month before the suspension. -/
def cantonal : Norm Month Payment :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona",
        gazette := "Službene novine Tuzlanskog kantona 2/25", article := "čl. 27 st. 3" }
    enacted := 20250130
    scope := fun m => m.cantonalStaff = true ∧ m.unfit = true ∧ m.suspendedDuringLeave = true
    exceptions := [difference]
    deontic := .duty fun m p => p.paid = m.halfBasicPay }

/-- Čl. 42 st. 2: pay or compensation would be due for the days of the month under the employment rules. For a suspended person that is
the half of čl. 67 st. 1. -/
def dueByEmploymentRules (m : Month) : Prop := m.suspendedDuringLeave = true → 0 < m.halfBasicPay

/-- Health insurance law čl. 47 st. 1 with čl. 19 tač. 1, 42, 43, 45 and 46 st. 1 (quoted above).

Conditions encoded: an employed insured person (here: the canton's staff); unfit on a ground of čl. 42 st. 1; the days are days for which
pay or compensation would be due (čl. 42 st. 2). Exceptions: loss of the right (čl. 45), unpaid leave (čl. 42 st. 3), the cases of 100 %
(čl. 47 st. 2). Compliant: at least 80 % of the base and at least the minimum pay. -/
def federal : Norm Month Payment :=
  { source := healthSource "čl. 47 st. 1"
    enacted := 19980102
    scope := fun m => m.cantonalStaff = true ∧ m.unfit = true ∧ dueByEmploymentRules m
    exceptions :=
      [ { source := healthSource "čl. 45", holds := fun m => m.rightLost = true },
        { source := healthSource "čl. 42 st. 3", holds := fun m => m.unpaidLeave = true },
        { source := healthSource "čl. 47 st. 2", holds := fun m => m.fullRateCase = true } ]
    deontic := .duty fun m p => 80 * m.earlierPay ≤ 100 * p.paid ∧ m.minimumPay ≤ p.paid }

/-- Where both govern, they collide exactly when the half is below 80 % of the earlier pay or below the minimum pay. -/
theorem collide_iff (m : Month) (ha : cantonal.applies m) (hb : federal.applies m) :
    Collide cantonal federal m ↔ 100 * m.halfBasicPay < 80 * m.earlierPay ∨ m.halfBasicPay < m.minimumPay := by
  constructor
  · intro h
    have hc : ¬ (m.halfBasicPay = m.halfBasicPay ∧
        (80 * m.earlierPay ≤ 100 * m.halfBasicPay ∧ m.minimumPay ≤ m.halfBasicPay)) := h.2.2 ⟨m.halfBasicPay⟩
    omega
  · intro h
    refine ⟨ha, hb, fun p ⟨h₁, h₂⟩ => ?_⟩
    have h₁ : p.paid = m.halfBasicPay := h₁
    have h₂ : 80 * m.earlierPay ≤ 100 * p.paid ∧ m.minimumPay ≤ p.paid := h₂
    omega

/-- Witness: a civil servant of a cantonal ministry falls ill (no injury at work) and is on sick leave. Criminal proceedings for an
offence committed in the performance of duty are opened, and the head suspends the person during the leave, as čl. 65 st. 1 tač. a orders;
they do not end in the person's favour. Pay before the illness 2.000 KM, all of it basic pay; minimum pay 1.000 KM (an invented
figure, chosen so that it decides nothing). -/
def witness : Month :=
  { cantonalStaff := true, unfit := true, suspendedDuringLeave := true, cleared := false, rightLost := false, unpaidLeave := false,
    fullRateCase := false, earlierPay := 200000, halfBasicPay := 100000, minimumPay := 100000 }

theorem cantonal_governs : cantonal.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [cantonal, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

theorem federal_governs : federal.applies witness := by
  refine ⟨⟨rfl, rfl, fun _ => by decide⟩, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> exact Bool.noConfusion

/-- In the witness the body owes 1.000 KM by the cantonal law and at least 1.600 KM by the federal one. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, (collide_iff witness cantonal_governs federal_governs).2 (Or.inl (by decide)),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not followed: čl. 42 st. 2 also caps the compensation of a suspended person at the amount due under the employment
rules. -/
def federalCapped : Norm Month Payment :=
  { federal with
    deontic := .duty fun m p =>
      if m.suspendedDuringLeave = true then p.paid = m.halfBasicPay
      else 80 * m.earlierPay ≤ 100 * p.paid ∧ m.minimumPay ≤ p.paid }

/-- On that reading there is no conflict in any case. -/
theorem no_conflict_if_capped : ¬ GenuineConflict cantonal federalCapped := by
  intro ⟨m, ⟨ha, _, hc⟩, _⟩
  have hs : m.suspendedDuringLeave = true := ha.1.2.2
  refine hc ⟨m.halfBasicPay⟩ ⟨rfl, ?_⟩
  simp [hs]

end BihLaw.Findings.Bih1491
