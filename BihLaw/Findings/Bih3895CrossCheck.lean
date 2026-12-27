import BihLaw.Defeasible

/-!
# BIH-3895, blind cross-check (MH-2611)

Independent second formalization, from the claim and the corpus text only. A joint-stock company reduces its capital. Čl. 163 has it
ask the Securities Commission within 30 days of the general meeting's decision, and has the Commission decide and enter the reduction
within 30 days of that request. Čl. 166 has the Commission enter it only with proof about the creditors, on a request made after the
creditors' 90 days (čl. 164 st. 2).
-/

namespace BihLaw.Findings.Bih3895CrossCheck

/-- Zakon o privrednim društvima, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o privrednim društvima"
    gazette := "Službene novine Federacije BiH 81/15, 75/21"
    article }

/-- A reduction of the capital of a joint-stock company that the general meeting has decided (čl. 161 st. 1) and for which the company
has filed the request of čl. 163 st. 1. Every reduction needs that request, so both articles speak of the same reductions. Days are
counted from the decision (day 0). -/
structure Situation where
  /-- the day of the request of čl. 163 st. 1 -/
  requestDay : Nat
  /-- the day of the second publication of the decision (čl. 161 st. 2); `none`: not published twice -/
  secondPublication : Option Nat
  /-- the last day of the creditors' 90 days (čl. 164 st. 2) -/
  creditorsEnd : Nat
  /-- the day the company files the auditor's report that it has no creditors (čl. 165 st. 1 a) or proof of an agreement with them on
  securing their claims; `none`: neither -/
  proofDay : Option Nat
  /-- shares are withdrawn under čl. 170 -/
  withdrawal : Bool
  /-- the reduction covers a loss (čl. 165 st. 1 b) -/
  coversLoss : Bool
  /-- at most 10% of the capital goes to the reserve fund for future losses (čl. 165 st. 1 c) -/
  toReserves : Bool

/-- What the Commission does: the day it decides on the request, whether it approves, and the day it enters the reduction. -/
structure Conduct where
  decided : Option Nat
  approved : Bool
  entered : Option Nat

/-- Done, and no later than `limit`. -/
def By (day : Option Nat) (limit : Nat) : Prop := ∃ d, day = some d ∧ d ≤ limit

/-- čl. 163 st. 2: 'osim u slučaju iz člana 170. ovog zakona'. -/
def withdrawalCase : Exception Situation := ⟨law "čl. 163 st. 2, čl. 170", fun s => s.withdrawal = true⟩

/-- čl. 165 st. 1 b, c: 'Odredbe člana 164. ovog zakona ne primjenjuju se'. The creditors then have no 90 days and no claim to security;
čl. 166 is taken not to ask for either. -/
def noCreditorProtection : Exception Situation :=
  ⟨law "čl. 165 st. 1 tač. b, c", fun s => s.coversLoss = true ∨ s.toReserves = true⟩

/-- čl. 163 st. 2: 'Komisija je dužna donijeti odluku o zahtjevu i upisati smanjenje osnovnog kapitala u Registar emitenata u roku 30
dana od dana podnošenja zahtjeva iz stava (1) ovog člana, osim u slučaju iz člana 170. ovog zakona.' Two acts, one time limit. -/
def enterWithin30 : Norm Situation Conduct where
  source := law "čl. 163 st. 2"
  scope _ := True
  exceptions := [withdrawalCase]
  deontic := .duty fun s c => By c.decided (s.requestDay + 30) ∧ By c.entered (s.requestDay + 30)

/-- čl. 166 st. 2: 'Komisija će upisati smanjenje … samo ako je odluka skupštine … objavljena u skladu sa članom 161. stav (2) … i ako
društvo podnese izvještaj revizora iz člana 165. … ili dokaz o sporazumu sa povjeriocima'. -/
def ProofGiven (s : Situation) (day : Nat) : Prop := By s.secondPublication day ∧ By s.proofDay day

/-- čl. 166 st. 2 with st. 1: the request for the entry comes 'nakon isteka roka iz člana 164. stav (2)', so there is nothing to enter on
before that. -/
def enterOnlyWithProof : Norm Situation Conduct where
  source := law "čl. 166 st. 1, 2"
  scope _ := True
  exceptions := [noCreditorProtection]
  deontic := .duty fun s c => ∀ d, c.entered = some d → ProofGiven s d ∧ s.creditorsEnd < d

/-- The request comes on day 20, within the 30 days of čl. 163 st. 1. The decision is published on days 5 and 15, so the creditors' 90
days end on day 105. The company has creditors and agrees with them on security on day 100. No shares are withdrawn; the reduction neither
covers a loss nor goes to reserves. -/
def witness : Situation :=
  { requestDay := 20, secondPublication := some 15, creditorsEnd := 105, proofDay := some 100
    withdrawal := false, coversLoss := false, toReserves := false }

theorem applies_a : enterWithin30.applies witness := by
  simp [Norm.applies, enterWithin30, withdrawalCase, witness]

theorem applies_b : enterOnlyWithProof.applies witness := by
  simp [Norm.applies, enterOnlyWithProof, noCreditorProtection, witness]

