import BihLaw.Defeasible

/-!
# BIH-2900, cross-check (MH-3534)

Second formalization, written without reading `BihLaw.Findings.Bih2900` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3534 and the texts in `corpus/`.

**ŽZH čl. 2 tač. a, last sentence.** "Iznimno javnim mjestom se smatra dio kuće ili stana u stambenoj zgradi, kada je zbog
blizine i izloženosti vidiku ili slušnom opažanju s javnog mjesta i izvršenom radnjom narušen javni red i mir."
So a part of a flat counts when it is near and exposed to sight or hearing from a public place and the act disturbed the peace.

**One misdemeanour.** The same shouting or music is described twice by one law, so there is one breach and one fine, and čl. 24
of the FBiH Zakon o prekršajima has nothing to join. An inference; `none_if_two` is the other reading.

**Mitigation.** FBiH Zakon o prekršajima čl. 19 allows a fine below the lowest one, down to the legal minimum of 30 KM for a
natural person (čl. 22 st. 4). It is in both norms; the witness has no such circumstances.
-/

namespace BihLaw.Findings.Bih2900CrossCheck

open BihLaw

inductive Place where
  /-- a street, a square and the other places of the first sentence of čl. 2 tač. a -/
  | publicPlace
  /-- a part of a house or of a flat in a residential building, its balcony included -/
  | dwelling
  | elsewhere
  deriving DecidableEq

inductive Act where
  | quarrel | shouting | indecentOrInsolent | banging | tooLoudMusic | other
  deriving DecidableEq

/-- One act of one natural person. -/
structure Situation where
  place : Place
  act : Act
  /-- "zbog blizine i izloženosti vidiku ili slušnom opažanju s javnog mjesta" -/
  exposed : Bool
  /-- the act disturbed the peace of people in the public place -/
  disturbsStreet : Bool
  /-- the act caused "negodovanje i uznemirenje" of the tenants of the building -/
  disturbsTenants : Bool
  /-- "nepotrebna" (čl. 10 tač. g); the law does not define it and names no level of sound -/
  unnecessary : Bool
  /-- čl. 19 of the FBiH Zakon o prekršajima -/
  mitigating : Bool

/-- A fine "od lo do hi" for a natural person, with čl. 19 of the FBiH Zakon o prekršajima. -/
def Range (lo hi : Nat) (s : Situation) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigating = true ∧ 30 ≤ c)) ∧ c ≤ hi

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article := article }

/-- čl. 2 tač. a: a public place, or by way of exception an exposed part of a dwelling. -/
def InPublic (s : Situation) : Prop :=
  s.place = .publicPlace ∨ (s.place = .dwelling ∧ s.exposed = true ∧ s.disturbsStreet = true)

/-- čl. 9 tač. a: "Novčanom kaznom u iznosu od 50,00 KM kaznit će se … tko na javnom mjestu remeti javni red i mir svađom,
vikom, nepristojnim ili drskim ponašanjem". -/
def publicShouting : Norm Situation Nat :=
  { source := src "čl. 9 st. 1 tač. a, čl. 2 st. 1 tač. a"
    scope := fun s => InPublic s ∧ s.disturbsStreet = true ∧
      (s.act = .quarrel ∨ s.act = .shouting ∨ s.act = .indecentOrInsolent)
    deontic := .duty (Range 50 50) }

/-- čl. 10 tač. g: "Novčanom kaznom u iznosu od 300,00 do 600,00 KM … tko u kući ili stanu stambene zgrade stvara ili izaziva
nepotrebnu buku galamom, lupanjem ili puštanjem pretjerano glasne glazbe zbog čega dolazi do negodovanja i uznemirenja građana
ili stanara u stambenoj zgradi". -/
def noiseInFlat : Norm Situation Nat :=
  { source := src "čl. 10 st. 1 tač. g"
    scope := fun s => s.place = .dwelling ∧ s.unnecessary = true ∧
      (s.act = .shouting ∨ s.act = .banging ∨ s.act = .tooLoudMusic) ∧
      (s.disturbsStreet = true ∨ s.disturbsTenants = true)
    deontic := .duty (Range 300 600) }

/-- Needless shouting from an exposed balcony that disturbs the street and the tenants; no mitigating circumstances. -/
def witness : Situation := ⟨.dwelling, .shouting, true, true, true, true, false⟩

/-- The witness is under čl. 9 tač. a (the balcony counts as a public place) and under čl. 10 tač. g (it is part of the flat).
One fine cannot be 50 KM and at least 300 KM. The conditions cross: shouting in the street is under the first alone, banging
inside the flat under the second alone. -/
theorem conflict : GenuineConflict publicShouting noiseInFlat := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · simp [publicShouting, InPublic, witness]
  · simp [noiseInFlat, witness]
  · intro c ⟨h1, h2⟩
    simp [Range, witness] at h1 h2
    omega
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.publicPlace, .shouting, true, true, false, true, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.dwelling, .banging, false, false, true, true, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [publicShouting, noiseInFlat, InPublic]

/-! ## Controls: the other readings -/

/-- čl. 10 tač. g read as the special rule for all noise made in a flat: an exception of čl. 9. Nothing collides. -/
theorem none_if_flat_rule_special :
    ¬ GenuineConflict { publicShouting with exceptions := [⟨src "čl. 10 st. 1 tač. g", noiseInFlat.scope⟩] } noiseInFlat :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

/-- The definition's sentence on flats compared alone, for shouting, with every such shouting taken as needless noise. -/
def shoutingFromFlat : Norm Situation Nat :=
  { publicShouting with
    scope := fun s => s.place = .dwelling ∧ s.exposed = true ∧ s.disturbsStreet = true ∧ s.act = .shouting ∧
      s.unnecessary = true }

/-- So compared, čl. 9 is the narrower rule and its 50 KM prevail. -/
theorem settled_if_flat_sentence_alone : Settled shoutingFromFlat noiseInFlat := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ⟨.dwelling, .banging, false, false, true, true, false⟩, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨h1, _, h3, h4, h5⟩
    exact ⟨h1, h5, Or.inl h4, Or.inl h3⟩
  · simp [noiseInFlat]
  · simp [shoutingFromFlat]

/-- Two misdemeanours, each with its own fine (a pair): both ranges can be kept. -/
theorem none_if_two (s : Situation) : ∃ c : Nat × Nat, Range 50 50 s c.1 ∧ Range 300 600 s c.2 :=
  ⟨(50, 300), ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2900CrossCheck
