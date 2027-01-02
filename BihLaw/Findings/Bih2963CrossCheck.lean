import BihLaw.Defeasible

/-!
# BIH-2963, cross-check (MH-3534)

Second formalization, written without reading `BihLaw.Findings.Bih2963` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3534 and the texts in `corpus/`.

**HNK čl. 3 tač. b, last sentence.** "Vanjski dijelovi kuće i stana u stambenim zgradama izuzetno se smatraju javnim mjestom, ako
su dostupna vidiku s javnog mjesta, jedino pod uvjetom kada se u njima ili iz njih muzikom, galamom i vikom narušava javni red i
mir u slučajevima posebno propisanim ovim Zakonom." Sight is asked for, hearing is not enough. "Slučajevi posebno propisani" are
read as the misdemeanours of čl. 5 committed in a public place by shouting or music; `none_if_only_flat_item` takes them as the item on flats alone.

**Čl. 3 tač. k.** "Nepotrebna buka" is sound "preko dopuštene granice intenziteta … kojom se remeti javni red i mir".

**One misdemeanour.** The same shouting or music is described twice by one law, so there is one breach and one fine, and čl. 24
of the FBiH Zakon o prekršajima has nothing to join. An inference; `none_if_two` is the other reading.

**Mitigation.** FBiH Zakon o prekršajima čl. 19 allows a fine below the lowest one, down to the legal minimum of 30 KM for a
natural person (čl. 22 st. 4). It is in both norms; the witness has no such circumstances.
-/

namespace BihLaw.Findings.Bih2963CrossCheck

open BihLaw

inductive Place where
  /-- the places of the first two sentences of čl. 3 tač. b -/
  | publicPlace
  /-- an outer part of a flat: a balcony, a terrace -/
  | balcony
  /-- the inside of a flat -/
  | insideFlat
  | elsewhere
  deriving DecidableEq

/-- "u stanu": the definition itself calls the outer parts parts of the flat ("vanjski dijelovi kuće i stana"). -/
def Place.InFlat (p : Place) : Prop := p = .balcony ∨ p = .insideFlat

inductive Act where
  | quarrel | shouting | indecentOrInsolent | banging | tooLoudMusic | other
  deriving DecidableEq

/-- One act of one natural person. -/
structure Situation where
  place : Place
  act : Act
  /-- "dostupna vidiku s javnog mjesta" -/
  visible : Bool
  /-- the public peace is disturbed -/
  disturbsPeace : Bool
  /-- "negodovanje i uznemirenje građana ili stanara u stambenoj zgradi" -/
  discontent : Bool
  /-- the sound is over the permitted limit (čl. 3 tač. k, čl. 16) -/
  overLimit : Bool
  /-- čl. 19 of the FBiH Zakon o prekršajima -/
  mitigating : Bool

/-- A fine "od lo do hi" for a natural person, with čl. 19 of the FBiH Zakon o prekršajima. -/
def Range (lo hi : Nat) (s : Situation) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigating = true ∧ 30 ≤ c)) ∧ c ≤ hi

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article := article }

/-- čl. 3 tač. b. -/
def InPublic (s : Situation) : Prop :=
  s.place = .publicPlace ∨ (s.place = .balcony ∧ s.visible = true ∧
    (s.act = .shouting ∨ s.act = .tooLoudMusic) ∧ s.disturbsPeace = true)

/-- čl. 5 st. 1 tač. a: "Novčanom kaznom od 100,00 KM … ko na javnom mjestu narušava javni red i mir svađom, vikom,
nepristojnim ili drskim ponašanjem". -/
def publicShouting : Norm Situation Nat :=
  { source := src "čl. 5 st. 1 tač. a, čl. 3 tač. b"
    scope := fun s => InPublic s ∧ s.disturbsPeace = true ∧
      (s.act = .quarrel ∨ s.act = .shouting ∨ s.act = .indecentOrInsolent)
    deontic := .duty (Range 100 100) }

