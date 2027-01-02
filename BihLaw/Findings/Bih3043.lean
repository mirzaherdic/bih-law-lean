import BihLaw.Defeasible

/-!
# BIH-3043: who pays for damage from the use of an owner's water supply when the leader of the action comes from another municipality, FBiH Zakon o zaštiti od požara i vatrogastvu: čl. 124 st. 3 or čl. 125 st. 2

Formalized in MH-2118. Službene novine Federacije BiH 64/09, 77/25 (77/25 replaced only čl. 112 and 114).

**The text.**
* čl. 99 st. 1 tač. 7: the leader of the action may 'narediti korištenje vode iz obližnjeg bunara, cisterni, rezervoara i sl. koji pripadaju pravnim licima, državnim organima, samostalnim radnjama i pojedincima'; st. 2: by a
  decision, which an inspector may issue too.
* čl. 124 st. 1: compensation for damage 'na njihovim materijalnim dobrima koja se koriste u gašenju požara na osnovu naredbi koje se donose na osnovu člana 99. stav 1. tač. 5), 7), 8), 9) i 11)'; st. 2: 'u visini stvarne štete';
  st. 3: 'plaća općina, grad, odnosno kanton na čijem je području gašen požar'; st. 4: no right where the goods were used 'radi gašenja požara na njihovim objektima i materijalnim dobrima'.
* čl. 101 st. 1: owners and users of land, buildings and other objects must allow, 'prilikom gašenja požara ili izvođenja drugih vatrogasnih intervencija', passage over and use of them (tač. 1) and 'upotrebu njihovih zaliha vode za
  gašenje požara' (tač. 2); st. 2: the leader of the action orders this by a decision.
* čl. 125 st. 1: compensation for goods used 'prema članu 101. ovog zakona'; st. 2: 'Stvarnu štetu … plaća općina, grad ili kanton čiji je rukovodilac akcije gašenja požara naredio korištenje tih sredstava'.
* **Who leads.** čl. 93 st. 1: the leader 'čija je jedinica prva počela gasiti požar', without asking where the unit is from; st. 2: where a voluntary unit began, the leader of the professional unit takes over when it arrives. Units of
  other municipalities are sent under čl. 96, and čl. 123 st. 1 counts on units 'na području druge općine'. So a leader from another municipality is a case the law foresees.

**Modelling choices.**
* Situation: one use of somebody's goods, with the unit (municipality, city or canton) on whose territory the fire was fought and the unit the leader belongs to. Conduct: what each unit pays.
* **One damage is paid once.** Both articles give the real damage ('stvarna šteta') and no more, so each is complied with when its payer pays all of it and the payments together are the damage. An inference; `no_collision_if_paid_twice`
  shows what follows without it.
* čl. 124 st. 4 is an exception of čl. 124. čl. 125 has no such words.
* **Priority.** One act, no clause. The conditions cross, for water alone too (`conflict_water_alone`): čl. 124 also covers water an inspector orders, čl. 125 also water of the owner whose own house burns.
-/

namespace BihLaw.Findings.Bih3043

/-- Units that may have to pay: two municipalities and the canton. -/
inductive Payer where
  | municipalityA
  | municipalityB
  | canton
  deriving DecidableEq, Repr

/-- What was used. -/
inductive Goods where
  /-- water from a well, tank or reservoir: čl. 99 st. 1 tač. 7, čl. 101 st. 1 tač. 2 -/
  | waterSupply
  /-- passage over or use of land or a building: čl. 101 st. 1 tač. 1 -/
  | landOrBuilding
  /-- a building pulled down, a vehicle, a room forced open: čl. 99 st. 1 tač. 5, 8, 9, 11 -/
  | otherOrder
  deriving DecidableEq, Repr

structure Use where
  goods : Goods
  /-- the action is the putting out of a fire, not another intervention of the fire service -/
  fire : Bool
  /-- the leader of the action ordered it (čl. 99 st. 2, 101 st. 2), not an inspector (čl. 99 st. 2) -/
  orderedByLeader : Bool
  /-- the goods were used to put out a fire on their owner's own property: čl. 124 st. 4 -/
  ownFire : Bool
  /-- on whose territory the fire was fought -/
  place : Payer
  /-- whose leader gave the order -/
  leaders : Payer
  /-- the real damage, in fening -/
  damage : Nat

