import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2896, cross-check (MH-3541)

Second formalization, written without reading `BihLaw.Findings.Bih2896` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/canton-posavski/zakon-o-prekrsajima-protiv-javnog-reda-i-mira/`.
The general rules of `docs/method/conflicts--fines-and-penalties.md`, read before this module as the method asks, name
this finding (which facts to take and which readings to prove); the first module itself was not opened.

**The texts** (Zakon o prekršajima protiv javnog reda i mira, Narodne novine Županije Posavske 2/16, 18/21).

* čl. 8 st. 2 tač. f: "Novčanom kaznom od 150,00 do 450,00 KM će se kazniti za prekršaj: … tko na javnom mjestu narušava
  javni red i mir stvaranjem nepotrebne buke izvođenjem ili reprodukcijom glazbenih i drugih sadržaja, korištenjem
  glazbenih instrumenata, radio i televizijskih prijemnika i drugih zvučnih uređaja, kao i radom motornog vozila, … ili
  na drugi način". A class: needless noise, however made.
* čl. 8 st. 3 tač. l: "Novčanom kaznom od 200,00 do 600,00 KM …: tko na javnom mjestu izvođenjem, reproduciranjem
  pjesama, skladbi i tekstova ili nošenjem ili isticanjem tekstova, slika, crteža, crtanjem grafita remeti javni red i
  mir." No word on noise and none on the content of the songs.
* čl. 4 defines 'javno mjesto' for both. 'Narušava' and 'remeti' public order are taken as one result.

**Reading.** One performance that disturbs public order is one breach of one rule (do not disturb public order), so one
fine is fixed (FBiH Zakon o prekršajima čl. 24 joins fines only for several misdemeanours). The conditions cross: a horn
disturbs by noise without any song, and a banner or a quiet insulting song disturbs without noise.

**Priority.** One act: no *posterior*; crossing conditions: no *specialis*; no clause.

**Readings that would remove the conflict**, each proved below: tač. l reaches only songs that disturb by what they say
(`no_collision_if_content_only`); only its limb on songs is compared and every such disturbance is by noise
(`settled_if_songs_always_noise`); two misdemeanours (`no_collision_if_two`). For the first speaks that the
songs stand beside banners and graffiti and that tač. f already names 'izvođenje glazbenih sadržaja'; against it that
'skladbe' have no words and the text states no such limit. No words of the act decide it.
-/

namespace BihLaw.Findings.Bih2896CrossCheck

open BihLaw

/-- One person's conduct in a public place, judged in one misdemeanour procedure. -/
structure Situation where
  /-- 'na javnom mjestu' (čl. 4) -/
  publicPlace : Bool
  /-- the conduct makes 'nepotrebna buka' and disturbs public order by it -/
  disturbsByNoise : Bool
  /-- songs, compositions or texts are performed or reproduced -/
  performsSongs : Bool
  /-- texts, pictures or drawings are carried or displayed, or graffiti drawn -/
  displays : Bool
  /-- what the songs or displays say or show disturbs public order -/
  disturbsByContent : Bool
  /-- the conditions of FBiH Zakon o prekršajima čl. 19 for a milder fine are met -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The fine the court fixes, in whole KM. -/
structure Fine where
  km : Nat
  deriving Repr, DecidableEq

/-- A range `[lo, hi]` with FBiH Zakon o prekršajima (63/14, 19/25) čl. 19: where the offence had no graver
consequences and there are mitigating circumstances, the fine may go below `lo`, but not below the least statutory
fine for a natural person (30 KM, čl. 22 st. 4). -/
def within (lo hi : Nat) (mitigated : Bool) (f : Fine) : Prop :=
  (lo ≤ f.km ∨ (mitigated = true ∧ 30 ≤ f.km)) ∧ f.km ≤ hi

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Narodne novine Županije Posavske 2/16, 18/21", article }

/-- čl. 8 st. 2 tač. f: public place, public order disturbed by making needless noise, in any way ('ili na drugi
način'). The court may fine 150 to 450 KM. -/
def noise : Norm Situation Fine :=
  { source := zp "čl. 8 st. 2 tač. f"
    scope := fun s => s.publicPlace = true ∧ s.disturbsByNoise = true
    deontic := .permission fun s f => within 150 450 s.mitigated f }

/-- čl. 8 st. 3 tač. l: public place, performing or reproducing songs, compositions and texts, or carrying, displaying
or drawing, and public order disturbed by it. The fine must be 200 to 600 KM. -/
def songs : Norm Situation Fine :=
  { source := zp "čl. 8 st. 3 tač. l"
    scope := fun s => s.publicPlace = true ∧ (s.performsSongs = true ∨ s.displays = true) ∧
      (s.disturbsByNoise = true ∨ s.disturbsByContent = true)
    deontic := .duty fun s f => within 200 600 s.mitigated f }

/-- Someone sings ordinary songs in the street so loudly that public order is disturbed; nothing in mitigation. -/
def witness : Situation :=
  { publicPlace := true, disturbsByNoise := true, performsSongs := true, displays := false,
    disturbsByContent := false, mitigated := false }

/-- A horn: noise without songs or displays. -/
def horn : Situation := { witness with performsSongs := false }

/-- A banner whose text disturbs: no noise. -/
def banner : Situation :=
  { witness with performsSongs := false, displays := true, disturbsByNoise := false, disturbsByContent := true }

theorem collide : Collide noise songs witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, Or.inl rfl⟩, ⟨150⟩, ?_, ?_⟩
  · exact ⟨Or.inl (by decide), by decide⟩
  · intro ⟨h, _⟩
    rcases h with h | ⟨h, _⟩
    · exact absurd h (by decide)
    · cases h

/-- Loud singing of ordinary songs in the street that disturbs public order is needless noise (tač. f) and a disturbance
by performing songs (tač. l). A fine of 150 KM is allowed by the first and below the range of the second. Neither item
is the narrower one (`horn`, `banner`) and nothing in the act orders them. -/
theorem conflict : GenuineConflict noise songs := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := horn) ⟨rfl, rfl⟩ ?_
    intro ⟨_, h, _⟩
    rcases h with h | h <;> cases h
  · refine not_moreSpecific_of (t := banner) ⟨rfl, Or.inr rfl, Or.inr rfl⟩ ?_
    intro ⟨_, h⟩
    cases h

/-- The other end of the ranges: a fine of 500 KM, lawful under tač. l, is above the ceiling of tač. f, with or without
mitigating circumstances. -/
theorem ceiling (m : Bool) : within 200 600 m ⟨500⟩ ∧ ¬ within 150 450 m ⟨500⟩ :=
  ⟨⟨Or.inl (by decide), by decide⟩, fun h => absurd h.2 (by decide)⟩

/-! ## Controls: the other readings -/

/-- Tač. l read as reaching only songs and displays that disturb by what they say or show, so not by noise. -/
def songsByContent : Norm Situation Fine :=
  { songs with scope := fun s => s.publicPlace = true ∧ (s.performsSongs = true ∨ s.displays = true) ∧
      s.disturbsByContent = true ∧ s.disturbsByNoise = false }

theorem no_collision_if_content_only : ¬ GenuineConflict noise songsByContent := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  have h1 := ha.1.2
  have h2 := hb.1.2.2.2
  rw [h1] at h2
  cases h2

/-- Only the limb on songs, every disturbance by a song taken as one by noise. -/
def songsLimbAsNoise : Norm Situation Fine :=
  { songs with scope := fun s => s.publicPlace = true ∧ s.performsSongs = true ∧ s.disturbsByNoise = true }

/-- On that division the item on songs is the narrower one and prevails. -/
theorem settled_if_songs_always_noise : Settled songsLimbAsNoise noise := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => ⟨h.1, h.2.2⟩, horn, ⟨rfl, rfl⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro ⟨_, h, _⟩
  cases h

/-- If the one performance were two misdemeanours, each would have a fine of its own in its own range. -/
theorem no_collision_if_two (m : Bool) : ∃ f g : Fine, within 150 450 m f ∧ within 200 600 m g :=
  ⟨⟨150⟩, ⟨200⟩, ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2896CrossCheck
