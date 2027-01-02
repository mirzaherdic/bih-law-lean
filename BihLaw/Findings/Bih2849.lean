import BihLaw.Defeasible

/-!
# BIH-2849: goods of Lista V. A II carried by a small producer into a protected zone without a plant passport: allowed (čl. 40 st. 1) vs forbidden (čl. 39 st. 1)

Formalized in MH-2012. State Zakon o zaštiti zdravlja bilja (Službeni glasnik BiH 23/03):
* čl. 40 st. 1: 'Nezavisno od člana 38. stav 1., količine biljki, biljnih proizvoda i reguliranih objekata s Liste V. A koje prenose mali proizvođači ili mali prerađivači, koji se ne moraju upisati u registar u skladu sa
  članom 23., mogu se prenositi bez biljnog pasoša.'
* čl. 23 st. 1: no entry is needed 'za male proizvođače i prerađivače ako je njihova cjelokupna proizvodnja ili prerada … namijenjena za njihovu vlastitu upotrebu ukoliko se profesionalno ne bave proizvodnjom i preradom bilja i
  ukoliko nema opasnosti od širenja štetnih organizama.'
* čl. 39 st. 1: 'Biljke, biljni proizvodi i regulirani objekti s Liste V. A II. mogu se prenositi u ili unutar zaštićene zone samo ako je uz pošiljku ili u pakovanju priložen pasoš koji važi za zaštićenu zonu ili se nalazi u
  prijevoznom sredstvu kao popratni dokument i ako su ispunjeni uslovi za prijevoz koje detaljnije propisuje Uprava.' St. 2 takes out carriage through or out of the zone.
* čl. 8 st. 1 tač. e: Lista V. A contains Lista V. A I and Lista V. A II. Čl. 38 st. 1 is on Lista V. A I only.

**The reading.** 's Liste V. A' in čl. 40 st. 1 is taken as čl. 8 defines it: both parts. 'Nezavisno od člana 38. stav 1.' says which rule is set aside; it does not narrow the goods, for čl. 38 st. 1 has no goods of V. A II at all, and the law writes
'V. A I.' where it means that part (čl. 38 st. 1, 41 st. 1). Against it: the article names čl. 38 st. 1 and not čl. 39, which stands between them and is the stricter rule for the zones, and the words 'V. A' are not idle
if čl. 39 stays untouched, since čl. 42 st. 1 asks a passport of all goods of V. A, those of V. A II outside the zones too. No words decide. Controls: nothing collides if the permission stops at čl. 39
(`no_collision_if_confined`), nor if čl. 40 is an exception of čl. 39 (`no_collision_if_exception`).

**The open term.** Whether there is 'opasnost od širenja štetnih organizama' is for the inspector and the Uprava. The theorem supposes there is none. It is written as an exception of the permission: čl. 23 lays it down, not čl. 40.

**Priority.** One act. Čl. 40 is special by the carrier, čl. 39 by the goods and the zone: the conditions cross. Neither names the other.

Left out of the situation: sale on the local market (čl. 40 st. 2), samples for trials (čl. 38 st. 2), carriage inside the place of production, which is no 'prijevoz' (čl. 3 tač. 12), and the time before the passport rules applied (čl. 93).
-/

namespace BihLaw.Findings.Bih2849

open BihLaw

inductive List5A where
  /-- Lista V. A I: plant passports -/
  | one
  /-- Lista V. A II: plant passports for protected zones -/
  | two
  deriving DecidableEq, Repr

/-- The carriage of goods of Lista V. A within Bosnia and Herzegovina, outside the place of production. -/
structure Carriage where
  goods : List5A
  /-- into or within a protected zone -/
  intoZone : Bool
  /-- only through the zone or out of it (čl. 39 st. 2) -/
  throughOrOut : Bool
  /-- carried by a small producer or processor by the criteria of čl. 23 st. 2 -/
  smallProducer : Bool
  /-- whose whole production is for their own use -/
  ownUse : Bool
  /-- and who produces or processes as a profession -/
  professional : Bool
  deriving DecidableEq, Repr

/-- What the carrier does. -/
structure Act where
  carries : Bool
  /-- a passport valid for the zone is with the goods -/
  zonePassport : Bool
  deriving DecidableEq, Repr

