import BihLaw.Defects

/-!
# BIH-1599, cross-check (MH-1474)

Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 75/21). Written from
the claim and the corpus text, before the first module was opened.

* čl. 35 st. 7: 'O ponovnom početku obavljanja obrta obrtnik je dužan pisanim putem obavijestiti nadležni organ najkasnije u
  roku od osam dana prije isteka trajanja privremene obustave obrta.'
* čl. 35 st. 1: 'Obrtnik može privremeno obustaviti obavljanje obrta u trajanju do jedne godine o čemu pisanim putem
  obavještava nadležni organ najkasnije u roku od sedam dana od dana obustave.' No least duration, no required reason; the
  suspension may come first and its notice after it.
* čl. 35 st. 2 and 3: up to three years for illness, force majeure or maternity leave.
* čl. 79 st. 1 tač. l: a fine for not informing the authority 'u propisanom roku'.

**The reading.** 'Najkasnije … osam dana prije isteka' sets a last day, eight days before the end. If the words meant a
window (some day within the last eight days), the duty could be met (`meetable_as_window`); 'najkasnije' speaks against it.
-/

namespace BihLaw.Findings.Bih1599CrossCheck

open BihLaw

/-- A temporary suspension after which the craftsman resumes. Days are numbered on one calendar. -/
structure Suspension where
  /-- The day the reason for the suspension arises and the craftsman first knows of it. -/
  known : Nat
  /-- The day of the suspension ('dan obustave'). -/
  start : Nat
  /-- Its length in days. -/
  length : Nat
  /-- Illness, force majeure or maternity leave (st. 2 and 3). -/
  longerGround : Bool
  deriving DecidableEq, Repr

/-- The day the suspension has run out. -/
def Suspension.ends (s : Suspension) : Nat := s.start + s.length

/-- The notice of resumption. -/
structure Notice where
  day : Nat
  written : Bool
  deriving DecidableEq, Repr

def src : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 75/21", article := "čl. 35 st. 7" }

/-- A suspension čl. 35 st. 1 to 3 allow: at least a day, at most a year (366 days, the longest), or three years (1096) on
the grounds of st. 2 and 3. It does not start before its reason is known. -/
def Lawful (s : Suspension) : Prop :=
  s.known ≤ s.start ∧ 1 ≤ s.length ∧ (s.length ≤ 366 ∨ (s.longerGround = true ∧ s.length ≤ 1096))

/-- The duty of čl. 35 st. 7, for every lawful suspension. Compliant: a written notice, at least eight days before the
suspension runs out, and not before the craftsman knows there will be a suspension: st. 7 asks for notice of the restart
after a suspension, and before its reason arises there is none to announce. -/
def notifyRestart : Norm Suspension Notice :=
  { source := src
    enacted := 20210930
    scope := Lawful
    deontic := .duty fun s n => n.written = true ∧ s.known ≤ n.day ∧ n.day + 8 ≤ s.ends }

/-- The duty is impossible exactly when fewer than eight days lie between the day the reason arises and the end. -/
theorem impossible_iff (s : Suspension) (h : Lawful s) :
    ImpossibleDutyAt notifyRestart s ↔ s.ends < s.known + 8 := by
  constructor
  · intro ⟨_, hu⟩
    refine Nat.lt_of_not_le fun hle => ?_
    exact hu ⟨s.known, true⟩ ⟨rfl, Nat.le_refl _, hle⟩
  · intro hl
    refine ⟨Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro n ⟨_, h1, h2⟩
    omega

/-- The craftsman falls ill on day 10 and suspends the craft that day for five days, to day 15. -/
def witness : Suspension := ⟨10, 10, 5, true⟩

/-- Witness: the notice was due on day 7 at the latest, three days before the illness. The craftsman may still notify the
suspension itself until day 17 (st. 1). -/
theorem defect : ImpossibleDuty notifyRestart :=
  ⟨witness, (impossible_iff witness (by simp [Lawful, witness])).2 (by decide)⟩

/-- Every suspension of less than eight days that starts when its reason arises. -/
theorem impossible_if_short (s : Suspension) (h : Lawful s) (hk : s.known = s.start) (hl : s.length < 8) :
    ImpossibleDutyAt notifyRestart s :=
  (impossible_iff s h).2 (by unfold Suspension.ends; omega)

/-- Control: a suspension of eight days or more can always be followed by a timely notice, given on its first day. -/
theorem meetable_if_long (s : Suspension) (hl : 8 ≤ s.length) (h : Lawful s) : ¬ ImpossibleDutyAt notifyRestart s :=
  fun hi => by
    have := (impossible_iff s h).1 hi
    have := h.1
    unfold Suspension.ends at *
    omega

/-- Control: a short suspension planned long enough before can be notified in time. -/
theorem meetable_if_planned : ¬ ImpossibleDutyAt notifyRestart ⟨1, 10, 5, false⟩ :=
  fun hi => absurd ((impossible_iff _ (by simp [Lawful])).1 hi) (by decide)

/-- The duty read as a window: some day within the last eight days of the suspension. -/
def asWindow : Norm Suspension Notice :=
  { notifyRestart with
    deontic := .duty fun s n => n.written = true ∧ s.known ≤ n.day ∧ s.ends ≤ n.day + 8 ∧ n.day ≤ s.ends }

/-- On that reading the duty can always be met, on the last day at the latest. -/
theorem meetable_as_window : ¬ ImpossibleDuty asWindow := by
  refine not_impossibleDuty_of_meetable rfl ?_
  intro s ⟨h, _⟩
  have hk : s.known ≤ s.start := h.1
  exact ⟨⟨s.ends, true⟩, rfl, by unfold Suspension.ends; simp only; omega, by simp, by simp⟩

end BihLaw.Findings.Bih1599CrossCheck
