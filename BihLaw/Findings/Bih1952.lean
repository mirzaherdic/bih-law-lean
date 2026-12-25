import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1952: release from citizenship: it ends on the day the ruling is served (FBiH Zakon o državljanstvu čl. 25 st. 1) vs the ruling enters into force 60 days after delivery to the Ministry of Civil Affairs (čl. 36 st. 1)

Formalized in MH-1406. Zakon o državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* Čl. 25 st. 1: 'Državljanstvo Federacije prestaje danom uručenja (dostave) rješenja o prestanku državljanstva Federacije licu na koje se rješenje
  odnosi.' St. 2: where the person's residence is unknown, on the day of publication instead.
* Čl. 36 st. 1: 'Rješenja o sticanju državljanstva Federacije prema čl. 8., 9., 10., 11., 12. i 13., odnosno rješenja o prestanku državljanstva
  Federacije prema čl. 20. i 21. ovog zakona moraju se dostaviti Ministarstvu civilnih poslova u roku 21 dan od dana donošenja rješenja. Ta
  rješenja stupaju na snagu 60 dana nakon što se dostave Ministarstvu civilnih poslova.' St. 2: a ruling the Ministry finds contrary to the state
  law goes back for reconsideration.

**Čl. 25 governs release too.** Čl. 39 st. 4: the end of citizenship by release (čl. 16 tač. b) is entered 'kada se rješenje o prestanku
državljanstva uruči (dostavi) stranci prema članu 25.' So čl. 36 cannot be read as taking release out of čl. 25.

**No rule orders the ruling to be served late.** For acquisition the rulebook 85/16 čl. 60 st. 2 has it served after it enters into force; for release
(čl. 68 to 70) it says nothing. If it is served that late, nothing collides (`no_collision_if_served_in_force`).

**The state law does not settle it**: it has the same two rules (22/16, čl. 24 st. 1 and čl. 32 st. 2).

**Priority.** One act, no clause between the two. Their conditions cross: čl. 25 also governs renunciation and withdrawal, čl. 36 also rulings on
acquisition and rulings not yet served. Taking from čl. 36 only its part on release changes nothing (`conflict_release_part`).

Modelling choices.
* Days are counted from any fixed day. Conduct: the day from which the authorities treat the person's citizenship as changed.
* A ruling with no force changes no status, so čl. 36 asks that this day be no earlier than its entry into force.
-/

namespace BihLaw.Findings.Bih1952

open BihLaw

/-- What a ruling on citizenship of the Federation decides. -/
inductive Matter where
  /-- acquisition under čl. 8 to 13 -/
  | acquisition
  /-- release, čl. 20 and 21 -/
  | release
  /-- renunciation, čl. 18 -/
  | renunciation
  /-- withdrawal, čl. 23 -/
  | withdrawal
  deriving DecidableEq, Repr

structure Ruling where
  matter : Matter
  /-- The person's residence is known (otherwise čl. 25 st. 2). -/
  residenceKnown : Bool
  /-- The day it was served on the person, if it was. -/
  served : Option Nat
  /-- The day it was delivered to the Ministry of Civil Affairs, if it was. -/
  toMinistry : Option Nat
  /-- That Ministry sent it back for reconsideration (čl. 36 st. 2). -/
  sentBack : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

/-- Čl. 25 st. 1 (quoted above). Conditions encoded: a ruling on the end of citizenship; the residence is known; it was served. Compliant:
citizenship ends on the day of service. -/
def endOnService : Norm Ruling Nat :=
  { source := law "čl. 25 st. 1"
    scope := fun r => r.matter ≠ .acquisition ∧ r.residenceKnown = true ∧ r.served.isSome = true
    deontic := .duty fun r day => ∀ d, r.served = some d → day = d }

/-- Čl. 36 st. 1 (quoted above) for the rulings in `covered`. Conditions encoded: such a ruling; it was delivered to the Ministry of Civil
Affairs. Exception: it was sent back (st. 2). Compliant: it has no effect before the 60 days have passed. -/
def inForceWith (covered : Matter → Prop) : Norm Ruling Nat :=
  { source := law "čl. 36 st. 1"
    scope := fun r => covered r.matter ∧ r.toMinistry.isSome = true
    exceptions := [{ source := law "čl. 36 st. 2", holds := fun r => r.sentBack = true }]
    deontic := .duty fun r day => ∀ d, r.toMinistry = some d → d + 60 ≤ day }

/-- Čl. 36 st. 1 as written: acquisition under čl. 8 to 13 and release under čl. 20 and 21. -/
def inForce : Norm Ruling Nat := inForceWith fun m => m = .acquisition ∨ m = .release

/-- A release served on day 0 (1 March) and delivered to the Ministry of Civil Affairs on day 9 (10 March), not sent back. -/
def releasedInMarch : Ruling := ⟨.release, true, some 0, some 9, false⟩

theorem collide (covered : Matter → Prop) (h : covered .release) :
    Collide endOnService (inForceWith covered) releasedInMarch := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩, ⟨⟨h, rfl⟩, ?_⟩, ?_⟩
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'
  · intro day ⟨h₁, h₂⟩
    have e₁ := h₁ 0 rfl
    have e₂ := h₂ 9 rfl
    omega

/-- Neither rule is narrower: a served renunciation is outside čl. 36, a release not yet served outside čl. 25. -/
theorem unsettled (covered : Matter → Prop) (h : covered .release) (hr : ¬ covered .renunciation) :
    ¬ Settled endOnService (inForceWith covered) ∧ ¬ Settled (inForceWith covered) endOnService :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.renunciation, true, some 0, some 0, false⟩) ⟨by decide, rfl, rfl⟩ fun hs => hr hs.1)
    (not_moreSpecific_of (t := ⟨.release, true, none, some 0, false⟩) ⟨h, rfl⟩ fun hs => Bool.noConfusion hs.2.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Witness: `releasedInMarch`. By čl. 25 the woman stopped being a citizen on 1 March; by čl. 36 the ruling has no force until 9 May, so in
April she still is one. -/
theorem conflict : GenuineConflict endOnService inForce :=
  ⟨releasedInMarch, collide _ (Or.inr rfl), unsettled _ (Or.inr rfl) (by intro h; cases h <;> contradiction)⟩

/-- The same with čl. 36 cut down to its part on release. -/
theorem conflict_release_part : GenuineConflict endOnService (inForceWith fun m => m = .release) :=
  ⟨releasedInMarch, collide _ rfl, unsettled _ rfl (by decide)⟩

/-- Control: a ruling served only once it is in force meets both. -/
theorem no_collision_if_served_in_force (r : Ruling) (s d : Nat) (hs : r.served = some s) (hd : r.toMinistry = some d)
    (h : d + 60 ≤ s) : ¬ Collide endOnService inForce r := by
  intro ⟨_, _, hc⟩
  refine hc s ⟨fun x hx => ?_, fun x hx => ?_⟩
  · exact Option.some.inj (hs.symm.trans hx)
  · have : d = x := Option.some.inj (hd.symm.trans hx)
    omega

end BihLaw.Findings.Bih1952
