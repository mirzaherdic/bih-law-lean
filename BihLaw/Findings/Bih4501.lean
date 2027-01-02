import BihLaw.Findings.Bih4500

/-!
# BIH-4501: device for measuring prothrombin time after the implant of a heart valve, a right up to 26, over 26 as funds allow (Kanton Sarajevo, Uredba 22/20 čl. 63a st. 1 i 2) vs no different treatment by age in health care (state Zakon o zabrani diskriminacije čl. 2, 3, 6)

Formalized in MH-3810. The result rests on the two open terms of čl. 5 of the state law and on what 'različito postupanje' compares.

**What the decree orders.** St. 1: up to 26 the device 'odobrava se'. St. 2: over 26 the devices 'se obezbjeđuju u skladu sa Listom, a konačnu odluku donosi Komisija iz člana 7. stav (2) Uredbe u zavisnosti od raspoloživih finansijskih sredstava'.
So the institute must decide the two claims on two footings: one as a right, the other by a choice of the Commission that depends on money. That order has no way out: 'konačnu odluku donosi Komisija' leaves the institute no power to treat the older
person's claim as a right.

**The footing is itself treatment.** ZZD čl. 2 st. 1 names 'svako … ograničavanje ili davanje prednosti'; čl. 3 st. 1 is met when a person 'je bila ili bi mogla biti dovedena u nepovoljniji položaj'. The worse chance is enough; no refusal is needed. So the main
theorem compares the footings.

**The other reading: only the result counts.** Then the Commission, which may approve the older person's claim while there is money, can treat both alike, and with no money both wait (čl. 2 st. 2). Only where two claims are decided together and the money covers one
device does the decree send it to the younger person (`no_collision_by_result`, `collision_by_result_on_last_device`).

**The List (E 10)** gives the indication 'Kod ugrađenog srčanog zalistka' and has periods of use for persons up to and over 65: the need is the same at every age.

**Priority** and **ZZD čl. 5**: as in BIH-4500.

**Modelling choices.** Age in completed years, 'do 26' as under 26 and 'preko 26' as the rest; the witnesses are 25 and 27.
-/

namespace BihLaw.Findings.Bih4501

open BihLaw BihLaw.Findings.Bih3398 BihLaw.Findings.Bih4500

/-- Two insured persons alike but for their age, who both claim the device. -/
structure TwoPatients where
  /-- completed years of the first claimant -/
  firstAge : Nat
  secondAge : Nat
  /-- 'kojima je izvršena ugradnja srčanih zalistaka', with the proposal the List asks for; insured as čl. 6 wants; the device registered (st. 3) -/
  valve : Bool
  /-- for how many more devices there is money when the two claims are decided (čl. 2 st. 2, čl. 63a st. 2) -/
  payable : Nat
  deriving Repr

/-- How a claim is decided. -/
inductive Footing where
  /-- st. 1: 'odobrava se' -/
  | asOfRight
  /-- st. 2: by the Commission, 'u zavisnosti od raspoloživih finansijskih sredstava' -/
  | asFundsAllow
  deriving Repr, DecidableEq

structure Decided where
  first : Footing
  second : Footing
  deriving Repr

/-- The footing čl. 63a gives a claimant of this age. -/
def footing (age : Nat) : Footing := if age < 26 then .asOfRight else .asFundsAllow

/-- Čl. 63a st. 1 and 2. Condition: an implanted heart valve. Inserted by 42/22, in force 28 October 2022. -/
def twoFootings : Norm TwoPatients Decided :=
  { source := decreeSource "čl. 63a st. 1 i 2"
    enacted := 20221028
    scope := fun s => s.valve = true
    deontic := .duty fun s c => c.first = footing s.firstAge ∧ c.second = footing s.secondAge }

/-- ZZD čl. 2 st. 1 and 2, čl. 3 st. 1 ('bi mogla biti dovedena u nepovoljniji položaj … u sličnim situacijama'), čl. 6 tač. d. Condition: the same implant, so a similar situation; the two are alike but for age by the situation type. Both claims
are decided on the same footing. Exceptions: čl. 5, both sentences. -/
def sameFooting : Norm TwoPatients Decided :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 3 st. 1, čl. 6 tač. d"
    enacted := 20090805
    scope := fun s => s.valve = true
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoPatients).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoPatients).Holds s }]
    deontic := .duty fun _ c => c.first = c.second }

