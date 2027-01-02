import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2877 (rejected): fine on a legal person for cruelty to an animal: 3.000 to 15.000 KM (FBiH Zakon o veterinarstvu čl. 144 st. 1 tač. 30, čl. 78 st. 1) vs 200 to 200.000 KM (state Zakon o zaštiti i dobrobiti životinja čl. 42 st. 1 tač. a, čl. 3)

Formalized in MH-2015. "ZVF": Službene novine Federacije BiH 46/00. "ZDŽ": Službeni glasnik BiH 25/09, 9/18.

* ZVF čl. 144 st. 1 tač. 30: 'Novčanom kaznom u iznosu od 3.000 do 15.000 KM kaznit će se za prekršaj pravno lice ako: … čini bilo koju radnju suprotno članu 78. ovog zakona'; čl. 78 st. 1: 'Zabranjeno
  je zlostavljati i mučiti životinje tokom uzgoja, držanja, korištenja, radne upotrebe, ili posebnih oblika školovanja (dresure).'
* ZDŽ čl. 42 st. 1: 'Novčanom kaznom u iznosu od 200,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ako: a) obavlja radnje iz člana 3. ovog zakona'; čl. 3: 'Zabranjeno je životinju bez opravdanog
  razloga ubiti, nanositi joj bol, patnju i štetu, mučiti je …'

**Why nothing collides.** One beating breaks two laws of two lawmakers, so it is two misdemeanours, and each range bounds the fine fixed for its own:
* FBiH Zakon o prekršajima (63/14, 19/25) čl. 12 st. 1 names the laws of BiH, of the Federation and of the cantons, and st. 3 lets each body prescribe fines 'samo za povrede propisa koje oni donose'.
* State Zakon o prekršajima (41/07 to 65/20) čl. 1 and 4: state misdemeanours are those laid down by laws of BiH and decisions of the Council of Ministers; čl. 8 st. 1: for them the courts apply the penal provisions of the law of BiH.
* Both laws (state čl. 21, FBiH čl. 24): where one act is several misdemeanours, 'novčana kazna utvrdit će se za svaki pojedini prekršaj', and a single fine is imposed from them, higher than each and not above their sum.
So 50.000 KM for the state misdemeanour and 5.000 KM for the federal one honour both (`honours_all`). Decided as BIH-0887 (canton and Federation). An inference: no article says in so many words that a state and a federal misdemeanour
can be joined. Were they tried apart, each court would fine in its own range; were one to absorb the other, or a second trial be barred, only one range would be applied. Neither makes one fine answer to both.

**The reading not taken**: one misdemeanour, one fine, two ranges. Then the state law allows 50.000 KM, which the federal law forbids, and two legal orders leave it unsettled (`conflict_if_one_misdemeanour`).
Fines below the lowest amount in mitigating circumstances only widen what a court may do and are left out.
-/

namespace BihLaw.Findings.Bih2877

/-- A legal person that keeps or uses animals, before the misdemeanour court in the Federation. -/
structure Case where
  /-- It torments an animal (both laws). -/
  torments : Bool
  /-- While raising, keeping, using, working or training it (ZVF čl. 78 st. 1). -/
  duringUse : Bool
  /-- 'Opravdan razlog' (ZDŽ čl. 3). -/
  justified : Bool
  deriving DecidableEq, Repr

/-- The fines in KM: fixed for each misdemeanour, and the single one imposed. -/
structure Decision where
  federalFine : Nat
  stateFine : Nat
  single : Nat
  deriving DecidableEq, Repr

def zvf : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu", gazette := "Službene novine Federacije BiH 46/00", article := "čl. 144 st. 1 tač. 30" }

def zdz : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja", gazette := "Službeni glasnik BiH 25/09, 9/18", article := "čl. 42 st. 1 tač. a" }

def federalScope (c : Case) : Prop := c.torments = true ∧ c.duringUse = true
def stateScope (c : Case) : Prop := c.torments = true ∧ c.justified = false

/-- ZVF čl. 144 st. 1 tač. 30 with čl. 78 st. 1 (quoted above): bounds the fine fixed for the federal misdemeanour. -/
def federal : Norm Case Decision :=
  { source := zvf, enacted := 20001110, scope := federalScope
    deontic := .duty fun _ d => 3000 ≤ d.federalFine ∧ d.federalFine ≤ 15000 }

/-- ZDŽ čl. 42 st. 1 tač. a with čl. 3 (quoted above): the fines the court may fix for the state misdemeanour. -/
def state : Norm Case Decision :=
  { source := zdz, enacted := 20090408, scope := stateScope
    deontic := .duty fun _ d => 200 ≤ d.stateFine ∧ d.stateFine ≤ 200000 }

/-- State Zakon o prekršajima čl. 21 st. 2, FBiH čl. 24 st. 2. -/
def Decision.concurrence (d : Decision) : Prop :=
  d.federalFine < d.single ∧ d.stateFine < d.single ∧ d.single ≤ d.federalFine + d.stateFine

def lawful : Decision := { federalFine := 5000, stateFine := 50000, single := 52000 }

/-- One decision honours both ranges and the rule on several misdemeanours, with a state fine far above the federal range. -/
theorem honours_all : (3000 ≤ lawful.federalFine ∧ lawful.federalFine ≤ 15000) ∧ (200 ≤ lawful.stateFine ∧ lawful.stateFine ≤ 200000) ∧ lawful.concurrence := by
  simp [lawful, Decision.concurrence]

theorem no_collision (c : Case) : ¬ Collide federal state c :=
  fun h => h.2.2 lawful ⟨honours_all.1, honours_all.2.1⟩

/-- Nor does the state range, read as what the court **may** fix, allow anything the federal range forbids: every fine fixed for the state misdemeanour goes with a lawful federal one. -/
theorem every_state_fine_possible (n : Nat) (h : 200 ≤ n ∧ n ≤ 200000) :
    ∃ d : Decision, d.stateFine = n ∧ (3000 ≤ d.federalFine ∧ d.federalFine ≤ 15000) ∧ (200 ≤ d.stateFine ∧ d.stateFine ≤ 200000) ∧ d.concurrence :=
  ⟨{ federalFine := 3000, stateFine := n, single := n + 3000 }, rfl, by simp, h, by simp [Decision.concurrence]; omega⟩

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict federal state :=
  fun ⟨c, h, _⟩ => no_collision c h

/-! ## Control: one misdemeanour -/

def federalOne : Norm Case Nat :=
  { source := zvf, enacted := 20001110, scope := federalScope, deontic := .duty fun _ n => 3000 ≤ n ∧ n ≤ 15000 }

def stateOne : Norm Case Nat :=
  { source := zdz, enacted := 20090408, scope := stateScope, deontic := .permission fun _ n => 200 ≤ n ∧ n ≤ 200000 }

/-- A riding school that beats its horses in training. -/
def ridingSchool : Case := { torments := true, duringUse := true, justified := false }

/-- The reading not taken: were it one misdemeanour with one fine, the state law would allow 50.000 KM and the federal law forbid it. -/
theorem conflict_if_one_misdemeanour : GenuineConflict federalOne stateOne :=
  ⟨ridingSchool, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 50000, ⟨by decide, by decide⟩,
      fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

end BihLaw.Findings.Bih2877
