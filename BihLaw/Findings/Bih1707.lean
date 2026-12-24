import BihLaw.Defects

/-!
# BIH-1707 (rejected): the decision extending an alien's detention, 15 days before the detention expires

State Zakon o strancima (Službeni glasnik BiH 88/15, 34/21, 63/23). Examined in MH-1262.

* čl. 119 st. 8: "Rješenje o produženju nadzora i rješenje o izuzetnom produženju nadzora donose se 15 dana prije isteka prethodno određenog nadzora."
* čl. 119 st. 3: detention "na period najduže do 90 dana"; st. 4: "strancu se može produžiti nadzor svaki put najviše do 90 dana"; st. 5: "trajanje
  nadzora može se produžiti i na period duži od 180 dana".

**Reading.** St. 8 sets the day of a decision the Service *may* make ('može se produžiti', st. 4 and 5); no provision orders it to extend. Where
detention was ordered for fewer than 15 days, that day never comes: the Service cannot extend, and the detention ends with the term set (st. 1:
"najduže do roka određenog rješenjem"). Not extending breaches nothing. The rule limits a power; it is no duty that cannot be met. The Service also
chooses the first term itself, up to 90 days.
-/

namespace BihLaw.Findings.Bih1707

open BihLaw

/-- A detention in the immigration centre; days are counted from any fixed day. -/
structure Detention where
  ordered : Nat
  expiry : Nat
  deriving DecidableEq, Repr

/-- Whether an extension is compulsory. -/
inductive Reading where
  /-- 'može se produžiti' (st. 4, 5) -/
  | optional
  /-- not the text: the Service would have to extend while the grounds last -/
  | compulsory
  deriving DecidableEq, Repr

/-- Čl. 119 st. 8, second sentence. Conditions: a detention for a term of st. 3 or 4 (one to 90 days). Conduct: the day of the decision to extend, or no
decision. Compliant: a decision only while the detention it extends exists, and 15 days before its expiry. -/
def extendInTime (r : Reading) : Norm Detention (Option Nat) :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
        gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 119 st. 8" }
    enacted := 20151125
    scope := fun s => s.ordered < s.expiry ∧ s.expiry ≤ s.ordered + 90
    deontic := .duty fun s c =>
      (∀ d, c = some d → s.ordered ≤ d ∧ d + 15 = s.expiry) ∧ (r = .compulsory → c ≠ none) }

/-- The rejection: in every detention the rule covers, not extending complies. -/
theorem not_defect : ¬ ImpossibleDuty (extendInTime .optional) :=
  not_impossibleDuty_of_meetable (n := extendInTime .optional) rfl fun _ _ => by
    refine ⟨none, ?_, ?_⟩
    · intro _ h
      cases h
    · intro h
      cases h

/-- An extension itself is possible whenever the detention lasts at least 15 days, on either reading. -/
theorem can_extend (r : Reading) (s : Detention) (h : s.ordered + 15 ≤ s.expiry) :
    (∀ d, some (s.expiry - 15) = some d → s.ordered ≤ d ∧ d + 15 = s.expiry) ∧
      (r = .compulsory → some (s.expiry - 15) ≠ none) := by
  refine ⟨fun d hd => ?_, fun _ h => nomatch h⟩
  cases hd
  constructor <;> omega

/-- What the candidate needed: were the Service bound to extend, a detention of ten days would leave it no lawful day. -/
theorem impossible_if_compulsory : ImpossibleDuty (extendInTime .compulsory) := by
  refine (impossibleDuty_iff (n := extendInTime .compulsory) rfl).2
    ⟨⟨100, 110⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, ?_⟩
  intro c ⟨h1, h2⟩
  cases c with
  | none => exact h2 rfl rfl
  | some d =>
    have h := h1 d rfl
    have ha : 100 ≤ d := h.1
    have hb : d + 15 = 110 := h.2
    omega

end BihLaw.Findings.Bih1707
