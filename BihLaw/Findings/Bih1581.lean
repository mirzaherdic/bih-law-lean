import BihLaw.Defects

/-!
# BIH-1581: the budget revision in Zapadnohercegovački kanton, due 15 days before the suspension of expenditure ends, when the imbalance shows later than that

Formalized in MH-1109.

Zakon o proračunima u Županiji Zapadnohercegovačkoj (Narodne novine ŽZH 30/20, 41/23, 12/25, 8/26; the amendments applied in `corpus/`):
* čl. 37 st. 1: 'Ako se za vrijeme provođenja mjera privremene obustave izvršavanja proračuna proračun ne može uravnotežiti, Vlada mora
  predložiti Skupštini izmjene i dopune proračuna, najkasnije u roku od 15 dana prije isteka roka za privremenu obustavu izvršavanja
  proračuna.'
* čl. 36 st. 1: the Government may suspend expenditure 'u trajanju do 45 dana': a maximum, no minimum.
* čl. 37 st. 3: 'U tijeku postupka izmjena i dopuna proračuna, Vlada može, na prijedlog ministra financija, produljiti privremenu obustavu
  izvršavanja pojedinih izdataka.'

Modelling choices.
* Days are counted from the start of the suspension (its first day is day 1, a suspension of `length` days ends with day `length`). Conduct: the
  day on which the Government proposes the revision.
* The duty arises during the suspension, on the day it shows that the budget cannot be balanced; a proposal under čl. 37 st. 1 answers that
  finding, so it cannot come before it.
* **Reading of the time limit.** 'najkasnije … 15 dana prije isteka' is read as the last day: 15 days before the end or earlier. The other
  reading, not taken, is a window of the last 15 days ('within 15 days before the end'), as the FBiH budget law čl. 37 st. 2 words it ('u roku 15
  dana prije isteka roka', without 'najkasnije'); then the duty can always be met (`met_as_window`). 'Najkasnije' sets a latest day, and in the
  window reading it would add nothing.
* **The extension of čl. 37 st. 3** does not save the time limit: it is open only once the revision is under way, so after the proposal, needs a
  proposal of the minister, and reaches only 'pojedinih izdataka'. The limit is measured from the end that runs when the proposal is made. If a
  later extension were allowed to move the limit back over a proposal already late, a long enough one would meet it
  (`met_if_later_extension_counts`).
  **Left open by the cross-check (MH-1447)**: čl. 37 st. 2 gives the revision the procedure of the budget, which has steps before the
  Government's proposal to the Assembly (čl. 33 st. 1), so an extension may also come first, and the proposal then keeps 15 days to the new
  end. The text does not say from which end the limit counts; the finding stays a candidate.
* Two cases: a suspension of 15 days or less (any imbalance comes too late, `impossible_if_short`), which the Government's own choice of the
  length brings about, and the full 45 days with an imbalance in the last 15, which it does not. The witness is the second.
-/

namespace BihLaw.Findings.Bih1581

/-- A temporary suspension of expenditure. -/
structure Suspension where
  /-- Its length in days (čl. 36 st. 1: up to 45). -/
  length : Nat
  /-- While the measures run it shows that the budget cannot be balanced. -/
  cannotBalance : Bool
  /-- The day of the suspension on which it shows. -/
  shownOn : Nat
  deriving Repr

/-- The day of the suspension on which the Government proposes the revision to the Assembly. -/
structure Proposal where
  day : Nat
  deriving Repr

/-- Čl. 37 st. 1 with čl. 36 st. 1 (quoted above).

Conditions: a suspension of at most 45 days; the budget cannot be balanced, which shows while the measures run. Compliant: the Government
proposes the revision, not before the imbalance shows, and at the latest 15 days before the suspension ends. -/
def proposeRevision : Norm Suspension Proposal :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 37 st. 1" }
    enacted := 20201231
    scope := fun s => 1 ≤ s.length ∧ s.length ≤ 45 ∧ s.cannotBalance = true ∧ 1 ≤ s.shownOn ∧ s.shownOn ≤ s.length
    deontic := .duty fun s p => s.shownOn ≤ p.day ∧ p.day + 15 ≤ s.length }

/-- Where the duty governs, it cannot be met exactly when the imbalance shows in the last 15 days. -/
theorem impossible_iff (s : Suspension) (h : proposeRevision.scope s) :
    ImpossibleDutyAt proposeRevision s ↔ s.length < s.shownOn + 15 := by
  constructor
  · intro hi
    have hc : ¬ (s.shownOn ≤ s.shownOn ∧ s.shownOn + 15 ≤ s.length) := hi.2 ⟨s.shownOn⟩
    omega
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun p hp => ?_⟩
    have hp : s.shownOn ≤ p.day ∧ p.day + 15 ≤ s.length := hp
    omega

/-- Witness: a suspension of the full 45 days; on day 40 a fall in revenue shows that the budget cannot be balanced. -/
def witness : Suspension := { length := 45, cannotBalance := true, shownOn := 40 }

theorem witness_scope : proposeRevision.scope witness := by
  refine ⟨?_, ?_, rfl, ?_, ?_⟩ <;> decide

/-- On day 40 of a suspension of 45 days it shows that the budget cannot be balanced. The Government must propose a revision, at the latest on
day 30, which has passed. -/
theorem defect : ImpossibleDuty proposeRevision := ⟨witness, (impossible_iff witness witness_scope).2 (by decide)⟩

/-- In a suspension of 15 days or less (the case of the candidate: ten days) the duty can never be met. -/
theorem impossible_if_short (s : Suspension) (h : proposeRevision.scope s) (hs : s.length ≤ 15) :
    ImpossibleDutyAt proposeRevision s := by
  have h1 : 1 ≤ s.shownOn := h.2.2.2.1
  exact (impossible_iff s h).2 (by omega)

/-- Control: an imbalance that shows at least 15 days before the end leaves time to comply. -/
theorem met_if_shown_early (s : Suspension) (h : s.shownOn + 15 ≤ s.length) : ¬ ImpossibleDutyAt proposeRevision s :=
  fun hi => hi.2 ⟨s.shownOn⟩ ⟨Nat.le_refl _, h⟩

/-- The reading not taken: the proposal is made within the last 15 days of the suspension. -/
def proposeInWindow : Norm Suspension Proposal :=
  { proposeRevision with deontic := .duty fun s p => s.shownOn ≤ p.day ∧ s.length ≤ p.day + 15 ∧ p.day ≤ s.length }

theorem met_as_window : ¬ ImpossibleDuty proposeInWindow := by
  intro ⟨s, ha, hu⟩
  have h : s.shownOn ≤ s.length := ha.1.2.2.2.2
  exact hu ⟨s.length⟩ ⟨h, Nat.le_add_right _ _, Nat.le_refl _⟩

/-- If an extension after the proposal (čl. 37 st. 3) moved the limit back, one of 15 days would always be enough. -/
theorem met_if_later_extension_counts (s : Suspension) (h : s.shownOn ≤ s.length) :
    ∃ p : Proposal, s.shownOn ≤ p.day ∧ p.day + 15 ≤ s.length + 15 :=
  ⟨⟨s.shownOn⟩, Nat.le_refl _, Nat.add_le_add_right h 15⟩

end BihLaw.Findings.Bih1581