/-- 25 and 27 years old; money for ten more devices. -/
def witness : TwoPatients := { firstAge := 25, secondAge := 27, valve := true, payable := 10 }

/-- The witness in words: two insured persons, 25 and 27 years old, have the same implanted heart valve and the same therapy, and the same doctors propose the device to both. Čl. 63a has the younger one's claim approved as a right and the other's put to
the Commission, which decides by the money there is. The state law forbids the institute to put the older person in a worse position because of age, unless a court finds the difference justified or proportionate under čl. 5. -/
theorem conflict (h1 : ¬ (justified TwoPatients).Holds witness) (h2 : ¬ (proportionate TwoPatients).Holds witness) :
    GenuineConflict twoFootings sameFooting := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he hh
    simp only [sameFooting, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h1 hh
    · exact h2 hh
  · intro c ⟨⟨hf, hs⟩, heq⟩
    have heq' : c.first = c.second := heq
    have : footing 25 = footing 27 := hf.symm.trans (heq'.trans hs)
    exact absurd this (by decide)

/-! ## Controls -/

/-- If a court finds that čl. 5 excepts the age limit, nothing collides. -/
theorem no_collision_if_excepted (s : TwoPatients) (h : (justified TwoPatients).Holds s ∨ (proportionate TwoPatients).Holds s) :
    ¬ Collide twoFootings sameFooting s := by
  rcases h with h | h
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- Two claimants on the same side of 26 are treated alike. -/
theorem no_collision_same_side (s : TwoPatients) (h : footing s.firstAge = footing s.secondAge) : ¬ Collide twoFootings sameFooting s :=
  fun hc => hc.2.2 ⟨footing s.firstAge, footing s.secondAge⟩ ⟨⟨rfl, rfl⟩, h⟩

/-- How many devices are given. -/
def given (c : Pair) : Nat := c.favoured.toNat + c.other.toNat

/-- The reading not taken, čl. 63a by its result, for a claimant under 26 (`favoured`) and one over 26 (`other`): the younger one is given the device while there is money for one, and no more are given than the money covers; the Commission is
free to approve the other claim within it. -/
def byResult : Norm TwoPatients Pair :=
  { source := decreeSource "čl. 63a st. 1 i 2, čl. 2 st. 2"
    enacted := 20221028
    scope := fun s => s.valve = true
    deontic := .duty fun s c => (0 < s.payable → c.favoured = true) ∧ given c ≤ s.payable }

/-- By the result alone nothing collides where the money covers both devices or none. -/
theorem no_collision_by_result (s : TwoPatients) (h : s.payable ≠ 1) : ¬ Collide byResult (equalTreatment TwoPatients) s := by
  intro ⟨_, _, hc⟩
  by_cases h0 : s.payable = 0
  · exact hc ⟨false, false⟩ ⟨⟨fun k => absurd k (by omega), Nat.zero_le _⟩, rfl⟩
  · exact hc ⟨true, true⟩ ⟨⟨fun _ => rfl, show 2 ≤ s.payable by omega⟩, rfl⟩

/-- By the result alone the two norms still collide where the claims are decided together and the money covers one device. -/
theorem collision_by_result_on_last_device (s : TwoPatients) (hv : s.valve = true) (hp : s.payable = 1)
    (h1 : ¬ (justified TwoPatients).Holds s) (h2 : ¬ (proportionate TwoPatients).Holds s) : Collide byResult (equalTreatment TwoPatients) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hv, equal_applies h1 h2, ?_⟩
  intro c ⟨⟨hf, hn⟩, heq⟩
  have hfav : c.favoured = true := hf (by omega)
  have hoth : c.other = true := (show c.favoured = c.other from heq) ▸ hfav
  have : 2 ≤ s.payable := by simpa [given, hfav, hoth] using hn
  omega

end BihLaw.Findings.Bih4501
