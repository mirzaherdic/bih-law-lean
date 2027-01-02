import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2962, cross-check (MH-3541)

Second formalization, written without reading `BihLaw.Findings.Bih2962` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/canton-hercegovacko-neretvanski/zakon-o-javnom-redu-i-miru/`.
The general rules of `docs/method/conflicts--fines-and-penalties.md`, read before this module as the method asks, name
this finding (which facts to take and which readings to prove); the first module itself was not opened.

**The texts** (Zakon o javnom redu i miru, Službene novine Hercegovačko-neretvanskog kantona 9/09).

* čl. 5 st. 1 tač. i: "Novčanom kaznom od 100,00 KM će se kazniti za prekršaj: … ko na javnom mjestu stvara nepotrebnu buku
  pojačanim radom motornog vozila, radnih strojeva, upotrebe sirene ili rukovanjem audio-video i drugim uređajima".
* čl. 3 tač. k: 'nepotrebna buka' is 'proizvođenje zvuka i šuma preko dopuštene granice intenziteta …, kojom se remeti javni
  red i mir' (not in work rooms). Both the level and the disturbance are encoded; the witness is in the open.
* čl. 5 st. 4 tač. h: "Novčanom kaznom od 500,00 - 1.000,00 KM …: ko na javnom mjestu remeti javni red i mir puštanjem
  preglasne muzike, izvođenjem ili reprodukcijom teksta, pjesama i muzike, bez odobrenja ili suprotno odobrenju
  nadležnog organa".
* čl. 3 tač. j: 'preglasna muzika' exceeds the prescribed level, 'reprodukuje se' from venues, other public places, dwellings or
  vehicles, and disturbs citizens and public order. A live song falls under the other limb.
* čl. 16: a rulebook of the Ministry sets the permitted level. It is not in the corpus; the model takes the exceeded level
  as a fact of the case, as the claim does.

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

namespace BihLaw.Findings.Bih2962CrossCheck

open BihLaw

/-- How sound is made. -/
inductive Means where
  /-- by mouth or on an instrument, without any device -/
  | bare
  /-- a performance sent through an audio or video device (microphone, amplifier, loudspeakers) the person handles -/
  | amplified
  /-- a recording played on such a device -/
  | playback
  /-- a motor vehicle, working machine or siren -/
  | machine
  deriving Repr, DecidableEq

/-- One natural person's conduct, judged in one misdemeanour procedure. -/
structure Situation where
  /-- 'na javnom mjestu' -/
  publicPlace : Bool
  means : Means
  /-- the sound exceeds the permitted level (čl. 3 tač. j and k, čl. 16) -/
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
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article }

/-- The noise comes from one of the sources the item lists: everything but a bare voice or instrument. -/
abbrev deviceOrMachine (s : Situation) : Prop := s.means ≠ .bare

/-- No approval, or conduct against it. -/
def unapproved (s : Situation) : Prop := s.approved = false ∨ s.againstApproval = true

/-- čl. 5 st. 1 tač. i with čl. 3 tač. k: public place; sound over the permitted level that disturbs public order, from a motor
vehicle, a working machine, a siren or the handling of audio-video and other devices. The fine is fixed: 100 KM. -/
def noise : Norm Situation Fine :=
  { source := src "čl. 5 st. 1 tač. i"
    scope := fun s => s.publicPlace = true ∧ deviceOrMachine s ∧ s.overLevel = true ∧ s.disturbs = true
    deontic := .duty fun s f => within 100 100 s.mitigated f }

/-- The limb on 'puštanje' of too loud music, with the act's definition of it. -/
def loudMusic (s : Situation) : Prop := s.means = .playback ∧ s.overLevel = true

/-- čl. 5 st. 4 tač. h with čl. 3 tač. j: public place; public order disturbed by playing too loud music or by performing or
reproducing a text, songs and music; no approval of the competent body, or against it. The fine is 500 to 1.000 KM. -/
def performance : Norm Situation Fine :=
  { source := src "čl. 5 st. 4 tač. h"
    scope := fun s => s.publicPlace = true ∧ s.disturbs = true ∧ (loudMusic s ∨ s.songs = true) ∧ unapproved s
    deontic := .duty fun s f => within 500 1000 s.mitigated f }

/-- Someone sings in the square into their own amplifier and loudspeakers, over the permitted level, so that public order is
disturbed, without approval; nothing in mitigation. -/
def witness : Situation :=
  { publicPlace := true, means := .amplified, overLevel := true, songs := true, disturbs := true, approved := false,
    againstApproval := false, mitigated := false }

/-- A machine run needlessly loud: no songs or music. -/
def machineOnly : Situation := { witness with means := .machine, songs := false }

/-- Singing without any device that disturbs public order, without approval. -/
def bareVoice : Situation := { witness with means := .bare }

/-- No fine is both the fixed one and within the range, unless it is mitigated. -/
theorem no_fine_meets_both (f : Fine) : ¬ (within 100 100 false f ∧ within 500 1000 false f) := by
  intro ⟨⟨_, h1⟩, ⟨h2, _⟩⟩
  rcases h2 with h2 | ⟨h2, _⟩
  · omega
  · cases h2

theorem collide : Collide noise performance witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl, Or.inl rfl⟩, no_fine_meets_both⟩

/-- Singing through one's own loudspeakers in the square, over the permitted level, without approval and so that order is
disturbed, is needless noise made by handling devices (st. 1 tač. i: exactly 100 KM) and a disturbance by performing songs
without approval (st. 4 tač. h: at least 500 KM). Neither item is narrower (`machineOnly`, `bareVoice`); no clause orders
them. -/
theorem conflict : GenuineConflict noise performance := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := machineOnly) ⟨rfl, by decide, rfl, rfl⟩ ?_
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
  · refine not_moreSpecific_of (t := machineOnly) ⟨rfl, by decide, rfl, rfl⟩ ?_
    intro ⟨_, _, h, _⟩
    cases h
  · refine not_moreSpecific_of (t := bareVoice) ⟨rfl, rfl, rfl, Or.inl rfl⟩ ?_
    intro ⟨_, h, _⟩
    exact h rfl

/-- Only the limb on too loud music played back. -/
def loudLimb : Norm Situation Fine :=
  { performance with scope := fun s => s.publicPlace = true ∧ s.disturbs = true ∧ loudMusic s ∧ unapproved s }

/-- That limb is narrower than the item on noise and prevails. The conflict is therefore not claimed for recorded
music. -/
theorem settled_loud_limb : Settled loudLimb noise := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, machineOnly, ⟨rfl, by decide, rfl, rfl⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro s h
    have hm := h.2.2.1.1
    refine ⟨h.1, ?_, h.2.2.1.2, h.2.1⟩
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
    ⟨fun _ h => h.2, machineOnly, ⟨rfl, by decide, rfl, rfl⟩, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro ⟨⟨_, _, h, _⟩, _⟩
  cases h

/-- With mitigating circumstances (čl. 19) the collision is gone: the range may then be left downwards. -/
theorem no_collision_if_mitigated : within 100 100 true ⟨100⟩ ∧ within 500 1000 true ⟨100⟩ :=
  ⟨⟨Or.inl (by decide), by decide⟩, ⟨Or.inr ⟨rfl, by decide⟩, by decide⟩⟩

/-- If the one performance were two misdemeanours, each would have a fine of its own. -/
theorem no_collision_if_two : ∃ f g : Fine, within 100 100 false f ∧ within 500 1000 false g :=
  ⟨⟨100⟩, ⟨500⟩, ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2962CrossCheck
