import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2967: far too loud music from a car in public: 200–400 KM (Kanton 10 Zakon o javnom redu i miru čl. 8 st. 2) vs 500–1.000 KM (čl. 8 st. 3). Settled: st. 2 prevails

Formalized in MH-2849. Rejected: st. 2 is the special rule for noise from a vehicle.

**The law**: Zakon o javnom redu i miru, Narodne novine Hercegbosanske županije 6/23, 7/23, in force 2. 8. 2023. Čl. 8 is headed 'Uznemiravanje građana bukom'.
* st. 2: 'Tko na javnom mjestu remeti javni red i mir škripom guma ili bukom vozila ili iz vozila, te drugim zvukovima ili svjetlosnim znakovima, kaznit će se
  novčanom kaznom u iznosu od 200,00 KM do 400,00 KM.'
* st. 3: 'Tko na javnom mjestu remeti javni red i mir puštanjem, izvođenjem ili reproduciranjem preglasne glazbe ili puštanjem, izvođenjem ili reproduciranjem
  glazbe bez potrebnog odobrenja ili protivno odobrenju nadležnog tijela ili stvaranjem buke na drugi način,kaznit će se novčanom kaznom u iznosu od 500.00 KM do
  1.000,00 KM.'
* čl. 2 st. 1 tač. u: '”Buka” je svaki zvuk čija vrijednost prelazi propisani dozvoljeni nivo'. So music above the level is noise too.
* čl. 2 st. 1 tač. i defines 'preglasna glazba' as music in cafés, halls, clubs, 'drugim javnih mjestima i objektima slične namjene', flats or common rooms. It names
  no vehicles.

**Why st. 2 is narrower.** St. 3 closes with 'ili stvaranjem buke na drugi način': the too loud music before it is one way of making noise, a class compared whole.
St. 2 lists different facts (noise, other sounds, light signals), compared one by one. Every noise of or from a vehicle is then a case of st. 3, and not the other
way round. Were st. 2 not its exception, all vehicle noise would fall under both paragraphs, and 'bukom … iz vozila' would never apply alone. 'Iz vozila', set
beside 'vozila', is the sound that comes out of a car and is not its engine, which is music above all.

**An inference, not a clause.** Two other comparisons leave the conflict genuine: st. 3 by its words on too loud music alone (`conflict_if_music_alone`), and
st. 2 whole, with the light signals (`conflict_if_whole`).

**Other laws**: in the items of BIH-2899 and BIH-2962 the heavier item is on music without approval, not on noise made in any way, so this answer does not
carry over to them. In BIH-2896 the item that ends in 'ili na drugi način' is the lighter one, and the other item does not speak of noise.
-/

namespace BihLaw.Findings.Bih2967

/-- What disturbs. -/
inductive Means where
  /-- Music played in or from a vehicle. -/
  | vehicleMusic
  /-- The vehicle itself: engine, exhaust, tyres. -/
  | vehicleItself
  /-- Music elsewhere (a café, a loudspeaker in a square). -/
  | otherMusic
  /-- Any other sound. -/
  | otherSound
  /-- 'svjetlosnim znakovima'. -/
  | lights
  deriving Repr, DecidableEq

structure Act where
  /-- A natural person; companies, traders and responsible persons have st. 7 and 8. -/
  natural : Bool
  publicPlace : Bool
  disturbsOrder : Bool
  means : Means
  /-- Above the prescribed level: čl. 2 st. 1 tač. u. Light has no such level (`Noise`). -/
  aboveLevel : Bool
  /-- With the approval needed and in keeping with it, or none is needed. -/
  approved : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- What both paragraphs share. -/
def Base (s : Act) : Prop := s.natural = true ∧ s.publicPlace = true ∧ s.disturbsOrder = true

/-- 'Buka' (čl. 2 st. 1 tač. u): a sound above the prescribed level. -/
def Noise (s : Act) : Prop := s.means ≠ .lights ∧ s.aboveLevel = true

def Music (s : Act) : Prop := s.means = .vehicleMusic ∨ s.means = .otherMusic

/-- St. 2, 'bukom vozila ili iz vozila' (quoted above). Conditions: a natural person, a public place, order disturbed, noise of or from a vehicle.
Compliant: 200 to 400 KM. -/
def vehicleNoise : Norm Act FineKM :=
  { source := src "čl. 8 st. 2"
    enacted := 20230802
    scope := fun s => Base s ∧ Noise s ∧ (s.means = .vehicleMusic ∨ s.means = .vehicleItself)
    deontic := .duty fun _ c => 200 ≤ c ∧ c ≤ 400 }

