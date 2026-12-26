import BihLaw.Defeasible

/-!
# BIH-2363 (rejected): court president or chief prosecutor whose term ends because of age 70 or dismissal: goes on as judge or prosecutor (Zakon o VSTV čl. 88 st. 3) vs that mandate ends too (čl. 88 st. 4, 58 st. 3)

Formalized in MH-1783.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (Službeni glasnik BiH 25/04 to 50/24):
* čl. 88 st. 3: 'U slučaju prestanka mandata predsjednika suda, glavnog tužioca ili zamjenika glavnog tužioca, on bez obzira na to nastavlja vršiti dužnost sudije ili tužioca u istom sudu
  ili tužilaštvu.'
* čl. 88 st. 4: 'Kada sudija ili tužilac navrši starosnu dob za obavezan odlazak u penziju, njegov mandat automatski prestaje.' The age is 70 (čl. 90).
* čl. 58 st. 3: 'Sudiji ili tužiocu koji je prema ovom članu razriješen dužnosti nije dozvoljeno da dalje vrši dužnost sudije ili tužioca.'
* čl. 88 st. 1 tač. c: the mandate of a chief prosecutor or deputy ends at that age 'ili nakon isteka perioda na koji su imenovani'.

**Two mandates.** The act keeps the leading post and the office of judge or prosecutor apart: a president may resign from the one and keep the other (čl. 88 st. 2), or be moved from the one to
the other as a measure (čl. 58 st. 1 tač. e).

**What st. 3 says.** Its case is the end of the leading post. 'Bez obzira na to' makes *that* end indifferent to the office of judge; 'nastavlja' has a person go on with an office they
hold. It gives no new mandate to a person whose mandate as judge has itself ended on a ground of its own. So a condition of st. 3 is that the office of judge has not ended, and it never
meets st. 4 or čl. 58 st. 3 (`not_genuine_age`, `not_genuine_dismissed`). It keeps its content where only the leading post ends: expiry of the term, resignation from the post, the measure
of čl. 58 st. 1 tač. e (`still_governs`).

**Reading not taken**: st. 3 applied to every end of the leading post, whatever became of the office of judge. Then it would have a prosecutor of 70, or one dismissed, stay in office
(`conflict_literal_age`, `conflict_literal_dismissed`). It needs 'nastavlja' and 'bez obzira na to' to reach a second event that the paragraph does not mention.
-/

namespace BihLaw.Findings.Bih2363

open BihLaw

/-- What happened to a judge or prosecutor. -/
inductive Event where
  /-- the term in the leading post ran out -/
  | expiry
  /-- resignation from the leading post only (čl. 88 st. 2) -/
  | resignedPost
  /-- moved from the leading post to that of judge or prosecutor (čl. 58 st. 1 tač. e) -/
  | moved
  /-- turned 70 (čl. 88 st. 1 tač. a, c; čl. 90) -/
  | age
  /-- dismissed as a disciplinary measure (čl. 58 st. 1 tač. f) -/
  | dismissed
  deriving DecidableEq, Repr

structure Holder where
  /-- was court president, chief prosecutor or deputy -/
  leading : Bool
  event : Event
  deriving DecidableEq, Repr

/-- The office of judge or prosecutor has itself ended (čl. 88 st. 4, čl. 58 st. 3). -/
def OfficeEnded (h : Holder) : Prop := h.event = .age ∨ h.event = .dismissed

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- Čl. 88 st. 3 (quoted above). Conditions: a holder of a leading post, whose mandate in it ended (every event ends it); the office of judge has not ended ('nastavlja').
Conduct: they act as judge or prosecutor (`true`). -/
def goesOn : Norm Holder Bool :=
  { source := law "čl. 88 st. 3"
    scope := fun h => h.leading = true ∧ ¬ OfficeEnded h
    deontic := .duty fun _ c => c = true }

/-- Čl. 88 st. 4 (quoted above). Condition: turned 70. Compliant: they no longer act. -/
def endsAt70 : Norm Holder Bool :=
  { source := law "čl. 88 st. 4"
    scope := fun h => h.event = .age
    deontic := .duty fun _ c => c = false }

/-- Čl. 58 st. 3 (quoted above). Condition: dismissed under čl. 58. Compliant: they no longer act. -/
def barred : Norm Holder Bool :=
  { source := law "čl. 58 st. 3"
    scope := fun h => h.event = .dismissed
    deontic := .duty fun _ c => c = false }

theorem not_genuine_age : ¬ GenuineConflict goesOn endsAt70 :=
  fun ⟨_, ⟨h1, h2, _⟩, _⟩ => h1.1.2 (Or.inl h2.1)

theorem not_genuine_dismissed : ¬ GenuineConflict goesOn barred :=
  fun ⟨_, ⟨h1, h2, _⟩, _⟩ => h1.1.2 (Or.inr h2.1)

/-- Control: st. 3 keeps its content where only the leading post ended. -/
theorem still_governs : goesOn.applies ⟨true, .expiry⟩ ∧ goesOn.applies ⟨true, .resignedPost⟩ ∧ goesOn.applies ⟨true, .moved⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩⟩ <;>
    (intro h; cases h with | inl h => cases h | inr h => cases h)

/-- St. 3 on the reading not taken: every end of the leading post. -/
def goesOnLiteral : Norm Holder Bool :=
  { goesOn with scope := fun h => h.leading = true }

theorem clash (h : Holder) : Deontic.Clash goesOnLiteral.deontic endsAt70.deontic h :=
  fun c ⟨h1, h2⟩ => Bool.noConfusion ((show c = true from h1).symm.trans (show c = false from h2))

/-- Control, the reading not taken: a chief prosecutor turns 70. -/
theorem conflict_literal_age : GenuineConflict goesOnLiteral endsAt70 :=
  ⟨⟨true, .age⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, .expiry⟩) rfl (fun h => by cases h))
      (not_moreSpecific_of (t := ⟨false, .age⟩) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control, the reading not taken: a chief prosecutor is dismissed. -/
theorem conflict_literal_dismissed : GenuineConflict goesOnLiteral barred :=
  ⟨⟨true, .dismissed⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, .expiry⟩) rfl (fun h => by cases h))
      (not_moreSpecific_of (t := ⟨false, .dismissed⟩) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2363
