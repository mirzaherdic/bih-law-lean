import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0720, cross-check (MH-1117)

Second formalization, written without reading `BihLaw.Findings.Bih0720` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1117 and the text in `corpus/` of the Zakon o prostornom
uređenju i građenju of Zeničko-dobojski kanton (17/23, 12/26), called ZPU below.

**The two regimes of čl. 114.** St. 1 lists works that need no building permit, but for which st. 2 has an urban
planning consent issued "koja u ovim slučajevima važi kao odobrenje za građenje". St. 8 lists works for which neither
the permit, "ni urbanistička saglasnost, odnosno lokacijska informacija", is needed. Fences and retaining walls toward
the neighbours stand in both: from above 1,0 m to 3,0 m in st. 1 tač. c, up to 1,6 m in st. 8 tač. b, and (fences
only) tač. c.

**No clause orders them.** St. 8 does not say 'izuzetno' or 'osim', st. 1 does not refer to st. 8, and čl. 113 st. 2
sends all "slučajevi iz člana 114." to the consent. St. 9 names the works of st. 1 and st. 8 side by side.
-/

namespace BihLaw.Findings.Bih0720CrossCheck

open BihLaw

/-- What is built on the parcel, toward the neighbours. -/
inductive Work where
  | fence
  | retainingWall
  | other
  deriving DecidableEq, Repr

/-- The main building of the parcel. -/
inductive Main where
  /-- 'porodična kuća', čl. 2 st. 39: up to 400 m2, for housing only, on its own building parcel -/
  | familyHouse
  /-- another building of čl. 114 st. 1 tač. a: a holiday home, residential or mixed building up to 200 m2 -/
  | otherOfItemA
  | none
  deriving DecidableEq, Repr

/-- The act on which the main building was allowed. -/
inductive MainAct where
  | buildingPermit
  /-- an urban planning consent valid as the building permit (čl. 114 st. 2) -/
  | consentAsPermit
  | none
  deriving DecidableEq, Repr

/-- A new structure to be built on a parcel in the canton. -/
structure Situation where
  work : Work
  /-- it stands toward the neighbours ('prema susjedima') -/
  towardNeighbours : Bool
  /-- height above ground level, in centimetres -/
  heightCm : Nat
  main : Main
  mainAct : MainAct
  /-- it serves the regular use of the main building ('namijenjene su redovnoj upotrebi') -/
  servesMain : Bool
  /-- it is part of arranging the yard of the main building ('uređenje okućnice') -/
  yardWork : Bool
  /-- the parcel is privately owned -/
  privateParcel : Bool
  /-- it serves to prevent or protect against a natural disaster or destruction, in the danger or right after it
  (čl. 115 st. 1) -/
  disasterProtection : Bool
  /-- the assembly or the council has banned building in the area (čl. 10) -/
  buildingBan : Bool
  deriving DecidableEq, Repr

/-- What the investor does. -/
structure Conduct where
  builds : Bool
  hasPermit : Bool
  hasConsent : Bool
  deriving DecidableEq, Repr

def zpu (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju"
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

/-- Čl. 114 st. 1 tač. c: "pomoćne građevine koje se grade na parceli za koju je izdato odobrenje za građenje ili
urbanistička saglasnost koja vrijedi kao odobrenje za građenje, a namijenjene su redovnoj upotrebi porodične kuće i
objekata iz tačke a), što podrazumijeva: … ograda i potpornih zidova prema susjedima visine iznad 1,0 m do 3,0 m od
nivoa tla". St. 2: "Za radove iz stava (1) ovog člana izdaje se urbanistička saglasnost koja u ovim slučajevima važi
kao odobrenje za građenje." It is a duty: čl. 113 st. 2 ("može pristupiti građenju građevine na osnovu odobrenja za
građenje, osim u slučajevima iz člana 114. ovog zakona, kada se građenje građevine može vršiti na osnovu izdate
urbanističke saglasnosti"), čl. 144 st. 1 ("Građenje građevine bez odobrenja za građenje nije dozvoljeno") and the
fine of čl. 172 st. 1 tač. d for building without the consent of čl. 114 st. 2. Whoever builds must hold the consent;
a building permit is accepted too, the reading kinder to the investor. Exception, čl. 115 st. 1: "bez odobrenja za
građenje mogu se graditi one građevine koje služe sprečavanju ili zaštiti od djelovanja tih pojava". -/
def consentNeeded : Norm Situation Conduct :=
  { source := zpu "čl. 114 st. 1 tač. c, st. 2; čl. 113 st. 2; čl. 144 st. 1"
    enacted := 20231125
    scope := fun s =>
      (s.work = .fence ∨ s.work = .retainingWall) ∧ s.towardNeighbours = true ∧
      100 < s.heightCm ∧ s.heightCm ≤ 300 ∧
      (s.main = .familyHouse ∨ s.main = .otherOfItemA) ∧
      (s.mainAct = .buildingPermit ∨ s.mainAct = .consentAsPermit) ∧ s.servesMain = true
    exceptions := [{ source := zpu "čl. 115 st. 1", holds := fun s => s.disasterProtection = true }]
    deontic := .duty fun _ c => c.builds = true → c.hasConsent = true ∨ c.hasPermit = true }

/-- A ban on building takes the freedom of čl. 114 st. 8 away: čl. 10 st. 2, "ne dozvoljava nikakva izgradnja, osim
tekućeg održavanja …". -/
def ban : Exception Situation := { source := zpu "čl. 10 st. 2", holds := fun s => s.buildingBan = true }

