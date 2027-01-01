import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2962: songs performed through loudspeakers in public, above the permitted level and without approval: 100 KM (HNK Zakon o javnom redu i miru čl. 5 st. 1 tač. i) vs 500–1.000 KM (čl. 5 st. 4 tač. h)

Formalized in MH-2849 together with BIH-2899 (the same two items in another canton).

**The law**: Zakon o javnom redu i miru, Službene novine Hercegovačko-neretvanskog kantona 9/09, in force 8. 1. 2010.
* čl. 5 st. 1: 'Novčanom kaznom od 100,00 KM će se kazniti za prekršaj: … i) ko na javnom mjestu stvara nepotrebnu buku pojačanim radom motornog vozila, radnih
  strojeva, upotrebe sirene ili rukovanjem audio-video i drugim uređajima,'. 'Od 100,00 KM' is read as a fixed sum, as in BIH-2958: st. 2 to 4 write two amounts.
* čl. 5 st. 4: 'Novčanom kaznom od 500,00 - 1.000,00 KM će se kazniti za prekršaj : … h) ko na javnom mjestu remeti javni red i mir puštanjem preglasne muzike,
  izvođenjem ili reprodukcijom teksta, pjesama i muzike, bez odobrenja ili suprotno odobrenju nadležnog organa,'
* čl. 3 tač. k: '“Nepotrebna buka”, u smislu ovog Zakona, je proizvođenje zvuka i šuma preko dopuštene granice intenziteta …, kojom se remeti javni red i mir.'
* čl. 3 tač. j: '“Preglasna muzika” je ona muzika koja prelazi jačinu propisanog zvuka i šuma i koja se reprodukuje iz ugostiteljskih objekata, … ili drugih
  javnih mjesta …, stambenih objekata ili motornih vozila, a koja uznemirava građane i remeti javni red i mir.'

**Does 'without approval' make the heavier item the narrower one?** Only for recorded music above the permitted level. There every case is also a case of
čl. 5 st. 1 tač. i, so taken by itself that limb is narrower and the heavier fine prevails (`settled_if_recorded_loud_music_alone`). The item has a second limb,
performing or playing text, songs and music. It asks for no loudness and no device: unamplified singing that disturbs is no case of čl. 5 st. 1 tač. i, and noise with
an approval, or from an engine, is no case of the heavier item. The conditions cross. `conflict` therefore takes a live performance over loudspeakers, which
is no 'puštanje' and not under the definition of too loud music (čl. 3 tač. j: 'koja se reprodukuje iz'): it collides whether the heavier item is compared whole or by that limb
(`conflict_performance_alone`). `conflict_recorded` is the recorded case, if the item is compared whole.

**Readings not taken.** If the definition of too loud music covered live performance and its limb governed all such music, the pair would be settled for the
heavier item (`settled_if_loud_limb_covers_performance`). Against it: čl. 3 tač. j speaks only of music that 'se reprodukuje', and the item names 'izvođenjem' apart. If the two are two misdemeanours, each has its own fine
(FBiH Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, čl. 24 st. 1): `no_collision_if_two`. Read as one (čl. 2 st. 1), an inference: the
same person, the same performance, the same disturbance.

**Mitigation.** FBiH Zakon o prekršajima čl. 19 lets the court go below the minimum with mitigating circumstances and no graver consequences, down to 30 KM
(čl. 22 st. 4). It is part of what the heavier range allows here; the witness has none (`shared_if_mitigated` shows the other case).
-/

namespace BihLaw.Findings.Bih2962

/-- Where the sound comes from. -/
inductive Sound where
  /-- A recording played on a device ('puštanje', 'reproduciranje'). -/
  | recording
  /-- Songs, music or text performed live through a microphone and loudspeakers ('izvođenje', with an audio device). -/
  | amplifiedPerformance
  /-- The same without any device. -/
  | unamplifiedPerformance
  /-- An engine, a machine or another device of čl. 5 st. 1 tač. i. -/
  | engine
  deriving Repr, DecidableEq

inductive Loudness where
  | moderate
  /-- Needlessly loud, but not above the prescribed level. -/
  | needless
  /-- Above the prescribed level of sound. -/
  | aboveLevel
  deriving Repr, DecidableEq

