import BihLaw.Defeasible

/-!
# BIH-1688, cross-check (MH-1510)

Written from the claim and the corpus text, before the first module was opened.

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini:

* čl. 233 st. 1: 'Novčanom kaznom u iznosu od 1.000,00 KM do 8.000,00 KM kaznit će se za prekršaj preduzeće ili drugo
  pravno lice ako: … 15) naredi ili dozvoli da njegovim vozilom upravlja lice koje nema pravo upravljati motornim vozilom
  ili nema pravo upravljati vozilom one kategorije u koju se ubraja vozilo (član 172.)';
* čl. 234 st. 1: 'Novčanom kaznom u iznosu od 500,00 KM do 5.000,00 KM kaznit će se za prekršaj preduzeće ili drugo
  pravno lice ako: … 16) upravlja vozilom, ili dozvoli, ili naredi da njegovim vozilom upravlja lice koje nema pravo
  upravljati motornim vozilom, ili nema pravo upravljati vozilom one kategorije u koju se ubraja vozilo (član 172. stav
  (3))';
* čl. 172 st. 5, the rule both punish: 'Vlasnik, odnosno nosilac prava raspolaganja vozilom ne smije dozvoliti da vozilom
  u saobraćaju na putu upravlja lice koje nema pravo upravljati tim vozilom, odnosno lice koje nema pravo upravljati
  kategorijom motornog vozila u koju se ubraja to vozilo …'.

**One misdemeanour.** The two points punish the same offender for the same act in breach of the same rule, so both
ranges bound the one fine (`docs/method/conflicts.md`, "Two fine ranges for one act"; state Zakon o prekršajima čl. 21
joins fines only for 'više prekršaja'). If they were two, nothing would collide (`no_collision_if_two`).

**Readings.**

* 'upravlja vozilom' in tač. 16 is a different fact from ordering or allowing another to drive, and is compared
  separately. The alternative the points share has equal conditions. Compared whole, tač. 15 would be the narrower
  point and prevail (`settled_if_whole`).
* 'član 172. stav (3)' in tač. 16: st. 3 now lets a candidate drive with an instructor and forbids an owner nothing;
  the owner's ban is st. 5. The reference is read as one to that ban. Read as limiting tač. 16 to candidates, tač. 16
  would be the narrower and prevail (`settled_if_candidates_only`).
-/

namespace BihLaw.Findings.Bih1688CrossCheck

open BihLaw

/-- The right the person at the wheel lacks. -/
inductive Lacks where
  /-- 'nema pravo upravljati motornim vozilom' -/
  | anyMotorVehicle
  /-- 'nema pravo upravljati vozilom one kategorije u koju se ubraja vozilo' -/
  | thisCategory
  /-- the person has the right -/
  | nothing
  deriving DecidableEq, Repr

/-- An enterprise or other legal person and a motor vehicle in road traffic. -/
structure Case where
  /-- 'njegovim vozilom': its own vehicle. -/
  ownVehicle : Bool
  /-- 'naredi ili dozvoli' that another person drives it. -/
  ordersOrAllows : Bool
  /-- 'upravlja vozilom': the offender itself drives (only tač. 16 has it). -/
  drivesItself : Bool
  driverLacks : Lacks
  /-- The driver is a candidate preparing for the exam (čl. 172 st. 3). -/
  candidate : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26"
    article }

/-- The act both points describe: it orders or allows a person without the right to drive its vehicle. -/
def Lets (c : Case) : Prop :=
  c.ownVehicle = true ∧ c.ordersOrAllows = true ∧ c.driverLacks ≠ .nothing

/-- Čl. 233 st. 1 tač. 15; conduct is the fine in KM. -/
def point15 : Norm Case Nat :=
  { source := src "čl. 233 st. 1 tač. 15", scope := Lets
    deontic := .duty fun _ f => 1000 ≤ f ∧ f ≤ 8000 }

/-- Čl. 234 st. 1 tač. 16, the alternative 'dozvoli, ili naredi': a fine in its range is allowed. -/
def point16 : Norm Case Nat :=
  { source := src "čl. 234 st. 1 tač. 16", scope := Lets
    deontic := .permission fun _ f => 500 ≤ f ∧ f ≤ 5000 }

/-- A company lets a person without a licence drive its van. -/
def witness : Case := ⟨true, true, false, .anyMotorVehicle, false⟩

theorem witness_lets : Lets witness := ⟨rfl, rfl, by decide⟩

/-- A company lets a person without the right to drive use its vehicle. Tač. 16 allows a fine of 700 KM, which tač. 15
forbids. The conditions are equal and no clause orders the two points. -/
theorem conflict : GenuineConflict point15 point16 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl witness_lets, Norm.applies_of_no_exceptions rfl witness_lets,
      700, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other way round: tač. 15 allows 7.000 KM, above the ceiling of tač. 16. -/
theorem above_ceiling :
    (1000 ≤ 7000 ∧ 7000 ≤ 8000) ∧ ¬ (500 ≤ 7000 ∧ 7000 ≤ 5000) := by decide

/-- Control: two misdemeanours with a fine fixed for each (first, second) do not collide. -/
theorem no_collision_if_two (s : Case) :
    ¬ Deontic.Clash (.duty fun (_ : Case) (f : Nat × Nat) => 1000 ≤ f.1 ∧ f.1 ≤ 8000)
      (.duty fun (_ : Case) (f : Nat × Nat) => 500 ≤ f.2 ∧ f.2 ≤ 5000) s :=
  fun h => h (1000, 500) ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩

/-- Tač. 16 with 'upravlja vozilom' as part of one condition. -/
def point16Whole : Norm Case Nat :=
  { point16 with scope := fun c => Lets c ∨ (c.drivesItself = true ∧ c.driverLacks ≠ .nothing) }

/-- Control: compared whole, tač. 15 is strictly narrower and prevails. -/
theorem settled_if_whole : Settled point15 point16Whole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, ⟨true, false, true, .anyMotorVehicle, false⟩, Or.inr ⟨rfl, by decide⟩,
      fun h => absurd h.2.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Tač. 16 limited to candidates by its reference to čl. 172 st. 3. -/
def point16Candidates : Norm Case Nat :=
  { point16 with scope := fun c => Lets c ∧ c.candidate = true }

/-- Control: so limited, tač. 16 is strictly narrower and prevails. -/
theorem settled_if_candidates_only : Settled point16Candidates point15 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, witness, witness_lets, fun h => absurd h.2 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1688CrossCheck
