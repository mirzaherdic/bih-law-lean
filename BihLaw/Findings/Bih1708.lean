import BihLaw.Defeasible

/-!
# BIH-1708 (rejected): priority in work permits for aliens on family reunification vs work only on the permit on which residence was approved

State Zakon o strancima (Službeni glasnik BiH 88/15, 34/21, 63/23). Examined in MH-1262.

* čl. 64 st. 5: "Prednost pri izdavanju radnih dozvola imaju stranci koji već imaju odobren privremeni boravak u BiH po osnovu spajanja porodice sa
  strancem s odobrenim privremenim boravkom u BiH."
* čl. 67 st. 2: "Stranac može raditi u BiH samo na osnovu one radne dozvole na osnovu koje mu je odobren privremeni boravak."
* čl. 6 tač. f: a work permit is a permit "kojom se dozvoljava plaćeni rad stranca u BiH".

**Readings.**
* `issuing`: čl. 64, 'Kvota radnih dozvola', orders the applicants for the permits of the quota (st. 4: extensions first, then new employment;
  st. 5: these aliens first). It speaks of issuing, not of work. The alien who gets the permit still needs residence on it before working (čl. 67 st. 1
  and 2), for which čl. 50 st. 7 opens a separate application after three years. Where the act lets family members work on their residence, it says so
  (čl. 50 st. 8 and 9, čl. 78 st. 1 tač. c). Nothing collides.
* `working`: with čl. 6 tač. f, the permit issued under čl. 64 st. 5 itself allows the work. Then the rule covers only aliens on family
  reunification among all holders of a permit, and is special to čl. 67 st. 2.

If čl. 67 binds only aliens who reside on a permit, it does not reach these aliens at all. On no reading is there a genuine conflict. That the
priority helps few before the three years pass (čl. 48 st. 5, čl. 67 st. 6) is a weakness of the rule, no contradiction.
-/

namespace BihLaw.Findings.Bih1708

open BihLaw

/-- An alien to whom a work permit is issued, or not. -/
structure Alien where
  workPermit : Bool
  /-- temporary residence for reunification with an alien who has temporary residence -/
  familyReunification : Bool
  /-- residence approved on the basis of that permit -/
  residenceOnPermit : Bool
  deriving DecidableEq, Repr

inductive Step where
  /-- the permit is issued to this alien before others -/
  | issuedFirst
  /-- the alien works on it -/
  | work
  deriving DecidableEq, Repr

inductive Reading where
  | issuing
  | working
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

/-- Čl. 64 st. 5. Conditions: a permit is issued, to an alien on family reunification. Allowed: being served first; on `.working` also the work. -/
def priority (r : Reading) : Norm Alien Step :=
  { source := src "čl. 64 st. 5"
    enacted := 20151125
    scope := fun s => s.workPermit = true ∧ s.familyReunification = true
    deontic := .permission fun _ c => c = .issuedFirst ∨ (r = .working ∧ c = .work) }

/-- Čl. 67 st. 2, read for every alien with a work permit ('Stranac'). Compliant: work only if residence was approved on that permit. -/
def onlyOnThatPermit : Norm Alien Step :=
  { source := src "čl. 67 st. 2"
    enacted := 20151125
    scope := fun s => s.workPermit = true
    deontic := .duty fun s c => c = .work → s.residenceOnPermit = true }

/-- On the words of čl. 64 st. 5 nothing collides. -/
theorem no_collision_issuing (s : Alien) : ¬ Collide (priority .issuing) onlyOnThatPermit s := by
  intro ⟨_, _, c, hc, hn⟩
  rcases hc with hc | hc
  · exact hn fun h => by rw [hc] at h; exact Step.noConfusion h
  · exact Reading.noConfusion hc.1

/-- On the wider reading the two collide for a spouse on family reunification … -/
theorem collide_working : Collide (priority .working) onlyOnThatPermit ⟨true, true, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .work, Or.inr ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩

/-- … but čl. 64 st. 5 is then the special rule. -/
theorem settled_working : Settled (priority .working) onlyOnThatPermit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, false, false⟩, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection: no genuine conflict on either reading. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict (priority r) onlyOnThatPermit := by
  intro ⟨s, h⟩
  cases r with
  | issuing => exact no_collision_issuing s h.1
  | working => exact not_genuine_of_settled (Or.inl settled_working) h

end BihLaw.Findings.Bih1708