structure Act where
  /-- A natural person fined for their own act, outside a company or a shop (čl. 6 has one range for both items for companies and their responsible persons). -/
  privatePerson : Bool
  publicPlace : Bool
  sound : Sound
  loudness : Loudness
  /-- With the approval of the authority and in keeping with it. -/
  approved : Bool
  disturbsOrder : Bool
  /-- No graver consequences and mitigating circumstances (FBiH Zakon o prekršajima čl. 19). -/
  mitigating : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article }

/-- čl. 5 st. 1 tač. i (quoted above). Conditions: a private person, a public place, sound above the permitted level that disturbs order (čl. 3 tač. k), made with an engine, a machine or an
audio or video device. Compliant: exactly 100 KM. -/
def noise : Norm Act FineKM :=
  { source := src "čl. 5 st. 1 tač. i"
    enacted := 20100108
    scope := fun s => s.privatePerson = true ∧ s.publicPlace = true ∧ s.loudness = .aboveLevel ∧ s.disturbsOrder = true ∧ s.sound ≠ .unamplifiedPerformance
    deontic := .duty fun _ c => c = 100 }

/-- The heavier range: 500 to 1000 KM, or below it down to 30 KM with mitigating circumstances. -/
def Range (s : Act) (c : FineKM) : Prop := c ≤ 1000 ∧ (500 ≤ c ∨ (s.mitigating = true ∧ 30 ≤ c))

/-- Recorded music above the prescribed level ('puštanjem' with the definition of too loud music). -/
def RecordedLoudMusic (s : Act) : Prop := s.sound = .recording ∧ s.loudness = .aboveLevel

/-- Text, songs or music performed or played, at any loudness. -/
def Performance (s : Act) : Prop := s.sound ≠ .engine

/-- What both limbs share: a private person, a public place, order disturbed, no approval or against it. -/
def Base (s : Act) : Prop :=
  s.privatePerson = true ∧ s.publicPlace = true ∧ s.disturbsOrder = true ∧ s.approved = false

/-- čl. 5 st. 4 tač. h (quoted above), compared whole. -/
def music : Norm Act FineKM :=
  { source := src "čl. 5 st. 4 tač. h"
    enacted := 20100108
    scope := fun s => Base s ∧ (RecordedLoudMusic s ∨ Performance s)
    deontic := .duty Range }

/-- A group sings through a microphone and loudspeakers in a park at night, above the permitted level, without approval; the neighbours are disturbed. -/
def park : Act :=
  { privatePerson := true, publicPlace := true, sound := .amplifiedPerformance, loudness := .aboveLevel, approved := false,
    disturbsOrder := true, mitigating := false }

/-- The same songs from a recording. -/
def recorded : Act := { park with sound := .recording }

/-- Unamplified singing that disturbs. -/
def unamplified : Act := { park with sound := .unamplifiedPerformance }

/-- The same noise with an approval. -/
def withApproval : Act := { park with approved := true }

/-- An engine run far too loud. -/
def engineNoise : Act := { park with sound := .engine }

theorem no_common_fine {s : Act} (h : s.mitigating = false) (c : FineKM) : ¬ (c = 100 ∧ Range s c) := by
  intro ⟨hc, _, h2⟩
  subst hc
  rcases h2 with h2 | ⟨h2, _⟩
  · exact absurd h2 (by decide)
  · rw [h] at h2; exact Bool.noConfusion h2

