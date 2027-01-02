import BihLaw.Defeasible

/-!
# BIH-2968, cross-check (MH-3534)

Second formalization, written without reading `BihLaw.Findings.Bih2968` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3534 and the texts in `corpus/`.

**Kanton 10 čl. 2 st. 1 tač. b, second paragraph.** "Prekršaj je počinjen na javnom mjestu i u situacijama kada su njegova obilježja
ostvarena na prostoru koji nema značaj javnog mjesta ako je to mjesto dostupno pogledu ili čujnosti s javnog mjesta (balkoni,
terase, hodnici, dvorišta, i sl.) ili je njegova posljedica nastupila na javnom mjestu". Sight or hearing is enough, and so is a
consequence in a public place.

**Čl. 2 st. 1 tač. u.** "Buka" is a sound over the permitted level "s obzirom na vrijeme i mjesto".

**Who.** One natural person acting alone and unmasked, without the aggravating circumstances of čl. 4 st. 2 and čl. 8 st. 5 to 8.

**Čl. 8 st. 2** ("bukom vozila ili iz vozila, te drugim zvukovima", 200 to 400 KM) is left out: too loud music is named in st. 3, and
the claim is about st. 1 and 3.

**One misdemeanour.** The same shouting or music is described twice by one law, so there is one breach and one fine, and čl. 24
of the FBiH Zakon o prekršajima has nothing to join. An inference; `none_if_two` is the other reading.

**Mitigation.** FBiH Zakon o prekršajima čl. 19 allows a fine below the lowest one, down to the legal minimum of 30 KM for a
natural person (čl. 22 st. 4). It is in both norms; the witness has no such circumstances.
-/

namespace BihLaw.Findings.Bih2968CrossCheck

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
  /-- playing, performing or reproducing too loud music (čl. 2 st. 1 tač. i: over the prescribed level) -/
  | tooLoudMusic
  /-- music at a permitted level -/
  | quietMusic
  /-- shouting, banging or another sound over the permitted level (čl. 2 st. 1 tač. u) -/
  | otherNoise
  | other
  deriving DecidableEq

structure Situation where
  place : Place
  act : Act
  /-- "bez potrebnog odobrenja ili protivno odobrenju nadležnog tijela" -/
  unapproved : Bool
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

/-- čl. 8 st. 1: "Tko u stanu ili zajedničkim prostorijama stvara ili izaziva buku galamom, lupanjem ili puštanjem preglasne glazbe
ili na drugi način, uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara u stambenoj zgradi, kaznit će se
novčanom kaznom od 100,00 KM do 300,00 KM." In the hours of st. 4 that paragraph takes its place. -/
def noiseInFlat : Norm Situation Nat :=
  { source := src "čl. 8 st. 1"
    scope := fun s => s.place.InBuilding ∧ (s.act = .tooLoudMusic ∨ s.act = .otherNoise) ∧
      (s.disturbsStreet = true ∨ s.disturbsTenants = true)
    exceptions := [⟨src "čl. 8 st. 4", RestHours⟩, religious]
    deontic := .duty (Range 100 300) }

/-- čl. 8 st. 3: "Tko na javnom mjestu remeti javni red i mir puštanjem, izvođenjem ili reproduciranjem preglasne glazbe ili
puštanjem, izvođenjem ili reproduciranjem glazbe bez potrebnog odobrenja ili protivno odobrenju nadležnog tijela ili stvaranjem
buke na drugi način,kaznit će se novčanom kaznom u iznosu od 500.00 KM do 1.000,00 KM." -/
def musicInPublic : Norm Situation Nat :=
  { source := src "čl. 8 st. 3, čl. 2 st. 1 tač. b"
    scope := fun s => InPublic s ∧ s.disturbsStreet = true ∧
      (s.act = .tooLoudMusic ∨ (s.act = .quietMusic ∧ s.unapproved = true) ∨ s.act = .otherNoise)
    exceptions := [religious]
    deontic := .duty (Range 500 1000) }

