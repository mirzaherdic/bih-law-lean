import BihLaw.Defeasible

/-!
# BIH-2969, cross-check (MH-3534)

Second formalization, written without reading `BihLaw.Findings.Bih2969` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3534 and the texts in `corpus/`.

**Kanton 10 čl. 2 st. 1 tač. b, second paragraph.** "Prekršaj je počinjen na javnom mjestu i u situacijama kada su njegova obilježja
ostvarena na prostoru koji nema značaj javnog mjesta ako je to mjesto dostupno pogledu ili čujnosti s javnog mjesta (balkoni,
terase, hodnici, dvorišta, i sl.) ili je njegova posljedica nastupila na javnom mjestu". Sight or hearing is enough, and so is a
consequence in a public place.

**Čl. 2 st. 1 tač. u.** "Buka" is a sound over the permitted level "s obzirom na vrijeme i mjesto".

**Who.** One natural person acting alone and unmasked, without the aggravating circumstances of čl. 4 st. 2 and čl. 8 st. 5 to 8.

**Čl. 2 st. 1 tač. n.** "Vika" is "verbalno izražavanje jakog intenziteta": no level is set, so shouting need not be "buka".

**Why a permission.** The ranges 100–300 and 200–400 KM overlap, so as duties they do not clash. But the court sets the fine anywhere
in the range (FBiH Zakon o prekršajima čl. 22 st. 3), and čl. 4 st. 1 forbids the 400 KM that čl. 8 st. 4 allows.

**One misdemeanour.** The same shouting or music is described twice by one law, so there is one breach and one fine, and čl. 24
of the FBiH Zakon o prekršajima has nothing to join. An inference; `none_if_two` is the other reading.

**Mitigation.** FBiH Zakon o prekršajima čl. 19 allows a fine below the lowest one, down to the legal minimum of 30 KM for a
natural person (čl. 22 st. 4). It is in both norms; the witness has no such circumstances.
-/

namespace BihLaw.Findings.Bih2969CrossCheck

open BihLaw

inductive Place where
  /-- the places of the first paragraph of čl. 2 st. 1 tač. b -/
  | publicPlace
  /-- a flat, its balcony included -/
  | flat
  /-- "zajedničke prostorije" of a residential building -/
  | commonRooms
  | elsewhere
  deriving DecidableEq

def Place.InBuilding (p : Place) : Prop := p = .flat ∨ p = .commonRooms

inductive Act where
  /-- "vika", "galama" -/
  | shouting
  /-- quarrel, insult, belittling, indecent or insolent behaviour -/
  | otherOfArticle4
  /-- banging, too loud music, another way of making noise -/
  | otherNoise
  | other
  deriving DecidableEq

structure Situation where
  place : Place
  act : Act
  /-- the sound is over the permitted level: "buka" (čl. 2 st. 1 tač. u) -/
  overLevel : Bool
  /-- "dostupno pogledu ili čujnosti s javnog mjesta" -/
  exposed : Bool
  /-- the act disturbs the peace of people in a public place -/
  disturbsStreet : Bool
  /-- "negodovanje i uznemirenje" of the tenants of the building -/
  disturbsTenants : Bool
  /-- minutes since midnight -/
  minute : Nat
  /-- a regular activity of a religious community (čl. 8 st. 10) -/
  religiousActivity : Bool
  /-- čl. 19 of the FBiH Zakon o prekršajima -/
  mitigating : Bool

/-- A fine "od lo do hi" for a natural person, with čl. 19 of the FBiH Zakon o prekršajima. -/
def Range (lo hi : Nat) (s : Situation) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigating = true ∧ 30 ≤ c)) ∧ c ≤ hi

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article := article }

/-- čl. 2 st. 1 tač. b. -/
def InPublic (s : Situation) : Prop :=
  s.place = .publicPlace ∨ s.exposed = true ∨ s.disturbsStreet = true

/-- "u vremenu od 15.00 do 17.00 i od 22.00 do 06.00 sati" (čl. 8 st. 4). -/
def RestHours (s : Situation) : Prop :=
  (900 ≤ s.minute ∧ s.minute ≤ 1020) ∨ 1320 ≤ s.minute ∨ s.minute ≤ 360

/-- čl. 8 st. 10: "Ne smatraju se uznemiravanjem građana bukom redovne aktivnosti vjerskih zajednica." -/
def religious : Exception Situation := ⟨src "čl. 8 st. 10", fun s => s.religiousActivity = true⟩

/-- čl. 4 st. 1: "Tko na javnom mjestu remeti javni red i mir svađom, vikom, vrijeđanjem,omalovažavanjem. nepristojnim ili drskim
ponašanjem, kaznit će se novčanom kaznom u iznosu od 100,00 KM do 300,00 KM." -/
def publicShouting : Norm Situation Nat :=
  { source := src "čl. 4 st. 1, čl. 2 st. 1 tač. b"
    scope := fun s => InPublic s ∧ s.disturbsStreet = true ∧ (s.act = .shouting ∨ s.act = .otherOfArticle4)
    deontic := .duty (Range 100 300) }

