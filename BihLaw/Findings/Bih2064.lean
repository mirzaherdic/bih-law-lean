import BihLaw.Defeasible

/-!
# BIH-2064: disposal of privately owned, undeveloped town building land (FBiH Zakon o građevinskom zemljištu čl. 7, čl. 41 st. 1)

* Čl. 7 st. 1: 'Gradsko građevinsko zemljište u privatnom vlasništvu je u prometu.' St. 2: 'Gradskim građevinskim zemljištem u privatnoj
  svojini raspolažu vlasnici, samo uz ograničenja i pod uvjetima propisanim drugim relevantnim zakonima.'
* Čl. 41 st. 1: 'Pravo svojine na gradskom građevinskom zemljištu može se prenijeti, otuđiti, naslijediti ili opteretiti samo zajedno sa
  zgradom.'

Formalized in MH-1492.

**Unbuilt private land exists in this act**: čl. 4 st. 2 counts as privately owned, beside built land, 'zemljište iz člana 96.', where state
ownership ends on land 'koje nije privedeno namjeni'.

**The reading the result rests on.** Čl. 41 st. 1 is read as worded: all town building land, with no condition that a building stands on it.
Against it: čl. 39, 40 and 41 st. 2 concern the land under and around a building; čl. 82 lets the council ban, for a time only, the trade in
unbuilt land, which supposes that it is traded; and unbuilt land could not even be inherited. If čl. 41 governs built land only, it does not
reach the witness (`no_collision_if_built_only`) and, on built land, is the special rule (`settled_if_built_only`).
The cross-check weighs the two readings.

**Priority.** One act; no clause orders them ('drugim relevantnim zakonima' in čl. 7 st. 2 yields to other laws, not to this one). The
conditions cross: čl. 7 covers every disposal by the private owner, also a lease (čl. 9 lists 'zakup' apart from transfer and encumbrance);
čl. 41 covers inheritance too, and its words do not separate private from state ownership. If čl. 41 is confined to private land, a sale falls
under both with equal conditions, and the result is the same (`conflict_sale_private`).
-/

namespace BihLaw.Findings.Bih2064

inductive Dealing where
  /-- 'prenijeti, otuđiti' -/
  | transfer
  /-- 'opteretiti' -/
  | encumber
  /-- 'naslijediti' -/
  | inherit
  /-- 'zakup' (čl. 9) -/
  | lease
  deriving DecidableEq, Repr

/-- A dealing with the ownership of a piece of town building land. -/
structure Case where
  /-- 'u privatnoj svojini' (else state-owned, čl. 4 st. 1) -/
  privatelyOwned : Bool
  dealing : Dealing
  /-- a building stands on the land -/
  built : Bool
  /-- the Zakon o stvarnim pravima is applied already -/
  realRightsLawApplies : Bool
  deriving Repr

/-- How the dealing is carried out. -/
inductive Way where
  | landWithBuilding
  | landAlone
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

/-- Zakon o stvarnim pravima (66/13) čl. 371 st. 3: "U slučaju kolizije odredbi ovog zakona sa odredbama drugog propisa primjenjivat
će se odredbe ovog zakona." Applied from six months after its entry into force (čl. 374). From then on that law decides the matter;
the exception stands in both norms alike. -/
def realRightsLaw : Exception Case :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o stvarnim pravima",
                gazette := "Službene novine Federacije BiH 66/13, 100/13, 32/19 (presuda Ustavnog suda FBiH)", article := "čl. 371 st. 3" }
    holds := fun s => s.realRightsLawApplies = true }

/-- Čl. 7 (quoted above). Conditions: privately owned; a disposal by the owner (succession by law is none). The limits of other laws are not
modelled: the witness meets none. -/
def ownerDisposes : Norm Case Way :=
  { source := src "čl. 7 st. 2"
    scope := fun s => s.privatelyOwned = true ∧ s.dealing ≠ .inherit
    exceptions := [realRightsLaw]
    deontic := .permission fun s w => w = .landWithBuilding → s.built = true }

/-- Čl. 41 st. 1 (quoted above). Conditions: a transfer, encumbrance or inheritance of the ownership. 'Samo zajedno sa zgradom': where there is
no building nothing meets it. -/
def onlyWithBuilding : Norm Case Way :=
  { source := src "čl. 41 st. 1"
    scope := fun s => s.dealing = .transfer ∨ s.dealing = .encumber ∨ s.dealing = .inherit
    exceptions := [realRightsLaw]
    deontic := .duty fun s w => w = .landWithBuilding ∧ s.built = true }

/-- The heir of a former owner whose unbuilt parcel came back under čl. 96 sells it in 2010. -/
def witness : Case := ⟨true, .transfer, false, false⟩

theorem notDefeated {s : Case} (h : s.realRightsLawApplies = false) : ∀ e ∈ [realRightsLaw], ¬ e.holds s := by
  intro e he hh
  rw [List.mem_singleton.mp he] at hh
  exact Bool.noConfusion (h.symm.trans hh)

theorem collide : Collide ownerDisposes onlyWithBuilding witness :=
  ⟨⟨⟨rfl, by decide⟩, notDefeated rfl⟩, ⟨Or.inl rfl, notDefeated rfl⟩,
    .landAlone, fun h => Way.noConfusion h, fun h => Way.noConfusion h.1⟩

/-- The witness in words: a former owner's heir sells, before the Zakon o stvarnim pravima is applied, an unbuilt parcel in town that came back
into private ownership under čl. 96. Čl. 7 lets the owner dispose of it; čl. 41 st. 1 lets the ownership pass only together with a building,
and there is none. One act, crossing conditions, no clause of priority. -/
theorem conflict : GenuineConflict ownerDisposes onlyWithBuilding :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, .lease, false, false⟩) ⟨rfl, by decide⟩ (by simp [onlyWithBuilding]))
    (not_moreSpecific_of (t := ⟨false, .transfer, false, false⟩) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Once the Zakon o stvarnim pravima is applied the pair no longer decides anything. -/
theorem no_collision_later (s : Case) (h : s.realRightsLawApplies = true) : ¬ Collide ownerDisposes onlyWithBuilding s :=
  not_collide_of_defeated_left ⟨realRightsLaw, List.mem_singleton.mpr rfl, h⟩

/-! ### Sales alone, čl. 41 confined to private land -/

def ownerSells : Norm Case Way :=
  { ownerDisposes with scope := fun s => s.privatelyOwned = true ∧ s.dealing = .transfer }

def saleOnlyWithBuilding : Norm Case Way :=
  { onlyWithBuilding with scope := fun s => s.privatelyOwned = true ∧ s.dealing = .transfer }

theorem conflict_sale_private : GenuineConflict ownerSells saleOnlyWithBuilding :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl⟩, notDefeated rfl⟩, ⟨⟨rfl, rfl⟩, notDefeated rfl⟩,
      .landAlone, fun h => Way.noConfusion h, fun h => Way.noConfusion h.1⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ### The other reading: čl. 41 governs built land only -/

def builtOnly : Norm Case Way :=
  { onlyWithBuilding with scope := fun s => s.privatelyOwned = true ∧ s.dealing = .transfer ∧ s.built = true }

theorem no_collision_if_built_only (s : Case) (h : s.built = false) : ¬ Collide ownerDisposes builtOnly s := by
  intro hc
  exact Bool.noConfusion (h.symm.trans hc.2.1.1.2.2)

theorem settled_if_built_only : Settled builtOnly ownerDisposes :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, by rw [h.2.1]; decide⟩, witness, ⟨rfl, by decide⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2064
