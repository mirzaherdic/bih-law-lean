import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1537: salary compensation on sick leave longer than six months, Zapadnohercegovački kanton office holders: due while the unfitness lasts (FBiH Zakon o zdravstvenom osiguranju čl. 43 st. 1, 60 st. 2) vs six months at most (ŽZH pay law čl. 13 st. 2)

Formalized in MH-1064.

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (14/26, applied from 1 June 2026), čl. 13:
* st. 1: for the first 42 days of absence 'zbog bolesti ili ozljede' elected officials (but not those without pay for the office), executive
  office holders, advisers, the attorney and deputy, the director and the defence counsel ('branitelj') of the cantonal legal aid
  institute have compensation in the amount of the previous month's pay.
* st. 2: 'Naknada plaće za bolovanje preko 42 dana iz stavka (1) ovoga članka ostvaruje se po propisu Federacije kojim se uređuje naknada za
  ovo bolovanje, a najduže šest mjeseci odnosno do kraja mandata.'
* st. 3: full compensation where the absence is due to an injury at work.

FBiH Zakon o zdravstvenom osiguranju (30/97 … 61/22):
* čl. 19 tač. 1 and 3: insured are persons in employment, and persons elected or appointed to standing duties in bodies of a canton who are
  paid for it.
* čl. 42 st. 1: the insured of tač. 1 to 7 have the right to compensation while temporarily unfit for work (tač. 1: illness or injury).
  St. 2: 'Naknada plaće pripada osiguraniku samo za dane za koje bi mu pripadala plata ili naknada plaće u smislu propisa o radnim
  odnosima.' St. 3: not during unpaid leave.
* čl. 43 st. 1: 'Naknada plaće … pripada osiguraniku od prvog dana privremene spriječenosti za rad i dok ta spriječenost traje.' St. 2: until
  a doctor finds fitness restored or invalidity is finally established.
* čl. 44 st. 1: at most 30 days once the employment has ended. Čl. 45: the grounds on which the right is lost.
* čl. 56 st. 3: the employer calculates and pays it also after 42 days, at the charge of the cantonal institute.
* čl. 60 st. 2: 'Osiguranik ima pravo na naknadu plaće …, do navršenih 14 mjeseci neprekidnog trajanja privremene spriječenosti za rad.'

**'Šest mjeseci odnosno do kraja mandata'** can be read in two ways (`Cap`): whichever comes first; or six months for those without a mandate and
the end of the mandate for those with one. The conflict holds on both, because čl. 13 covers a person without a mandate: the institute's
defence counsel, appointed 'bez ograničenja mandata' (Zakon o Županijskom zavodu za pravnu pomoć, 5/08 … 26/24, čl. 13 st. 2). For a minister
or an adviser still in office it holds only on the first (`minister_conflict`, `no_cap_for_minister`).

**From which day the six months run** (`Count`): the first day of the leave or the 43rd. The conflict holds on both. In whole months completed, the
second is over at the latest when eight are (42 days are less than two months).

**Čl. 42 st. 2** asks whether pay *would* have been due ('bi mu pripadala plata ili naknada') on the day: it leaves out days for which nothing
is owed even to a fit person. A person in office would have been paid. The other reading, that the day counts only if the pay law itself
gives compensation for it, lets the cantonal limit set the federal right; on it nothing collides (`no_conflict_if_circular`).

Modelling choices. Situation: a day of one uninterrupted sick leave. Conduct: whether the body pays the compensation for that day. The limit is
read as a rule for the paying body: beyond it nothing is due and nothing may be paid as this compensation. Two legal orders, so *specialis*
and *posterior* do not order the norms; čl. 13 st. 2 refers to the federal rules but then sets its own limit, so it does not yield to them.
-/

namespace BihLaw.Findings.Bih1537

open BihLaw

