import BihLaw.Defeasible

/-!
# BIH-3680, cross-check (MH-2725)

Second formalization, made from the claim and the articles alone. Brčko law on children and juveniles in criminal
proceedings (44/11), čl. 82 st. 1: 'Maloljetnik se poziva preko roditelja, odnosno zakonskog zastupnika, osim ako to nije
moguće zbog potrebe hitnog postupanja ili drugih okolnosti, i tada sudija na prijedlog tužioca u interesu maloljetnika
imenuje posebnog staraoca do okončanja postupka. Posebnog staraoca do okončanja postupka imenuje organ
starateljstva.'

Two sentences of one paragraph name two different bodies for one appointment.
-/

namespace BihLaw.Findings.Bih3680CrossCheck

/-- A juvenile's criminal proceedings and the reason a special guardian is needed. -/
structure Case where
  /-- The age at the time of the offence: a juvenile was 14 and not yet 18 (čl. 2 st. 3). -/
  ageAtOffence : Nat
  /-- The juvenile has to be summoned in the criminal proceedings. -/
  toBeSummoned : Bool
  /-- 'to nije moguće zbog potrebe hitnog postupanja ili drugih okolnosti': no summons through the parents or the
  legal representative. -/
  parentsImpossible : Bool
  /-- The prosecutor moved for the appointment ('na prijedlog tužioca'). -/
  prosecutorMoved : Bool
  /-- čl. 110 st. 3: at the main trial the parent, guardian or adopter cannot attend, is unfit or is unknown. -/
  absentAtTrial : Bool
  deriving DecidableEq

inductive Body where
  | judge
  | guardianshipAuthority
  deriving DecidableEq

/-- The appointment: who makes it, and whether on the prosecutor's motion. -/
structure Appointment where
  by_ : Body
  onMotion : Bool
  deriving DecidableEq

def zm (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11"
    article := article }

/-- The case of the paragraph: a juvenile to be summoned who cannot be summoned through the parents or the legal
representative ('osim ako to nije moguće …, i tada'). -/
def noSummonsThroughParents (s : Case) : Prop :=
  14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18 ∧ s.toBeSummoned = true ∧ s.parentsImpossible = true

/-- First sentence: 'i tada sudija na prijedlog tužioca … imenuje posebnog staraoca do okončanja postupka'. The
condition is what 'osim ako' and 'i tada' introduce; the motion stands with the verb and says how the judge appoints. -/
def firstSentence : Norm Case Appointment :=
  { source := zm "čl. 82 st. 1, first sentence"
    scope := noSummonsThroughParents
    deontic := .duty fun _ c => c.by_ = .judge ∧ c.onMotion = true }

/-- Second sentence: 'Posebnog staraoca do okončanja postupka imenuje organ starateljstva.' It repeats the words of the
first ('posebnog staraoca do okončanja postupka') and so speaks of the same guardian. The act's only other special
guardian (čl. 110 st. 3) is appointed by the judge, and not 'do okončanja postupka'. -/
def secondSentence : Norm Case Appointment :=
  { source := zm "čl. 82 st. 1, second sentence"
    scope := noSummonsThroughParents
    deontic := .duty fun _ c => c.by_ = .guardianshipAuthority }

/-- A juvenile of 16 must be heard at once, the parents cannot be reached, and the prosecutor moves for a special
guardian. -/
def witness : Case :=
  { ageAtOffence := 16, toBeSummoned := true, parentsImpossible := true, prosecutorMoved := true
    absentAtTrial := false }

theorem clash (s : Case) : Deontic.Clash firstSentence.deontic secondSentence.deontic s := by
  intro c ⟨h, h'⟩
  have h1 : c.by_ = .judge := h.1
  have h2 : c.by_ = .guardianshipAuthority := h'
  rw [h1] at h2; cases h2

theorem witness_in : noSummonsThroughParents witness := by
  refine ⟨?_, ?_, rfl, rfl⟩ <;> decide

/-- In `witness` the first sentence has the judge appoint the guardian and the second the guardianship authority. One
appointment has one maker. The conditions are the same, so *lex specialis* does not order the sentences, and no clause
does. -/
theorem conflict : GenuineConflict firstSentence secondSentence :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_in, Norm.applies_of_no_exceptions rfl witness_in, clash _⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- The first sentence with the prosecutor's motion as a condition of the judge's competence. -/
def firstIfMoved : Norm Case Appointment :=
  { firstSentence with scope := fun s => noSummonsThroughParents s ∧ s.prosecutorMoved = true }

/-- On that reading the judge appoints when the prosecutor moved and the authority otherwise. The words do not say so:
the second sentence has no 'inače' or 'u ostalim slučajevima'. -/
theorem settled_if_motion_is_condition : Settled firstIfMoved secondSentence := by
  refine settled_specialis_within_act rfl rfl rfl ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact ⟨fun _ h => h.1, { witness with prosecutorMoved := false }, witness_in,
      fun h => absurd h.2 (by decide)⟩

/-- The second sentence as a rule for every special guardian of the act, that of čl. 110 st. 3 too. -/
def secondIfGeneral : Norm Case Appointment :=
  { secondSentence with scope := fun s => noSummonsThroughParents s ∨
      (14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18 ∧ s.absentAtTrial = true) }

/-- On that reading the first sentence would be the special rule. -/
theorem settled_if_general : Settled firstSentence secondIfGeneral := by
  refine settled_specialis_within_act rfl rfl rfl ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · refine ⟨fun _ h => Or.inl h, { witness with parentsImpossible := false, absentAtTrial := true }, Or.inr ?_, ?_⟩
    · refine ⟨?_, ?_, rfl⟩ <;> decide
    · exact fun h => absurd h.2.2.2 (by decide)

/-- Čl. 110 st. 3: 'sudija može … postaviti posebnog staraoca'. -/
def trialGuardian (s : Case) : Prop :=
  14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18 ∧ s.absentAtTrial = true

/-- But that reading would leave the second sentence nothing: every case it reaches is one for which the first sentence
or čl. 110 st. 3 names the judge. So it is not taken. -/
theorem general_reading_empties_second (s : Case) (h : secondIfGeneral.scope s) :
    firstSentence.scope s ∨ trialGuardian s := h

/-- If the judge only ordered that there be a guardian and the authority chose the person, both sentences could be kept.
Both say 'imenuje', of the same guardian. -/
theorem no_collision_if_two_steps :
    ∃ orderedBy chosenBy : Body, orderedBy = .judge ∧ chosenBy = .guardianshipAuthority :=
  ⟨_, _, rfl, rfl⟩

end BihLaw.Findings.Bih3680CrossCheck