/-- The witness in words: a group sings through loudspeakers in a park at night, above the permitted level, without approval, and disturbs the neighbours. That is
noise made with audio devices (čl. 5 st. 1 tač. i: exactly 100 KM) and disturbing order by performing songs without approval (čl. 5 st. 4 tač. h: at least
500 KM). No amount is both. The conditions cross (`engineNoise`, `unamplified`), it is one act, and no clause orders the items. -/
theorem conflict : GenuineConflict noise music :=
  ⟨park,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [noise, park]),
      Norm.applies_of_no_exceptions rfl (by simp [music, Base, Performance, park]), no_common_fine rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := engineNoise) (by simp [noise, engineNoise, park])
        (by simp [music, Base, RecordedLoudMusic, Performance, engineNoise, park]))
      (not_moreSpecific_of (t := unamplified) (by simp [music, Base, Performance, unamplified, park]) (by simp [noise, unamplified, park]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same for recorded music, if the heavier item is compared whole. -/
theorem conflict_recorded : GenuineConflict noise music :=
  ⟨recorded,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [noise, recorded, park]),
      Norm.applies_of_no_exceptions rfl (by simp [music, Base, Performance, recorded, park]), no_common_fine rfl⟩,
    conflict.elim fun _ h => h.2⟩

/-! ## The limbs one by one -/

/-- The limb on performing and playing, and of čl. 5 st. 1 tač. i the limb on audio and video devices. -/
def performanceAlone : Norm Act FineKM := { music with scope := fun s => Base s ∧ Performance s }

def deviceNoiseAlone : Norm Act FineKM := { noise with scope := fun s => noise.scope s ∧ s.sound ≠ .engine }

/-- Compared limb by limb the performance still collides: the approval is what čl. 5 st. 1 tač. i does not ask for, the device what the heavier item does not. -/
theorem conflict_performance_alone : GenuineConflict deviceNoiseAlone performanceAlone :=
  ⟨park,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [deviceNoiseAlone, noise, park]),
      Norm.applies_of_no_exceptions rfl (by simp [performanceAlone, Base, Performance, park]), no_common_fine rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := withApproval) (by simp [deviceNoiseAlone, noise, withApproval, park])
        (by simp [performanceAlone, Base, withApproval, park]))
      (not_moreSpecific_of (t := unamplified) (by simp [performanceAlone, Base, Performance, unamplified, park])
        (by simp [deviceNoiseAlone, noise, unamplified, park]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

def recordedAlone : Norm Act FineKM := { music with scope := fun s => Base s ∧ RecordedLoudMusic s }

/-- Recorded music above the level without approval, taken by itself, is always noise of čl. 5 st. 1 tač. i and not the other way round: the heavier fine prevails. -/
theorem settled_if_recorded_loud_music_alone : Settled recordedAlone noise :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s ⟨⟨h1, h2, h3, _⟩, h5, h6⟩ => by simp [noise, h1, h2, h3, h5, h6],
      engineNoise, by simp [noise, engineNoise, park], by simp [recordedAlone, RecordedLoudMusic, engineNoise, park]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The limb on too loud music if it also covered what is performed live through loudspeakers. -/
def loudLimbWide : Norm Act FineKM :=
  { music with scope := fun s => Base s ∧ (s.sound = .recording ∨ s.sound = .amplifiedPerformance) ∧ s.loudness = .aboveLevel }

theorem settled_if_loud_limb_covers_performance : Settled loudLimbWide noise :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s ⟨⟨h1, h2, h3, _⟩, h5, h6⟩ => by rcases h5 with h5 | h5 <;> simp [noise, h1, h2, h3, h5, h6],
      engineNoise, by simp [noise, engineNoise, park], by simp [loudLimbWide, engineNoise, park]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With mitigating circumstances 100 KM honours both items. -/
theorem shared_if_mitigated : (100 : FineKM) = 100 ∧ Range { park with mitigating := true } 100 :=
  ⟨rfl, by decide, Or.inr ⟨rfl, by decide⟩⟩

/-! ## Two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1)

'Ukoliko okrivljeni jednom ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini prekršaj …' -/

/-- The fines fixed for each of two misdemeanours. -/
structure Fixings where
  forNoise : FineKM
  forMusic : FineKM
  deriving Repr, DecidableEq

def noiseIfTwo : Norm Act Fixings :=
  { source := noise.source, scope := noise.scope, deontic := .duty fun _ f => f.forNoise = 100 }

def musicIfTwo : Norm Act Fixings :=
  { source := music.source, scope := music.scope, deontic := .duty fun s f => Range s f.forMusic }

theorem no_collision_if_two (s : Act) : ¬ Collide noiseIfTwo musicIfTwo s :=
  fun ⟨_, _, h⟩ => h ⟨100, 500⟩ ⟨rfl, by decide, Or.inl (by decide)⟩

end BihLaw.Findings.Bih2962
