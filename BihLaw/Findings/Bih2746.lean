import BihLaw.Patterns.Numeric

/-!
# BIH-2746 (rejected): water acts for a hydropower plant of more than 2 and up to 5 MW on category II water, less than 2 km from another such plant: the water agency (čl. 139 st. 1 tač. 7) vs the cantonal ministry (čl. 139 st. 2 tač. 4)

FBiH Zakon o vodama (70/06, not amended). Formalized in MH-1976, with its twin on flood works.

The provisions.
* Čl. 139 st. 1 tač. 7: the agency issues the water acts for 'izgradnju hidroelektrane … kada je: – postrojenje locirano na površinskim vodama I. kategorije, – postrojenje locirano na površinskim vodama II. kategorije i snage veće od
  5 MNJ, – dva ili više postrojenja locirano je na površinskim vodama II. kategorije, snage veće od po 2MNJ, a nalaze se na međusobnoj udaljenosti manjoj od 2 kilometra'.
* Čl. 139 st. 2 tač. 4: the cantonal ministry, 'kada je postrojenje locirano na površinskim vodama II. kategorije, snage do 5MNJ'. ('MNJ' is a misprint for MW.)
* Čl. 120 st. 3: 'Vodne akte izdaje nadležni organ iz člana 139. ovog Zakona': one body for one plant.
* Twin: st. 1 tač. 9, flood works on category II waters 'koji mogu uticati na: – površinske vode I. kategorije, – vodno dobro koje se nalazi uz površinske vode I. kategorije' (agency), against st. 2 tač. 6, the same works 'ako te
  aktivnosti ne utiču na površinske vode I kategorije' (ministry).

**The third indent is the exception to st. 2 tač. 4 and prevails** (`settled`). A plant above 5 MW belongs to the agency already by the second indent (`second_indent_covers_the_rest`), so the third adds something only for plants of more
than 2 and up to 5 MW, and there each of its cases is a case of st. 2 tač. 4. If the canton were competent there too, the indent would never do anything (`never_usable_otherwise`). Read as the exception, both keep a use: the canton has
every single plant up to 5 MW and every plant up to 2 MW (`canton_keeps_a_use`). This is an inference: st. 2 does not say 'osim'. `conflict_if_side_by_side` proves the reading not taken, in which the conditions cross. As BIH-2694.
It does not matter whether the plants are built together or one after the other: the indent asks only where they stand.

The twin is settled in the same way (`twin_settled`): works that may affect the category I water itself are the agency's by the first indent.
-/

namespace BihLaw.Findings.Bih2746

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vodama", gazette := "Službene novine Federacije BiH 70/06", article }

/-- The body that issues the water acts. -/
inductive Body where
  | agency
  | cantonalMinistry
  deriving DecidableEq, Repr

/-- A hydropower plant to be built. -/
structure Plant where
  /-- On surface water of category II (čl. 5); otherwise of category I. -/
  categoryII : Bool
  /-- Power in kW. -/
  kw : Nat
  /-- Another plant of more than 2 MW on category II water stands, or is to stand, less than 2 km away. -/
  nearAnother : Bool
  deriving DecidableEq, Repr

/-- St. 1 tač. 7, second indent: category II, more than 5 MW. -/
def large : Norm Plant Body :=
  { source := law "čl. 139 st. 1 tač. 7, alineja 2", scope := fun s => s.categoryII = true ∧ 5000 < s.kw, deontic := .duty fun _ b => b = .agency }

/-- St. 1 tač. 7, third indent, as worded: category II, each of more than 2 MW, less than 2 km apart. -/
def pairAsWorded : Norm Plant Body :=
  { source := law "čl. 139 st. 1 tač. 7, alineja 3", scope := fun s => s.categoryII = true ∧ 2000 < s.kw ∧ s.nearAnother = true, deontic := .duty fun _ b => b = .agency }

