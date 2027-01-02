import BihLaw.Defeasible

/-!
# BIH-2964, cross-check (MH-3534)

Second formalization, written without reading `BihLaw.Findings.Bih2964` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3534 and the texts in `corpus/`.

**HNK čl. 3 tač. b, last sentence.** "Vanjski dijelovi kuće i stana u stambenim zgradama izuzetno se smatraju javnim mjestom, ako
su dostupna vidiku s javnog mjesta, jedino pod uvjetom kada se u njima ili iz njih muzikom, galamom i vikom narušava javni red i
mir u slučajevima posebno propisanim ovim Zakonom." Sight is asked for, hearing is not enough. "Slučajevi posebno propisani" are
read as the misdemeanours of čl. 5 committed in a public place by shouting or music; `none_if_only_flat_item` takes them as the item on flats alone.

**Čl. 3 tač. k.** "Nepotrebna buka" is sound "preko dopuštene granice intenziteta … kojom se remeti javni red i mir".

**Čl. 3 tač. j.** "Preglasna muzika" is over the prescribed level, also from "stambenih objekata", "a koja uznemirava građane i
remeti javni red i mir".

**Why a permission.** The ranges 200–500 and 500–1.000 KM share the figure 500, so as duties they do not clash. But the court sets
the fine anywhere in the range (FBiH Zakon o prekršajima čl. 22 st. 3), and the item on flats forbids what the other allows.

**One misdemeanour.** The same shouting or music is described twice by one law, so there is one breach and one fine, and čl. 24
of the FBiH Zakon o prekršajima has nothing to join. An inference; `none_if_two` is the other reading.

**Mitigation.** FBiH Zakon o prekršajima čl. 19 allows a fine below the lowest one, down to the legal minimum of 30 KM for a
natural person (čl. 22 st. 4). It is in both norms; the witness has no such circumstances.
-/

namespace BihLaw.Findings.Bih2964CrossCheck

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
  /-- "puštanje" of too loud music (čl. 3 tač. j: over the prescribed level) -/
  | playTooLoud
  /-- "izvođenje ili reprodukcija teksta, pjesama i muzike", at a permitted level -/
  | performQuiet
  /-- the same over the level -/
  | performTooLoud
  | shouting | banging | other
  deriving DecidableEq

/-- One act of one natural person. -/
structure Situation where
  place : Place
  act : Act
  /-- "dostupna vidiku s javnog mjesta" -/
  visible : Bool
  /-- "bez odobrenja ili suprotno odobrenju nadležnog organa" -/
  unapproved : Bool
  /-- the public peace is disturbed -/
  disturbsPeace : Bool
  /-- "negodovanje i uznemirenje građana ili stanara u stambenoj zgradi" -/
  discontent : Bool
  /-- shouting or banging over the permitted limit (čl. 3 tač. k); for music the act says it -/
  overLimit : Bool
  /-- čl. 19 of the FBiH Zakon o prekršajima -/
  mitigating : Bool

/-- A fine "od lo do hi" for a natural person, with čl. 19 of the FBiH Zakon o prekršajima. -/
def Range (lo hi : Nat) (s : Situation) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigating = true ∧ 30 ≤ c)) ∧ c ≤ hi

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article := article }

def IsMusic (a : Act) : Prop := a = .playTooLoud ∨ a = .performQuiet ∨ a = .performTooLoud

/-- čl. 3 tač. b. -/
def InPublic (s : Situation) : Prop :=
  s.place = .publicPlace ∨ (s.place = .balcony ∧ s.visible = true ∧ (IsMusic s.act ∨ s.act = .shouting) ∧
    s.disturbsPeace = true)

/-- čl. 5 st. 2 tač. a: "Novčanom kaznom od 200,00 - 500,00 KM … ko u stanu stvara ili izaziva nepotrebnu buku galamom,
lupanjem ili puštanjem preglasne muzike uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara u stambenoj
zgradi", with čl. 3 tač. j and k. -/
def noiseInFlat : Norm Situation Nat :=
  { source := src "čl. 5 st. 2 tač. a, čl. 3 tač. j, k"
    scope := fun s => s.place.InFlat ∧ s.disturbsPeace = true ∧ s.discontent = true ∧
      (s.act = .playTooLoud ∨ ((s.act = .shouting ∨ s.act = .banging) ∧ s.overLimit = true))
    deontic := .duty (Range 200 500) }

/-- čl. 5 st. 4 tač. h: "Novčanom kaznom od 500,00 - 1.000,00 KM … ko na javnom mjestu remeti javni red i mir puštanjem preglasne
muzike, izvođenjem ili reprodukcijom teksta, pjesama i muzike, bez odobrenja ili suprotno odobrenju nadležnog organa". The
approval is read with performing and reproducing only; `conflict_if_approval_for_all` is the other reading. -/
def musicInPublic : Norm Situation Nat :=
  { source := src "čl. 5 st. 4 tač. h, čl. 3 tač. b"
    scope := fun s => InPublic s ∧ s.disturbsPeace = true ∧
      (s.act = .playTooLoud ∨ ((s.act = .performQuiet ∨ s.act = .performTooLoud) ∧ s.unapproved = true))
    deontic := .permission (Range 500 1000) }

