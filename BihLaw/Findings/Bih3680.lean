import BihLaw.Defeasible

/-!
# BIH-3680: who appoints the special guardian of a juvenile who cannot be summoned through the parents: the judge (first sentence) vs the guardianship authority (second sentence)

Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine (44/11), čl. 82 st. 1. Formalized in MH-2654.

* First sentence: 'Maloljetnik se poziva preko roditelja, odnosno zakonskog zastupnika, osim ako to nije moguće zbog potrebe hitnog postupanja ili drugih okolnosti, i tada
  sudija na prijedlog tužioca u interesu maloljetnika imenuje posebnog staraoca do okončanja postupka.'
* Second sentence: 'Posebnog staraoca do okončanja postupka imenuje organ starateljstva.'

Modelling choices.
* **The same guardian.** The second sentence follows the first in one paragraph, takes up its words ('posebnog staraoca do okončanja postupka') and adds no condition, so it is
  read as speaking of the guardian the first sentence has just introduced: equal conditions, no *lex specialis*. An inference from the place and the words.
  Read instead as a rule for every such juvenile, with or without a motion of the prosecutor, the second sentence is the wider one and the first prevails:
  `settled_if_second_is_general`. Nothing in the paragraph says that the second sentence is for the cases without a motion.
* **'Imenuje' names the one body that appoints.** A rule of competence in the indicative gives the act to the body it names and not to another. Read as only asking that the body
  named takes part, a double appointment of one person honours both: `no_collision_if_not_exclusive`.
* The parallel FBiH law (7/14, čl. 82 st. 1) has 'predlaže organ starateljstva': the authority proposes, the judge appoints. With that verb nothing collides
  (`no_collision_if_proposes`), but the Brčko text has 'imenuje' twice. The RS law had the sentence too, with 'именује'; 61/13 čl. 23 deleted it. Another legal order's law
  does not change this text.
* Conditions: a juvenile, 14 to 17 at the time of the offence (čl. 2 st. 3); under 21 when the proceedings are brought or tried, since čl. 72 st. 2 takes čl. 82 out after that. 'U interesu
  maloljetnika' is read as the aim of the appointment, not as a separate condition.
* Čl. 110 st. 3 (the judge 'može … postaviti posebnog staraoca' at the main hearing) is a rule for another moment and is not one of the two norms; the witness is a summons before it.
* Priority: one act, never amended, no clause between the sentences. Čl. 11 lets general regulations apply only where this law does not say otherwise; the family law (Porodični zakon,
  čl. 246 st. 2), which gives such appointments to the guardianship authority, so does not choose between two sentences of this law.
-/

namespace BihLaw.Findings.Bih3680

/-- A juvenile is to be summoned in criminal proceedings. Ages in completed years. -/
structure Summons where
  ageAtOffence : Nat
  ageNow : Nat
  /-- The juvenile can be summoned through the parents or the legal representative. -/
  throughParentsPossible : Bool
  /-- What prevents it is the need to act urgently. -/
  urgent : Bool
  /-- What prevents it is another circumstance ('ili drugih okolnosti'). -/
  otherCircumstance : Bool
  /-- The prosecutor has moved for a special guardian. -/
  motion : Bool
  deriving Repr

/-- Who issues the appointment of the special guardian. -/
structure Appointment where
  byJudge : Bool
  byAuthority : Bool
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- A juvenile to whom čl. 82 applies (čl. 2 st. 3, čl. 72 st. 2), whom a summons cannot reach through the parents for one of the reasons the first sentence names. -/
def unreachable (s : Summons) : Prop :=
  14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18 ∧ s.ageNow < 21 ∧ s.throughParentsPossible = false ∧ (s.urgent = true ∨ s.otherCircumstance = true)

/-- First sentence (quoted above): the parents cannot be used and the prosecutor moves for a guardian. Compliant: the judge appoints, and nobody else. -/
def judgeAppoints : Norm Summons Appointment :=
  { source := lawSource "čl. 82 st. 1 (prva rečenica)"
    scope := fun s => unreachable s ∧ s.motion = true
    deontic := .duty fun _ c => c.byJudge = true ∧ c.byAuthority = false }

/-- Second sentence (quoted above), on the guardian of the first. Compliant: the guardianship authority appoints, and nobody else. -/
def authorityAppoints : Norm Summons Appointment :=
  { source := lawSource "čl. 82 st. 1 (druga rečenica)"
    scope := fun s => unreachable s ∧ s.motion = true
    deontic := .duty fun _ c => c.byAuthority = true ∧ c.byJudge = false }

/-- A 16-year-old whose parents are abroad and cannot be reached; the prosecutor moves for a special guardian. -/
def witness : Summons :=
  { ageAtOffence := 16, ageNow := 16, throughParentsPossible := false, urgent := false, otherCircumstance := true, motion := true }

theorem governed : judgeAppoints.scope witness :=
  ⟨⟨by decide, by decide, by decide, rfl, Or.inr rfl⟩, rfl⟩

theorem collide : Collide judgeAppoints authorityAppoints witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl governed, Norm.applies_of_no_exceptions rfl governed, ?_⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.1.symm.trans h2.2)

/-- The witness in words: a 16-year-old is charged; the parents are abroad and cannot be reached, so the summons cannot go through them, and the prosecutor moves for a special guardian
until the proceedings end. By the first sentence the judge appoints that guardian, by the second the guardianship authority does. One act, equal conditions, no clause of priority. -/
theorem conflict : GenuineConflict judgeAppoints authorityAppoints :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other readings -/

/-- The second sentence read as a rule for every unreachable juvenile, with or without a motion. -/
def authorityInGeneral : Norm Summons Appointment :=
  { authorityAppoints with scope := unreachable }

/-- On that reading the first sentence is the narrower one and prevails: the judge on a motion, the authority otherwise. -/
theorem settled_if_second_is_general : Settled judgeAppoints authorityInGeneral :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with motion := false }, governed.1, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The first sentence if it only asks that the judge appoints, whoever else does. -/
def judgeTakesPart : Norm Summons Appointment :=
  { judgeAppoints with deontic := .duty fun _ c => c.byJudge = true }

/-- The second sentence if it only asks that the authority appoints, whoever else does. -/
def authorityTakesPart : Norm Summons Appointment :=
  { authorityAppoints with deontic := .duty fun _ c => c.byAuthority = true }

/-- Then an appointment of the same person by both honours both sentences. -/
theorem no_collision_if_not_exclusive (s : Summons) : ¬ Collide judgeTakesPart authorityTakesPart s :=
  fun h => h.2.2 { byJudge := true, byAuthority := true } ⟨rfl, rfl⟩

/-- The second sentence with the verb of the FBiH law ('predlaže'): it asks nothing of who issues the appointment. -/
def authorityProposes : Norm Summons Appointment :=
  { authorityAppoints with deontic := .duty fun _ _ => True }

/-- Then the judge's appointment honours both. -/
theorem no_collision_if_proposes (s : Summons) : ¬ Collide judgeAppoints authorityProposes s :=
  fun h => h.2.2 { byJudge := true, byAuthority := false } ⟨⟨rfl, rfl⟩, trivial⟩

end BihLaw.Findings.Bih3680