/-- The third indent where it adds to the second: up to 5 MW. -/
def pair : Norm Plant Body := { pairAsWorded with scope := fun s => pairAsWorded.scope s ∧ s.kw ≤ 5000 }

/-- St. 2 tač. 4: category II, up to 5 MW. -/
def canton : Norm Plant Body :=
  { source := law "čl. 139 st. 2 tač. 4", scope := fun s => s.categoryII = true ∧ s.kw ≤ 5000, deontic := .duty fun _ b => b = .cantonalMinistry }

/-- 3 MW on a category II river, 1.5 km from another plant of 3 MW. -/
def plant : Plant := { categoryII := true, kw := 3000, nearAnother := true }

/-- The ground of the reading: what the third indent covers beyond `pair` is the agency's already by the second. -/
theorem second_indent_covers_the_rest (s : Plant) (h : pairAsWorded.scope s) : pair.scope s ∨ large.scope s := by
  by_cases hk : s.kw ≤ 5000
  · exact Or.inl ⟨h, hk⟩
  · exact Or.inr ⟨h.1, Nat.lt_of_not_le hk⟩

theorem narrower : MoreSpecific pair canton :=
  ⟨fun _ h => ⟨h.1.1, h.2⟩, { plant with nearAnother := false }, ⟨rfl, by decide⟩, fun h => Bool.noConfusion h.1.2.2⟩

/-- **The agency issues the water acts**: one act, the narrower rule, no clause the other way. -/
theorem settled : Settled pair canton :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2746 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict pair canton :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Wherever the third indent adds something, the canton's item without an exception would name the other body. -/
theorem never_usable_otherwise (s : Plant) (h : pair.applies s) : Collide pair canton s :=
  ⟨h, Norm.applies_of_no_exceptions rfl (narrower.1 s h.1), fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The canton keeps a plant of 3 MW with none near it, and one of 1.5 MW beside another. -/
theorem canton_keeps_a_use :
    (∃ s, canton.applies s ∧ s.nearAnother = false) ∧ ∃ s, canton.applies s ∧ s.nearAnother = true ∧ ¬ pairAsWorded.scope s :=
  ⟨⟨{ plant with nearAnother := false }, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, rfl⟩,
    ⟨{ plant with kw := 1500 }, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, rfl, fun h => absurd h.2.1 (by decide)⟩⟩

/-- Control, the reading not taken: the indent as worded beside st. 2 tač. 4. The conditions cross (a plant of 6 MW near another; one of 3 MW alone). -/
theorem conflict_if_side_by_side : GenuineConflict pairAsWorded canton :=
  genuine_of_one_act (s := plant)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩ rfl
    (t₁ := { plant with kw := 6000 }) (t₂ := { plant with nearAnother := false })
    ⟨rfl, by decide, rfl⟩ (fun h => absurd h.2 (by decide)) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.2.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The twin: flood works on category II waters -/

/-- Flood works on category II waters and what they may affect. -/
structure Works where
  /-- Category I surface water. -/
  affectsWater : Bool
  /-- The water estate along category I surface water. -/
  affectsEstate : Bool
  deriving DecidableEq, Repr

/-- St. 1 tač. 9, second indent, where it adds to the first: only the water estate may be affected. -/
def estateOnly : Norm Works Body :=
  { source := law "čl. 139 st. 1 tač. 9, alineja 2", scope := fun s => s.affectsEstate = true ∧ s.affectsWater = false, deontic := .duty fun _ b => b = .agency }

/-- St. 2 tač. 6: the works do not affect category I water. -/
def cantonWorks : Norm Works Body :=
  { source := law "čl. 139 st. 2 tač. 6", scope := fun s => s.affectsWater = false, deontic := .duty fun _ b => b = .cantonalMinistry }

/-- The agency decides on these works too; the canton keeps works that affect neither. -/
theorem twin_settled : Settled estateOnly cantonWorks :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { affectsWater := false, affectsEstate := false }, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2746