/-- Čl. 114 st. 8: "Odobrenje za građenje, kao ni urbanistička saglasnost, odnosno lokacijska informacija nisu
potrebni za sljedeće zahvate: … b) uređenje okućnice porodičnog stambenog objekta za koji je izdato odobrenje za
građenje, što podrazumijeva građenje: ograda prema susjedima i potpornih zidova visine do 1,6 m od nivoa tla". Read
narrowly: the house was allowed by a building permit proper, not a consent valid as one. 'Prema susjedima' stands with
the fences only. Building is allowed whatever documents the investor holds. -/
def freeInYard : Norm Situation Conduct :=
  { source := zpu "čl. 114 st. 8 tač. b"
    enacted := 20231125
    scope := fun s =>
      ((s.work = .fence ∧ s.towardNeighbours = true) ∨ s.work = .retainingWall) ∧ s.heightCm ≤ 160 ∧
      s.main = .familyHouse ∧ s.mainAct = .buildingPermit ∧ s.yardWork = true
    exceptions := [ban]
    deontic := .permission fun _ c => c.builds = true }

/-- Čl. 114 st. 8 tač. c: "ograda prema susjedima visine do 1,6 m od nivoa tla na parcelama koje se nalaze u privatnom
vlasništvu". Fences only, with or without a house. -/
def freeOnPrivateParcel : Norm Situation Conduct :=
  { source := zpu "čl. 114 st. 8 tač. c"
    enacted := 20231125
    scope := fun s =>
      s.work = .fence ∧ s.towardNeighbours = true ∧ s.heightCm ≤ 160 ∧ s.privateParcel = true
    exceptions := [ban]
    deontic := .permission fun _ c => c.builds = true }

/-- Building with neither the permit nor the consent. -/
def bare : Conduct := { builds := true, hasPermit := false, hasConsent := false }

theorem consentNeeded_applies {s : Situation} (h : consentNeeded.scope s) (hd : s.disasterProtection = false) :
    consentNeeded.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [consentNeeded, List.mem_singleton] at he
  subst he
  simp [hd]

theorem not_banned {s : Situation} (hb : s.buildingBan = false) : ∀ e ∈ [ban], ¬ e.holds s := by
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  simp [ban, hb]

/-- Wherever both conditions hold, outside a disaster and a ban, st. 8 tač. b and the consent collide. -/
theorem collides_yard {s : Situation} (h : consentNeeded.scope s) (hf : freeInYard.scope s)
    (hd : s.disasterProtection = false) (hb : s.buildingBan = false) : Collide consentNeeded freeInYard s :=
  ⟨consentNeeded_applies h hd, ⟨hf, not_banned hb⟩, bare, rfl, by simp [bare]⟩

/-- The same for st. 8 tač. c. -/
theorem collides_private {s : Situation} (h : consentNeeded.scope s) (hf : freeOnPrivateParcel.scope s)
    (hd : s.disasterProtection = false) (hb : s.buildingBan = false) :
    Collide consentNeeded freeOnPrivateParcel s :=
  ⟨consentNeeded_applies h hd, ⟨hf, not_banned hb⟩, bare, rfl, by simp [bare]⟩

/-- A fence of 1,5 m toward the neighbours, in the yard of a family house built on a building permit, on a private
parcel; no disaster, no ban. -/
def witness : Situation :=
  { work := .fence, towardNeighbours := true, heightCm := 150, main := .familyHouse, mainAct := .buildingPermit
    servesMain := true, yardWork := true, privateParcel := true, disasterProtection := false, buildingBan := false }

/-- The same fence, 2,5 m high: only the consent regime. -/
def high : Situation := { witness with heightCm := 250 }

/-- The same fence, 0,8 m high: only the free regime. -/
def low : Situation := { witness with heightCm := 80 }

/-- The witness is higher than 1,0 m and not over 3,0 m, on a permitted parcel, for the family house: st. 1 tač. c. It
is not over 1,6 m, in the yard of a family house with a building permit: st. 8 tač. b. St. 2 forbids building it
without the consent, st. 8 allows it. The conditions cross (a fence of 2,5 m, one of 0,8 m), so neither provision is
the special one, and both are of one act: genuine. -/
theorem conflict : GenuineConflict consentNeeded freeInYard :=
  ⟨witness, collides_yard (by simp [consentNeeded, witness]) (by simp [freeInYard, witness]) rfl rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := high) (by simp [consentNeeded, high, witness]) (by simp [freeInYard, high, witness]))
      (not_moreSpecific_of (t := low) (by simp [freeInYard, low, witness]) (by simp [consentNeeded, low, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same witness under st. 8 tač. c: the fence is on a privately owned parcel. -/
theorem conflict_private : GenuineConflict consentNeeded freeOnPrivateParcel :=
  ⟨witness, collides_private (by simp [consentNeeded, witness]) (by simp [freeOnPrivateParcel, witness]) rfl rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := high) (by simp [consentNeeded, high, witness])
        (by simp [freeOnPrivateParcel, high, witness]))
      (not_moreSpecific_of (t := low) (by simp [freeOnPrivateParcel, low, witness])
        (by simp [consentNeeded, low, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: up to 1,0 m and above 1,6 m nothing collides. The defect is the band between the two figures. -/
theorem no_collide_outside_band (s : Situation) (h : s.heightCm ≤ 100 ∨ 160 < s.heightCm) :
    ¬ Collide consentNeeded freeInYard s ∧ ¬ Collide consentNeeded freeOnPrivateParcel s := by
  constructor
  · intro ⟨ha, hb, _⟩
    have h1 := ha.1.2.2.1
    have h2 := hb.1.2.1
    omega
  · intro ⟨ha, hb, _⟩
    have h1 := ha.1.2.2.1
    have h2 := hb.1.2.2.1
    omega

end BihLaw.Findings.Bih0720CrossCheck
