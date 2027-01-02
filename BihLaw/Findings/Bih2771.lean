import BihLaw.Defeasible

/-!
# BIH-2771: fine on a legal person that puts a new fish species into a fishing water without approval: 2.000–8.000 KM (čl. 52 st. 1) vs 1.000–5.000 KM (čl. 53 st. 1)

FBiH Zakon o slatkovodnom ribarstvu (Službene novine Federacije BiH 64/04, 27/10, 10/25; no amendment touched čl. 2, 34 or 52 to 54). Formalized in MH-1990.

* Čl. 52 st. 1: 'Novčanom kaznom od 2.000,00 KM do 8.000,00 KM kazniće se pravno lice za prekršaj ako: … vrši poribljavanje ribolovne vode i ribnjaka suprotno odredbama člana 34.st.2.i 3.;'
* Čl. 53 st. 1: 'Novčanom kaznom od 1.000,00 KM do 5.000,00 KM kazniće se za prekršaj pravno lice, ako: … unese novu vrstu ribe u ribolovne vode bez odobrenja federalnog ministra (član 34. stav 3.);'
* Čl. 34 st. 3: 'Unošenje novih vrsta ribe u ribolovnu vodu, nakon pribavljenog mišljenja naučno-stručne institucije iz člana 48. ovog zakona odobrava federalni ministar.' St. 2: stocking is done with healthy fish after a health check.
* Čl. 2: 'poribljavanje je plansko unošenje riba u ribolovne vode na osnovu ribarske osnove i godišnjeg plana'.
* Čl. 54 st. 1 has its own range, 1.000 to 3.000 KM, for the Savez and the associations of sport fishermen: an exception of both items here (`associations`).

**How the words are read** (`conflict`).
* One misdemeanour described twice: one act of one person against one rule, čl. 34 st. 3 (FBiH Zakon o prekršajima 63/14, 19/25, čl. 2 st. 1, 24). An inference; `no_collision_if_two` shows the other reading.
* 'Poribljavanje' has the meaning of čl. 2: planned stocking. Čl. 52 joins the breaches of st. 2 and st. 3 in one item, compared whole. Then the conditions cross: čl. 52 also covers planned stocking with unhealthy fish, čl. 53 also a
  new species brought in outside any plan.
* A range allows the court every amount in it and forbids every other. Read as two duties only, 2.000 to 5.000 KM honours both (`shared_range`).
* Mitigation (Zakon o prekršajima čl. 19) lowers a minimum, never a ceiling: the witness fine is above the lower ceiling.

**The open doubt.** The result depends on both choices (`rule52` takes them as parameters):

| čl. 52 | compared whole | st. 3 alone |
|---|---|---|
| planned stocking (čl. 2) | genuine (`conflict`) | čl. 52 is narrower and prevails (`settled_if_planned_and_divided`) |
| any stocking | čl. 53 is narrower and prevails (`settled_if_any_and_whole`) | genuine (`conflict_if_any_and_divided`) |

The act's definition speaks for the first line; no words decide between the columns. The finding stays a candidate.

**The witness** uses a species native to the region but new to the lake, so the fine of the nature law for foreign species (66/13, 10/25 čl. 232; BIH-2841) does not reach it. That the Federal Ministry consents to the fishing programme (čl. 10
st. 7) is not read as the minister's approval of a new species, which needs the opinion of an institution of čl. 48.
-/

namespace BihLaw.Findings.Bih2771

/-- A legal person puts fish into a water. -/
structure Release where
  /-- The Savez, an association or an organisation of sport fishermen (čl. 54). -/
  association : Bool
  /-- A fishing water, not a pond. -/
  fishingWater : Bool
  /-- On the basis of the fishing plan and the annual programme (čl. 2). -/
  planned : Bool
  /-- A species new to that water. -/
  newSpecies : Bool
  /-- The federal minister approved it (čl. 34 st. 3). -/
  approved : Bool
  /-- Healthy fish, after the health check and the check of quality (čl. 34 st. 2). -/
  healthy : Bool
  deriving Repr

/-- The fine imposed on the legal person, in KM. -/
abbrev FineKM := Nat

def zsr (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu",
    gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article }

/-- Čl. 54 st. 1, for the associations. -/
def associations : Exception Release := { source := zsr "čl. 54 st. 1", holds := fun s => s.association = true }

/-- A new species in a fishing water without the minister's approval: contrary to čl. 34 st. 3. -/
def Breach3 (s : Release) : Prop := s.fishingWater = true ∧ s.newSpecies = true ∧ s.approved = false

