import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1491, cross-check (MH-1362)

Second formalization, written without reading `BihLaw.Findings.Bih1491` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1362 and the texts in `corpus/canton-tuzlanski/` (pay law 2/25 as
published; civil service law 11/24, official consolidated text) and `corpus/fbih/zakon-o-zdravstvenom-osiguranju/` (30/97 with
7/02, 70/08, 48/11, 36/18 and 61/22 applied by the project; no official consolidated text).

**The canton.** Pay law čl. 27 st. 3: "U slučaju da, za vrijeme privremene spriječenosti za rad (bolovanje) do i preko 42
kalendarska dana, rukovoditelj organa donese rješenje o suspenziji državnog službenika i namještenika u smislu članaka 65. i 66.
Zakona o državnoj službi … naknada plaće će se obračunavati sukladno odredbama članka 67. Zakona o državnoj službi." Civil
service law čl. 67 st. 1: "… државном службенику припада накнада плате у висини ½ основне плате исплаћене у мјесецу који је
претходио суспензији"; čl. 85 st. 1 applies the rules on suspension to employees (namještenici) too.

**The Federation.** čl. 47 st. 1: "Naknada plaće određuje se u visini od najmanje 80% osnovice za naknadu s tim da ne može biti
niža od iznosa minimalne plaće važeće za mjesec za koji se utvrđuje naknada"; čl. 46 st. 1: the base is "plaća isplaćena
osiguraniku za mjesec koji prethodi mjesecu u kojem nastupi slučaj na osnovu kojeg se stiče pravo na naknadu".

**Readings.**

* čl. 42 st. 2 ("Naknada plaće pripada osiguraniku samo za dane za koje bi mu pripadala plata ili naknada plaće u smislu propisa
  o radnim odnosima") limits the *days*, not the amount. A day of suspension is such a day, because čl. 67 st. 1 of the civil
  service law, which regulates the employment status of civil servants (its čl. 1), itself gives 'naknada plate' for it.
* Persons employed in cantonal bodies are insured under čl. 19 tač. 1 ('drugim oblicima organiziranja … pravna i fizička lica').
* čl. 46 st. 3 (indexation after three months) and čl. 47 st. 2 (100 % for some causes) only raise the compensation, so the
  floor of čl. 47 st. 1 holds there too and neither is a condition. čl. 47 st. 3 and 56 st. 2 let a body fix the amount, within
  that floor.
-/

namespace BihLaw.Findings.Bih1491CrossCheck

open BihLaw BihLaw.Patterns

/-- Pay law čl. 27: "državni službenik i namještenik" (in a body of the civil service, čl. 1 and čl. 2 tač. e); the other
persons the law pays (čl. 9) have their own rule, čl. 11, without a rule on suspension. -/
inductive Person where
  | civilServant
  | employee
  | other
  deriving DecidableEq

/-- The article under which the head of the body decided the suspension. -/
inductive Suspension where
  /-- civil service law čl. 65, by reason of criminal proceedings -/
  | criminal
  /-- civil service law čl. 66, by reason of disciplinary proceedings -/
  | disciplinary
  deriving DecidableEq

/-- Health insurance law čl. 42 st. 1 tač. 1 to 5: the cause of the temporary incapacity for work. -/
inductive Cause where
  | illnessOrInjury
  | treatmentOrExamination
  | isolation
  | escortOfPatient
  | careOfFamilyMember
  deriving DecidableEq

/-- One month's compensation of a person temporarily unable to work, on the days that fall under both the incapacity and, if
there is one, the suspension. -/
structure Situation where
  person : Person
  /-- works in a body of the civil service of the Canton, and the employment lasts (health law čl. 19 tač. 1, čl. 44) -/
  employedInCantonalBody : Bool
  /-- the cause of a temporary incapacity established by the chosen doctor (health law čl. 42 st. 1, čl. 55 st. 1) -/
  incapacity : Option Cause
  /-- months the incapacity has lasted without a break (health law čl. 60 st. 2) -/
  monthsSick : Nat
  /-- the suspension decided by the head of the body during the sick leave, if one was -/
  suspendedDuringLeave : Option Suspension
  /-- without the suspension, pay or compensation would belong to the person for these days -/
  otherwisePaidDay : Bool
  /-- čl. 67 st. 2: criminal proceedings ended without a conviction as described there, or no disciplinary responsibility found -/
  clearedAtEnd : Bool
  /-- the incapacity began during unpaid leave that still lasts (health law čl. 42 st. 3) -/
  onUnpaidLeave : Bool
  /-- health law čl. 45 st. 1: one of the circumstances listed there. For the fourth ('se bez opravdanog razloga ne odazove na
  poziv') any failure to answer the call counts here, justified or not: the exception is taken wider than it is written,
  which can only narrow the federal rule. -/
  article45 : Bool
  /-- basic pay ('osnovna plaća', pay law čl. 6) paid in the month before the suspension -/
  basicPayBeforeSuspension : Qty .fening
  /-- pay paid for the month before the month in which the case arose (health law čl. 46 st. 1); 0 if none was earned -/
  payBeforeIncapacity : Qty .fening
  /-- the minimum pay valid for the month of the compensation -/
  minimumPay : Qty .fening

/-- Health law čl. 42 st. 2: a day for which pay or compensation would belong to the person under the employment rules. A day of
suspension is one by čl. 67 st. 1 of the civil service law ('припада накнада плате'). -/
def DayOwed (s : Situation) : Prop :=
  s.otherwisePaidDay = true ∨ s.suspendedDuringLeave ≠ none

/-- Pay law čl. 27 st. 3 with civil service law čl. 67 st. 1: the compensation is half of the basic pay paid in the month
before the suspension. Conditions: a civil servant or employee of a body of the civil service; temporary incapacity, of up to or
over 42 days (so its length is no condition); a suspension under čl. 65 or 66 decided by the head during it. Exception: čl. 67
st. 2, the difference to the whole basic pay where the person is cleared. -/
def halfPay : Norm Situation (Qty .fening) :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law
        act := "Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona"
        gazette := "Službene novine Tuzlanskog kantona 2/25"
        article := "čl. 27 st. 3" }
    enacted := 20250130
    scope := fun s => (s.person = .civilServant ∨ s.person = .employee) ∧ s.employedInCantonalBody = true ∧
      s.incapacity ≠ none ∧ s.suspendedDuringLeave ≠ none
    exceptions :=
      [{ source :=
          { jurisdiction := .canton "Tuzlanski", rank := .law
            act := "Закон о државној служби у Тузланском кантону"
            gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst"
            article := "čl. 67 st. 2" }
         holds := fun s => s.clearedAtEnd = true }]
    deontic := .duty fun s c => 2 * c.val = s.basicPayBeforeSuspension.val }

def healthLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22"
    article := article }

/-- Health insurance law čl. 47 st. 1 with čl. 46 st. 1: at least 80 % of the pay of the month before the case arose, and not
below the minimum pay. Conditions: an insured person in employment (čl. 42 st. 1 with čl. 19 tač. 1) unable to work for a cause of
čl. 42 st. 1; pay earned in the month before (otherwise čl. 46 st. 2 sets another base); a day of čl. 42 st. 2; at most 14 months
(čl. 60 st. 2). Exceptions: unpaid leave (čl. 42 st. 3) and the circumstances of čl. 45. -/
def atLeastEighty : Norm Situation (Qty .fening) :=
  { source := healthLaw "čl. 47 st. 1"
    enacted := 19980102
    scope := fun s => s.employedInCantonalBody = true ∧ s.incapacity ≠ none ∧ 0 < s.payBeforeIncapacity.val ∧
      DayOwed s ∧ s.monthsSick ≤ 14
    exceptions :=
      [{ source := healthLaw "čl. 42 st. 3", holds := fun s => s.onUnpaidLeave = true },
       { source := healthLaw "čl. 45 st. 1", holds := fun s => s.article45 = true }]
    deontic := .duty fun s c =>
      80 * s.payBeforeIncapacity.val ≤ 100 * c.val ∧ s.minimumPay ≤ c }

/-- Wherever both govern, they collide as soon as the basic pay before the suspension is under 160 % of the pay before the
incapacity: half of the first is then below 80 % of the second. -/
theorem collide_of_basic_lt {s : Situation} (ha : halfPay.applies s) (hb : atLeastEighty.applies s)
    (h : 100 * s.basicPayBeforeSuspension.val < 160 * s.payBeforeIncapacity.val) :
    Collide halfPay atLeastEighty s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h1, h2, _⟩
  have h1 : 2 * c.val = s.basicPayBeforeSuspension.val := h1
  have h2 : 80 * s.payBeforeIncapacity.val ≤ 100 * c.val := h2
  omega

/-- In particular whenever both rules look at the same month: basic pay is a part of the pay, never more than it. -/
theorem collide_of_same_month {s : Situation} (ha : halfPay.applies s) (hb : atLeastEighty.applies s)
    (h : s.basicPayBeforeSuspension.val ≤ s.payBeforeIncapacity.val) :
    Collide halfPay atLeastEighty s := by
  have hpos : 0 < s.payBeforeIncapacity.val := hb.1.2.2.1
  exact collide_of_basic_lt ha hb (by omega)

/-- A civil servant falls ill on 3 March 2025 and on 10 March, still on sick leave, is suspended because disciplinary
proceedings for a serious breach were opened (čl. 66). The month before is February for both rules; pay and basic pay were
2.000 KM. The proceedings are not over. (The minimum pay of 1.000 KM is an assumed figure; it plays no part in the proof.) -/
def witness : Situation :=
  { person := .civilServant, employedInCantonalBody := true, incapacity := some .illnessOrInjury, monthsSick := 0
    suspendedDuringLeave := some .disciplinary, otherwisePaidDay := true, clearedAtEnd := false
    onUnpaidLeave := false, article45 := false
    basicPayBeforeSuspension := km 2000, payBeforeIncapacity := km 2000, minimumPay := km 1000 }

theorem witness_halfPay : halfPay.applies witness :=
  ⟨⟨Or.inl rfl, rfl, by decide, by decide⟩, by simp [halfPay, witness]⟩

theorem witness_atLeastEighty : atLeastEighty.applies witness :=
  ⟨⟨rfl, by decide, by decide, Or.inl rfl, by decide⟩, by simp [atLeastEighty, witness]⟩

/-- The canton gives exactly 1.000 KM, the Federation at least 1.600 KM, for the same days of the same sick leave. Norms of two
legal orders, neither yielding to the other: no rule settles them. -/
theorem conflict : GenuineConflict halfPay atLeastEighty :=
  ⟨witness, collide_of_same_month witness_halfPay witness_atLeastEighty (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Without a suspension the canton's rule does not apply: the finding is about the suspended person only. -/
theorem no_collision_without_suspension {s : Situation} (h : s.suspendedDuringLeave = none) :
    ¬ Collide halfPay atLeastEighty s :=
  fun hc => hc.1.1.2.2.2 h

end BihLaw.Findings.Bih1491CrossCheck