/-- What each unit pays the owner, in fening. -/
structure Payment where
  a : Nat
  b : Nat
  k : Nat

def Payment.by (c : Payment) : Payer → Nat
  | .municipalityA => c.a
  | .municipalityB => c.b
  | .canton => c.k

def Payment.total (c : Payment) : Nat := c.a + c.b + c.k

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu", gazette := "Službene novine Federacije BiH 64/09, 77/25", article }

/-- čl. 124 st. 1 to 3 with čl. 99 (quoted above). Conditions: goods used in putting out a fire under an order of čl. 99 st. 1 tač. 5, 7, 8, 9 or 11, by the leader or an inspector; damage. Exception: st. 4, the owner's own fire.
Compliant: the unit on whose territory the fire was fought pays the real damage. -/
def placePays : Norm Use Payment :=
  { source := src "čl. 124 st. 1, 2, 3; čl. 99 st. 1 tač. 7"
    scope := fun s => s.fire = true ∧ (s.goods = .waterSupply ∨ s.goods = .otherOrder) ∧ 0 < s.damage
    exceptions := [{ source := src "čl. 124 st. 4", holds := fun s => s.ownFire = true }]
    deontic := .duty fun s c => c.by s.place = s.damage ∧ c.total = s.damage }

/-- čl. 125 with čl. 101 (quoted above). Conditions: land, a building or a water supply used in an intervention on the order of the leader; water only 'za gašenje požara'; damage. Compliant: the unit whose leader gave the order pays the
real damage. -/
def leadersUnitPays : Norm Use Payment :=
  { source := src "čl. 125 st. 1, 2; čl. 101 st. 1, 2"
    scope := fun s => (s.goods = .landOrBuilding ∨ (s.goods = .waterSupply ∧ s.fire = true)) ∧ s.orderedByLeader = true ∧ 0 < s.damage
    deontic := .duty fun s c => c.by s.leaders = s.damage ∧ c.total = s.damage }

/-- Where the two units differ and there is damage, no payment honours both. -/
theorem clash {s : Use} (hne : s.place ≠ s.leaders) (hd : 0 < s.damage) :
    Deontic.Clash placePays.deontic leadersUnitPays.deontic s := by
  rintro ⟨a, b, k⟩ ⟨⟨h₁, ht⟩, h₂, _⟩
  cases s with
  | mk goods fire ordered own place leaders damage =>
    cases place <;> cases leaders <;> simp_all [Payment.by, Payment.total] <;> omega

/-- A fire in municipality A. Its voluntary unit began; the professional unit of municipality B was sent and its leader took over (čl. 93 st. 2), and ordered the use of a neighbour's water tank. The damage is 800 KM. -/
def witness : Use :=
  { goods := .waterSupply, fire := true, orderedByLeader := true, ownFire := false, place := .municipalityA, leaders := .municipalityB, damage := 80000 }

