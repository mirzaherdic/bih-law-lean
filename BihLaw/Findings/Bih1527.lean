import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1527: how long a sick civil servant or employee of Županija Posavska is paid: at most 12 months (ŽP pay law čl. 32 st. 2) vs as long as the unfitness lasts, to 14 months at least (FBiH Zakon o zdravstvenom osiguranju čl. 43 st. 1, 60 st. 2)

Formalized in MH-1058.

ŽP Zakon o plaćama i naknadama u tijelima vlasti:
* čl. 32 st. 2: 'Naknada plaće za bolovanje preko 42 dana iz stavka (1) ovog članka isplaćuje se u iznosu od 80% plaće …, a najduže 12
  mjeseci.' St. 3: an injury at work has full pay, with no such limit.
* čl. 48 tač. c: the head of the body is fined 'ako odredi naknade suprotno člancima od 29. do 40. ovog Zakona'.

FBiH Zakon o zdravstvenom osiguranju:
* čl. 43 st. 1: 'Naknada plaće u slučajevima iz člana 42. ovog zakona pripada osiguraniku od prvog dana privremene spriječenosti za rad i dok
  ta spriječenost traje.' St. 2: it lasts until a doctor or commission finds the person fit or a final decision finds invalidity.
* čl. 60 st. 2: 'Osiguranik ima pravo na naknadu plaće na teret sredstava kantonalnog zavoda osiguranja … do navršenih 14 mjeseci neprekidnog
  trajanja privremene spriječenosti za rad.' St. 3: if the pension body is late, the institute goes on paying.
* čl. 56 st. 3: the employer calculates and pays the compensation also after 42 days, at the charge of the cantonal institute.
* čl. 19 tač. 1, 42 st. 1: employed persons; čl. 42 st. 2 (days for which pay or compensation would be due), st. 3 (unpaid leave), 44 (after the
  employment ends), 45 (loss of the right).

Modelling choices.
* Situation: one day of an uninterrupted sick leave. Conduct: whether the body pays the compensation for that day.
* 'A najduže 12 mjeseci' is read as a limit on the payment by the body: after it nothing is paid. The other reading, that it limits only what
  the pay law itself gives and leaves the federal compensation alone, would leave no conflict; the text names no second compensation.
* The text does not say whether the 12 months count from the first day of the illness or from the 43rd. The conflict is proved for both
  (`conflict_either`); `conflict` uses the later end.
* Months are counted as days from an actual calendar, given in the situation, so that no length of a month is assumed.
* Only čl. 60 st. 2 is used for the length (up to 14 months), not the further payment of st. 3.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms; neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih1527

/-- One day of an uninterrupted sick leave; days are numbered from its first day. -/
structure Day where
  /-- 'državni službenik' or 'namještenik' of a civil service body (ŽP pay law čl. 1, 2 tač. 5), still employed. -/
  staff : Bool
  /-- Still unfit for work: nobody has found the person fit, and no final decision has found invalidity (čl. 43 st. 2). -/
  unfit : Bool
  /-- The sick leave comes from an injury at work. -/
  workInjury : Bool
  /-- Pay or compensation would be due for the day under the employment rules (čl. 42 st. 2). -/
  payDay : Bool
  /-- One of the grounds of čl. 45 of the health insurance law on which the right is lost. -/
  rightLost : Bool
  /-- On unpaid leave (čl. 42 st. 3). -/
  unpaidLeave : Bool
  /-- The number of the day. -/
  number : Nat
  /-- The last day of twelve months counted from the first day. -/
  twelveFromFirst : Nat
  /-- The last day of twelve months counted from the 43rd day. -/
  twelveFrom43rd : Nat
  /-- The last day of fourteen months counted from the first day. -/
  fourteenFromFirst : Nat
  deriving Repr

/-- Whether the body pays the compensation for the day. -/
inductive Payment where
  | paid
  | notPaid
  deriving DecidableEq, Repr

