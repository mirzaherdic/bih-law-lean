import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3112: citizenship ends on the day the ruling is served (Zakon o državljanstvu RS čl. 27 st. 1) vs the decision enters into force 60 days after delivery to the Ministry of Civil Affairs (čl. 33 st. 1)

Formalized in MH-2162 after its twins BIH-1952 (FBiH) and BIH-2320 (state). Zakon o državljanstvu Republike Srpske (59/14).

* Čl. 27 st. 1: 'Državljanstvo prestaje danom dostavljanja rješenja o prestanku državljanstva Republike Srpske licu na koje se rješenje odnosi.' St. 2:
  where the residence is unknown or cannot be established, on the day of publication instead.
* Čl. 33 st. 1: 'Sve odluke o sticanju, odnosno prestanku državljanstva Republike Srpske, osim odluka iz čl. 6, 7, 8, 9, 10, 29, 30, 37, 38. i 39. ovog
  zakona, obavezno se dostavljaju Ministarstvu civilnih poslova Bosne i Hercegovine u roku od 21 dan od dana njihovog donošenja i te odluke stupaju
  na snagu 60 dana nakon dostavljanja Ministarstvu civilnih poslova Bosne i Hercegovine.' St. 2: a decision contrary to the state law goes back.

**The same rulings.** Čl. 33 takes in every decision on the end of citizenship but those on a change of entity (čl. 29, 30), so release, renunciation,
withdrawal and the end under an agreement (čl. 19), the rulings čl. 27 speaks of. Čl. 23 st. 2 says for renunciation too that it ends when the
ruling is served. Unlike in the FBiH law, no ground is left to čl. 27 alone.

**What čl. 33 says of the end.** A decision that has not entered into force ends nothing: an inference from 'stupaju na snagu'. The review of st. 2
would otherwise come after the person has lost the citizenship.

**No rule orders the ruling to be served late.** If it is served only once in force, nothing collides (`no_collision_if_served_in_force`).

**Priority.** One act, no clause between the two. The conditions cross: čl. 27 also covers a served ruling not yet delivered to the Ministry, čl. 33
also acquisition and rulings not yet served. Rulings that end citizenship, served and delivered, fall under both alike, and nothing orders the
articles there either (`conflict_same_rulings`). Only if čl. 33 is cut down to served rulings and čl. 27 is not cut down to delivered ones does
čl. 33 look narrower (`settled_if_only_served`); but delivery is no special case, since čl. 33 orders it for every such ruling.

Modelling choices.
* Days are counted from any fixed day. Conduct: the day from which the authorities treat the person's citizenship as changed.
-/

namespace BihLaw.Findings.Bih3112

open BihLaw

/-- What a ruling on citizenship of Republika Srpska decides. -/
inductive Matter where
  /-- acquisition under čl. 11 to 17 and 28 -/
  | acquisition
  /-- acquisition under čl. 6 to 10 and 37 to 39, and changes of entity citizenship (čl. 29, 30): outside čl. 33 -/
  | exempt
  /-- release, čl. 20, 22 -/
  | release
  /-- renunciation, čl. 23, 24 -/
  | renunciation
  /-- withdrawal, čl. 26 -/
  | withdrawal
  /-- the end under an international agreement, čl. 19 tač. g -/
  | agreement
  deriving DecidableEq, Repr

/-- A ruling on the end of citizenship. -/
def Matter.Ends (m : Matter) : Prop := m ≠ .acquisition ∧ m ≠ .exempt

structure Ruling where
  matter : Matter
  /-- The person's residence is known (otherwise čl. 27 st. 2). -/
  residenceKnown : Bool
  /-- The day it was served on the person, if it was. -/
  served : Option Nat
  /-- The day it was delivered to the Ministry of Civil Affairs, if it was. -/
  toMinistry : Option Nat
  /-- That Ministry returned it as contrary to the state law (čl. 33 st. 2). -/
  sentBack : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

/-- Čl. 27 st. 1 (quoted above) for the rulings in `among`. Conditions encoded: a ruling on the end of citizenship; the residence is known; it was
served. Compliant: citizenship ends on the day of service. -/
def endOnServiceAmong (among : Ruling → Prop) : Norm Ruling Nat :=
  { source := law "čl. 27 st. 1"
    scope := fun r => (r.matter.Ends ∧ r.residenceKnown = true ∧ r.served.isSome = true) ∧ among r
    deontic := .duty fun r day => ∀ d, r.served = some d → day = d }

