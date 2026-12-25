import BihLaw.Defeasible

/-!
# BIH-2061: the third failed specialist examination of a candidate who gave up without a justified reason: at least 90 days of training first (FBiH Pravilnik o specijalizacijama 75/20 čl. 35 st. 3) vs the examination again within 90 days (čl. 35 st. 5)

* Čl. 35 st. 1: a candidate who failed 'prvi put' may repeat the examination in 30 to 90 days 'od dana polaganja ispita'. St. 2: 'Ako kandidat ne položi ispit drugi put,
  može ga još jednom ponoviti kroz daljih 90 dana.'
* St. 3: 'Ako niti nakon ponovljenog roka iz stava (2) ovog člana, kandidat ne položi ispit, upućuje se na ponovno obavljanje specijalizantskog, odnosno
  subspecijalizantskog staža u trajanju koje odredi ispitna komisija, a koje ne može biti kraće od 90 dana.'
* St. 5: 'Ako kandidat ne pristupi polaganju … ispita ili odustane od započetog ispita bez opravdanog razloga, smatra se da ispit taj put nije položio i mora
  ga ponoviti u roku koji odredi ispitna komisija, a koji ne smije biti duži od 90 dana.'
* Čl. 26 st. 1: 'Nakon obavljenog programa … staža specijalizant … polaže … ispit.'

Formalized in MH-1487. The grid of `BihLaw/Discovery/FbihSpec35.lean` found the pair.

**Open term.** Whether the reason was justified is for the examination commission; the rulebook gives no criteria. `conflict` takes it as a hypothesis (`noGoodReason`).

**'Taj put'** covers each date, the third too, and st. 5 has no reservation for st. 3. A failure under st. 5 on the third date is a failure after the repeated time limit of st. 2. If st. 5
were meant for the first two dates only, nothing would collide (`no_collision_firstTwoOnly`).

**Days** are counted from the examination (day 0), as st. 1 counts them. The additional training comes before the next examination (čl. 26 st. 1) and starts on the day after
the failed one at the earliest: it takes up the trainee's full working hours (čl. 18 st. 2). Ninety days then end on day 90 and the examination falls on day 91 at the earliest,
without counting the new application with the completed booklet (čl. 27 st. 2 tač. d) and the minister's decision on it (čl. 28 st. 1). Only training begun on the day of
the failed examination itself would leave one day, the 90th (`same_day_start_leaves_day_90`). If the time limit of st. 5 ran only from the end of the training,
both could be met; st. 5 does not say so.

**Priority.** One act; st. 3 also covers a candidate who sat and failed, st. 5 also the first and second date, so neither is special.
-/

namespace BihLaw.Findings.Bih2061

open BihLaw

inductive Attempt where
  | first
  | second
  /-- in the repeated time limit of st. 2 -/
  | third
  deriving DecidableEq, Repr

inductive Course where
  /-- sat the examination and was marked 'nije položio' -/
  | satAndFailed
  /-- did not come -/
  | didNotCome
  /-- gave up after it began -/
  | gaveUp
  deriving DecidableEq, Repr

/-- Why the candidate did not come or gave up; its assessment is the open term. -/
structure Reason where
  description : String

/-- An examination that was not passed. -/
structure FailedExam where
  attempt : Attempt
  course : Course
  reason : Reason

/-- What follows: the additional training, if any, by its first and last day, and the day of the next examination, if any. -/
structure Sequel where
  training : Option (Nat × Nat)
  exam : Option Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26", article }

def noGoodReason : OpenTerm Reason :=
  { term := "bez opravdanog razloga"
    source := src "čl. 35 st. 5"
    decidedBy := "the examination commission, under review of the minister and the court in an administrative dispute"
    why := "the rulebook gives no criteria for a justified reason" }

/-- The training lasts at least 90 days, counting both its ends, starts on day `start` at the earliest, and any next examination comes after its last day. -/
def TrainedFirst (start : Nat) (q : Sequel) : Prop :=
  ∃ a b, q.training = some (a, b) ∧ start ≤ a ∧ a + 90 ≤ b + 1 ∧ ∀ e, q.exam = some e → b < e

