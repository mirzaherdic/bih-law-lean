import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2503, cross-check (MH-2297)

The proposals of the operational plans of a Bosansko-podrinjski kanton budget user for the periods that begin on
1 January 2024 are due five days before (čl. 20 st. 2), on 27 December 2023; the law that lays down the duty
entered into force on 29 December 2023 (čl. 82). Written from the articles in `corpus/`, without the first formalization.
-/

namespace BihLaw.Findings.Bih2503CrossCheck

def source : Source where
  jurisdiction := .canton "Bosansko-podrinjski"
  rank := .law
  act := "Zakon o izvršenju Proračuna Bosansko-podrinjskog kantona Goražde za 2024. godinu"
  gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 16/23"
  article := "čl. 20 st. 2"

/-- čl. 82: 'Ovaj Zakon stupa na snagu danom objavljivanja u “Službenim novinama Bosansko-podrinjskog kantona Goražde”';
the issue with the law is of 29 December 2023. -/
def inForce : Date := ⟨2023, 12, 29⟩

/-- The plan a proposal is for: 'godišnjih, kvartalnih i mjesečnih'. -/
inductive Plan where
  | annual
  | quarterly
  | monthly
  deriving DecidableEq

/-- The first months of the periods of each plan. -/
def Plan.startsIn : Plan → Nat → Prop
  | .annual, m => m = 1
  | .quarterly, m => m = 1 ∨ m = 4 ∨ m = 7 ∨ m = 10
  | .monthly, m => 1 ≤ m ∧ m ≤ 12

structure Situation where
  /-- čl. 5 st. 1: 'ministarstva i ostali organi uprave, te ostali koji su u proračun uvršteni kao proračunski korisnici' -/
  budgetUser : Bool
  /-- the day on which the duty is looked at -/
  today : Date
  plan : Plan
  /-- the month of the fiscal year with which the plan's period begins -/
  startMonth : Nat
  /-- the user has already sent the proposal for that period -/
  submitted : Bool

/-- What the user does: sends the proposal on a day, in accordance with the Ministry's instruction or not. -/
structure Submission where
  day : Date
  asInstructed : Bool

/-- The first day of the plan's period; čl. 4: 'Proračun se odnosi i važi za fiskalnu 2024. godinu', which begins on 1 January. -/
def start (s : Situation) : Date := ⟨2024, s.startMonth, 1⟩

/-- Five days before the first day of month `m` of 2024. -/
def due (m : Nat) : Date :=
  if m = 1 then ⟨2023, 12, 27⟩ else ⟨2024, m - 1, Date.daysIn 2024 (m - 1) - 4⟩

/-- `due` is right for every month: five days later the month begins. -/
theorem due_add_five : ∀ m ∈ [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
    (due m).addDays 5 = ⟨2024, m, 1⟩ := by decide

/-- Čl. 20 st. 2: 'Proračunski korisnici su dužni dostavljati prijedloge godišnjih, kvartalnih i mjesečnih operativnih planova sukladno
uputi Ministarstva za financije pet (5) dana prije početka sljedećeg mjeseca, odnosno tromjesečja.'
In scope: a budget user, on a day on which the law is in force (čl. 82), for a period of the fiscal year 2024 (čl. 4)
that has not begun ('sljedećeg'), whose proposal has not been sent. The annual plan, for which the article names no
other day, is due with the first period. To comply is to send it, as the instruction says, no later than five
days before the period begins; a proposal not yet sent can be sent only today or later. -/
def submitPlans : Norm Situation Submission where
  source := source
  enacted := 20231229
  scope := fun s => s.budgetUser = true ∧ inForce ≤ s.today ∧ s.today < start s ∧
    s.plan.startsIn s.startMonth ∧ s.submitted = false
  deontic := .duty fun s c => c.asInstructed = true ∧ s.today ≤ c.day ∧ c.day ≤ due s.startMonth

/-- A budget user on 29 December 2023 that has not sent its proposal for the period beginning on 1 January. -/
def witness (p : Plan) : Situation where
  budgetUser := true
  today := inForce
  plan := p
  startMonth := 1
  submitted := false

theorem impossible_for (p : Plan) : ImpossibleDutyAt submitPlans (witness p) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ?_, ?_, ?_, rfl⟩, ?_⟩
  · exact Nat.le_refl _
  · show inForce < (⟨2024, 1, 1⟩ : Date)
    decide
  · cases p <;> simp [Plan.startsIn, witness]
  · rintro c ⟨_, h1, h2⟩
    have h : inForce ≤ due 1 := Nat.le_trans h1 h2
    exact absurd h (by decide)

/-- The witness: on 29 December 2023, the day the law enters into force, a budget user that has not sent its proposal for
the first quarter of 2024 falls under čl. 20 st. 2. The proposal was due on 27 December; whatever the user
sends from that day on is late. `impossible_for` proves the same for the plan for January and for the annual plan. -/
theorem defect : ImpossibleDuty submitPlans :=
  ⟨witness .quarterly, impossible_for .quarterly⟩

/-- Already on the first day of the law the day for every plan beginning on 1 January has passed, so no user ever
had a day on which the law was in force and the proposal in time. -/
theorem due_before_law : due 1 < inForce := by decide

/-! ## Controls -/

/-- The duty read as reaching only the periods whose due day falls after the law entered into force. -/
def submitPlansFromEntry : Norm Situation Submission :=
  { submitPlans with
    scope := fun s => submitPlans.scope s ∧ inForce ≤ due s.startMonth ∧ s.today ≤ due s.startMonth }

/-- On that reading the duty can be met. No transitional provision of the law says so. -/
theorem not_impossible_from_entry : ¬ ImpossibleDuty submitPlansFromEntry := by
  refine not_impossibleDuty_of_meetable rfl ?_
  intro s h
  exact ⟨⟨s.today, true⟩, rfl, Nat.le_refl _, h.1.2.2⟩

/-- The plan for February can be sent in time by a user that looks at it on the day the law enters into force. -/
theorem february_can_be_met :
    ∃ c : Submission, c.asInstructed = true ∧ inForce ≤ c.day ∧ c.day ≤ due 2 :=
  ⟨⟨⟨2024, 1, 10⟩, true⟩, rfl, by decide, by decide⟩

/-! ## Added after the comparison with the first module -/

/-- The duty looked at only on the first day on which the law is in force and the period still ahead, so that a user
late through its own fault is left out. -/
def submitPlansFirstDay : Norm Situation Submission :=
  { submitPlans with
    scope := fun s => submitPlans.scope s ∧ ∀ d, inForce ≤ d → d < start s → s.today ≤ d }

/-- The duty is impossible on that day too, for the same witness. -/
theorem defect_on_first_day : ImpossibleDuty submitPlansFirstDay := by
  obtain ⟨ha, hu⟩ := impossible_for .quarterly
  exact ⟨witness .quarterly, Norm.applies_of_no_exceptions rfl ⟨ha.1, fun _ h _ => h⟩, hu⟩

end BihLaw.Findings.Bih2503CrossCheck
