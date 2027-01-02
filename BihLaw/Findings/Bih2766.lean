import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2766: a natural person who hunts in the closed season: 1.000–1.500 KM (FBiH Zakon o lovstvu čl. 84 st. 1 tač. 1) vs 500–1.500 KM (čl. 85 st. 1 tač. 2)

Formalized in MH-1989. Text: Službene novine Federacije BiH 4/06, 8/10, 81/14; the amounts are of 8/10.
* čl. 84 st. 1: 'Novčanom kaznom u iznosu od 1.000 KM do 1.500 KM kaznit će se za prekršaj fizičko lice ako. 1. za vrijeme zabrane lova ili lovostaja proganja, lovi ili uznemirava divljač, ili na neki drugi način ugrožava opstanak divljači (član 14. stav 2.);'
* čl. 85 st. 1: 'Novčanom kaznom u iznosu od 500 KM do 1.500 KM … 2. lovi divljač nedozvoljenim sredstvima, na nepropisan način i izvan određenog vremena (član 9. stav 2.);'
* čl. 9 st. 2: 'Lov divljači može se vršiti samo dozvoljenim sredstvima, na propisan način i u određeno vrijeme.'
* čl. 14 st. 2: 'Za vrijeme zabrane lova ili lovostaja određena vrsta divljači se ne smije loviti, proganjati, ili namjerno uznemirivati, ako zakonom nije drukčije određeno.' St. 4 allows the shooting of sick or wounded game at that time.
* FBiH Zakon o prekršajima (63/14, 19/25) čl. 2 st. 1, 19, 22 st. 4, 24 st. 1.

**How the words are read.**
* The three circumstances of tač. 2 are a list, one of which is enough, since čl. 9 st. 2 sets three duties. An inference; with all three needed together the conflict stays for the hunter who does all three (`conflict_if_cumulative`).
* The ban on hunting in the closed season (čl. 14 st. 2) and the duty to hunt only at the set time (čl. 9 st. 2) are one rule stated twice, so there is one misdemeanour. An inference; `no_collision_if_two` shows the other reading.
* Each item is compared whole, and they cross: chasing game in the closed season falls only under čl. 84, hunting by a forbidden means in the open season only under čl. 85.

**The open doubt.** Means, way and time are different facts, and so are hunting and chasing. If they are compared one by one, hunting in the closed season stands against hunting at a wrong time. Then it turns on 'određeno vrijeme':
* if it also covers the hours (čl. 57 st. 1 al. 11, 'u noćima bez mjesečine'), čl. 84 is the narrower rule and prevails (`settled_if_one_by_one`);
* if it is only the season (čl. 24 st. 1: the minister prescribes the 'vrijeme lova lovostajem zaštićene divljači'), the conditions are equal and the conflict stays (`conflict_if_one_by_one_season_only`).
No words decide.
-/

namespace BihLaw.Findings.Bih2766

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu",
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article }

/-- What a natural person does to game. -/
structure Act where
  hunts : Bool
  /-- Chases the game or disturbs it on purpose. -/
  chasesOrDisturbs : Bool
  /-- Endangers its survival in another way. -/
  endangersOtherwise : Bool
  /-- The species is in its closed season or under a ban on hunting. -/
  closedSeason : Bool
  /-- The law allows the act at that time: sick or wounded game (čl. 14 st. 4), or another rule of a law. -/
  allowedByLaw : Bool
  forbiddenMeans : Bool
  improperWay : Bool
  /-- A moonless night (čl. 57 st. 1 al. 11). -/
  moonlessNight : Bool
  /-- Mitigating circumstances and no graver consequences (ZP čl. 19). -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

/-- In the closed season or under a ban, and no rule allows the act then. -/
def InClosedSeason (s : Act) : Prop := s.closedSeason = true ∧ s.allowedByLaw = false

/-- 'izvan određenog vremena': in the closed season or at a forbidden hour. -/
def WrongTime (s : Act) : Prop := InClosedSeason s ∨ s.moonlessNight = true

/-- A fine of the heavier range: at most 1.500 KM; at least 1.000 KM, or with mitigation (ZP čl. 19) the least statutory fine for a natural person, 30 KM (ZP čl. 22 st. 4). -/
def InHeavierRange (s : Act) (c : FineKM) : Prop :=
  c ≤ 1500 ∧ (1000 ≤ c ∨ (s.mitigated = true ∧ 30 ≤ c))

/-- čl. 84 st. 1 tač. 1 (quoted above). Conditions: the closed season or a ban, with no rule that allows the act; the person chases, hunts, disturbs or otherwise endangers the game. Compliant: a fine of its range. -/
def heavier : Norm Act FineKM :=
  { source := src "čl. 84 st. 1 tač. 1"
    scope := fun s => InClosedSeason s ∧ (s.hunts = true ∨ s.chasesOrDisturbs = true ∨ s.endangersOtherwise = true)
    deontic := .duty InHeavierRange }

/-- čl. 85 st. 1 tač. 2 (quoted above). Conditions: the person hunts; by a forbidden means, in an improper way or at a wrong time. Allowed: 500 to 1.500 KM. -/
def lighter : Norm Act FineKM :=
  { source := src "čl. 85 st. 1 tač. 2"
    scope := fun s => s.hunts = true ∧ (s.forbiddenMeans = true ∨ s.improperWay = true ∨ WrongTime s)
    deontic := .permission fun _ c => 500 ≤ c ∧ c ≤ 1500 }