/-- Too loud music on an exposed balcony at noon; the street and the tenants are disturbed. -/
def witness : Situation := ⟨.flat, .tooLoudMusic, true, true, true, true, 720, false, false⟩

theorem witness_noise : noiseInFlat.applies witness :=
  ⟨by simp [noiseInFlat, witness, Place.InBuilding],
    by simp [noiseInFlat, witness, RestHours, religious]⟩

theorem witness_clash (c : Nat) : ¬ (Range 100 300 witness c ∧ Range 500 1000 witness c) := by
  intro ⟨h1, h2⟩
  simp [Range, witness] at h1 h2
  omega

/-- The witness is under st. 1 (a balcony is part of the flat) and st. 3 (an offence on a balcony in sight or hearing is committed
in a public place). One fine cannot be at most 300 KM and at least 500. Noise that only the tenants hear is under st. 1 alone,
music in the street under st. 3 alone. -/
theorem conflict : GenuineConflict noiseInFlat musicInPublic := by
  refine ⟨witness, ⟨witness_noise, ⟨?_, ?_⟩, witness_clash⟩, ?_⟩
  · simp [musicInPublic, InPublic, witness]
  · simp [musicInPublic, religious, witness]
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.flat, .tooLoudMusic, true, false, false, true, 720, false, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.publicPlace, .tooLoudMusic, true, true, true, false, 720, false, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [musicInPublic, noiseInFlat, InPublic, Place.InBuilding]

/-! ## Controls: the other readings -/

/-- St. 1 as the special rule for all noise in flats. Nothing collides. -/
theorem none_if_flat_rule_special :
    ¬ GenuineConflict noiseInFlat
      { musicInPublic with exceptions := [⟨src "čl. 8 st. 1", noiseInFlat.scope⟩, religious] } :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_cons_self ..) h.1.1.1

/-- The definition's second paragraph compared alone, for flats and common rooms, with every act of st. 3. -/
def musicFromBuilding : Norm Situation Nat :=
  { musicInPublic with scope := fun s => s.place.InBuilding ∧ musicInPublic.scope s }

/-- So compared the conditions still cross: music without approval at a permitted level is under st. 3 alone. -/
theorem conflict_if_flat_sentence_alone : GenuineConflict noiseInFlat musicFromBuilding := by
  refine ⟨witness, ⟨witness_noise, ⟨?_, ?_⟩, witness_clash⟩, ?_⟩
  · simp [musicFromBuilding, musicInPublic, InPublic, Place.InBuilding, witness]
  · simp [musicFromBuilding, musicInPublic, religious, witness]
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.flat, .tooLoudMusic, true, false, false, true, 720, false, false⟩) ?_ ?_)
      (not_moreSpecific_of (t := ⟨.flat, .quietMusic, true, true, true, true, 720, false, false⟩) ?_ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h) <;>
      simp [musicFromBuilding, musicInPublic, noiseInFlat, InPublic, Place.InBuilding]

/-- With too loud music taken alone as well, st. 3 is the narrower rule and its 500 to 1.000 KM prevail. -/
theorem settled_if_too_loud_music_alone :
    Settled { musicFromBuilding with scope := fun s => musicFromBuilding.scope s ∧ s.act = .tooLoudMusic } noiseInFlat := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨?_, ⟨.flat, .otherNoise, true, false, false, true, 720, false, false⟩, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨⟨h1, _, h3, _⟩, h5⟩
    exact ⟨h1, Or.inl h5, Or.inl h3⟩
  · simp [noiseInFlat, Place.InBuilding]
  · simp [musicFromBuilding]

/-- Two misdemeanours, each with its own fine (a pair): both ranges can be kept. -/
theorem none_if_two (s : Situation) : ∃ c : Nat × Nat, Range 100 300 s c.1 ∧ Range 500 1000 s c.2 :=
  ⟨(100, 500), ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2968CrossCheck
