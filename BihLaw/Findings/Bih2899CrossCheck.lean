import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2899, cross-check (MH-3541)

Second formalization, written without reading `BihLaw.Findings.Bih2899` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/canton-zapadnohercegovacki/zakon-o-javnom-redu-i-miru/`.
The general rules of `docs/method/conflicts--fines-and-penalties.md`, read before this module as the method asks, name
this finding (which facts to take and which readings to prove); the first module itself was not opened.

**The texts** (Zakon o javnom redu i miru, Narodne novine Županije Zapadnohercegovačke 4/09).

* čl. 9 st. 1 tač. h: "Novčanom kaznom u iznosu od 50,00 KM kaznit će se za prekršaj: … tko na javnom mjestu stvara buku
  nepotrebnim pojačanim radom motornog vozila, radnih strojeva, uporabe zvučnog uređaja na vozilu ili rukovanjem audio i
  video tehničkim uređajima". No word on approval, and none that order must be disturbed.
* čl. 10 st. 1 tač. h: "Novčanom kaznom u iznosu od 300,00 do 600,00 KM …: tko na javnom mjestu remeti javni red i mir
  puštanjem preglasne glazbe, izvođenjem ili reproduciranjem teksta, pjesama i glazbe, bez odobrenja ili protivno
  odobrenju ovlaštenog tijela".
* čl. 2 tač. g: 'preglasna glazba' exceeds the prescribed level, 'reproducira se' from a venue or another public place,
  disturbs citizens and public order. A live song is not 'reproduced': it falls under the other limb.

**Reading.** The words 'bez odobrenja ili protivno odobrenju' are read with every limb of the item on music; the witness
has no approval, so the other way of reading them changes nothing. One performance that disturbs public order is one
breach of one duty towards public order, so one fine is fixed (FBiH Zakon o prekršajima čl. 24 joins fines only for several
misdemeanours). Čl. 19 of that law lets a range be left downwards in mitigating circumstances: the witness has none.
A reprimand or a conditional sentence (čl. 25, 27) is outside the model: the case is one where a fine is imposed.

**Priority.** One act, no *posterior*, no clause. The conditions cross: a machine makes noise without songs, and bare
singing without approval disturbs order without any of the devices listed. The limb on recorded too loud music taken
alone is narrower than the item on noise and would prevail (`settled_loud_limb`), so the witness is a live
performance.
-/

namespace BihLaw.Findings.Bih2899CrossCheck

open BihLaw

/-- How sound is made. -/
inductive Means where
  /-- by mouth or on an instrument, without any device -/
  | bare
  /-- a performance sent through an audio or video device (microphone, amplifier, loudspeakers) the person handles -/
  | amplified
  /-- a recording played on such a device -/
  | playback
  /-- a motor vehicle, working machine or the sound device of a vehicle -/
  | machine
  deriving Repr, DecidableEq

/-- One natural person's conduct, judged in one misdemeanour procedure. -/
structure Situation where
  /-- 'na javnom mjestu' -/
  publicPlace : Bool
  means : Means
  /-- noise, needlessly amplified ('buku nepotrebnim pojačanim …') -/
  needlessNoise : Bool
  /-- the sound exceeds the level the competent body prescribed (čl. 2 tač. g) -/
  overLevel : Bool
  /-- a text, songs or music are performed or reproduced -/
  songs : Bool
  /-- public order is disturbed -/
  disturbs : Bool
  /-- the authorised body approved it -/
  approved : Bool
  /-- it goes against what the approval allows -/
  againstApproval : Bool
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

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article }

/-- The noise comes from one of the sources the item lists: everything but a bare voice or instrument. -/
abbrev deviceOrMachine (s : Situation) : Prop := s.means ≠ .bare

/-- No approval, or conduct against it. -/
def unapproved (s : Situation) : Prop := s.approved = false ∨ s.againstApproval = true

/-- čl. 9 st. 1 tač. h: public place; noise, needlessly amplified, from a motor vehicle, a working machine, the sound device of
a vehicle or the handling of audio and video devices. The fine is fixed: 50 KM. -/
def noise : Norm Situation Fine :=
  { source := src "čl. 9 st. 1 tač. h"
    scope := fun s => s.publicPlace = true ∧ deviceOrMachine s ∧ s.needlessNoise = true
    deontic := .duty fun s f => within 50 50 s.mitigated f }

/-- The limb on 'puštanje' of too loud music, with the act's definition of it. -/
def loudMusic (s : Situation) : Prop := s.means = .playback ∧ s.overLevel = true ∧ s.needlessNoise = true

/-- čl. 10 st. 1 tač. h: public place; public order disturbed by playing too loud music or by performing or reproducing a text,
songs and music; no approval of the authorised body, or against it. The fine is 300 to 600 KM. -/
def performance : Norm Situation Fine :=
  { source := src "čl. 10 st. 1 tač. h"
    scope := fun s => s.publicPlace = true ∧ s.disturbs = true ∧ (loudMusic s ∨ s.songs = true) ∧ unapproved s
    deontic := .duty fun s f => within 300 600 s.mitigated f }

/-- Someone sings in the square into their own amplifier and loudspeakers, needlessly loud, so that public order is
disturbed, without approval; nothing in mitigation. -/
def witness : Situation :=
  { publicPlace := true, means := .amplified, needlessNoise := true, overLevel := true, songs := true, disturbs := true, approved := false,
    againstApproval := false, mitigated := false }

/-- A machine run needlessly loud: no songs or music. -/
def machineOnly : Situation := { witness with means := .machine, songs := false }

/-- Singing without any device that disturbs public order, without approval. -/
def bareVoice : Situation := { witness with means := .bare }

/-- No fine is both the fixed one and within the range, unless it is mitigated. -/
theorem no_fine_meets_both (f : Fine) : ¬ (within 50 50 false f ∧ within 300 600 false f) := by
  intro ⟨⟨_, h1⟩, ⟨h2, _⟩⟩
  rcases h2 with h2 | ⟨h2, _⟩
  · omega
  · cases h2

theorem collide : Collide noise performance witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl, Or.inl rfl⟩, no_fine_meets_both⟩

/-- Singing through one's own loudspeakers in the square, needlessly loud, without approval and so that order is disturbed, is
noise made by handling audio devices (čl. 9 tač. h: exactly 50 KM) and a disturbance by performing songs without approval
(čl. 10 tač. h: at least 300 KM). Neither item is narrower (`machineOnly`, `bareVoice`); no clause orders them. -/
theorem conflict : GenuineConflict noise performance := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := machineOnly) ⟨rfl, by decide, rfl⟩ ?_
    intro ⟨_, _, h, _⟩
    rcases h with h | h
    · cases h.1
    · cases h
  · refine not_moreSpecific_of (t := bareVoice) ⟨rfl, rfl, Or.inr rfl, Or.inl rfl⟩ ?_
    intro ⟨_, h, _⟩
    exact h rfl

/-! ## The limbs alone -/

/-- Only the limb on performing or reproducing a text, songs and music. -/
def songsLimb : Norm Situation Fine :=
  { performance with scope := fun s => s.publicPlace = true ∧ s.disturbs = true ∧ s.songs = true ∧ unapproved s }

/-- The conflict stands on that limb alone. -/
theorem conflict_songs_limb : GenuineConflict noise songsLimb := by
  refine ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩, no_fine_meets_both⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := machineOnly) ⟨rfl, by decide, rfl⟩ ?_
    intro ⟨_, _, h, _⟩
    cases h
  · refine not_moreSpecific_of (t := bareVoice) ⟨rfl, rfl, rfl, Or.inl rfl⟩ ?_
    intro ⟨_, h, _⟩
    exact h rfl

/-- Only the limb on too loud music played back. -/
def loudLimb : Norm Situation Fine :=
  { performance with scope := fun s => s.publicPlace = true ∧ s.disturbs = true ∧ loudMusic s ∧ unapproved s }

/-- That limb is narrower than the item on noise and prevails: music over the prescribed level is taken as needless
noise. The conflict is therefore not claimed for recorded music. -/
theorem settled_loud_limb : Settled loudLimb noise := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, machineOnly, ⟨rfl, by decide, rfl⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro s h
    have hm := h.2.2.1.1
    refine ⟨h.1, ?_, h.2.2.1.2.2⟩
    intro hb
    rw [hm] at hb
    cases hb
  · intro ⟨_, _, h, _⟩
    cases h.1

/-! ## Controls: the other readings -/

/-- If the performance sent through a device were not 'rukovanje' with it (the singer is no operator), the item on noise
would not reach the singer. -/
def noiseWithoutPerformance : Norm Situation Fine :=
  { noise with scope := fun s => noise.scope s ∧ s.means ≠ .amplified }

theorem no_collision_if_singing_is_not_handling : ¬ Collide noiseWithoutPerformance performance witness :=
  fun h => h.1.1.2 rfl

/-- The item on songs cut down to performances through a device that make such noise. -/
def songsCutDown : Norm Situation Fine :=
  { performance with scope := fun s => songsLimb.scope s ∧ noise.scope s }

/-- On that division the item on songs is the narrower one and its heavier range prevails. Not taken: a rule is compared
with all its cases, and the text does not single these out. -/
theorem settled_if_cut_down : Settled songsCutDown noise := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, machineOnly, ⟨rfl, by decide, rfl⟩, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro ⟨⟨_, _, h, _⟩, _⟩
  cases h

/-- With mitigating circumstances (čl. 19) the collision is gone: the range may then be left downwards. -/
theorem no_collision_if_mitigated : within 50 50 true ⟨50⟩ ∧ within 300 600 true ⟨50⟩ :=
  ⟨⟨Or.inl (by decide), by decide⟩, ⟨Or.inr ⟨rfl, by decide⟩, by decide⟩⟩

/-- If the one performance were two misdemeanours, each would have a fine of its own. -/
theorem no_collision_if_two : ∃ f g : Fine, within 50 50 false f ∧ within 300 600 false g :=
  ⟨⟨50⟩, ⟨300⟩, ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2899CrossCheck