theorem collide : Collide enterWithin30 enterOnlyWithProof witness := by
  refine ⟨applies_a, applies_b, ?_⟩
  intro c ⟨⟨_, d, hd, hle⟩, h⟩
  have h2 : (105 : Nat) < d := (h d hd).2
  have h1 : d ≤ 20 + 30 := hle
  omega

theorem unsettled : ¬ Settled enterWithin30 enterOnlyWithProof ∧ ¬ Settled enterOnlyWithProof enterWithin30 :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness falls under both articles: an ordinary reduction by a company with creditors, asked for in time. Čl. 163 st. 2 wants it
entered by day 50; čl. 166 forbids the entry before the creditors' time is over and their agreement is shown. -/
theorem conflict : GenuineConflict enterWithin30 enterOnlyWithProof := ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- Čl. 166 st. 2 alone, without the time of st. 1. -/
def proofOnly : Norm Situation Conduct :=
  { enterOnlyWithProof with
    source := law "čl. 166 st. 2"
    deontic := .duty fun s c => ∀ d, c.entered = some d → ProofGiven s d }

/-- The conflict does not rest on st. 1: no agreement is shown by day 50, so st. 2 alone forbids the entry. -/
theorem conflict_on_proof_alone : GenuineConflict enterWithin30 proofOnly := by
  refine ⟨witness, ⟨applies_a, applies_b, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨⟨_, d, hd, hle⟩, h⟩
  obtain ⟨_, p, hp, hpd⟩ := h d hd
  have hp' : (100 : Nat) = p := Option.some.inj hp
  have h1 : d ≤ 20 + 30 := hle
  omega

/-- No accident of the witness: a request made in time (day 30 at the latest, čl. 163 st. 1) and 90 days that cannot begin before the
decision collide in every reduction outside the two exceptions. -/
theorem always_collides (s : Situation) (hreq : s.requestDay ≤ 30) (hend : 90 ≤ s.creditorsEnd)
    (ha : enterWithin30.applies s) (hb : enterOnlyWithProof.applies s) : Collide enterWithin30 enterOnlyWithProof s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨⟨_, d, hd, hle⟩, h⟩
  have h2 := (h d hd).2
  omega

/-- Nor of how the exceptions are written: with each folded into its norm's conditions, the conditions cross. -/
theorem unsettled_if_exceptions_in_scope :
    let a := { enterWithin30 with scope := fun s => s.withdrawal = false, exceptions := [] }
    let b := { enterOnlyWithProof with scope := fun s => s.coversLoss = false ∧ s.toReserves = false, exceptions := [] }
    ¬ Settled a b ∧ ¬ Settled b a := by
  intro a b
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with coversLoss := true }) (by simp [a, witness]) (by simp [b]))
    (not_moreSpecific_of (t := { witness with withdrawal := true }) (by simp [b, witness]) (by simp [a]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: the 30 days are for the decision alone, and the entry follows the second request of čl. 166 st. 1. -/
def decideWithin30 : Norm Situation Conduct :=
  { enterWithin30 with deontic := .duty fun s c => By c.decided (s.requestDay + 30) }

/-- Then nothing collides. Čl. 163 st. 2 says otherwise: 'i upisati … u roku 30 dana od dana podnošenja zahtjeva iz stava (1)'. -/
theorem no_collision_if_decision_only (s : Situation) : ¬ Collide decideWithin30 enterOnlyWithProof s := by
  intro hc
  exact hc.2.2 ⟨some (s.requestDay + 30), true, none⟩ ⟨⟨_, rfl, Nat.le_refl _⟩, fun _ h => by cases h⟩

/-- Reading not taken: the Commission enters within 30 days only a reduction it approves, and may refuse for want of proof. -/
def enterIfApproved : Norm Situation Conduct :=
  { enterWithin30 with
    deontic := .duty fun s c => By c.decided (s.requestDay + 30) ∧ (c.approved = true → By c.entered (s.requestDay + 30)) }

/-- Then a refusal honours both. But by `no_approval_possible` the Commission would have to refuse every reduction of a company with
creditors that asks in time, as čl. 163 st. 1 orders it to: the reading leaves the procedure of čl. 164 and 166 no case. -/
theorem no_collision_if_refusal (s : Situation) : ¬ Collide enterIfApproved enterOnlyWithProof s := by
  intro hc
  exact hc.2.2 ⟨some (s.requestDay + 30), false, none⟩
    ⟨⟨⟨_, rfl, Nat.le_refl _⟩, fun h => by cases h⟩, fun _ h => by cases h⟩

theorem no_approval_possible (s : Situation) (c : Conduct) (hreq : s.requestDay ≤ 30) (hend : 90 ≤ s.creditorsEnd)
    (hok : c.approved = true) :
    ¬ ((By c.decided (s.requestDay + 30) ∧ (c.approved = true → By c.entered (s.requestDay + 30))) ∧
      ∀ d, c.entered = some d → ProofGiven s d ∧ s.creditorsEnd < d) := by
  intro ⟨⟨_, h1⟩, h2⟩
  obtain ⟨d, hd, hle⟩ := h1 hok
  have h3 := (h2 d hd).2
  omega

end BihLaw.Findings.Bih3895CrossCheck