/-- St. 3 (quoted above), whole. Conditions: a natural person, a public place, order disturbed, and noise made in any way (too loud music or other), or music
without the approval needed. Compliant: 500 to 1.000 KM. -/
def noiseAnyWay : Norm Act FineKM :=
  { source := src "čl. 8 st. 3"
    enacted := 20230802
    scope := fun s => Base s ∧ (Noise s ∨ (Music s ∧ s.approved = false))
    deontic := .duty fun _ c => 500 ≤ c ∧ c ≤ 1000 }

/-- A car parked on a square with its doors open, playing music far above the level. -/
def car : Act :=
  { natural := true, publicPlace := true, disturbsOrder := true, means := .vehicleMusic, aboveLevel := true, approved := true }

/-- A loudspeaker on the same square. -/
def loudspeaker : Act := { car with means := .otherMusic }

/-- Headlights flashed at people. -/
def flashing : Act := { car with means := .lights }

/-- Both paragraphs describe the car, and no fine is within both ranges. -/
theorem collide : Collide vehicleNoise noiseAnyWay car :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [vehicleNoise, Base, Noise, car]),
    Norm.applies_of_no_exceptions rfl (by simp [noiseAnyWay, Base, Noise, car]),
    fun _ ⟨h1, h2⟩ => absurd (Nat.le_trans h2.1 h1.2) (by decide)⟩

/-- Noise from a vehicle is the narrower case of noise made in any way, in one act and without a clause on priority: st. 2 prevails, 200 to 400 KM. -/
theorem settled : Settled vehicleNoise noiseAnyWay :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2.1⟩,
      loudspeaker, by simp [noiseAnyWay, Base, Noise, loudspeaker, car], by simp [vehicleNoise, loudspeaker, car]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict vehicleNoise noiseAnyWay :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## The comparisons not taken -/

/-- St. 3 by its words on too loud music alone. -/
def loudMusicAlone : Norm Act FineKM :=
  { noiseAnyWay with scope := fun s => Base s ∧ Music s ∧ s.aboveLevel = true }

/-- An engine far too loud. -/
def engine : Act := { car with means := .vehicleItself }

/-- Then the conditions cross (an engine; a loudspeaker), and the conflict would be genuine. -/
theorem conflict_if_music_alone : GenuineConflict vehicleNoise loudMusicAlone :=
  ⟨car,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [vehicleNoise, Base, Noise, car]),
      Norm.applies_of_no_exceptions rfl (by simp [loudMusicAlone, Base, Music, car]),
      fun _ ⟨h1, h2⟩ => absurd (Nat.le_trans h2.1 h1.2) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := engine) (by simp [vehicleNoise, Base, Noise, engine, car]) (by simp [loudMusicAlone, Music, engine, car]))
      (not_moreSpecific_of (t := loudspeaker) (by simp [loudMusicAlone, Base, Music, loudspeaker, car]) (by simp [vehicleNoise, loudspeaker, car]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 2 whole: noise of or from a vehicle, 'drugi zvukovi' (not music elsewhere) and light signals. -/
def paragraph2Whole : Norm Act FineKM :=
  { vehicleNoise with scope := fun s => Base s ∧ s.means ≠ .otherMusic }

/-- Then light signals, which are no noise, make the conditions cross, and the conflict would be genuine. -/
theorem conflict_if_whole : GenuineConflict paragraph2Whole noiseAnyWay :=
  ⟨car,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [paragraph2Whole, Base, car]),
      Norm.applies_of_no_exceptions rfl (by simp [noiseAnyWay, Base, Noise, car]),
      fun _ ⟨h1, h2⟩ => absurd (Nat.le_trans h2.1 h1.2) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := flashing) (by simp [paragraph2Whole, Base, flashing, car])
        (by simp [noiseAnyWay, Noise, Music, flashing, car]))
      (not_moreSpecific_of (t := loudspeaker) (by simp [noiseAnyWay, Base, Noise, loudspeaker, car]) (by simp [paragraph2Whole, loudspeaker, car]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1): nothing collides either -/

/-- The fines fixed for each of two misdemeanours. -/
structure Fixings where
  forVehicleNoise : FineKM
  forNoise : FineKM
  deriving Repr, DecidableEq

def vehicleNoiseIfTwo : Norm Act Fixings :=
  { source := vehicleNoise.source, scope := vehicleNoise.scope, deontic := .duty fun _ f => 200 ≤ f.forVehicleNoise ∧ f.forVehicleNoise ≤ 400 }

def noiseAnyWayIfTwo : Norm Act Fixings :=
  { source := noiseAnyWay.source, scope := noiseAnyWay.scope, deontic := .duty fun _ f => 500 ≤ f.forNoise ∧ f.forNoise ≤ 1000 }

theorem no_collision_if_two (s : Act) : ¬ Collide vehicleNoiseIfTwo noiseAnyWayIfTwo s :=
  fun ⟨_, _, h⟩ => h ⟨200, 500⟩ ⟨⟨by decide, by decide⟩, by decide, by decide⟩

end BihLaw.Findings.Bih2967
