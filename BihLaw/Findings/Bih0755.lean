import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0755: a kiosk of up to 12 m² for a fair of up to 90 days: no permit, consent or location information needed (čl. 109 st. 5 tač. e) vs without a permit only with location information or consent, design and staking (čl. 109 st. 1 tač. b with st. 2)

Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26; the amending laws
applied in MH-190), čl. 2 st. 1 tač. 31, čl. 108 st. 1, čl. 109 st. 1, 2, 5 and 6 as 7/26 replaced the article.
Formalized in MH-771.

Modelling choices.
* Situation: a work an investor wants to carry out, with the facts that place it under st. 1 or st. 5 tač. e. Conduct:
  whether it is carried out and which of the acts the article names were obtained first.
* St. 2 is a prohibition ('mogu se izvoditi bez odobrenja za građenje jedino ako'), the rest of čl. 108 st. 1: a work of
  st. 1 is carried out on a building permit or on the four conditions. Both items of st. 1 are kept in its scope.
* St. 5 tač. e waives the permit, the consent and the location information in words. It says nothing of the design and
  the staking, so the module rests the collision on the location information alone. St. 6 (proof of the right to
  build) is kept as a condition of the permission.
* **The reading the finding rests on**: a work in both lists of čl. 109 is under both. Were tač. e read as taking the
  fair buildings out of st. 2, nothing would collide (`no_collision_if_special`); no words of čl. 109 say so.
* Priority: one article, all text of 7/26; the conditions cross (`incomparable`): tač. e takes fair buildings of any
  size and kind, st. 1 tač. b small montage objects of any purpose and duration. So *lex specialis* does not settle
  the pair, and no `Settled` theorem is available. St. 1 and st. 5 do not name each other.
* Čl. 123 st. 1 (buildings for fairs only on a permit for temporary buildings) is a separate question and is not used.
-/

namespace BihLaw.Findings.Bih0755

open BihLaw

/-- A work an investor wants to carry out. -/
structure Work where
  /-- an auxiliary building of st. 1 tač. a -/
  auxiliaryOfHouse : Bool
  /-- 'montažni objekat' or 'kiosk gotove konstrukcije' (st. 1 tač. b) -/
  montage : Bool
  /-- the area, in dm² (12 m² = 1200 dm²) -/
  areaDm2 : Nat
  /-- 'privremena građevina' (čl. 2 st. 1 tač. 31) -/
  temporary : Bool
  /-- 'za potrebe sajmova i javnih manifestacija' -/
  forFairOrEvent : Bool
  /-- 'odobrenih po posebnom propisu' -/
  approvedUnderSpecialRegulation : Bool
  /-- how long it is to stand, in days -/
  days : Nat
  /-- 'dokaz o pravu građenja u skladu sa članom 114.' (st. 6) -/
  proofOfRightToBuild : Bool

/-- What the investor does. -/
structure Course where
  carriedOut : Bool
  /-- 'odobrenje za građenje' obtained -/
  buildingPermit : Bool
  /-- 'prethodno riješeni imovinsko-pravni odnosi o čemu postoji valjan dokaz' -/
  propertySettled : Bool
  /-- 'uredno zatražena i dobivena lokacijska informacija, odnosno urbanistička saglasnost' -/
  locationInformationOrConsent : Bool
  /-- 'napravljen odgovarajući projekat za izvođenje sa elaboratom o iskolčavanju objekta' -/
  designWithStakingStudy : Bool
  /-- 'izvršeno njegovo iskolčavanje od strane ovlaštenog organa' -/
  stakedOut : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article }

/-- Čl. 109 st. 5 tač. e with st. 6: "Odobrenje za građenje, kao ni urbanistička saglasnost, odnosno lokacijska
informacija nisu potrebni za sljedeće zahvate: … e) privremenih građevina za potrebe sajmova i javnih manifestacija
odobrenih po posebnom propisu s najdužim rokom trajanja do 90 dana, nakon čega se građevina mora ukloniti"; st. 6:
"Izvođenje radova iz stava (5) ovog člana vrši se na osnovu dokaza o pravu građenja u skladu sa članom 114."