/-- Čl. 52 st. 1, item on stocking (quoted above). Allowed: 2.000 to 8.000 KM. `plannedOnly`: 'poribljavanje' as čl. 2 defines it; `whole`: the item with the breach of čl. 34 st. 2 too. -/
def rule52 (plannedOnly whole : Bool) : Norm Release FineKM :=
  { source := zsr "čl. 52 st. 1"
    enacted := 20041128
    scope := fun s => (plannedOnly = true → s.planned = true) ∧ (Breach3 s ∨ (whole = true ∧ s.healthy = false))
    exceptions := [associations]
    deontic := .permission fun _ c => 2000 ≤ c ∧ c ≤ 8000 }

/-- Čl. 53 st. 1, item on new species (quoted above). Compliant: 1.000 to 5.000 KM. -/
def rule53 : Norm Release FineKM :=
  { source := zsr "čl. 53 st. 1"
    enacted := 20041128
    scope := Breach3
    exceptions := [associations]
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 5000 }

/-- A company that uses a lake stocks it, as its annual programme provides, with healthy fish of a species new to the lake, and has no approval of the minister. -/
def company : Release :=
  { association := false, fishingWater := true, planned := true, newSpecies := true, approved := false, healthy := true }

/-- Planned stocking with fish of a known species that nobody checked: čl. 52 only. -/
def unchecked : Release := { company with newSpecies := false, healthy := false }

/-- The new species brought in outside any plan. -/
def unplanned : Release := { company with planned := false }

theorem breach : Breach3 company := ⟨rfl, rfl, rfl⟩

theorem not_association : ∀ e ∈ [associations], ¬ e.holds company := by
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact Bool.noConfusion h

/-- The ranges collide for the company on every reading of čl. 52: 7.000 KM is allowed by one and barred by the other. -/
theorem collide (p w : Bool) : Collide (rule52 p w) rule53 company :=
  ⟨⟨⟨fun _ => rfl, Or.inl breach⟩, not_association⟩, ⟨breach, not_association⟩,
    7000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem unchecked_not_53 : ¬ rule53.scope unchecked := fun h => Bool.noConfusion h.2.1

/-- The witness in words: the company above. Its planned stocking is contrary to čl. 34 st. 3, so čl. 52 allows a fine of 7.000 KM; it brought in a new species without the minister's approval, so čl. 53 forbids a fine above 5.000 KM.
The conditions cross, in one act without a clause between the two. -/
theorem conflict : GenuineConflict (rule52 true true) rule53 :=
  ⟨company, collide true true,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unchecked) ⟨fun _ => rfl, Or.inr ⟨rfl, rfl⟩⟩ unchecked_not_53)
      (not_moreSpecific_of (t := unplanned) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion (h.1 rfl)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the other readings of čl. 52 -/

theorem conflict_if_any_and_divided : GenuineConflict (rule52 false false) rule53 :=
  ⟨company, collide false false,
    unsettled_within_act rfl rfl
      (fun _ => ⟨fun h => h.2.elim id (fun h' => Bool.noConfusion h'.1), fun h => ⟨fun h' => Bool.noConfusion h', Or.inl h⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem settled_if_planned_and_divided : Settled (rule52 true false) rule53 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.elim id (fun h' => Bool.noConfusion h'.1),
      ⟨unplanned, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion (h.1 rfl)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem settled_if_any_and_whole : Settled rule53 (rule52 false true) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨fun h' => Bool.noConfusion h', Or.inl h⟩,
      ⟨unchecked, ⟨fun _ => rfl, Or.inr ⟨rfl, rfl⟩⟩, unchecked_not_53⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Amounts both ranges hold. -/
theorem shared_range : ∃ c : FineKM, (2000 ≤ c ∧ c ≤ 8000) ∧ (1000 ≤ c ∧ c ≤ 5000) := ⟨3000, by decide⟩

/-! ## Control: two misdemeanours (Zakon o prekršajima čl. 24) -/

inductive Item where
  | stocking
  | newSpecies
  deriving Repr, DecidableEq

/-- A fine fixed for one of two misdemeanours. -/
structure Fixing where
  item : Item
  amount : FineKM
  deriving Repr

def rule52IfTwo : Norm Release Fixing :=
  { source := zsr "čl. 52 st. 1", enacted := 20041128, scope := (rule52 true true).scope, exceptions := [associations],
    deontic := .permission fun _ c => c.item = .stocking ∧ 2000 ≤ c.amount ∧ c.amount ≤ 8000 }

def rule53IfTwo : Norm Release Fixing :=
  { source := zsr "čl. 53 st. 1", enacted := 20041128, scope := Breach3, exceptions := [associations],
    deontic := .duty fun _ c => c.item = .newSpecies → 1000 ≤ c.amount ∧ c.amount ≤ 5000 }

theorem no_collision_if_two (s : Release) : ¬ Collide rule52IfTwo rule53IfTwo s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun h => Item.noConfusion (hp.1.symm.trans h)

end BihLaw.Findings.Bih2771