/-- Too loud music played without approval on a balcony seen from the street; street and tenants are disturbed. -/
def witness : Situation := ⟨.balcony, .playTooLoud, true, true, true, true, true, false⟩

/-- The witness is under both items. The one allows a fine of 1.000 KM, the other at most 500. Banging in the flat is under the
item on flats alone, music in the street under the other alone. -/
theorem conflict : GenuineConflict noiseInFlat musicInPublic := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · simp [noiseInFlat, witness, Place.InFlat]
  · simp [musicInPublic, InPublic, IsMusic, witness]
  · exact ⟨1000, by simp [Range], by simp [Range]⟩
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.insideFlat, .banging, false, true, true, true, true, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.publicPlace, .playTooLoud, true, true, true, true, true, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [musicInPublic, noiseInFlat, InPublic, IsMusic, Place.InFlat]

/-! ## Controls: the other readings -/

/-- "Bez odobrenja" read with the playing of too loud music too: the witness has no approval, so the conflict stays. -/
theorem conflict_if_approval_for_all :
    GenuineConflict noiseInFlat { musicInPublic with scope := fun s => musicInPublic.scope s ∧ s.unapproved = true } := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · simp [noiseInFlat, witness, Place.InFlat]
  · simp [musicInPublic, InPublic, IsMusic, witness]
  · exact ⟨1000, by simp [Range], by simp [Range]⟩
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.insideFlat, .banging, false, true, true, true, true, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.publicPlace, .playTooLoud, true, true, true, true, true, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [musicInPublic, noiseInFlat, InPublic, IsMusic, Place.InFlat]

/-- The item on flats as the special rule for all noise there. Nothing collides. -/
theorem none_if_flat_rule_special :
    ¬ GenuineConflict noiseInFlat { musicInPublic with exceptions := [⟨src "čl. 5 st. 2 tač. a", noiseInFlat.scope⟩] } :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- "U slučajevima posebno propisanim ovim Zakonom" read as the item on flats alone. Nothing collides. -/
theorem none_if_only_flat_item :
    ¬ GenuineConflict noiseInFlat { musicInPublic with scope := fun s => s.place = .publicPlace ∧ musicInPublic.scope s } := by
  intro ⟨s, h⟩
  have h1 : s.place = .publicPlace := h.1.2.1.1.1
  have h2 : s.place.InFlat := h.1.1.1.1
  simp [h1, Place.InFlat] at h2

/-- The definition's sentence on flats compared alone, with every kind of music of the item. -/
def musicFromBalcony : Norm Situation Nat :=
  { musicInPublic with scope := fun s => s.place = .balcony ∧ musicInPublic.scope s }

/-- So compared the conditions still cross: a performance without approval at a permitted level is no noise in a flat. -/
theorem conflict_if_flat_sentence_alone : GenuineConflict noiseInFlat musicFromBalcony := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · simp [noiseInFlat, witness, Place.InFlat]
  · simp [musicFromBalcony, musicInPublic, InPublic, IsMusic, witness]
  · exact ⟨1000, by simp [Range], by simp [Range]⟩
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.insideFlat, .banging, false, true, true, true, true, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.balcony, .performQuiet, true, true, true, true, false, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [musicFromBalcony, musicInPublic, noiseInFlat, InPublic, IsMusic, Place.InFlat]

/-- With the playing of too loud music taken out of the item as well (and always causing discontent), the heavier item is the
narrower one and prevails. -/
theorem settled_if_playing_alone :
    Settled { musicFromBalcony with
      scope := fun s => musicFromBalcony.scope s ∧ s.act = .playTooLoud ∧ s.discontent = true } noiseInFlat := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨?_, ⟨.insideFlat, .banging, false, true, true, true, true, false⟩, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨⟨h1, _, h3, _⟩, h5, h6⟩
    exact ⟨Or.inl h1, h3, h6, Or.inl h5⟩
  · simp [noiseInFlat, Place.InFlat]
  · simp [musicFromBalcony]

/-- Two misdemeanours: a fine is then imposed for one of them (`true`: the one of the permission), and each rule speaks only of
its own. Nothing collides. -/
theorem none_if_two (s : Situation) :
    ¬ ∃ c : Bool × Nat, (c.1 = true ∧ Range 500 1000 s c.2) ∧ ¬ (c.1 = false → Range 200 500 s c.2) := by
  intro ⟨_, ⟨h1, _⟩, h2⟩
  exact h2 fun h => absurd (h1.symm.trans h) (by decide)

end BihLaw.Findings.Bih2964CrossCheck
