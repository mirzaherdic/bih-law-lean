import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2896: songs played so loudly in public that order is disturbed: 150–450 KM (ŽP Zakon o prekršajima protiv javnog reda i mira čl. 8 st. 2 tač. f) vs 200–600 KM (čl. 8 st. 3 tač. l)

Formalized in MH-2849, on the shape of BIH-0096 and BIH-0274 (two fine ranges for one misdemeanour).

**The law**: Zakon o prekršajima protiv javnog reda i mira, Narodne novine Županije Posavske 2/16, 18/21 (18/21 changes čl. 4 only), in force 27. 4. 2016.
* čl. 8 st. 2: 'Novčanom kaznom od 150,00 do 450,00 KM će se kazniti za prekršaj: … f) tko na javnom mjestu narušava javni red i mir stvaranjem nepotrebne
  buke izvođenjem ili reprodukcijom glazbenih i drugih sadržaja, korištenjem glazbenih instrumenata, radio i televizijskih prijemnika i drugih zvučnih
  uređaja, kao i radom motornog vozila, prijevozom, utovarom, istovarom, uporabom sirene, rukovanjem predmetima ili na drugi način,'
* čl. 8 st. 3: 'Novčanom kaznom od 200,00 do 600,00 KM će se kazniti za prekršaj: … l) tko na javnom mjestu izvođenjem, reproduciranjem pjesama, skladbi i
  tekstova ili nošenjem ili isticanjem tekstova, slika, crteža, crtanjem grafita remeti javni red i mir.'
* Čl. 8 is headed 'Prekršaji i novčane kazne za fizičke osobe'; legal and responsible persons have čl. 9 (st. 3 names tač. f).

**Specialis.** Neither item asks for an approval. Tač. f closes with 'ili na drugi način', so its list gives the ways of one thing, needless noise: a class,
compared whole. In tač. l songs and banners are different facts, compared one by one; `conflict_songs_alone` keeps the songs only. The conditions cross either
way: a lorry is not a song, and a song that disturbs without being loud is not noise.

**Readings the text leaves open** (the finding stays a `candidate`):
* tač. f taken limb by limb: the limb on music is then narrower than tač. l, and the lower range prevails (`settled_if_music_limb_alone`);
* tač. l meant for what disturbs by its content, as banners and graffiti do: a song that disturbs only by its loudness is then outside it
  (`no_collision_if_content_only`). For it: the words beside it, and čl. 9 st. 3 and čl. 10 st. 2, which know only tač. f for companies and cafés. Against it:
  'skladbi', compositions that need no words, and no word on content;
* two misdemeanours, each with its own fine (FBiH Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, čl. 24 st. 1): `no_collision_if_two`.
  Read here as one (čl. 2 st. 1): the same person disturbs the same order in the same place by the same playing.

A range is read as in BIH-0096: a permission to fine within it and a duty to stay within it. Čl. 19 (mitigation) lowers only a minimum and plays no part.
-/

namespace BihLaw.Findings.Bih2896

/-- What disturbs. -/
inductive Means where
  /-- 'izvođenjem, reproduciranjem pjesama, skladbi i tekstova'; of these the musical ones are 'glazbeni sadržaji'. -/
  | song
  /-- 'nošenjem ili isticanjem tekstova, slika, crteža, crtanjem grafita'. -/
  | display
  /-- 'radom motornog vozila, prijevozom, utovarom, istovarom, uporabom sirene, rukovanjem predmetima ili na drugi način'. -/
  | otherSound
  deriving Repr, DecidableEq

/-- An act and its offender. -/
structure Act where
  /-- A natural person fined for their own act (čl. 8), not as a responsible person (čl. 9). -/
  natural : Bool
  /-- 'na javnom mjestu' (čl. 4). -/
  publicPlace : Bool
  means : Means
  /-- It makes needless noise ('nepotrebna buka', not defined in the law). -/
  needlessNoise : Bool
  /-- Its content (words, message) disturbs. Used only for a reading not taken. -/
  contentDisturbs : Bool
  /-- 'narušava javni red i mir', 'remeti javni red i mir'. -/
  disturbsOrder : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Narodne novine Županije Posavske 2/16, 18/21", article }

/-- Čl. 8 st. 2 tač. f (quoted above). Conditions: a natural person, a public place, needless noise made in any way, order disturbed.
A banner makes no noise. Compliant: 150 to 450 KM. -/
def noise : Norm Act FineKM :=
  { source := src "čl. 8 st. 2 tač. f"
    enacted := 20160427
    scope := fun s => s.natural = true ∧ s.publicPlace = true ∧ s.disturbsOrder = true ∧ s.needlessNoise = true ∧ s.means ≠ .display
    deontic := .duty fun _ c => 150 ≤ c ∧ c ≤ 450 }