/-- čl. 8 st. 4: "Tko prekršaj iz stavka (1) ovog članka počini u vremenu od 15.00 do 17.00 i od 22.00 do 06.00 sati, kaznit će se
novčanom kaznom od 200,00 KM do 400,00 KM", with st. 1: "Tko u stanu ili zajedničkim prostorijama stvara ili izaziva buku galamom,
lupanjem ili puštanjem preglasne glazbe ili na drugi način, uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara
u stambenoj zgradi". -/
def noiseAtNight : Norm Situation Nat :=
  { source := src "čl. 8 st. 4, čl. 8 st. 1"
    scope := fun s => s.place.InBuilding ∧ (s.act = .shouting ∨ s.act = .otherNoise) ∧ s.overLevel = true ∧
      (s.disturbsStreet = true ∨ s.disturbsTenants = true) ∧ RestHours s
    exceptions := [religious]
    deontic := .permission (Range 200 400) }

/-- Shouting over the permitted level from an exposed balcony at 23.00; the street and the tenants are disturbed. -/
def witness : Situation := ⟨.flat, .shouting, true, true, true, true, 1380, false, false⟩

theorem witness_night : noiseAtNight.applies witness :=
  ⟨by simp [noiseAtNight, witness, Place.InBuilding, RestHours], by simp [noiseAtNight, witness, religious]⟩

/-- The witness is under čl. 4 st. 1 (an offence on a balcony in sight or hearing is committed in a public place) and čl. 8 st. 4 (a
balcony is part of the flat, at night). The one allows at most 300 KM, the other 400. Shouting in the street is under the first
alone, banging in the flat at night under the second alone. -/
theorem conflict : GenuineConflict publicShouting noiseAtNight := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, witness_night, ?_⟩, ?_⟩
  · simp [publicShouting, InPublic, witness]
  · exact ⟨400, by simp [Range], by simp [Range]⟩
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.publicPlace, .shouting, true, true, true, false, 1380, false, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.flat, .otherNoise, true, false, false, true, 1380, false, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [publicShouting, noiseAtNight, InPublic, Place.InBuilding, RestHours]

/-! ## Controls: the other readings -/

/-- Čl. 8 as the special rule for all noise in flats. Nothing collides. -/
theorem none_if_flat_rule_special :
    ¬ GenuineConflict { publicShouting with exceptions := [⟨src "čl. 8 st. 4", noiseAtNight.scope⟩] } noiseAtNight :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

/-- The definition's second paragraph compared alone: shouting from flats and common rooms. -/
def shoutingFromBuilding : Norm Situation Nat :=
  { publicShouting with scope := fun s => s.place.InBuilding ∧ s.disturbsStreet = true ∧ s.act = .shouting }

/-- So compared the conditions still cross: čl. 8 st. 4 asks for an hour and a level of sound that čl. 4 does not. -/
theorem conflict_if_flat_sentence_alone : GenuineConflict shoutingFromBuilding noiseAtNight := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, witness_night, ?_⟩, ?_⟩
  · simp [shoutingFromBuilding, Place.InBuilding, witness]
  · exact ⟨400, by simp [Range], by simp [Range]⟩
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.flat, .shouting, false, true, true, true, 720, false, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.flat, .otherNoise, true, false, false, true, 1380, false, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [shoutingFromBuilding, noiseAtNight, Place.InBuilding, RestHours]

/-- Only with the hour and the level put into čl. 4 too is it the narrower rule; its ceiling of 300 KM then prevails. -/
theorem settled_if_hour_and_level_set_aside :
    Settled { shoutingFromBuilding with
      scope := fun s => shoutingFromBuilding.scope s ∧ s.overLevel = true ∧ RestHours s } noiseAtNight := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨?_, ⟨.flat, .otherNoise, true, false, false, true, 1380, false, false⟩, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨⟨h1, h2, h3⟩, h4, h5⟩
    exact ⟨h1, Or.inl h3, h4, Or.inl h2, h5⟩
  · simp [noiseAtNight, Place.InBuilding, RestHours]
  · simp [shoutingFromBuilding]

/-- Two misdemeanours: a fine is then imposed for one of them (`true`: the one of the permission), and each rule speaks only of
its own. Nothing collides. -/
theorem none_if_two (s : Situation) :
    ¬ ∃ c : Bool × Nat, (c.1 = true ∧ Range 200 400 s c.2) ∧ ¬ (c.1 = false → Range 100 300 s c.2) := by
  intro ⟨_, ⟨h1, _⟩, h2⟩
  exact h2 fun h => absurd (h1.symm.trans h) (by decide)

end BihLaw.Findings.Bih2969CrossCheck
