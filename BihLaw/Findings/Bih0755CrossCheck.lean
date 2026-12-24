import BihLaw.Defeasible

/-!
# BIH-0755, cross-check (MH-1128)

Written from the articles, without the first module. A temporary building for an approved fair or public event of up to
90 days needs neither a building permit nor a planning consent or location information (čl. 109 st. 5 tač. e); a
ready-made montage object or kiosk of up to 12 m² may be placed without a building permit only if one of the latter two
was obtained, with a design and staking (čl. 109 st. 2 with st. 1 tač. b).
-/

namespace BihLaw.Findings.Bih0755CrossCheck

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

/-- Čl. 109 st. 5 tač. e: "Odobrenje za građenje, kao ni urbanistička saglasnost, odnosno lokacijska informacija nisu
potrebni za sljedeće zahvate: … privremenih građevina za potrebe sajmova i javnih manifestacija odobrenih po posebnom
propisu s najdužim rokom trajanja do 90 dana, nakon čega se građevina mora ukloniti". St. 6 keeps the proof of the
right to build (čl. 114), so what is allowed is placing without the three acts, with that proof. -/
def fairBuildingFree : Norm Object Placing :=
  { source := src "čl. 109 st. 5 tač. e, st. 6"
    enacted := 20100106
    scope := fun o => o.temporary = true ∧ o.forFairOrEvent = true ∧ o.eventApproved = true ∧ o.days ≤ 90
    deontic := .permission fun _ c => c.buildingPermit = false ∧ c.planningConsent = false ∧
      c.locationInformation = false ∧ c.rightProved = true }

/-- Čl. 109 st. 2: "Radovi iz prethodnog stava mogu se izvoditi bez odobrenja za građenje jedino ako su prethodno
riješeni imovinsko-pravni odnosi …, uredno zatražena i dobivena lokacijska informacija, odnosno urbanistička
saglasnost, napravljen odgovarajući projekat za izvođenje sa elaboratom o iskolčavanju …, te izvršeno njegovo
iskolčavanje", for the works of st. 1 tač. b: "postavljanje montažnih objekata i kioska gotove konstrukcije površine do
12 m2". Neither st. 2 nor st. 5 reserves the other. -/
def smallObjectConditions : Norm Object Placing :=
  { source := src "čl. 109 st. 2 (with st. 1 tač. b)"
    enacted := 20100106
    scope := fun o => o.readyMadeMontage = true ∧ o.areaDm2 ≤ 1200
    deontic := .duty fun _ c => c.buildingPermit = false → c.MeetsSt2 }

/-- A temporary kiosk of 10 m² for an approved fair of 10 days. -/
def fairKiosk : Object :=
  { readyMadeMontage := true, areaDm2 := 1000, temporary := true, forFairOrEvent := true, eventApproved := true,
    days := 10 }

/-- A temporary hall of 50 m² for the same fair: st. 5 only. -/
def fairHall : Object := { fairKiosk with areaDm2 := 5000 }

/-- A kiosk of 10 m² for no fair: st. 1 and 2 only. -/
def streetKiosk : Object := { fairKiosk with forFairOrEvent := false, eventApproved := false }

/-- Placed on the proof of the right to build alone. -/
def freely : Placing :=
  { buildingPermit := false, rightProved := true, locationInformation := false, planningConsent := false,
    designWithStakingStudy := false, stakedOut := false }

/-- Neither paragraph is the special one: one goes by purpose and time, the other by size and make. -/
theorem unsettled : ¬ Settled fairBuildingFree smallObjectConditions ∧
    ¬ Settled smallObjectConditions fairBuildingFree :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := fairHall) (by simp [fairBuildingFree, fairHall, fairKiosk])
      (by simp [smallObjectConditions, fairHall, fairKiosk]))
    (not_moreSpecific_of (t := streetKiosk) (by simp [smallObjectConditions, streetKiosk, fairKiosk])
      (by simp [fairBuildingFree, streetKiosk, fairKiosk]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Witness: a temporary ready-made kiosk of 10 m² for an approved fair of 10 days. St. 5 tač. e lets it be placed with no
permit, planning consent or location information; it is also a kiosk of up to 12 m², and st. 2 lets those be placed
without a permit only if location information or a planning consent was obtained. -/
theorem conflict : GenuineConflict fairBuildingFree smallObjectConditions :=
  ⟨fairKiosk,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [fairBuildingFree, fairKiosk]),
      Norm.applies_of_no_exceptions rfl (by simp [smallObjectConditions, fairKiosk]),
      freely, by simp [freely], by simp [freely, Placing.MeetsSt2]⟩,
    unsettled⟩

/-- Added after the comparison (MH-1128): the collision does not rest on the design or the staking, on which st. 5 is
silent. Whatever st. 5 tač. e allows breaches st. 2 through the missing location information or consent alone. -/
theorem breach_by_missing_information (c : Placing) (hl : c.locationInformation = false)
    (hc : c.planningConsent = false) : ¬ c.MeetsSt2 := by
  intro ⟨_, h, _⟩
  rw [hl, hc] at h
  simp at h

end BihLaw.Findings.Bih0755CrossCheck
