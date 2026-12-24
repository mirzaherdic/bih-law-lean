import BihLaw.Defeasible

/-!
# BIH-0750, cross-check (MH-1128)

Written from the articles, without the first module. A ready-made montage object or kiosk of up to 12 m² may be placed
without a building permit (čl. 109 st. 1 tač. b, st. 2); a temporary montage object to be used for more than 90 days may
be placed only on the basis of one (čl. 123 st. 1).
-/

namespace BihLaw.Findings.Bih0750CrossCheck

/-- Zakon o prostornom uređenju i građenju BPK Goražde: the consolidated text 7/13 with 16/13, 6/15, 7/17, 8/22,
11/24 and 7/26 applied (`corpus/canton-bosansko-podrinjski/zakon-o-prostornom-uredjenju-i-gradjenju`). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski"
    rank := .law
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26"
    article := article }

/-- An object about to be placed. -/
structure Object where
  /-- 'montažni objekat' or 'kiosk', 'gotove konstrukcije' (čl. 109 st. 1 tač. b). -/
  readyMadeMontage : Bool
  /-- Its area in dm² ('površine do 12 m2' = 1200 dm²). -/
  areaDm2 : Nat
  /-- 'privremena građevina' (čl. 2 st. 1 tač. 31): of 'montažno demontažne izvedbe' or light materials, 'sa jasno
  definiranim ograničenim rokom upotrebe'. -/
  temporary : Bool
  /-- 'za potrebe sajmova i javnih manifestacija'. -/
  forFairOrEvent : Bool
  /-- The fair or event is 'odobren po posebnom propisu' (čl. 109 st. 5 tač. e). -/
  eventApproved : Bool
  /-- Days it is to stand and be used, from its placing. -/
  days : Nat

/-- How the investor goes about placing it. -/
structure Placing where
  /-- a final 'odobrenje za građenje' (for a temporary building, that of čl. 123) was obtained -/
  buildingPermit : Bool
  /-- 'riješeni imovinsko-pravni odnosi o čemu postoji valjan dokaz' / 'dokaz o pravu građenja' (čl. 114) -/
  rightProved : Bool
  /-- 'uredno zatražena i dobivena lokacijska informacija' -/
  locationInformation : Bool
  /-- or 'urbanistička saglasnost' -/
  planningConsent : Bool
  /-- 'odgovarajući projekat za izvođenje sa elaboratom o iskolčavanju' -/
  designWithStakingStudy : Bool
  /-- 'izvršeno njegovo iskolčavanje od strane ovlaštenog organa' -/
  stakedOut : Bool

/-- The conditions of čl. 109 st. 2, all required ('jedino ako su prethodno …, … , … te …'); the location information
and the planning consent are alternatives ('odnosno'). -/
def Placing.MeetsSt2 (c : Placing) : Prop :=
  c.rightProved = true ∧ (c.locationInformation = true ∨ c.planningConsent = true) ∧
    c.designWithStakingStudy = true ∧ c.stakedOut = true

/-- Čl. 109 st. 1 tač. b: "Odobrenje za građenje nije potrebno za: … postavljanje montažnih objekata i kioska gotove
konstrukcije površine do 12 m2." It sets no limit on how long the object stands. What it allows is placing without the
permit once the conditions of st. 2 are met. Čl. 108 st. 1, the general duty to have a permit, excepts 'slučajeve iz
člana 109'. -/
def noPermitNeeded : Norm Object Placing :=
  { source := src "čl. 109 st. 1 tač. b, st. 2"
    enacted := 20100106
    scope := fun o => o.readyMadeMontage = true ∧ o.areaDm2 ≤ 1200
    deontic := .permission fun _ c => c.buildingPermit = false ∧ c.MeetsSt2 }

/-- Čl. 123 st. 1: "Građevine za potrebe sajmova i javnih manifestacija, te privremeni montažni objekti koji će se
koristiti duže od 90 dana od njihovog postavljanja, mogu se postavljati samo na osnovu odobrenja za građenje za
privremene građevine." The 90 days are read with the montage objects only (the reading that leaves the fair buildings
without a time limit); the witness is no fair building, so the other reading changes nothing. No size is
excepted, and čl. 109 is not reserved, as čl. 108 st. 1 reserves it. -/
def permitForTemporary : Norm Object Placing :=
  { source := src "čl. 123 st. 1"
    enacted := 20100106
    scope := fun o => o.forFairOrEvent = true ∨
      (o.temporary = true ∧ o.readyMadeMontage = true ∧ 90 < o.days)
    deontic := .duty fun _ c => c.buildingPermit = true }

/-- A temporary kiosk of 10 m² to stand for 180 days, for no fair. -/
def kiosk : Object :=
  { readyMadeMontage := true, areaDm2 := 1000, temporary := true, forFairOrEvent := false, eventApproved := false,
    days := 180 }

/-- The same kiosk for 60 days: čl. 109 only. -/
def shortKiosk : Object := { kiosk with days := 60 }

/-- A temporary montage hall of 50 m² for 180 days: čl. 123 only. -/
def hall : Object := { kiosk with areaDm2 := 5000 }

/-- Placed without a permit, everything st. 2 asks for done. -/
def withoutPermit : Placing :=
  { buildingPermit := false, rightProved := true, locationInformation := true, planningConsent := false,
    designWithStakingStudy := true, stakedOut := true }

/-- Neither article is the special one: one goes by size, the other by time. -/
theorem unsettled : ¬ Settled noPermitNeeded permitForTemporary ∧ ¬ Settled permitForTemporary noPermitNeeded :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := shortKiosk) (by simp [noPermitNeeded, shortKiosk, kiosk])
      (by simp [permitForTemporary, shortKiosk, kiosk]))
    (not_moreSpecific_of (t := hall) (by simp [permitForTemporary, hall, kiosk])
      (by simp [noPermitNeeded, hall, kiosk]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Witness: a temporary ready-made kiosk of 10 m² to be used for 180 days. It is within the 12 m² of čl. 109 st. 1
tač. b, so with the conditions of st. 2 met it may be placed without a building permit; it is a temporary montage object
used for more than 90 days, so čl. 123 st. 1 allows its placing only on the basis of one. -/
theorem conflict : GenuineConflict noPermitNeeded permitForTemporary :=
  ⟨kiosk,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [noPermitNeeded, kiosk]),
      Norm.applies_of_no_exceptions rfl (by simp [permitForTemporary, kiosk]),
      withoutPermit, by simp [withoutPermit, Placing.MeetsSt2], by simp [withoutPermit]⟩,
    unsettled⟩

end BihLaw.Findings.Bih0750CrossCheck
