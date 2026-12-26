import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2320: release from citizenship: citizenship of BiH ends on the day the ruling is served (Zakon o državljanstvu BiH čl. 24 st. 1) vs the entity's decision enters into force two months after it is sent to the Ministry (čl. 32 st. 2)

Formalized in MH-1757 after its FBiH twin BIH-1952. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16).

* Čl. 24 st. 1: 'Državljanstvo BiH prestaje otpustom, odricanjem ili oduzimanjem, danom dostavljanja rješenja o prestanku državljanstva BiH licu na
  koje se ono odnosi.' St. 2: where the person's residence is unknown, on the day of publication instead.
* Čl. 31 st. 2: decisions under čl. 9 to 14, 21 and 22 (among others) 'donose kompetentne vlasti entiteta'. Čl. 32 st. 1: they must be sent to the
  Ministry of Civil Affairs within three weeks of being made.
* Čl. 32 st. 2: 'Odluka kompetentne vlasti entiteta stupa na snagu dva mjeseca nakon slanja Ministarstvu, ukoliko Ministarstvo ne odredi da nisu
  ispunjeni uslovi iz čl. 9., 10., 11., 12., 13., 14., 21. i 22. U tom slučaju nadležni moraju uputiti slučaj kompetentnoj vlasti entiteta radi
  ponovnog razmatranja.'

**Čl. 24 governs release too.** It names it first ('otpustom'), and only the entities decide on release (čl. 31 st. 2, čl. 21 and 22). So čl. 32
cannot be read as taking release out of čl. 24.

**No rule orders the ruling to be served late.** If it is served only once in force, nothing collides (`no_collision_if_served_in_force`).

**Priority.** One act, no clause between the two. Their conditions cross: čl. 24 also governs renunciation and withdrawal, which the Ministry
decides, čl. 32 also acquisition and rulings not yet served. Taking from čl. 32 only its part on release changes nothing
(`conflict_release_part`).

Modelling choices.
* Days are counted from any fixed day. Conduct: the day from which the authorities treat the person's citizenship as changed.
* A ruling with no force changes no status, so čl. 32 asks that this day be no earlier than its entry into force.
* Two months are 59 to 62 days. The model asks only for 59, the least they can be, so it never asks more than the article.
-/

namespace BihLaw.Findings.Bih2320

open BihLaw

/-- What a ruling on citizenship of BiH decides. -/
inductive Matter where
  /-- acquisition under čl. 9 to 14 -/
  | acquisition
  /-- release, čl. 21 and 22, decided by the entity -/
  | release
  /-- renunciation, čl. 19 -/
  | renunciation
  /-- withdrawal, čl. 23 -/
  | withdrawal
  deriving DecidableEq, Repr

structure Ruling where
  matter : Matter
  /-- The person's residence is known (otherwise čl. 24 st. 2). -/
  residenceKnown : Bool
  /-- The day it was served on the person, if it was. -/
  served : Option Nat
  /-- The day it was sent to the Ministry of Civil Affairs, if it was. -/
  toMinistry : Option Nat
  /-- That Ministry found the conditions not met and it went back for reconsideration (čl. 32 st. 2). -/
  sentBack : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- Čl. 24 st. 1 (quoted above). Conditions encoded: a ruling on the end of citizenship; the residence is known; it was served. Compliant:
citizenship ends on the day of service. -/
def endOnService : Norm Ruling Nat :=
  { source := law "čl. 24 st. 1"
    scope := fun r => r.matter ≠ .acquisition ∧ r.residenceKnown = true ∧ r.served.isSome = true
    deontic := .duty fun r day => ∀ d, r.served = some d → day = d }

/-- Čl. 32 st. 2 (quoted above) for the rulings in `covered`. Conditions encoded: such a ruling; it was sent to the Ministry of Civil
Affairs. Exception: the Ministry found the conditions not met (same paragraph). Compliant: it has no effect before two months have passed. -/
def inForceWith (covered : Matter → Prop) : Norm Ruling Nat :=
  { source := law "čl. 32 st. 2"
    scope := fun r => covered r.matter ∧ r.toMinistry.isSome = true
    exceptions := [{ source := law "čl. 32 st. 2", holds := fun r => r.sentBack = true }]
    deontic := .duty fun r day => ∀ d, r.toMinistry = some d → d + 59 ≤ day }

/-- Čl. 32 st. 2 as written: acquisition under čl. 9 to 14 and release under čl. 21 and 22. -/
def inForce : Norm Ruling Nat := inForceWith fun m => m = .acquisition ∨ m = .release

/-- A release served on day 0 (1 March) and sent to the Ministry of Civil Affairs on day 9 (10 March), not sent back. -/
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

/-- Neither rule is narrower: a served renunciation is outside čl. 32, a release not yet served outside čl. 24. -/
theorem unsettled (covered : Matter → Prop) (h : covered .release) (hr : ¬ covered .renunciation) :
    ¬ Settled endOnService (inForceWith covered) ∧ ¬ Settled (inForceWith covered) endOnService :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.renunciation, true, some 0, some 0, false⟩) ⟨by decide, rfl, rfl⟩ fun hs => hr hs.1)
    (not_moreSpecific_of (t := ⟨.release, true, none, some 0, false⟩) ⟨h, rfl⟩ fun hs => Bool.noConfusion hs.2.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Witness: `releasedInMarch`. By čl. 24 the woman stopped being a citizen on 1 March; by čl. 32 the ruling has no force until 10 May, so in
April she still is one. -/
theorem conflict : GenuineConflict endOnService inForce :=
  ⟨releasedInMarch, collide _ (Or.inr rfl), unsettled _ (Or.inr rfl) (by intro h; cases h <;> contradiction)⟩

/-- The same with čl. 32 cut down to its part on release. -/
theorem conflict_release_part : GenuineConflict endOnService (inForceWith fun m => m = .release) :=
  ⟨releasedInMarch, collide _ rfl, unsettled _ rfl (by decide)⟩

/-- Control: a ruling served only once it is in force (62 days: the longest two months can be) meets both. -/
theorem no_collision_if_served_in_force (r : Ruling) (s d : Nat) (hs : r.served = some s) (hd : r.toMinistry = some d)
    (h : d + 62 ≤ s) : ¬ Collide endOnService inForce r := by
  intro ⟨_, _, hc⟩
  refine hc s ⟨fun x hx => ?_, fun x hx => ?_⟩
  · exact Option.some.inj (hs.symm.trans hx)
  · have : d = x := Option.some.inj (hd.symm.trans hx)
    omega

end BihLaw.Findings.Bih2320