Conditions encoded: a temporary building, for a fair or public event, approved under the special regulation, for at
most 90 days, with the proof of the right to build. Allows: carrying it out without a building permit and without
location information or consent, the property relations being settled. -/
def nothingNeeded : Norm Work Course :=
  { source := src "čl. 109 st. 5 tač. e"
    scope := fun w => w.temporary = true ∧ w.forFairOrEvent = true ∧ w.approvedUnderSpecialRegulation = true ∧
      w.days ≤ 90 ∧ w.proofOfRightToBuild = true
    deontic := .permission fun _ c => c.carriedOut = true ∧ c.propertySettled = true ∧ c.buildingPermit = false ∧
      c.locationInformationOrConsent = false }

/-- Čl. 109 st. 2 for the works of st. 1: "Radovi iz prethodnog stava mogu se izvoditi bez odobrenja za građenje jedino
ako su prethodno riješeni imovinsko-pravni odnosi o čemu postoji valjan dokaz, uredno zatražena i dobivena lokacijska
informacija, odnosno urbanistička saglasnost, napravljen odgovarajući projekat za izvođenje sa elaboratom o
iskolčavanju objekta i drugog zahvata u prostoru, te izvršeno njegovo iskolčavanje od strane ovlaštenog organa."

Conditions encoded: a work of st. 1, tač. a or tač. b ("postavljanje montažnih objekata i kioska gotove konstrukcije
površine do 12 m2"). Compliant: it is carried out without a building permit only with all four conditions met. -/
def onlyIfPrepared : Norm Work Course :=
  { source := src "čl. 109 st. 2"
    scope := fun w => w.auxiliaryOfHouse = true ∨ (w.montage = true ∧ w.areaDm2 ≤ 1200)
    deontic := .duty fun _ c => c.carriedOut = true → c.buildingPermit = false →
      c.propertySettled = true ∧ c.locationInformationOrConsent = true ∧ c.designWithStakingStudy = true ∧
        c.stakedOut = true }

/-- A kiosk of finished construction of 10 m² for a ten-day fair approved under the special regulation. -/
def fairKiosk : Work :=
  { auxiliaryOfHouse := false, montage := true, areaDm2 := 1000, temporary := true, forFairOrEvent := true,
    approvedUnderSpecialRegulation := true, days := 10, proofOfRightToBuild := true }

/-- The exhibitor designs the kiosk and has it staked out, but obtains neither permit nor location information. -/
def withoutInformation : Course :=
  { carriedOut := true, buildingPermit := false, propertySettled := true, locationInformationOrConsent := false,
    designWithStakingStudy := true, stakedOut := true }

theorem collide : Collide nothingNeeded onlyIfPrepared fairKiosk :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, by decide⟩),
    withoutInformation, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion (h rfl rfl).2.1⟩

/-- The conditions cross: a fair tent of 200 m² is under tač. e only, a kiosk of 10 m² for no fair under st. 1 tač. b
only. -/
theorem incomparable :
    ¬ MoreSpecific nothingNeeded onlyIfPrepared ∧ ¬ MoreSpecific onlyIfPrepared nothingNeeded := by
  constructor
  · refine not_moreSpecific_of (t := { fairKiosk with areaDm2 := 20000 }) ⟨rfl, rfl, rfl, by decide, rfl⟩ ?_
    rintro (h | ⟨_, h⟩)
    · exact Bool.noConfusion h
    · exact absurd h (by decide)
  · exact not_moreSpecific_of (t := { fairKiosk with forFairOrEvent := false }) (Or.inr ⟨rfl, by decide⟩)
      fun h => Bool.noConfusion h.2.1

/-- The witness in words: an exhibitor with the proof of the right to build places a kiosk of finished construction of
10 m² for a ten-day fair in Goražde approved under the special regulation, without location information or an urban
planning consent. It is a temporary building for a fair of up to 90 days, so under čl. 109 st. 5 tač. e neither is
needed; it is a kiosk of up to 12 m², a work of st. 1 tač. b, so under st. 2 it may be placed without a building permit
only if one of them was obtained. One act, crossing conditions, no clause on priority. -/
theorem conflict : GenuineConflict nothingNeeded onlyIfPrepared :=
  ⟨fairKiosk, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading the module does not take: tač. e as the special rule for fairs, taking its buildings out of st. 2. -/
def onlyIfPreparedSpecial : Norm Work Course :=
  { onlyIfPrepared with
    exceptions := [{ source := src "čl. 109 st. 5 tač. e", holds := nothingNeeded.scope }] }

/-- Control: on that reading the two never collide. -/
theorem no_collision_if_special (w : Work) : ¬ Collide nothingNeeded onlyIfPreparedSpecial w := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton_self _) ha.1

end BihLaw.Findings.Bih0755