/-- Čl. 27 st. 1 as written. -/
def endOnService : Norm Ruling Nat := endOnServiceAmong fun _ => True

/-- Čl. 33 st. 1 (quoted above) for the rulings in `among`. Conditions encoded: any decision on acquisition or the end of citizenship but the listed
ones; it was delivered to the Ministry of Civil Affairs. Exception: it was returned (st. 2). Compliant: no effect before the 60 days have passed. -/
def inForceAmong (among : Ruling → Prop) : Norm Ruling Nat :=
  { source := law "čl. 33 st. 1"
    scope := fun r => (r.matter ≠ .exempt ∧ r.toMinistry.isSome = true) ∧ among r
    exceptions := [{ source := law "čl. 33 st. 2", holds := fun r => r.sentBack = true }]
    deontic := .duty fun r day => ∀ d, r.toMinistry = some d → d + 60 ≤ day }

/-- Čl. 33 st. 1 as written. -/
def inForce : Norm Ruling Nat := inForceAmong fun _ => True

/-- A release served on day 0 (1 March) and delivered to the Ministry of Civil Affairs on day 9 (10 March), not returned. -/
def releasedInMarch : Ruling := ⟨.release, true, some 0, some 9, false⟩

theorem collide {p q : Ruling → Prop} (hp : p releasedInMarch) (hq : q releasedInMarch) :
    Collide (endOnServiceAmong p) (inForceAmong q) releasedInMarch := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨⟨⟨by decide, by decide⟩, rfl, rfl⟩, hp⟩, ⟨⟨⟨by decide, rfl⟩, hq⟩, ?_⟩, ?_⟩
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'
  · intro day ⟨h₁, h₂⟩
    have e₁ := h₁ 0 rfl
    have e₂ := h₂ 9 rfl
    omega

/-- Witness: `releasedInMarch`. By čl. 27 the woman stopped being a citizen on 1 March; by čl. 33 the ruling has no force until 9 May, so in April she
still is one. -/
theorem conflict : GenuineConflict endOnService inForce :=
  ⟨releasedInMarch, collide trivial trivial,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.release, true, some 0, none, false⟩) ⟨⟨⟨by decide, by decide⟩, rfl, rfl⟩, trivial⟩
        fun h => Bool.noConfusion h.1.2)
      (not_moreSpecific_of (t := ⟨.release, true, none, some 0, false⟩) ⟨⟨by decide, rfl⟩, trivial⟩
        fun h => Bool.noConfusion h.1.2.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A ruling both articles reach: it ends citizenship, was served on a person of known residence and delivered to the Ministry. -/
def Both (r : Ruling) : Prop :=
  r.matter.Ends ∧ r.residenceKnown = true ∧ r.served.isSome = true ∧ r.toMinistry.isSome = true

/-- With only the rulings both articles reach compared, the conditions are equal and nothing orders the articles. -/
theorem conflict_same_rulings : GenuineConflict (endOnServiceAmong Both) (inForceAmong Both) :=
  have h : Both releasedInMarch := ⟨⟨by decide, by decide⟩, rfl, rfl, rfl⟩
  ⟨releasedInMarch, collide h h,
    unsettled_within_act rfl rfl
      (fun _ => ⟨fun ⟨_, hb⟩ => ⟨⟨hb.1.2, hb.2.2.2⟩, hb⟩, fun ⟨_, hb⟩ => ⟨⟨hb.1, hb.2.1, hb.2.2.1⟩, hb⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: čl. 33 cut down to rulings already served, čl. 27 left whole. Then čl. 33 is narrower, by the delivery alone. -/
theorem settled_if_only_served : Settled (inForceAmong Both) endOnService :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨⟨h.2.1, h.2.2.1, h.2.2.2.1⟩, trivial⟩,
      ⟨.release, true, some 0, none, false⟩, ⟨⟨⟨by decide, by decide⟩, rfl, rfl⟩, trivial⟩, fun h => Bool.noConfusion h.1.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: a ruling served only once it is in force meets both. -/
theorem no_collision_if_served_in_force (r : Ruling) (s d : Nat) (hs : r.served = some s) (hd : r.toMinistry = some d)
    (h : d + 60 ≤ s) : ¬ Collide endOnService inForce r := by
  intro ⟨_, _, hc⟩
  refine hc s ⟨fun x hx => ?_, fun x hx => ?_⟩
  · exact Option.some.inj (hs.symm.trans hx)
  · have : d = x := Option.some.inj (hd.symm.trans hx)
    omega

end BihLaw.Findings.Bih3112