/-- A hunter shoots a healthy roebuck in its closed season, with a hunting rifle and by day; nothing mitigates. -/
def roebuck : Act :=
  { hunts := true, chasesOrDisturbs := false, endangersOtherwise := false, closedSeason := true, allowedByLaw := false, forbiddenMeans := false, improperWay := false, moonlessNight := false, mitigated := false }

/-- Somebody only chases game in the closed season: čl. 84 only. -/
def chase : Act := { roebuck with hunts := false, chasesOrDisturbs := true }

/-- A hunt by a forbidden means in the open season: čl. 85 only. -/
def trap : Act := { roebuck with closedSeason := false, forbiddenMeans := true }

/-- A hunt on a moonless night in the open season. -/
def night : Act := { roebuck with closedSeason := false, moonlessNight := true }

theorem closed : InClosedSeason roebuck := ⟨rfl, rfl⟩

/-- 700 KM is below the heavier range for who has no mitigating circumstances. -/
theorem below {s : Act} (h : s.mitigated = false) : ¬ InHeavierRange s 700 := by
  simp [InHeavierRange, h]

/-- The witness in words: the hunter above hunts in the closed season (čl. 84) and outside the set time (čl. 85). Čl. 85 allows a fine of 700 KM; čl. 84 forbids every fine below 1.000 KM. Neither item is the narrower, and both stand in one act
without a clause between them. -/
theorem conflict : GenuineConflict lighter heavier :=
  ⟨roebuck,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inl closed))⟩, Norm.applies_of_no_exceptions rfl ⟨closed, Or.inl rfl⟩,
      700, ⟨by decide, by decide⟩, below rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := trap) (by simp [lighter, trap, roebuck]) (by simp [heavier, InClosedSeason, trap, roebuck]))
      (not_moreSpecific_of (t := chase) (by simp [heavier, InClosedSeason, chase, roebuck]) (by simp [lighter, chase, roebuck]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Hunting in the closed season, alone. -/
def heavierHunting : Norm Act FineKM := { heavier with scope := fun s => InClosedSeason s ∧ s.hunts = true }

/-- Hunting at a wrong time, alone; the hours count. -/
def lighterTime : Norm Act FineKM := { lighter with scope := fun s => s.hunts = true ∧ WrongTime s }

/-- Hunting at a wrong time, alone; 'određeno vrijeme' is only the season. -/
def lighterSeason : Norm Act FineKM := { lighter with scope := fun s => s.hunts = true ∧ InClosedSeason s }

theorem settled_if_one_by_one : Settled heavierHunting lighterTime :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2, Or.inl h.1⟩, night, by simp [lighterTime, WrongTime, night, roebuck], by simp [heavierHunting, InClosedSeason, night, roebuck]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem conflict_if_one_by_one_season_only : GenuineConflict lighterSeason heavierHunting :=
  ⟨roebuck,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, closed⟩, Norm.applies_of_no_exceptions rfl ⟨closed, rfl⟩,
      700, ⟨by decide, by decide⟩, below rfl⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h.2, h.1⟩, fun h => ⟨h.2, h.1⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- tač. 2, if its 'i' asks for all three circumstances together. -/
def lighterAll : Norm Act FineKM :=
  { lighter with scope := fun s => s.hunts = true ∧ s.forbiddenMeans = true ∧ s.improperWay = true ∧ WrongTime s }

/-- A hunter who does all three in the closed season. -/
def allThree : Act := { roebuck with forbiddenMeans := true, improperWay := true }

theorem conflict_if_cumulative : GenuineConflict lighterAll heavier :=
  ⟨allThree,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, Or.inl rfl⟩,
      700, ⟨by decide, by decide⟩, below rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { allThree with closedSeason := false, moonlessNight := true })
        (by simp [lighterAll, WrongTime, allThree, roebuck]) (by simp [heavier, InClosedSeason, allThree, roebuck]))
      (not_moreSpecific_of (t := roebuck) ⟨closed, Or.inl rfl⟩ (by simp [lighterAll, roebuck]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The fines fixed for each of two misdemeanours (ZP čl. 24 st. 1). -/
structure Fixings where
  underArt84 : FineKM
  underArt85 : FineKM
  deriving Repr, DecidableEq

def heavierIfTwo : Norm Act Fixings :=
  { source := heavier.source, scope := heavier.scope, deontic := .duty fun s f => InHeavierRange s f.underArt84 }

def lighterIfTwo : Norm Act Fixings :=
  { source := lighter.source, scope := lighter.scope, deontic := .duty fun _ f => 500 ≤ f.underArt85 ∧ f.underArt85 ≤ 1500 }

theorem no_collision_if_two (s : Act) : ¬ Collide heavierIfTwo lighterIfTwo s :=
  fun ⟨_, _, h⟩ => h ⟨1200, 700⟩ ⟨⟨by decide, Or.inl (by decide)⟩, by decide, by decide⟩

end BihLaw.Findings.Bih2766