def zzzb (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti zdravlja bilja", gazette := "Službeni glasnik BiH 23/03", article }

/-- `Holds`: this producer's goods bring a danger that harmful organisms spread. -/
def danger : OpenTerm Carriage :=
  { term := "opasnosti od širenja štetnih organizama", source := zzzb "čl. 23 st. 1"
    decidedBy := "the phytosanitary inspector and the Uprava, under court review"
    why := "the law gives no measure of the danger" }

/-- Čl. 40 st. 1 with čl. 23 st. 1 (quoted above). Conditions: goods of Lista V. A, either part; a small producer not bound to register. Allowed: carrying without a passport. -/
def smallMayCarry : Norm Carriage Act :=
  { source := zzzb "čl. 40 st. 1"
    scope := fun s => s.smallProducer = true ∧ s.ownUse = true ∧ s.professional = false
    exceptions := [{ source := zzzb "čl. 23 st. 1", holds := fun s => danger.Holds s }]
    deontic := .permission fun _ c => c.carries = true }

/-- Čl. 39 (quoted above). Conditions: goods of Lista V. A II, into or within a protected zone; not through or out of it (st. 2). Compliant: no carriage without a passport for the zone. -/
def zonePassportNeeded : Norm Carriage Act :=
  { source := zzzb "čl. 39 st. 1"
    scope := fun s => s.goods = .two ∧ s.intoZone = true
    exceptions := [{ source := zzzb "čl. 39 st. 2", holds := fun s => s.throughOrOut = true }]
    deontic := .duty fun _ c => c.carries = true → c.zonePassport = true }

/-- A hobby grower takes a few young trees of Lista V. A II to their own garden in a protected zone. -/
def witness : Carriage :=
  { goods := .two, intoZone := true, throughOrOut := false, smallProducer := true, ownUse := true, professional := false }

theorem collide (h : ¬ danger.Holds witness) : Collide smallMayCarry zonePassportNeeded witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨true, false⟩, rfl, fun hc => Bool.noConfusion (hc rfl)⟩
  · intro e he
    simp only [smallMayCarry, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact h
  · intro e he
    simp only [zonePassportNeeded, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]

theorem unsettled : ¬ Settled smallMayCarry zonePassportNeeded ∧ ¬ Settled zonePassportNeeded smallMayCarry :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with intoZone := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (t := { witness with smallProducer := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a hobby grower, who need not register, carries a few young trees of Lista V. A II to their own garden in a protected zone, with no passport. Čl. 40 st. 1 lets goods of Lista V. A be carried so; čl. 39 st. 1 allows it
only with a passport valid for the zone. If the trees bring no danger that harmful organisms spread, both articles govern the trip. -/
theorem conflict (h : ¬ danger.Holds witness) : GenuineConflict smallMayCarry zonePassportNeeded :=
  ⟨witness, collide h, unsettled⟩

/-! ## Controls -/

/-- Where there is such a danger, the producer must register and the permission falls away. -/
theorem no_collision_if_danger (s : Carriage) (h : danger.Holds s) : ¬ Collide smallMayCarry zonePassportNeeded s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self _ _, h⟩

/-- The first reading not taken: čl. 40 st. 1 lifts only the passport of čl. 38 st. 1, so it leaves goods of V. A II bound for a zone to čl. 39. -/
def confined : Norm Carriage Act :=
  { smallMayCarry with scope := fun s => smallMayCarry.scope s ∧ ¬ (s.goods = .two ∧ s.intoZone = true) }

theorem no_collision_if_confined (s : Carriage) : ¬ Collide confined zonePassportNeeded s :=
  fun hc => hc.1.1.2 hc.2.1.1

/-- The second reading not taken: čl. 40, headed 'Izuzeci', is an exception of čl. 39 as well. -/
def zoneWithException : Norm Carriage Act :=
  { zonePassportNeeded with exceptions := [{ source := zzzb "čl. 40 st. 1", holds := fun s => smallMayCarry.scope s }] }

theorem no_collision_if_exception (s : Carriage) : ¬ Collide smallMayCarry zoneWithException s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) hc.1.1

end BihLaw.Findings.Bih2849