/-- From when the twelve months of čl. 32 st. 2 count. -/
inductive Count where
  | fromFirstDay
  | from43rdDay

def Count.lastDay : Count → Day → Nat
  | .fromFirstDay, d => d.twelveFromFirst
  | .from43rdDay, d => d.twelveFrom43rd

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
    gazette := "Narodne novine Županije Posavske 9/23, 2/25", article }

def healthSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- ŽP pay law čl. 32 st. 2, the limit (quoted above).

Conditions encoded: a civil servant or employee; on sick leave; over 42 days; the twelve months have run out. Exception: an injury at work
(st. 3). Compliant: no payment. -/
def cantonal (c : Count) : Norm Day Payment :=
  { source := cantonalSource "čl. 32 st. 2"
    enacted := 20230722
    scope := fun d => d.staff = true ∧ d.unfit = true ∧ 42 < d.number ∧ c.lastDay d < d.number
    exceptions := [{ source := cantonalSource "čl. 32 st. 3", holds := fun d => d.workInjury = true }]
    deontic := .duty fun _ p => p = .notPaid }

/-- Health insurance law čl. 43 st. 1 and 60 st. 2 with čl. 19 tač. 1, 42, 45 and 56 st. 3 (quoted above).

Conditions encoded: an employed insured person (here: the canton's staff); still unfit for work; within fourteen months without interruption;
a day for which pay or compensation would be due. Exceptions: loss of the right (čl. 45), unpaid leave (čl. 42 st. 3). Compliant: the
compensation is paid. -/
def federal : Norm Day Payment :=
  { source := healthSource "čl. 43 st. 1, čl. 60 st. 2"
    enacted := 19980102
    scope := fun d => d.staff = true ∧ d.unfit = true ∧ d.number ≤ d.fourteenFromFirst ∧ d.payDay = true
    exceptions :=
      [ { source := healthSource "čl. 45", holds := fun d => d.rightLost = true },
        { source := healthSource "čl. 42 st. 3", holds := fun d => d.unpaidLeave = true } ]
    deontic := .duty fun _ p => p = .paid }

/-- Witness: an employee ill without interruption since 1 January 2025 (no injury at work), whose fitness has not been decided, on
19 February 2026, the 415th day. Twelve months from the first day ended on 31 December 2025 (day 365), twelve months from the 43rd day
(12 February 2025) on 11 February 2026 (day 407); fourteen months end on 28 February 2026 (day 424). -/
def witness : Day :=
  { staff := true, unfit := true, workInjury := false, payDay := true, rightLost := false, unpaidLeave := false, number := 415,
    twelveFromFirst := 365, twelveFrom43rd := 407, fourteenFromFirst := 424 }

theorem cantonal_governs (c : Count) : (cantonal c).applies witness := by
  refine ⟨⟨rfl, rfl, by decide, by cases c <;> decide⟩, ?_⟩
  intro e he
  simp only [cantonal, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

theorem federal_governs : federal.applies witness := by
  refine ⟨⟨rfl, rfl, by decide, rfl⟩, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion

/-- However the twelve months are counted, on the witness day the cantonal law stops the compensation and the federal law orders it. -/
theorem conflict_either (c : Count) : GenuineConflict (cantonal c) federal := by
  refine ⟨witness, ⟨cantonal_governs c, federal_governs, ?_⟩,
    unsettled_of_order_ne (by cases c <;> decide) (fun h => h) (fun h => h)⟩
  intro p ⟨h₁, h₂⟩
  have h₁ : p = .notPaid := h₁
  have h₂ : p = .paid := h₂
  rw [h₁] at h₂
  exact Payment.noConfusion h₂

/-- The conflict on the count that leaves the cantonal limit the longest: twelve months from the 43rd day. -/
theorem conflict : GenuineConflict (cantonal .from43rdDay) federal := conflict_either _

end BihLaw.Findings.Bih1527