/-- Čl. 8 st. 3 tač. l (quoted above). Conditions: a natural person, a public place, songs, compositions or texts performed or played, or texts, pictures or
graffiti shown, order disturbed. Allowed: 200 to 600 KM. -/
def songs : Norm Act FineKM :=
  { source := src "čl. 8 st. 3 tač. l"
    enacted := 20160427
    scope := fun s => s.natural = true ∧ s.publicPlace = true ∧ s.disturbsOrder = true ∧ s.means ≠ .otherSound
    deontic := .permission fun _ c => 200 ≤ c ∧ c ≤ 600 }

/-- Songs from a loudspeaker in a square at night, far too loud; the words offend nobody. -/
def square : Act :=
  { natural := true, publicPlace := true, means := .song, needlessNoise := true, contentDisturbs := false, disturbsOrder := true }

/-- A lorry unloaded at night with needless noise. -/
def lorry : Act := { square with means := .otherSound }

/-- Songs that disturb though they are not loud. -/
def softSong : Act := { square with needlessNoise := false, contentDisturbs := true }

/-- The witness in words: a man plays songs from a loudspeaker in a square at night, so loudly that order is disturbed. That is needless noise made by playing
musical content (tač. f) and disturbing order by playing songs (tač. l). The court may fine him 550 KM under tač. l; tač. f stops at 450 KM. The conditions
cross (`lorry`, `softSong`), it is one act, and no clause orders the items. -/
theorem conflict : GenuineConflict songs noise :=
  ⟨square,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [songs, square]), Norm.applies_of_no_exceptions rfl (by simp [noise, square]),
      550, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := softSong) (by simp [songs, softSong, square]) (by simp [noise, softSong, square]))
      (not_moreSpecific_of (t := lorry) (by simp [noise, lorry, square]) (by simp [songs, lorry, square]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other divisions and readings -/

/-- Tač. l with its limb on songs only. -/
def songsAlone : Norm Act FineKM :=
  { songs with scope := fun s => s.natural = true ∧ s.publicPlace = true ∧ s.disturbsOrder = true ∧ s.means = .song }

/-- The conflict does not rest on the banners and graffiti of tač. l. -/
theorem conflict_songs_alone : GenuineConflict songsAlone noise :=
  ⟨square,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [songsAlone, square]), Norm.applies_of_no_exceptions rfl (by simp [noise, square]),
      550, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := softSong) (by simp [songsAlone, softSong, square]) (by simp [noise, softSong, square]))
      (not_moreSpecific_of (t := lorry) (by simp [noise, lorry, square]) (by simp [songsAlone, lorry, square]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Tač. f with its limb on music only ('izvođenjem ili reprodukcijom glazbenih … sadržaja'). -/
def musicNoiseAlone : Norm Act FineKM :=
  { noise with
    scope := fun s => s.natural = true ∧ s.publicPlace = true ∧ s.disturbsOrder = true ∧ s.needlessNoise = true ∧ s.means = .song }

/-- Taken limb by limb, tač. f on loud music is the narrower rule and prevails: 150 to 450 KM. -/
theorem settled_if_music_limb_alone : Settled musicNoiseAlone songs :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.1, by rw [h.2.2.2.2]; decide⟩,
      softSong, by simp [songs, softSong, square], by simp [musicNoiseAlone, noise, softSong, square]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Tač. l for what disturbs by its content. -/
def songsByContent : Norm Act FineKM :=
  { songs with scope := fun s => songs.scope s ∧ s.contentDisturbs = true }

/-- On that reading nothing collides for a song that disturbs by its loudness alone. -/
theorem no_collision_if_content_only : ¬ Collide songsByContent noise square :=
  fun h => Bool.noConfusion h.1.1.2

/-! ## Two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1)

'Ukoliko okrivljeni jednom ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini prekršaj …' -/

inductive Item where
  | noise
  | songs
  deriving Repr, DecidableEq

/-- A fine fixed for one of two misdemeanours. -/
structure Fixing where
  item : Item
  amount : FineKM
  deriving Repr, DecidableEq

def noiseIfTwo : Norm Act Fixing :=
  { source := noise.source, scope := noise.scope
    deontic := .duty fun _ f => f.item = .noise → 150 ≤ f.amount ∧ f.amount ≤ 450 }

def songsIfTwo : Norm Act Fixing :=
  { source := songs.source, scope := songs.scope
    deontic := .permission fun _ f => f.item = .songs ∧ 200 ≤ f.amount ∧ f.amount ≤ 600 }

theorem no_collision_if_two (s : Act) : ¬ Collide songsIfTwo noiseIfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Item.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2896