/-- A day of one uninterrupted sick leave. -/
structure SickDay where
  /-- One of the persons of pay law čl. 13 st. 1, paid for the office. -/
  officeHolder : Bool
  /-- The office is held for a mandate (false: the institute's defence counsel). -/
  hasMandate : Bool
  /-- The office, and with a mandate the mandate, still lasts. -/
  inOffice : Bool
  /-- Temporarily unfit for work through illness or injury, as found by the doctor (health insurance law čl. 42 st. 1 tač. 1, 43 st. 2). -/
  unfit : Bool
  /-- An injury at work or an occupational disease. -/
  workInjury : Bool
  /-- Had the person been fit, pay would have been due for the day (čl. 42 st. 2). -/
  payWouldBeDue : Bool
  /-- One of the grounds of čl. 45 on which the right is lost. -/
  rightLost : Bool
  /-- On unpaid leave (čl. 42 st. 3). -/
  unpaidLeave : Bool
  /-- Whole months of the leave completed before the day. -/
  months : Nat
  deriving DecidableEq, Repr

inductive Cap where
  /-- Six months or the end of the mandate, whichever is first. -/
  | earlier
  /-- Six months without a mandate; with one, the end of the mandate. -/
  | byPerson
  deriving DecidableEq, Repr

inductive Count where
  | fromFirstDay
  | fromDay43
  deriving DecidableEq, Repr

/-- Whole months of leave after which the six months are over. -/
def capMonths : Count → Nat
  | .fromFirstDay => 6
  | .fromDay43 => 8

/-- The six-month limit binds this person. -/
def Capped : Cap → SickDay → Prop
  | .earlier, _ => True
  | .byPerson, d => d.hasMandate = false

def healthSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

def paySource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- Health insurance law čl. 43 st. 1 with čl. 19 tač. 1 and 3, 42 and 60 st. 2 (quoted above).

Conditions encoded: a paid office holder of the canton, still in office (after the end čl. 44 applies); unfit; a day for which pay would have been
due; fewer than 14 months completed. Exceptions: čl. 45, čl. 42 st. 3. Compliant: the compensation is paid for the day. -/
def federal : Norm SickDay Bool :=
  { source := healthSource "čl. 43 st. 1, čl. 60 st. 2"
    enacted := 19980102
    scope := fun d => d.officeHolder = true ∧ d.inOffice = true ∧ d.unfit = true ∧ d.payWouldBeDue = true ∧ d.months < 14
    exceptions :=
      [ { source := healthSource "čl. 45", holds := fun d => d.rightLost = true },
        { source := healthSource "čl. 42 st. 3", holds := fun d => d.unpaidLeave = true } ]
    deontic := .duty fun _ paid => paid = true }

/-- Pay law čl. 13 st. 2 (quoted above), beyond the six months.

Conditions encoded: a person of st. 1; absent through illness or injury; the six months are over on the counting `k`; the limit binds the person on
the reading `r`. Exception: injury at work (st. 3). Compliant: no compensation for the day. -/
def cantonal (r : Cap) (k : Count) : Norm SickDay Bool :=
  { source := paySource "čl. 13 st. 2"
    enacted := 20260618
    scope := fun d => d.officeHolder = true ∧ d.unfit = true ∧ capMonths k ≤ d.months ∧ Capped r d
    exceptions := [{ source := paySource "čl. 13 st. 3", holds := fun d => d.workInjury = true }]
    deontic := .duty fun _ paid => paid = false }

/-- The defence counsel of the cantonal legal aid institute, in the ninth month of an uninterrupted sick leave for an illness. -/
def counsel : SickDay :=
  { officeHolder := true, hasMandate := false, inOffice := true, unfit := true, workInjury := false, payWouldBeDue := true,
    rightLost := false, unpaidLeave := false, months := 8 }

/-- A minister in the same position, the mandate still running. -/
def minister : SickDay := { counsel with hasMandate := true }

theorem federal_governs (d : SickDay) (h : federal.scope d) (h1 : d.rightLost = false) (h2 : d.unpaidLeave = false) :
    federal.applies d := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [h1, h2]

theorem cantonal_governs (r : Cap) (k : Count) (d : SickDay) (h : (cantonal r k).scope d) (h1 : d.workInjury = false) :
    (cantonal r k).applies d := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [cantonal, List.mem_singleton] at he
  subst he
  simp [h1]

theorem clash (r : Cap) (k : Count) (d : SickDay) : Deontic.Clash federal.deontic (cantonal r k).deontic d :=
  fun _ ⟨h1, h2⟩ => Bool.noConfusion ((show _ = true from h1).symm.trans h2)

theorem unsettled (r : Cap) (k : Count) : ¬ Settled federal (cantonal r k) ∧ ¬ Settled (cantonal r k) federal :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- On every reading of 'odnosno' and every counting of the six months: the counsel is still unfit in the ninth month, the federal law gives
the compensation for the day, the cantonal law ended it. -/
theorem conflict (r : Cap) (k : Count) : GenuineConflict federal (cantonal r k) := by
  refine ⟨counsel, ⟨federal_governs _ ⟨rfl, rfl, rfl, rfl, by decide⟩ rfl rfl, cantonal_governs r k _ ⟨rfl, rfl, ?_, ?_⟩ rfl, clash r k _⟩,
    unsettled r k⟩
  · cases k <;> decide
  · cases r
    · exact True.intro
    · rfl

/-- For a minister in office the pair collides where the limit is whichever comes first … -/
theorem minister_conflict (k : Count) : GenuineConflictAt federal (cantonal .earlier k) minister :=
  ⟨⟨federal_governs _ ⟨rfl, rfl, rfl, rfl, by decide⟩ rfl rfl,
    cantonal_governs _ k _ ⟨rfl, rfl, by cases k <;> decide, True.intro⟩ rfl, clash _ k _⟩, unsettled _ k⟩

/-- … and not where a person with a mandate is limited by its end alone. -/
theorem no_cap_for_minister (k : Count) : ¬ Collide federal (cantonal .byPerson k) minister :=
  fun h => Bool.noConfusion (show true = false from h.2.1.1.2.2.2)

/-- The reading of čl. 42 st. 2 not followed: the federal right exists only for days for which the cantonal pay law itself gives
compensation. -/
def federalCircular (r : Cap) (k : Count) : Norm SickDay Bool :=
  { federal with scope := fun d => federal.scope d ∧ ¬ (cantonal r k).applies d }

theorem no_conflict_if_circular (r : Cap) (k : Count) : ¬ GenuineConflict (federalCircular r k) (cantonal r k) :=
  fun ⟨_, h, _⟩ => h.1.1.2 h.2.1

end BihLaw.Findings.Bih1537
