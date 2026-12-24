import BihLaw.Defects

/-!
# BIH-1599: notice of resumption eight days before the end of an unforeseen suspension shorter than eight days (FBiH Zakon o obrtu i srodnim djelatnostima čl. 35 st. 7)

Formalized in MH-1166. The act: Službene novine Federacije BiH 75/21, no amendment.

* Čl. 35 st. 7: 'O ponovnom početku obavljanja obrta obrtnik je dužan pisanim putem obavijestiti nadležni organ najkasnije u roku od osam dana
  prije isteka trajanja privremene obustave obrta.' Čl. 79 st. 1 tač. l fines the craftsman who does not do so 'u propisanom roku'.
* Čl. 35 st. 1: 'Obrtnik može privremeno obustaviti obavljanje obrta u trajanju do jedne godine o čemu pisanim putem obavještava nadležni organ
  najkasnije u roku od sedam dana od dana obustave.' A longest length, no shortest, and notice after the start is enough.
* Čl. 35 st. 2 and 3: up to three years 'u slučaju bolesti ili nastupa više sile', and 'kada koristi porodiljski dopust do navršene treće
  godine života djeteta'.

Modelling choices.
* Days are counted from the day the suspension starts (day 0); a suspension of `length` days expires on day `length`. Days before the start are
  negative. Conduct: the day on which the craftsman gives the notice of resumption.
* **When the notice becomes possible.** A craftsman who foresees the suspension can announce it and its end in advance, so the model allows a
  notice from the day the suspension was foreseen (`foreseen` days before the start). Before that there is nothing to resume. This favours the
  duty: if a notice before the start did not count, the duty would fail more often.
* **Reading of the time limit.** 'Najkasnije … osam dana prije isteka' is read as the last day: eight days before the end or earlier. The other
  reading, a window of the last eight days, can always be met (`met_as_window`); 'najkasnije' would then add nothing.
* **The length.** The craftsman may choose a longer suspension, or not report one at all, but the article asks for the notice in every
  suspension and excepts no short one. One year is written as 365 days and three as 1095; a leap day changes nothing here.
* Čl. 35 st. 4 (the authority's decision on the suspension) sets no other day for the notice.
-/

namespace BihLaw.Findings.Bih1599

/-- Why the craft is suspended (čl. 35 st. 1–3). -/
inductive Ground where
  /-- st. 1: no ground needed -/
  | any
  /-- st. 2: 'u slučaju bolesti ili nastupa više sile' -/
  | illnessOrForceMajeure
  /-- st. 3: 'porodiljski dopust' -/
  | maternityLeave
  deriving Repr, DecidableEq

/-- The longest suspension, in days. -/
def Ground.longest : Ground → Int
  | .any => 365
  | .illnessOrForceMajeure => 1095
  | .maternityLeave => 1095

/-- A temporary suspension of the craft. -/
structure Suspension where
  ground : Ground
  /-- Its length in days. -/
  length : Int
  /-- How many days before its start the craftsman foresaw it (0: on the day itself). -/
  foreseen : Int
  deriving Repr

/-- The day of the notice of resumption, counted from the start of the suspension. -/
structure Notice where
  day : Int
  deriving Repr

/-- Čl. 35 st. 7 with st. 1–3 (quoted above). Conditions: a temporary suspension within the longest length. Compliant: notice at the latest
eight days before the suspension expires, and not before the craftsman foresaw the suspension. -/
def noticeOfResumption : Norm Suspension Notice :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 75/21", article := "čl. 35 st. 7" }
    enacted := 20210930
    scope := fun s => 1 ≤ s.length ∧ s.length ≤ s.ground.longest ∧ 0 ≤ s.foreseen
    deontic := .duty fun s n => -s.foreseen ≤ n.day ∧ n.day + 8 ≤ s.length }

/-- Where the duty governs, it cannot be met exactly when the days from foreseeing the suspension to its end are fewer than eight. -/
theorem impossible_iff (s : Suspension) (h : noticeOfResumption.scope s) :
    ImpossibleDutyAt noticeOfResumption s ↔ s.foreseen + s.length < 8 := by
  constructor
  · intro hi
    have hc : ¬ (-s.foreseen ≤ -s.foreseen ∧ -s.foreseen + 8 ≤ s.length) := hi.2 ⟨-s.foreseen⟩
    omega
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, fun n hn => ?_⟩
    have hn : -s.foreseen ≤ n.day ∧ n.day + 8 ≤ s.length := hn
    omega

/-- Witness: the craftsman falls ill and suspends the craft the same day, for five days. -/
def witness : Suspension := { ground := .illnessOrForceMajeure, length := 5, foreseen := 0 }

theorem witness_scope : noticeOfResumption.scope witness := by
  refine ⟨?_, ?_, ?_⟩ <;> decide

/-- A craftsman falls ill on Monday and suspends the craft that day for five days. The notice of resumption is due at the latest eight days
before the suspension ends, three days before it began and before anybody knew of it. -/
theorem defect : ImpossibleDuty noticeOfResumption :=
  ⟨witness, (impossible_iff witness witness_scope).2 (by decide)⟩

/-- Control: a suspension of eight days or more leaves time for the notice, also an unforeseen one. -/
theorem met_if_eight_days (s : Suspension) (hf : 0 ≤ s.foreseen) (h : 8 ≤ s.length) :
    ¬ ImpossibleDutyAt noticeOfResumption s := by
  intro hi
  have hc : ¬ (-s.foreseen ≤ 0 ∧ 0 + 8 ≤ s.length) := hi.2 ⟨0⟩
  omega

/-- Control: five days off planned ten days ahead can be announced in time. -/
theorem met_if_planned : ¬ ImpossibleDutyAt noticeOfResumption { ground := .any, length := 5, foreseen := 10 } := by
  intro hi
  have hc : ¬ ((-10 : Int) ≤ -10 ∧ (-10 : Int) + 8 ≤ 5) := hi.2 ⟨-10⟩
  omega

/-- The reading not taken: the notice is given within the last eight days of the suspension. -/
def noticeInWindow : Norm Suspension Notice :=
  { noticeOfResumption with deontic := .duty fun s n => -s.foreseen ≤ n.day ∧ s.length ≤ n.day + 8 ∧ n.day ≤ s.length }

theorem met_as_window : ¬ ImpossibleDuty noticeInWindow := by
  intro ⟨s, ha, hu⟩
  have h1 : 1 ≤ s.length := ha.1.1
  have h2 : 0 ≤ s.foreseen := ha.1.2.2
  have hc : ¬ (-s.foreseen ≤ s.length ∧ s.length ≤ s.length + 8 ∧ s.length ≤ s.length) := hu ⟨s.length⟩
  omega

end BihLaw.Findings.Bih1599
