import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2384: an electricity undertaking that does not meet the technical and operating conditions of čl. 35 st. 1 tač. d: fined 20.000–60.000 KM (FBiH Zakon o električnoj energiji čl. 162 st. 1 tač. d) vs 5.000–20.000 KM (čl. 163 st. 1 tač. b)

Zakon o električnoj energiji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 60/23). Formalized in MH-1801, the shape of
BIH-0096 and BIH-1210.

* Čl. 162 st. 1: 'Novčanom kaznom od 20.000 KM do 60.000 KM kaznit će se za prekršaj elektroenergetski subjekt kao pravno lice ako: … d) ne
  zadovoljava tehničke i pogonske uslove definisane tehničkim propisima i standardima, uključujući vođenje pogonske i tehničke dokumentacije
  (član 35. stav (1) tačka d))'.
* Čl. 163 st. 1: 'Novčanom kaznom od 5.000 KM do 20.000 KM kaznit će se za prekršaj elektroenergetski subjekt kao pravno lice ako: … b)' and
  then the same words with the same reference.

Modelling choices.
* Conduct: the fine imposed on the legal person, in KM.
* **One offence.** The two items name the same offender, describe the same omission in the same words and cite the same duty. FBiH Zakon o
  prekršajima (63/14, 19/25) čl. 24 has a fine fixed for each misdemeanour where one act is several; here one breach of one rule is described
  twice (`docs/method/conflicts.md`, 'Two fine ranges for one act'). If they were two, nothing would collide (`no_collision_if_two`).
* A range bounds the court and leaves the amount within it to the court: čl. 162 is written as the permission to fine within its range, čl. 163
  as the duty to stay within its own. Read as two duties only, the ranges meet in the single amount of 20.000 KM (`ranges_meet_once`).
* Čl. 19 of the Zakon o prekršajima lets a fine go below a minimum in mitigating circumstances; the witness is a fine above the ceiling of
  čl. 163, which that article does not touch.
* St. 2 of both articles (the responsible person: 3.000–9.000 KM and 2.000–6.000 KM) repeats the defect. Čl. 163 st. 3 (craftsmen and natural
  persons) has no counterpart in čl. 162 and is outside the situation.
* Čl. 166: neither item is among those given to the Regulatory Commission, so the same bodies prosecute both.
* Priority: one act, one enactment, the same conditions, no clause that orders the articles (`unsettled_within_act`).
-/

namespace BihLaw.Findings.Bih2384

open BihLaw

/-- An offender before the misdemeanour court. -/
structure Case where
  /-- an electricity undertaking that is a legal person ('elektroenergetski subjekt kao pravno lice') -/
  undertakingLegalPerson : Bool
  /-- it produces electricity, so that čl. 35 binds it ('Proizvođač električne energije ima obavezu da') -/
  producer : Bool
  /-- it does not meet the technical and operating conditions, the keeping of the documentation included (čl. 35 st. 1 tač. d) -/
  conditionsNotMet : Bool
  deriving Repr

/-- Conduct: the fine imposed on the legal person, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- The offence both items describe. -/
def Offence (s : Case) : Prop :=
  s.undertakingLegalPerson = true ∧ s.producer = true ∧ s.conditionsNotMet = true

/-- Čl. 162 st. 1 tač. d (quoted above). Conditions encoded: an electricity undertaking as a legal person, a producer (čl. 35 st. 1), that
does not meet the conditions of čl. 35 st. 1 tač. d. Allowed: any fine from 20.000 to 60.000 KM. -/
def range162 : Norm Case FineKM :=
  { source := src "čl. 162 st. 1 tač. d"
    scope := Offence
    deontic := .permission fun _ c => 20000 ≤ c ∧ c ≤ 60000 }

/-- Čl. 163 st. 1 tač. b (quoted above). The same conditions. Compliant: a fine from 5.000 to 20.000 KM. -/
def range163 : Norm Case FineKM :=
  { source := src "čl. 163 st. 1 tač. b"
    scope := Offence
    deontic := .duty fun _ c => 5000 ≤ c ∧ c ≤ 20000 }

/-- Witness: a company that runs a hydropower plant does not keep its operating documentation. -/
def witness : Case := { undertakingLegalPerson := true, producer := true, conditionsNotMet := true }

theorem collide : Collide range162 range163 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨40000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- A company that runs a hydropower plant does not keep its operating documentation. Both items describe that offence. A fine of 40.000 KM,
which čl. 162 lets the court impose, is above the 20.000 KM of čl. 163. One act, the same conditions, no clause on priority: genuine. -/
theorem conflict : GenuineConflict range162 range163 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: a producer that meets the conditions falls under neither item. -/
theorem no_collision_conditions_met : ¬ Collide range162 range163 { witness with conditionsNotMet := false } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-- Read as two duties, the ranges share exactly one amount. -/
theorem ranges_meet_once (c : Nat) :
    ((20000 ≤ c ∧ c ≤ 60000) ∧ (5000 ≤ c ∧ c ≤ 20000)) ↔ c = 20000 := by omega

/-! ## The reading not taken: two misdemeanours -/

/-- One fine for each misdemeanour (Zakon o prekršajima čl. 24): the first under čl. 162, the second under čl. 163. -/
def each162 : Norm Case (FineKM × FineKM) :=
  { source := src "čl. 162 st. 1 tač. d", scope := Offence, deontic := .permission fun _ c => 20000 ≤ c.1 ∧ c.1 ≤ 60000 ∧ 5000 ≤ c.2 ∧ c.2 ≤ 20000 }

def each163 : Norm Case (FineKM × FineKM) :=
  { source := src "čl. 163 st. 1 tač. b", scope := Offence, deontic := .duty fun _ c => 5000 ≤ c.2 ∧ c.2 ≤ 20000 }

/-- If the items were two misdemeanours, each range would bound its own fine and nothing would collide. -/
theorem no_collision_if_two (s : Case) : ¬ Collide each162 each163 s := by
  intro ⟨_, _, c, hp, hn⟩
  exact hn ⟨hp.2.2.1, hp.2.2.2⟩

end BihLaw.Findings.Bih2384