/-- Čl. 35 st. 3 with čl. 26 st. 1. Condition: the examination on the third date was not passed (sat and failed, or counted so by st. 5; a candidate with a justified reason
has not failed). Compliant: the training first. -/
def trainingFirst : Norm FailedExam Sequel :=
  { source := src "čl. 35 st. 3"
    enacted := 20201027
    scope := fun s => s.attempt = .third ∧ (s.course = .satAndFailed ∨ noGoodReason.Holds s.reason)
    deontic := .duty fun _ q => TrainedFirst 1 q }

/-- Čl. 35 st. 5. Conditions: the candidate did not come or gave up; without a justified reason. Compliant: the examination again within 90 days. -/
def examWithin90 : Norm FailedExam Sequel :=
  { source := src "čl. 35 st. 5"
    enacted := 20201027
    scope := fun s => (s.course = .didNotCome ∨ s.course = .gaveUp) ∧ noGoodReason.Holds s.reason
    deontic := .duty fun _ q => ∃ e, q.exam = some e ∧ e ≤ 90 }

/-- The candidate gives up on the third date, for the reason `r`. -/
def witness (r : Reason) : FailedExam := ⟨.third, .gaveUp, r⟩

/-- No sequel has 90 days of training and, after it, an examination by day 90. -/
theorem clash (q : Sequel) : ¬ (TrainedFirst 1 q ∧ ∃ e, q.exam = some e ∧ e ≤ 90) := by
  rintro ⟨⟨a, b, _, h1, h2, h3⟩, e, he, h4⟩
  have := h3 e he
  omega

/-- **BIH-2061.** A candidate who failed twice begins the third examination and gives up without a justified reason. Čl. 35 st. 3 sends the candidate to at least
90 days of training before the next examination; st. 5 has the candidate repeat it within 90 days. -/
theorem conflict (r : Reason) (h : Determined [noGoodReason] r) : GenuineConflict trainingFirst examWithin90 := by
  have hr : noGoodReason.Holds r := h _ (List.mem_singleton.2 rfl)
  exact ⟨witness r,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr hr⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, hr⟩, clash⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.third, .satAndFailed, r⟩) ⟨rfl, Or.inl rfl⟩
        (fun k => k.1.elim (fun k => Course.noConfusion k) (fun k => Course.noConfusion k)))
      (not_moreSpecific_of (t := ⟨.first, .gaveUp, r⟩) ⟨Or.inr rfl, hr⟩ (fun k => Attempt.noConfusion k.1))
      (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)⟩

/-! ## Controls -/

/-- Čl. 35 st. 5 read for the first two dates only. -/
def firstTwoOnly : Norm FailedExam Sequel :=
  { examWithin90 with scope := fun s => s.attempt ≠ .third ∧ examWithin90.scope s }

theorem no_collision_firstTwoOnly (s : FailedExam) : ¬ Collide trainingFirst firstTwoOnly s :=
  fun ⟨ha, hb, _⟩ => hb.1.1 ha.1.1

/-- A candidate who sat the third examination and failed is under st. 3 alone. -/
theorem no_collision_if_sat (r : Reason) : ¬ Collide trainingFirst examWithin90 ⟨.third, .satAndFailed, r⟩ :=
  fun ⟨_, hb, _⟩ => hb.1.1.elim (fun k => Course.noConfusion k) (fun k => Course.noConfusion k)

/-- Were the training allowed to begin on the day of the failed examination, one course would be left: 90 days without a break and the examination exactly on day 90. -/
theorem same_day_start_leaves_day_90 (q : Sequel) (h : TrainedFirst 0 q) (h5 : ∃ e, q.exam = some e ∧ e ≤ 90) :
    q.training = some (0, 89) ∧ q.exam = some 90 := by
  obtain ⟨a, b, ht, _, h2, h3⟩ := h
  obtain ⟨e, he, h4⟩ := h5
  have := h3 e he
  have ha : a = 0 := by omega
  have hb : b = 89 := by omega
  have hee : e = 90 := by omega
  subst ha hb hee
  exact ⟨ht, he⟩

end BihLaw.Findings.Bih2061