theorem place_applies : placePays.applies witness :=
  ⟨⟨rfl, Or.inl rfl, by decide⟩, by
    intro e he
    simp only [placePays, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion⟩

theorem leaders_applies : leadersUnitPays.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl⟩, rfl, by decide⟩

/-- The witness in words: the neighbour's tank was used on an order of čl. 99 st. 1 tač. 7, so municipality A, where the fire was, pays (čl. 124 st. 3); it is also the use of a water supply under čl. 101 st. 1 tač. 2, so municipality B,
whose leader gave the order, pays (čl. 125 st. 2). One act, no clause, conditions that cross: the conflict is genuine. -/
theorem conflict : GenuineConflict placePays leadersUnitPays :=
  ⟨witness, ⟨place_applies, leaders_applies, clash (by decide) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with goods := .otherOrder }) ⟨rfl, Or.inr rfl, by decide⟩ (by
        rintro ⟨h | h, _⟩
        · cases h
        · cases h.1))
      (not_moreSpecific_of (t := { witness with goods := .landOrBuilding }) ⟨Or.inl rfl, rfl, by decide⟩ (by
        rintro ⟨_, h | h, _⟩ <;> cases h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Compared by water alone, with čl. 124 st. 4 read into the conditions of čl. 124, they still cross: an inspector's order falls only under čl. 124, the owner's own fire only under čl. 125. -/
theorem conflict_water_alone :
    GenuineConflict
      { placePays with scope := fun s => s.fire = true ∧ s.goods = .waterSupply ∧ 0 < s.damage ∧ s.ownFire = false, exceptions := [] }
      { leadersUnitPays with scope := fun s => s.fire = true ∧ s.goods = .waterSupply ∧ 0 < s.damage ∧ s.orderedByLeader = true } :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩,
      clash (by decide) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with orderedByLeader := false }) ⟨rfl, rfl, by decide, rfl⟩ (fun h => Bool.noConfusion h.2.2.2))
      (not_moreSpecific_of (t := { witness with ownFire := true }) ⟨rfl, rfl, by decide, rfl⟩ (fun h => Bool.noConfusion h.2.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The unit `p` pays the whole damage. -/
def payAll (p : Payer) (d : Nat) : Payment :=
  match p with
  | .municipalityA => ⟨d, 0, 0⟩
  | .municipalityB => ⟨0, d, 0⟩
  | .canton => ⟨0, 0, d⟩

/-- Where the leader belongs to the unit on whose territory the fire was, which is the usual case, one payment honours both. -/
theorem no_collision_if_same_unit (s : Use) (h : s.place = s.leaders) : ¬ Collide placePays leadersUnitPays s := by
  intro hc
  refine hc.2.2 (payAll s.place s.damage) ⟨?_, ?_⟩
  · constructor <;> cases s.place <;> simp [payAll, Payment.by, Payment.total]
  · show Payment.by _ s.leaders = s.damage ∧ Payment.total _ = s.damage
    rw [← h]
    constructor <;> cases s.place <;> simp [payAll, Payment.by, Payment.total]

/-- An owner whose own property burned has no right under čl. 124 (st. 4), so there only čl. 125 speaks. -/
theorem no_collision_own_fire (s : Use) (h : s.ownFire = true) : ¬ Collide placePays leadersUnitPays s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- čl. 125 if water ordered under čl. 99 st. 1 tač. 7 were left to čl. 124, and čl. 125 kept only passage over and use of land and buildings. -/
def leadersUnitPaysLand : Norm Use Payment :=
  { leadersUnitPays with scope := fun s => s.goods = .landOrBuilding ∧ s.orderedByLeader = true ∧ 0 < s.damage }

/-- Then nothing collides. Not taken: čl. 125 st. 1 takes in the whole of čl. 101, and water is one of its two items. -/
theorem no_collision_if_water_left_to_124 (s : Use) : ¬ Collide placePays leadersUnitPaysLand s := by
  rintro ⟨⟨⟨_, h | h, _⟩, _⟩, ⟨⟨h', _⟩, _⟩, _⟩ <;> rw [h] at h' <;> cases h'

/-- The two articles if each only named a payer and the owner could collect the damage from both. -/
def placePaysOwnPart : Norm Use Payment := { placePays with deontic := .duty fun s c => c.by s.place = s.damage }
def leadersUnitPaysOwnPart : Norm Use Payment := { leadersUnitPays with deontic := .duty fun s c => c.by s.leaders = s.damage }

/-- Then both are honoured, by paying one damage twice. Not taken: both articles give the real damage and no more. -/
theorem no_collision_if_paid_twice (s : Use) : ¬ Collide placePaysOwnPart leadersUnitPaysOwnPart s := by
  intro hc
  refine hc.2.2 ⟨s.damage, s.damage, s.damage⟩ ⟨?_, ?_⟩
  · show Payment.by _ s.place = s.damage
    cases s.place <;> rfl
  · show Payment.by _ s.leaders = s.damage
    cases s.leaders <;> rfl

end BihLaw.Findings.Bih3043