/-- čl. 5 st. 2 tač. a: "Novčanom kaznom od 200,00 - 500,00 KM … ko u stanu stvara ili izaziva nepotrebnu buku galamom,
lupanjem ili puštanjem preglasne muzike uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara u stambenoj
zgradi", with čl. 3 tač. k. -/
def noiseInFlat : Norm Situation Nat :=
  { source := src "čl. 5 st. 2 tač. a, čl. 3 tač. k"
    scope := fun s => s.place.InFlat ∧ s.overLimit = true ∧ s.disturbsPeace = true ∧
      (s.act = .shouting ∨ s.act = .banging ∨ s.act = .tooLoudMusic) ∧ s.discontent = true
    deontic := .duty (Range 200 500) }

/-- Shouting over the permitted limit from a balcony seen from the street; street and tenants are disturbed. -/
def witness : Situation := ⟨.balcony, .shouting, true, true, true, true, false⟩

/-- The witness is under both items: the balcony counts as a public place and is part of the flat. One fine cannot be 100 KM
and at least 200 KM. Shouting in the street is under the first item alone, banging in the flat under the second alone. -/
theorem conflict : GenuineConflict publicShouting noiseInFlat := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · simp [publicShouting, InPublic, witness]
  · simp [noiseInFlat, witness, Place.InFlat]
  · intro c ⟨h1, h2⟩
    simp [Range, witness] at h1 h2
    omega
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.publicPlace, .shouting, true, true, true, true, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.insideFlat, .banging, false, true, true, true, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [publicShouting, noiseInFlat, InPublic, Place.InFlat]

/-! ## Controls: the other readings -/

/-- The item on flats as the special rule for all noise there. Nothing collides. -/
theorem none_if_flat_rule_special :
    ¬ GenuineConflict { publicShouting with exceptions := [⟨src "čl. 5 st. 2 tač. a", noiseInFlat.scope⟩] } noiseInFlat :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

/-- "U slučajevima posebno propisanim ovim Zakonom" read as the item on flats alone: for čl. 5 st. 1 tač. a the balcony is then
no public place. Nothing collides. -/
theorem none_if_only_flat_item :
    ¬ GenuineConflict { publicShouting with scope := fun s => s.place = .publicPlace ∧ publicShouting.scope s } noiseInFlat := by
  intro ⟨s, h⟩
  have h1 : s.place = .publicPlace := h.1.1.1.1
  have h2 : s.place.InFlat := h.1.2.1.1.1
  simp [h1, Place.InFlat] at h2

/-- The definition's sentence on flats compared alone: shouting from a balcony in view. -/
def shoutingFromBalcony : Norm Situation Nat :=
  { publicShouting with
    scope := fun s => s.place = .balcony ∧ s.visible = true ∧ s.disturbsPeace = true ∧ s.act = .shouting }

/-- Even so compared the conditions cross: shouting below the permitted limit is no "nepotrebna buka" (čl. 3 tač. k). -/
theorem conflict_if_flat_sentence_alone : GenuineConflict shoutingFromBalcony noiseInFlat := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · simp [shoutingFromBalcony, witness]
  · simp [noiseInFlat, witness, Place.InFlat]
  · intro c ⟨h1, h2⟩
    simp [Range, witness] at h1 h2
    omega
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.balcony, .shouting, true, true, true, false, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.insideFlat, .banging, false, true, true, true, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [shoutingFromBalcony, noiseInFlat, Place.InFlat]

/-- Only if that shouting is also taken as over the limit and as causing discontent is the 100 KM rule narrower; it prevails. -/
theorem settled_if_level_set_aside :
    Settled { shoutingFromBalcony with
      scope := fun s => shoutingFromBalcony.scope s ∧ s.overLimit = true ∧ s.discontent = true } noiseInFlat := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ⟨.insideFlat, .banging, false, true, true, true, false⟩, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨⟨h1, _, h3, h4⟩, h5, h6⟩
    exact ⟨Or.inl h1, h5, h3, Or.inl h4, h6⟩
  · simp [noiseInFlat, Place.InFlat]
  · simp [shoutingFromBalcony]

/-- Two misdemeanours, each with its own fine (a pair): both ranges can be kept. -/
theorem none_if_two (s : Situation) : ∃ c : Nat × Nat, Range 100 100 s c.1 ∧ Range 200 500 s c.2 :=
  ⟨(100, 200), ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2963CrossCheck
